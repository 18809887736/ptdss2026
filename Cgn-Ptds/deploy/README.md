# Cgn-Ptds 部署说明（Docker Compose）

记录日期 2026-12-28 · 目标机：实验机 10.0.0.159 · 本文不含任何密码，密码只放在不入库的 `.env` 里

## 1. 结构

| 服务 | 容器名 | 作用 | 对外端口 |
|---|---|---|---|
| web | `cgn-ptds-web` | Nginx：前端静态页面，并把接口请求转给后端 | 80 |
| backend | `cgn-ptds-backend` | Spring Boot 应用 `cgn-ptds-admin` | 不对外 |
| redis | `cgn-ptds-redis` | 缓存、会话、限流 | 不对外 |

- **数据库不在本栈内**，使用外部 MySQL：`43.155.156.140` 的 `13306` 端口（8.0.46）。同一台主机上 `3306` 端口是 5.7.44，不要用错。
- **镜像在开发机上构建**，经 SSH 传到目标机后加载。目标机上不需要源码，也不需要构建工具。
- 上传文件和日志在目标机的 `/data/ptdss/data/` 下。

## 2. 文件清单

| 文件 | 用途 |
|---|---|
| `compose.yml` | 运行定义。目标机上用的就是这一份 |
| `compose.build.yml` | 构建定义。只在开发机上构建镜像时叠加使用 |
| `.env.example` | 变量模板，入库。实际的 `.env` 不入库 |
| `backend.Dockerfile` | 后端镜像：用 Maven 和 JDK 17 构建，再用 JRE 17 运行 |
| `frontend.Dockerfile` | 前端镜像：用 Node 构建，再用 Nginx 运行 |
| `nginx/default.conf.template` | Nginx 配置模板，启动时按环境变量渲染 |
| `deploy.sh` | 一键部署脚本 |
| `*.Dockerfile.dockerignore` | 两个 Dockerfile 各自的构建上下文忽略规则 |

容器运行时用环境变量覆盖 `application*.yml` 里的数据库、Redis、令牌密钥等配置，所以部署不需要改动代码里的配置文件。

## 3. 首次部署

### 第 1 步：准备数据库

在 `43.155.156.140:13306` 的 `cgn_ptds` 库里依次导入三个脚本。表已经建好时跳过这一步。

| 顺序 | 脚本 | 内容 |
|---|---|---|
| 1 | `sql/cgn_ptds_20261117.sql` | 系统表和初始数据 |
| 2 | `sql/quartz.sql` | 定时任务表 |
| 3 | `sql/cgn_ptds_clean_demo_data.sql` | 可选，清理若依的演示数据 |

用 Navicat 运行 SQL 文件即可。应用使用的账号不要用 root，账号的允许来源要包含实验机的出口地址；云主机有安全组时，安全组也要放行。

### 第 2 步：生成配置

```bash
cd Cgn-Ptds/deploy && ./deploy.sh init
```

脚本会生成 `.env`，并把 Redis 密码和令牌密钥填成随机值。打开 `.env`，填写 `DB_USER` 和 `DB_PASSWORD`。

### 第 3 步：在目标机上建目录

只需执行一次，会要求输入目标机的 sudo 密码：

```bash
./deploy.sh prepare
```

### 第 4 步：构建、传输、启动

```bash
./deploy.sh release
```

### 第 5 步：验证

```bash
./deploy.sh verify
```

两行都返回 `HTTP 200` 表示网页和验证码接口正常。然后用浏览器打开 `http://10.0.0.159` 登录，并立即修改 `admin` 的初始密码。办公网外用 Tailscale 地址 `http://100.110.195.39`。

## 4. 日常操作

以下命令都在 `Cgn-Ptds/deploy/` 下执行。

| 要做的事 | 命令 |
|---|---|
| 发布新版本 | `./deploy.sh release` |
| 发布指定版本 | `./deploy.sh release <标签>` |
| 回滚 | 旧镜像还在目标机上时：把目标机 `.env` 里的 `BACKEND_IMAGE`、`WEB_IMAGE` 改回旧标签，再执行 `./deploy.sh up`。否则执行 `./deploy.sh push <旧标签>` |
| 查看状态 | `./deploy.sh ps` |
| 看日志 | `./deploy.sh logs backend` |
| 重启某个服务 | `./deploy.sh restart backend` |
| 停止全部服务 | `./deploy.sh down` |

标签默认是 git 短提交号；工作区有未提交的改动时，后面会加上 `-dirty`。

首次推送之后，目标机上的 `.env` 是权威版本，脚本不再覆盖它。要在目标机上改数据目录或端口，直接改目标机上的 `.env`，再执行 `./deploy.sh up`。

## 5. 变量说明

| 变量 | 说明 |
|---|---|
| `BACKEND_IMAGE`、`WEB_IMAGE` | 镜像标签，由 `deploy.sh push` 自动改写 |
| `DB_URL` | 数据库 JDBC 连接串 |
| `DB_USER`、`DB_PASSWORD` | 数据库账号 |
| `REDIS_PASSWORD` | Redis 密码 |
| `TOKEN_SECRET` | 登录令牌的签名密钥，不少于 32 位 |
| `HTTP_PORT` | 网页端口，默认 80 |
| `WEB_BIND` | 对外发布的网卡。默认 `0.0.0.0`，办公网和 Tailscale 都能访问；填 Tailscale 地址则只经 Tailscale 访问 |
| `API_PREFIX` | 接口前缀，与前端 `VITE_APP_BASE_API` 一致 |
| `DATA_DIR` | 数据目录，相对 `.env` 所在的目录 |
| `BACKEND_JAVA_OPTS`、`*_MEM_LIMIT` | JVM 参数和各容器的内存上限 |

## 6. 注意事项

1. **数据库延迟高。** 从实验机到数据库一次往返约 250 到 290 毫秒，页面会明显偏慢。这是物理距离造成的。
2. **连接必须加密。** `DB_URL` 里是 `sslMode=REQUIRED`。数据库不支持加密时改为 `PREFERRED`。
3. **调试入口已关闭。** Druid 控制台和 Swagger 在测试环境用环境变量关掉了，Nginx 上也拦了一层。
4. **内存上限。** 三个容器合计最多约 2.3 GB；实验机可用约 5 GB。
5. **代码里的配置文件还没改。** `application-druid.yml` 里仍有明文数据库密码，`logback.xml` 里的日志路径仍然写死。容器里靠挂载和环境变量绕开了，但明文密码应该尽快从仓库里去掉并更换。
6. **`.env` 不入库。** 它被 `deploy/.gitignore` 忽略，权限应为 600。
7. **脚本运行的前提。** 开发机要有 Docker、buildx、rsync、openssl，并能 SSH 到目标机；目标机上的账号要在 docker 组里。
8. **每次推送会多次连接目标机。** 目标机目前是密码登录，一次推送要输入多次密码；给目标机配置 SSH 公钥后可以免密。

## 7. 排障

| 现象 | 可能原因 | 处理 |
|---|---|---|
| 后端起不来，日志里有 `Access denied` | 数据库账号或密码不对 | 核对 `.env` 里的 `DB_USER`、`DB_PASSWORD` |
| 日志里有 `Communications link failure` 或连接超时 | 实验机连不到数据库：端口写错，或账号、安全组没有放行实验机的出口地址 | 确认端口是 13306，并在实验机上核对放行情况 |
| 日志里有 `Connections using insecure transport are prohibited` | 连接串要求加密，但数据库不支持 | 把 `DB_URL` 里的 `sslMode` 改为 `PREFERRED` |
| 网页能打开，接口返回 502 | 后端还没启动完，或在反复重启 | 等一分钟后重试；仍有问题看 `./deploy.sh logs backend` |
| 验证码图片不显示 | 镜像里缺字体 | 镜像已安装字体；仍有问题时看后端日志 |
| `deploy.sh push` 很慢 | 镜像需要经网络传输 | 正常现象，后端镜像约几百 MB |
| `docker compose up` 提示 `network cgn-ptds was found but has incorrect label` | 已有同名网络，但不是由本 compose 创建的 | 执行 `docker network rm cgn-ptds` 后重试；网络上还连着其他容器时先把它们移开 |
