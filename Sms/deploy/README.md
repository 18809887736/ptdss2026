# Cgn-Ptds 短信服务部署说明（Docker Compose）

记录日期 2026-12-29 · 目标机：实验机 10.0.0.159 · 本文不含任何密码，密码只放在不入库的 `.env` 里

## 1. 结构

| 服务 | 容器名 | 作用 | 对外端口 |
|---|---|---|---|
| sms | `cgn-ptds-sms` | Spring Boot 应用 `cgn-ptds-sms` | 8081 |
| redis | `cgn-ptds-sms-redis` | 验证码、发送间隔限制、限流计数 | 不对外 |

- **不需要 MySQL。** 这个栈里只有短信服务和 Redis。
- **镜像在开发机上构建**，经 SSH 传到目标机后加载。目标机上不需要源码，也不需要构建工具。
- Redis 的数据在目标机的 `/data/ptdss-sms/data/` 下。
- **和主应用（Cgn-Ptds）是两个独立的栈**，网络名分别是 `cgn-ptds-sms` 和 `cgn-ptds`，默认不互通。其他程序通过 `http://<目标机>:8081` 调用短信接口。

## 2. 文件清单

| 文件 | 用途 |
|---|---|
| `compose.yml` | 运行定义。目标机上用的就是这一份 |
| `compose.build.yml` | 构建定义。只在开发机上构建镜像时叠加使用 |
| `.env.example` | 变量模板，入库。实际的 `.env` 不入库 |
| `sms.Dockerfile` | 服务镜像：用 Maven 和 JDK 17 构建，再用 JRE 17 运行 |
| `deploy.sh` | 一键部署脚本，用法与主应用的一致 |
| `sms.Dockerfile.dockerignore` | 构建上下文的忽略规则 |

容器运行时用环境变量覆盖 `application.yml` 里的 Redis、管理令牌和腾讯云参数，所以部署不需要改动代码里的配置文件。

## 3. 首次部署

以下命令都在 `Sms/deploy/` 下执行。

### 第 1 步：生成配置

```bash
./deploy.sh init
```

脚本会生成 `.env`，并把 Redis 密码和管理令牌填成随机值。此时短信功能是关闭的：服务可以启动，发送接口返回“短信服务未启用”。要真正发送短信，打开 `.env` 填写腾讯云参数，并把 `SMS_ENABLED` 改为 `true`。

### 第 2 步：在目标机上建目录

只需执行一次，会要求输入目标机的 sudo 密码：

```bash
./deploy.sh prepare
```

### 第 3 步：构建、传输、启动

```bash
./deploy.sh release
```

### 第 4 步：验证

```bash
./deploy.sh verify
```

`POST .../sms/sendCode` 返回 `HTTP 200`、`GET .../sms/remainCount` 返回 `HTTP 401` 表示服务正常。`verify` 发送的是不合法的手机号，接口在校验手机号时就会拒绝，不会真的发出短信。

## 4. 日常操作

| 要做的事 | 命令 |
|---|---|
| 发布新版本 | `./deploy.sh release` |
| 发布指定版本 | `./deploy.sh release <标签>` |
| 回滚 | 旧镜像还在目标机上时：把目标机 `.env` 里的 `SMS_IMAGE` 改回旧标签，再执行 `./deploy.sh up`。否则执行 `./deploy.sh push <旧标签>` |
| 查看状态 | `./deploy.sh ps` |
| 看日志 | `./deploy.sh logs sms` |
| 重启某个服务 | `./deploy.sh restart sms` |
| 停止全部服务 | `./deploy.sh down` |

标签默认是 git 短提交号；`Sms/` 目录里有未提交的改动时，后面会加上 `-dirty`。

首次推送之后，目标机上的 `.env` 是权威版本，脚本不再覆盖它。要在目标机上改端口或腾讯云参数，直接改目标机上的 `.env`，再执行 `./deploy.sh up`。

## 5. 变量说明

| 变量 | 说明 |
|---|---|
| `SMS_IMAGE` | 镜像标签，由 `deploy.sh push` 自动改写 |
| `REDIS_PASSWORD` | Redis 密码 |
| `REDIS_USER` | Redis 进程在容器里使用的 uid:gid，默认 `0:0`（root，数据文件归 root）。想让数据文件归宿主机用户时改成该用户的 uid:gid（如 `1000:1000`），并先把 `DATA_DIR` 下的内容 chown 给它；切换属主免 sudo 的办法见排障表 |
| `SMS_ADMIN_TOKEN` | 管理令牌，不少于 32 位。调用查询套餐余量、校验验证码时放在请求头 `Authorization: Bearer <令牌>` |
| `SMS_ENABLED` | 是否启用短信功能，默认 `false` |
| `SMS_SDK_APP_ID`、`SMS_APP_KEY`、`SMS_TEMPLATE_ID`、`SMS_SIGN_NAME` | 腾讯云短信应用参数，含义见上一级目录的 README.md |
| `SMS_SECRET_ID`、`SMS_SECRET_KEY` | 查询套餐余量用的接口密钥 |
| `SMS_TRUST_PROXY_HEADERS` | 默认 `false`。服务前面有 Nginx 等反向代理时设为 `true` |
| `SMS_CORS_ALLOWED_ORIGINS` | 允许浏览器跨源（CORS）直接调用接口的来源列表，逗号分隔，如 `http://127.0.0.1:8088`。留空不启用；填 `*` 表示允许任意来源。需要管理令牌的接口仍要令牌 |
| `SMS_PORT` | 对外端口，默认 8081 |
| `SMS_BIND` | 对外发布的网卡。默认 `0.0.0.0`，办公网和 Tailscale 都能访问；填 Tailscale 地址则只经 Tailscale 访问；只给本机的其他程序调用时填 `127.0.0.1` |
| `DATA_DIR` | 数据目录，相对 `.env` 所在的目录 |
| `SMS_JAVA_OPTS`、`*_MEM_LIMIT` | JVM 参数和各容器的内存上限 |

## 6. 注意事项

1. **发送接口不需要鉴权。** 能访问到 8081 端口的人都可以触发发送验证码，只有每手机号 60 秒一次、每 IP 每分钟 10 次的限制。只打算给主应用的后端调用时，建议把 `SMS_BIND` 设成 `127.0.0.1` 或 Tailscale 地址。
2. **短信功能默认关闭。** `SMS_ENABLED=false` 时不调用腾讯云，发送接口只返回提示。
3. **管理令牌要保密。** 拿到它就能查询套餐余量、校验验证码。
4. **放在反向代理后面时要打开 `SMS_TRUST_PROXY_HEADERS`。** 否则限流会把所有请求都算成代理服务器的 IP。
5. **旧的发送接口已用真实密钥确认过。** 发送短信沿用原系统的 qcloudsms SDK，2026-12-29 用真实密钥（AppID 1400495278，模板 901003 + 签名"阜新市中等职业技术学校"）真发验证成功，腾讯云正常受理并计费。
6. **内存上限。** 两个容器合计最多约 640 MB。
7. **`.env` 不入库。** 它被 `deploy/.gitignore` 忽略，权限应为 600。
8. **脚本运行的前提。** 开发机要有 Docker、buildx、rsync、openssl，并能 SSH 到目标机；目标机上的账号要在 docker 组里。

## 7. 排障

| 现象 | 可能原因 | 处理 |
|---|---|---|
| 发送接口返回“短信服务未启用” | `SMS_ENABLED` 还是 `false` | 在目标机 `.env` 里改为 `true` 并填好腾讯云参数，再执行 `./deploy.sh up` |
| 发送接口返回“短信服务配置不完整” | 腾讯云参数没填全 | 核对 `SMS_SDK_APP_ID`、`SMS_APP_KEY`、`SMS_TEMPLATE_ID`、`SMS_SIGN_NAME` |
| 发送接口返回“短信发送失败，请稍后重试” | 腾讯云拒绝了请求，或目标机连不上腾讯云 | 看服务日志里 `短信发送失败` 或 `短信发送异常` 那一行 |
| 查询套餐余量返回“查询短信套餐余量失败” | `SMS_SECRET_ID`、`SMS_SECRET_KEY` 不对或没配置，或连不上腾讯云 | 核对后执行 `./deploy.sh up`，并看服务日志 |
| 查询套餐余量返回 HTTP 401 | 没带管理令牌，或与 `.env` 里的 `SMS_ADMIN_TOKEN` 不一致 | 核对请求头 `Authorization: Bearer <令牌>` |
| 提示“访问过于频繁” | 同一 IP 每分钟超过 10 次 | 一分钟后自动恢复 |
| 提示“验证码发送过于频繁” | 同一手机号 60 秒内重复请求 | 等一分钟再试 |
| 服务起不来，日志里有 Redis 连接错误 | Redis 没起来，或密码不一致 | 用 `./deploy.sh ps` 看 redis 是否 healthy，用 `./deploy.sh logs sms` 看原因 |
| `docker compose up` 提示 `network cgn-ptds-sms was found but has incorrect label` | 已有同名网络，但不是由本 compose 创建的 | 执行 `docker network rm cgn-ptds-sms` 后重试 |
| `deploy.sh verify` 只打印一行提示 | `SMS_BIND` 不是 `0.0.0.0`，服务没有对外发布 | 在能访问该地址的机器上检查 |
| 浏览器打开 `http://<机>:8081/sms/sendCode` 显示一个演示页面 | 这是内置演示页（GET 返回页面，发送仍只接受 POST），属正常现象 | 在页面上点「发送」或用 curl 以 POST 调用 |
| 打包 `Sms` 目录时报 `deploy/data` 下文件"拒绝访问" | Redis 数据文件归容器用户（默认 root）所有，宿主机普通用户读不了 | 不需要数据可跳过；需要时把 `DATA_DIR` 内容 chown 给宿主机用户。免 sudo 的办法：`docker run --rm -v <DATA_DIR绝对路径>:/data redis:7-alpine chown -R <uid>:<gid> /data`；根治则设 `REDIS_USER=<uid>:<gid>` 后 `up -d` |
