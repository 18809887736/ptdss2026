# PTDSS2026 项目长期笔记

## 项目定位
- 中广核电力交易辅助决策系统（cgn-ptds），基于 RuoYi-Vue v3.9.3（springboot3 分支）二次开发。
- 后端：JDK 17 / Spring Boot 3.5.16 / Spring Security + JWT / MyBatis + PageHelper / Druid / MySQL 8.0 / Redis / Quartz；前端：Vue 3.5 + Element Plus 2.14 + Vite 6 + Pinia + ECharts 6（JavaScript，非 TS）。
- 代码在 `Cgn-Ptds/`：admin / framework / system / quartz / generator / common / ui；目前仅底座，无业务模块代码（views 只有 system、monitor、tool）。

## 关键文档（docs/）
- `中广核电力交易辅助决策系统-开发文档.md`（11078 行，V1.0 2026-12-22）：41 个业务事件的菜单/字典/接口/表设计，附录 A/B/C 为菜单、字典、建表 SQL；规划新增业务模块 `cgn-ptds-trade`（包 com.cgn.ptds.trade，子包 common/market/decision/declare/settlement/review/config）。
- `PTDSS2026一期落地方案.md`（2026-12-28 草案）：一期只做结算单闭环（事件 35、36、40/41、27 的入口），目标 2027-02-04；单体部署 + 独立 Python OCR 服务；新增 settle 相关表 settle_file/settle_subject_version/settle_subject/settle_record/settle_record_item/settle_change_log/settle_unit_auth；按可拆分标准（settle-api 模块）开发。
- `GitHub可利用项目调研第二版/`：开源组件选型，底座已定 RuoYi v3.9.3，算法服务 Python FastAPI。
- `repo-branch-migration-plan.md`：分支规范，master 已设为保护分支，后续走 feature/xxx + PR。
- `实验机/10.0.0.159.md`：Docker 实验机（麒麟 V10，Docker 26.1.3 + Compose v2.35.1 + Portainer + Tailscale），业务系统尚未部署，待办含编写 Dockerfile/compose、修改默认密码密钥。

## 分支状态
- master：当前开发主线（含底座 + docs）。
- 王思泽 分支有未合并 WIP 提交 a5a31d5「机组配置和考核参数配置」：新增 cgn-ptds-trade 模块 pom、引入 MyBatis-Plus 3.5.15、navType 改 3（纯顶部）、导航栏显示角色标签、删除 MyBatisConfig 等。
- docs/问题/ 下 3 张截图：分时段交易限价页面（智慧发电→配置→分时段交易限价）空表，对比另一个参考平台有数据，疑似待解决问题记录。
