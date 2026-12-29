# Cgn-Ptds 短信服务（cgn-ptds-sms）

独立的 Spring Boot 服务，Spring Boot 3.5.16 + JDK 17，只依赖 Redis，不依赖 MySQL。提供腾讯云短信的验证码发送、校验和套餐余量查询，自 `StudentSystem2025` 的 `SmsController` 迁移而来。部署方式见 [deploy/README.md](deploy/README.md)。

## 1. 接口

返回结构统一为 `{"code":200,"msg":"操作成功","data":...}`，与 Cgn-Ptds 主应用一致：

- 成功时 `code` 为 200。
- 出错时 HTTP 状态码仍是 200，`code` 为 500，`msg` 是可以直接展示给用户的提示。
- 需要管理令牌的接口没带令牌或令牌不对时，是 HTTP 401，`code` 为 401。

| 方法 | 路径 | 鉴权 | 请求体 | 说明 |
|---|---|---|---|---|
| GET | `/sms/sendCode` | 不需要 | 无 | **内置演示页**。浏览器地址栏直接打开时返回一个可交互的演示页面（自动发一次格式不合法的真实请求并显示结果）；GET 本身不触发任何业务逻辑 |
| POST | `/sms/sendCode` | 不需要 | `{"phonenumber":"13800138000"}` | 发送验证码短信 |
| POST | `/sms/validateCode` | 管理令牌 | `{"phonenumber":"13800138000","code":"123456"}` | 校验验证码，通过后立即失效 |
| GET | `/sms/remainCount` | 管理令牌 | 无 | 查询套餐剩余条数，`data` 是条数 |

管理令牌放在请求头 `Authorization: Bearer <SMS_ADMIN_TOKEN>`。

```bash
curl -X POST http://localhost:8080/sms/sendCode -H 'Content-Type: application/json' -d '{"phonenumber":"13800138000"}'
```

```bash
curl http://localhost:8080/sms/remainCount -H "Authorization: Bearer $SMS_ADMIN_TOKEN"
```

发送验证码不需要鉴权，靠下面三条限制防止被刷：同一手机号 60 秒只能发一次；同一来源 IP 每分钟最多 10 次请求；验证码 2 小时有效，输错 5 次作废。这三个数值都可以在 `application.yml` 里调整。

这些接口是给服务端之间调用的。演示页与接口同源，浏览器直接打开 `http://<服务地址>/sms/sendCode` 就能演示，不依赖 CORS 配置。浏览器页面（例如前端开发服务器）要跨源直接调用时，才需要配置 CORS：给环境变量 `SMS_CORS_ALLOWED_ORIGINS` 一个逗号分隔的来源列表，例如 `http://127.0.0.1:8088,https://ptds.example.com`。配置后，列表内来源的预检请求直接放行、实际请求的响应会带上 `Access-Control-Allow-Origin`，列表外来源返回 403；填 `*` 表示允许任意来源。留空（默认）不启用，跨源请求保持被浏览器拦截，服务端行为与未配置时完全一样。注意：即使配置了 CORS，需要管理令牌的接口仍要令牌，管理令牌不要放进浏览器前端。

## 2. 配置

配置在 `src/main/resources/application.yml` 的 `sms:` 段。密钥一律通过环境变量注入，不写进仓库：

| 环境变量 | 默认值 | 说明 |
|---|---|---|
| `SMS_ENABLED` | `false` | 是否启用短信功能。为 `false` 时发送接口只返回“短信服务未启用” |
| `SMS_SDK_APP_ID` | 空 | 腾讯云短信应用的 SDK AppID |
| `SMS_APP_KEY` | 空 | 短信应用的 AppKey，发送短信用 |
| `SMS_TEMPLATE_ID` | 空 | 验证码短信的模板 ID，模板只需要一个参数（验证码） |
| `SMS_SIGN_NAME` | 空 | 短信签名内容 |
| `SMS_SECRET_ID`、`SMS_SECRET_KEY` | 空 | 查询套餐余量用的接口密钥（CAM 的 SecretId 和 SecretKey），与 AppKey 不是同一组 |
| `SMS_ADMIN_TOKEN` | 空 | 管理令牌。不配置时需要授权的接口都无法访问 |
| `SMS_TRUST_PROXY_HEADERS` | `false` | 是否信任反向代理传来的 `X-Forwarded-For`、`X-Real-IP`。放在 Nginx 等代理后面时设为 `true`，否则限流会把所有请求都算成代理的 IP |
| `SMS_CORS_ALLOWED_ORIGINS` | 空 | 允许浏览器跨源（CORS）调用的来源列表，逗号分隔。留空不启用，`*` 表示允许任意来源 |
| `REDIS_HOST`、`REDIS_PORT`、`REDIS_DATABASE` | `localhost`、`6379`、`0` | Redis 地址 |
| `REDIS_PASSWORD`、`REDIS_TIMEOUT` | 空、`10s` | Redis 密码和连接超时 |

## 3. 本地运行与测试

需要 JDK 17 或更高版本、Maven 3.6.3 或更高版本，以及一个 Redis。`pom.xml` 指向了阿里云的 Maven 镜像。

```bash
mvn test
```

测试不访问网络，也不需要 Redis，约 10 秒跑完。

```bash
REDIS_HOST=localhost SMS_ADMIN_TOKEN=change-me-to-a-random-string mvn spring-boot:run
```

## 4. 和原系统的差异

- **验证码由服务端生成。** 原系统由前端把验证码传上来，任何人都能给任意手机号指定验证码。
- **验证码存在 Redis 里并带过期时间。** 原系统存在 `sms` 表里，再用定时任务清理。
- **鉴权方式变了。** 原系统依赖若依的登录；这里查询套餐余量需要管理令牌。
- **校验验证码独立成了接口。** 原系统在 `/signUpLogin` 里比对验证码；这里是 `POST /sms/validateCode`，由业务后端在用户提交验证码后调用。
- **发送失败会报错。** 原系统忽略腾讯云的返回结果，照常保存验证码。
- **套餐余量改为求和。** 原来的循环只统计到最后一个未过期的套餐包。
- **加了防刷限制。** 见第 1 节。
- **密钥没有搬过来。** 原项目里的 AppKey、SecretId、SecretKey、模板 ID、签名都没有写进仓库，由环境变量提供。

发送短信仍然沿用原系统的 qcloudsms SDK，查询套餐余量用腾讯云 API 3.0 的 SDK。限流注解和切面、统一返回结构、异常处理改写自若依（MIT 协议）。

## 5. 代码结构

```
src/main/java/com/cgn/ptds/sms
├── SmsApplication.java              启动类
├── annotation/RateLimiter.java      限流注解
├── aspectj/RateLimiterAspect.java   限流切面（Redis 脚本计数）
├── config/
│   ├── CorsConfig.java              浏览器跨源（CORS）规则，来源列表来自配置
│   ├── SecurityConfig.java          接口鉴权规则
│   └── properties/SmsProperties.java  sms.* 配置项
├── constant/CacheConstants.java     Redis key 常量
├── core/domain/
│   ├── AjaxResult.java              统一返回结构
│   └── model/                       请求体
├── exception/                       业务异常和全局异常处理
├── sender/                          短信服务商接口和腾讯云实现
├── service/                         验证码的发送、校验逻辑
├── security/                        管理令牌过滤器和 401 响应
├── util/IpUtils.java                取请求方 IP
└── web/controller/SmsController.java
```

测试在 `src/test/java` 下，覆盖验证码逻辑、腾讯云适配、接口鉴权、限流切面和配置绑定。
