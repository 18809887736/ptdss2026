# 中广核电力交易辅助决策系统（cgn-ptds）

面向发电企业的电力交易全流程辅助决策系统，基于 RuoYi-Vue（Spring Boot 3 分支，v3.9.3）二次开发。

## 技术栈

- 后端：JDK 17、Spring Boot 3.5、Spring Security、MyBatis、Redis、JWT、Maven
- 前端：Vue 3、Element Plus、Vite、Pinia、ECharts
- 数据库：MySQL 8.0

## 目录结构

| 目录 | 说明 |
|---|---|
| `cgn-ptds-admin` | 后端服务入口，启动类 `com.cgn.ptds.CgnPtdsApplication` |
| `cgn-ptds-framework` | 框架核心：安全、缓存、MyBatis、数据源等配置 |
| `cgn-ptds-system` | 系统功能模块：用户、角色、菜单、字典等 |
| `cgn-ptds-quartz` | 定时任务 |
| `cgn-ptds-generator` | 代码生成 |
| `cgn-ptds-common` | 通用工具与基础类 |
| `cgn-ptds-ui` | 前端工程（Vue 3） |
| `sql` | 数据库初始化脚本 |

## 本地运行

### 后端

1. 执行 `sql/` 下的脚本初始化数据库（MySQL 8.0，库名 `cgn_ptds`）。
2. 在 `cgn-ptds-admin/src/main/resources/application-druid.yml` 中配置数据库连接，在 `application.yml` 中确认 Redis 地址。
3. 以 Maven 工程导入 IDEA，运行 `CgnPtdsApplication`，服务地址 `http://localhost:8080`。

### 前端

```bash
cd cgn-ptds-ui
npm install --registry=https://registry.npmmirror.com
npm run dev
```

访问 `http://localhost:80`，接口通过 `/dev-api` 代理到后端 8080。

默认账号：admin / admin123（以初始化脚本为准）

## 打包部署

```bash
mvn clean package -Dmaven.test.skip=true   # 后端，产物 cgn-ptds-admin/target/cgn-ptds-admin.jar
cd cgn-ptds-ui && npm run build:prod       # 前端，产物 dist/
```

启动脚本：`cgn-ptds.sh`、`cgn-ptds.bat`（与 jar 包放在同一目录）。
