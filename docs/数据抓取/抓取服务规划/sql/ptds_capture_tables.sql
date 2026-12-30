-- =============================================================================
-- 抓取服务规划：在 cgn_ptds 库里新增的表（共 33 张）
-- 适用版本：MySQL 8.0（以 2026-12-30 导出的 cgn_ptds.sql 为准，97 张表）
-- 实测记录：先导入 cgn_ptds.sql，再执行本文件，在 MySQL 8.0.46 上一次通过，得到 130 张表。
-- 配套文档：docs/数据抓取/抓取服务规划/抓取服务规划.md
--
-- 约定：
--   1. ptds_cap_ 前缀的表归抓取服务读写；其余 ptds_* 业务表只有 Cgn-Ptds 写。
--   2. 审计字段、软删除、active_key 生成列的写法与现有表保持一致。
--   3. 暂存表（ptds_cap_stg_*）不带审计字段，按 stg_updated_at 增量被同步任务取走，过期由清理任务删除。
--
-- 分四部分：
--   一、运行控制 6 张：ptds_cap_job、ptds_cap_job_run、ptds_cap_account、ptds_cap_session、
--                   ptds_cap_raw_doc、ptds_cap_item_error
--   二、映射 1 张：  ptds_cap_mapping（暂存表 → 业务表，带初始化数据）
--   三、暂存 25 张：  ptds_cap_stg_*
--   四、Cgn-Ptds 一侧新增的 1 张：ptds_common_sync_cursor（同步水位）
-- 给 ptds_declare_bill 加领取字段的语句在另一个文件 ptds_declare_bill_claim.sql 里，那个文件只能执行一次。
-- 执行方式：本文件可以重复执行。重复执行会删掉并重建全部 ptds_cap_* 表和 ptds_common_sync_cursor，
--           里面的数据会丢，所以只适合在开发环境这样做；生产环境只执行一次。
-- =============================================================================
SET NAMES utf8mb4;

-- ----------------------------
-- 一、运行控制
-- ----------------------------

DROP TABLE IF EXISTS `ptds_cap_job`;
CREATE TABLE `ptds_cap_job` (
  `job_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `job_code` varchar(64) NOT NULL COMMENT '任务编码，全局唯一，如 disclose.ts.market',
  `job_name` varchar(100) NOT NULL COMMENT '任务名称',
  `job_group` varchar(16) NOT NULL DEFAULT 'DISCLOSE' COMMENT '任务组：DISCLOSE 披露采集、FILE 文件下载、MASTER 主数据、RPA 申报、READBACK 回读',
  `need_login` char(1) NOT NULL DEFAULT 'N' COMMENT '是否需要登录交易中心，字典 `sys_yes_no`',
  `trigger_type` varchar(16) NOT NULL DEFAULT 'CRON' COMMENT '触发方式：CRON 定时、EVENT 事件触发、MANUAL 手动',
  `cron_expr` varchar(100) NULL DEFAULT NULL COMMENT 'Cron 表达式，trigger_type 为 CRON 时必填',
  `time_window` varchar(100) NULL DEFAULT NULL COMMENT '允许运行的时段，如 06:00-23:30；为空不限制',
  `lookback_minutes` int NOT NULL DEFAULT 0 COMMENT '每次运行回看的分钟数，用于补采',
  `timeout_sec` int NOT NULL DEFAULT 900 COMMENT '单次运行超时秒数',
  `max_retry` tinyint NOT NULL DEFAULT 2 COMMENT '失败后的重试次数',
  `concurrency` varchar(24) NOT NULL DEFAULT 'PER_MARKET' COMMENT '并发策略：PER_MARKET 同一市场同时只跑一个、GLOBAL 全局只跑一个、FREE 不限',
  `entry_point` varchar(128) NOT NULL COMMENT '执行入口，Python 模块路径，如 app.jobs.ts_market:run',
  `params_json` json NULL COMMENT '任务参数，JSON；按市场的差异写在这里',
  `enabled` char(1) NOT NULL DEFAULT 'Y' COMMENT '是否启用，字典 `sys_yes_no`',
  `remark` varchar(500) NULL DEFAULT NULL COMMENT '备注',
  `create_by` varchar(64) NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (case when `del_flag` = '0' then 1 else NULL end) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL',
  PRIMARY KEY (`job_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_job`(`job_code` ASC, `active_key` ASC) USING BTREE,
   INDEX `idx_ptds_cap_job_group`(`job_group` ASC, `enabled` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '抓取任务定义' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_job_run`;
CREATE TABLE `ptds_cap_job_run` (
  `run_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `job_id` bigint NOT NULL COMMENT '任务，关联 `ptds_cap_job.job_id`',
  `job_code` varchar(64) NOT NULL COMMENT '任务编码（冗余）',
  `market_code` varchar(64) NULL DEFAULT NULL COMMENT '本次运行的交易市场',
  `trigger_type` varchar(16) NOT NULL COMMENT '触发方式：CRON、EVENT、MANUAL、RETRY',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号，规则 C + yyyyMMddHHmmss + 3 位序号',
  `attempt` tinyint NOT NULL DEFAULT 1 COMMENT '第几次尝试',
  `worker_id` varchar(64) NULL DEFAULT NULL COMMENT '执行进程标识',
  `account_id` bigint NULL DEFAULT NULL COMMENT '使用的登录账号，关联 `ptds_cap_account.account_id`',
  `status` varchar(16) NOT NULL DEFAULT 'RUNNING' COMMENT '结果：RUNNING 运行中、SUCCESS 全部成功、PARTIAL 部分失败、FAILED 失败、TIMEOUT 超时、SKIPPED 跳过',
  `started_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '开始时间',
  `finished_at` datetime NULL DEFAULT NULL COMMENT '结束时间',
  `duration_ms` int NULL DEFAULT NULL COMMENT '耗时，毫秒',
  `data_date_start` date NULL DEFAULT NULL COMMENT '本次处理的数据日期起',
  `data_date_end` date NULL DEFAULT NULL COMMENT '本次处理的数据日期止',
  `items_read` int NOT NULL DEFAULT 0 COMMENT '读取到的记录数',
  `items_staged` int NOT NULL DEFAULT 0 COMMENT '写入暂存表的记录数',
  `items_failed` int NOT NULL DEFAULT 0 COMMENT '解析或校验失败的记录数',
  `snapshot_dir` varchar(500) NULL DEFAULT NULL COMMENT '原始快照目录',
  `error_msg` text NULL COMMENT '失败原因',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`run_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_job_run_batch`(`batch_no` ASC) USING BTREE,
   INDEX `idx_ptds_cap_job_run_job`(`job_id` ASC, `started_at` ASC) USING BTREE,
   INDEX `idx_ptds_cap_job_run_status`(`status` ASC, `started_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '抓取运行记录' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_account`;
CREATE TABLE `ptds_cap_account` (
  `account_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `market_code` varchar(64) NOT NULL COMMENT '交易市场编码，关联 `ptds_config_market`',
  `platform_code` varchar(32) NOT NULL COMMENT '交易中心平台编码，摸底后确定，如省级现货平台、北京电力交易平台',
  `login_name` varchar(128) NOT NULL COMMENT '登录名',
  `secret_enc` varbinary(1024) NULL DEFAULT NULL COMMENT '密码密文：AES-256-GCM，密钥在环境变量 CAP_SECRET_KEY；短信、UKey、扫码方式为空',
  `login_mode` varchar(16) NOT NULL DEFAULT 'PWD' COMMENT '登录方式：PWD 账号密码、SMS 密码加短信码、UKEY 数字证书、QR 扫码',
  `account_kind` varchar(16) NOT NULL DEFAULT 'UNIT' COMMENT '账号类型：UNIT 交易单元账号、MEMBER 市场成员账号',
  `trade_unit_code` varchar(64) NULL DEFAULT NULL COMMENT '对应的本方交易单元编码，关联 `ptds_config_trade_unit`；账号类型为 UNIT 时填',
  `exchange_code` varchar(64) NULL DEFAULT NULL COMMENT '交易中心登录主体编码',
  `status` char(1) NOT NULL DEFAULT '0' COMMENT '状态：0 正常、1 停用',
  `last_login_time` datetime NULL DEFAULT NULL COMMENT '最近一次登录时间',
  `last_login_ok` char(1) NULL DEFAULT NULL COMMENT '最近一次登录是否成功，字典 `sys_yes_no`',
  `remark` varchar(500) NULL DEFAULT NULL COMMENT '备注',
  `create_by` varchar(64) NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (case when `del_flag` = '0' then 1 else NULL end) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL',
  PRIMARY KEY (`account_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_account`(`market_code` ASC, `platform_code` ASC, `login_name` ASC, `active_key` ASC) USING BTREE,
   INDEX `idx_ptds_cap_account_unit`(`trade_unit_code` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '交易中心登录账号' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_session`;
CREATE TABLE `ptds_cap_session` (
  `account_id` bigint NOT NULL COMMENT '账号，关联 `ptds_cap_account.account_id`；主键',
  `state` varchar(16) NOT NULL DEFAULT 'OFFLINE' COMMENT '会话状态：OFFLINE 未登录、LOGGING_IN 登录中、READY 可用、NEED_HUMAN 需人工处理、EXPIRED 已过期、BLOCKED 被限制',
  `need_reason` varchar(200) NULL DEFAULT NULL COMMENT '需要人工处理的原因：图形验证码、短信验证码、UKey、扫码',
  `storage_path` varchar(500) NULL DEFAULT NULL COMMENT '会话文件路径（Playwright storageState）；文件系统权限 600',
  `storage_sha256` char(64) NULL DEFAULT NULL COMMENT '会话文件哈希',
  `logged_in_at` datetime NULL DEFAULT NULL COMMENT '登录成功时间',
  `expires_at` datetime NULL DEFAULT NULL COMMENT '预计过期时间',
  `last_used_at` datetime NULL DEFAULT NULL COMMENT '最近一次使用时间',
  `last_checked_at` datetime NULL DEFAULT NULL COMMENT '最近一次有效性检查时间',
  `kicked_count` int NOT NULL DEFAULT 0 COMMENT '被交易中心踢下线的次数',
  `kicked_last_time` datetime NULL DEFAULT NULL COMMENT '最近一次被踢的时间',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`account_id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '交易中心登录会话（一个账号一行）' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_raw_doc`;
CREATE TABLE `ptds_cap_raw_doc` (
  `doc_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `job_code` varchar(64) NOT NULL COMMENT '任务编码',
  `market_code` varchar(64) NULL DEFAULT NULL COMMENT '交易市场',
  `data_date` date NULL DEFAULT NULL COMMENT '数据日期',
  `doc_kind` varchar(16) NOT NULL COMMENT '原始文件类型：HTML、JSON、XLSX、PDF、CSV、IMG',
  `source_url` varchar(1000) NULL DEFAULT NULL COMMENT '来源地址；去掉含账号信息的查询参数',
  `storage_path` varchar(500) NOT NULL COMMENT '原始文件相对路径：raw/{任务}/{年}/{月}/{日}/{批次}/{sha256}.{扩展名}',
  `sha256` char(64) NOT NULL COMMENT '文件内容哈希；内容相同不重复保存',
  `size_bytes` int NULL DEFAULT NULL COMMENT '文件大小，字节',
  `http_status` smallint NULL DEFAULT NULL COMMENT 'HTTP 状态码',
  `captured_at` datetime NOT NULL COMMENT '抓取时间',
  `keep_until` date NOT NULL COMMENT '保留截止日，过期由清理任务删除',
  PRIMARY KEY (`doc_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_raw_doc_sha`(`sha256` ASC) USING BTREE,
   INDEX `idx_ptds_cap_raw_doc_job`(`job_code` ASC, `captured_at` ASC) USING BTREE,
   INDEX `idx_ptds_cap_raw_doc_keep`(`keep_until` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '原始快照登记' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_item_error`;
CREATE TABLE `ptds_cap_item_error` (
  `error_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `run_id` bigint NOT NULL COMMENT '运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_table` varchar(64) NULL DEFAULT NULL COMMENT '要写入的暂存表',
  `biz_key` varchar(300) NULL DEFAULT NULL COMMENT '出错的业务键',
  `error_stage` varchar(16) NOT NULL COMMENT '出错阶段：FETCH 取数、PARSE 解析、VALIDATE 校验、STAGE 写暂存',
  `error_msg` varchar(1000) NOT NULL COMMENT '错误说明',
  `payload_json` json NULL COMMENT '出错的原始数据，便于修好规则后重放',
  `resolved` char(1) NOT NULL DEFAULT 'N' COMMENT '是否已处理，字典 `sys_yes_no`',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`error_id`) USING BTREE,
   INDEX `idx_ptds_cap_item_error_run`(`run_id` ASC) USING BTREE,
   INDEX `idx_ptds_cap_item_error_open`(`resolved` ASC, `create_time` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '单条数据的解析、校验错误' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- 三、暂存表（抓取服务写，Cgn-Ptds 的同步任务读）
-- ----------------------------

-- ----------------------------
-- 二、映射表：暂存表 → 业务表（Cgn-Ptds 的同步任务按它执行）
-- ----------------------------

DROP TABLE IF EXISTS `ptds_cap_mapping`;
CREATE TABLE `ptds_cap_mapping` (
  `mapping_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `mapping_code` varchar(32) NOT NULL COMMENT '映射编码，全局唯一',
  `stg_table` varchar(64) NOT NULL COMMENT '暂存表名',
  `target_table` varchar(64) NULL DEFAULT NULL COMMENT '目标业务表名；READ_ONLY 时为空',
  `sync_mode` varchar(16) NOT NULL DEFAULT 'UPSERT' COMMENT '同步方式：UPSERT 按唯一键更新、REPLACE_SCOPE 按范围整批覆盖、EXPAND 自定义展开、READ_ONLY 只读不同步',
  `key_cols` varchar(500) NULL DEFAULT NULL COMMENT 'UPSERT 的唯一键列，逗号分隔',
  `scope_cols` varchar(500) NULL DEFAULT NULL COMMENT 'REPLACE_SCOPE 的范围列，逗号分隔',
  `value_cols` text NULL COMMENT '要写入目标表的列，逗号分隔；EXPAND 由专用处理逻辑决定',
  `resolver` varchar(32) NULL DEFAULT NULL COMMENT '自然键换成内部主键或编码的解析器：SERIES series_code→series_id、ANNOUNCEMENT source_key→announcement_id、UNIT 名称→trade_unit_code',
  `order_no` int NOT NULL DEFAULT 0 COMMENT '执行顺序',
  `enabled` char(1) NOT NULL DEFAULT 'Y' COMMENT '是否启用，字典 `sys_yes_no`',
  `remark` varchar(500) NULL DEFAULT NULL COMMENT '备注',
  `create_by` varchar(64) NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (case when `del_flag` = '0' then 1 else NULL end) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL',
  PRIMARY KEY (`mapping_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_mapping`(`mapping_code` ASC, `active_key` ASC) USING BTREE,
   INDEX `idx_ptds_cap_mapping_order`(`enabled` ASC, `order_no` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存表到业务表的映射' ROW_FORMAT = DYNAMIC;

INSERT INTO ptds_cap_mapping (mapping_code, stg_table, target_table, sync_mode, key_cols, scope_cols, value_cols, resolver, order_no, enabled, remark) VALUES ('TS_DAY', 'ptds_cap_stg_ts_day', 'ptds_common_ts_day', 'UPSERT', 'indicator_code,object_type,object_code,data_date,version_code,version_date,source_type', NULL, 'p001,p002,p003,p004,p005,p006,p007,p008,p009,p010,p011,p012,p013,p014,p015,p016,p017,p018,p019,p020,p021,p022,p023,p024,p025,p026,p027,p028,p029,p030,p031,p032,p033,p034,p035,p036,p037,p038,p039,p040,p041,p042,p043,p044,p045,p046,p047,p048,p049,p050,p051,p052,p053,p054,p055,p056,p057,p058,p059,p060,p061,p062,p063,p064,p065,p066,p067,p068,p069,p070,p071,p072,p073,p074,p075,p076,p077,p078,p079,p080,p081,p082,p083,p084,p085,p086,p087,p088,p089,p090,p091,p092,p093,p094,p095,p096', NULL, 10, 'Y', '');
INSERT INTO ptds_cap_mapping (mapping_code, stg_table, target_table, sync_mode, key_cols, scope_cols, value_cols, resolver, order_no, enabled, remark) VALUES ('ANNOUNCEMENT', 'ptds_cap_stg_announcement', 'ptds_market_announcement', 'UPSERT', 'market_code,source_key', NULL, 'title,platform_module,publish_org,publish_time,data_date,content,attach_url,source_url,source_type', NULL, 20, 'Y', '');
INSERT INTO ptds_cap_mapping (mapping_code, stg_table, target_table, sync_mode, key_cols, scope_cols, value_cols, resolver, order_no, enabled, remark) VALUES ('TRADE_SERIES', 'ptds_cap_stg_trade_series', 'ptds_market_trade_series', 'UPSERT', 'market_code,series_code', NULL, 'series_name,trade_type,apply_start_time,apply_end_time,trade_start_time,trade_end_time,exec_start_date,exec_end_date,source_type', 'ANNOUNCEMENT', 21, 'Y', 'announce_source_key 按交易市场换成 announcement_id');
INSERT INTO ptds_cap_mapping (mapping_code, stg_table, target_table, sync_mode, key_cols, scope_cols, value_cols, resolver, order_no, enabled, remark) VALUES ('TRADE_SERIES_UNIT', 'ptds_cap_stg_trade_series_unit', 'ptds_market_trade_series_unit', 'REPLACE_SCOPE', NULL, 'market_code,series_code', 'trade_unit_code', 'SERIES', 22, 'Y', 'trade_unit_code 为空的行（名称没匹配上）不写入');
INSERT INTO ptds_cap_mapping (mapping_code, stg_table, target_table, sync_mode, key_cols, scope_cols, value_cols, resolver, order_no, enabled, remark) VALUES ('WECHAT', 'ptds_cap_stg_wechat_article', 'ptds_market_wechat_article', 'UPSERT', 'source_key', NULL, 'source_name,market_code,title,publish_time,content_url,source_type', NULL, 30, 'Y', '');
INSERT INTO ptds_cap_mapping (mapping_code, stg_table, target_table, sync_mode, key_cols, scope_cols, value_cols, resolver, order_no, enabled, remark) VALUES ('INTER_CLEAR', 'ptds_cap_stg_inter_clear', 'ptds_market_inter_clear', 'REPLACE_SCOPE', NULL, 'trade_date,side,company_code,spot_type', 'point_no,clear_qty,clear_price,source_type', NULL, 40, 'Y', '');
INSERT INTO ptds_cap_mapping (mapping_code, stg_table, target_table, sync_mode, key_cols, scope_cols, value_cols, resolver, order_no, enabled, remark) VALUES ('INTER_TIE_FLOW', 'ptds_cap_stg_inter_tie_flow', 'ptds_market_inter_tie_flow', 'REPLACE_SCOPE', NULL, 'trade_date,channel_code', 'point_no,load_value,source_type', NULL, 41, 'Y', '');
INSERT INTO ptds_cap_mapping (mapping_code, stg_table, target_table, sync_mode, key_cols, scope_cols, value_cols, resolver, order_no, enabled, remark) VALUES ('SECTION_OVERLIMIT', 'ptds_cap_stg_section_overlimit', 'ptds_market_section_overlimit', 'REPLACE_SCOPE', NULL, 'market_code,data_date,spot_type', 'section_name,point_no', NULL, 42, 'Y', '');
INSERT INTO ptds_cap_mapping (mapping_code, stg_table, target_table, sync_mode, key_cols, scope_cols, value_cols, resolver, order_no, enabled, remark) VALUES ('UNIT_RUN_STATUS', 'ptds_cap_stg_unit_run_status', 'ptds_market_unit_run_status', 'UPSERT', 'market_code,unit_name,data_date', NULL, 'run_status,source_type', NULL, 43, 'Y', '');
INSERT INTO ptds_cap_mapping (mapping_code, stg_table, target_table, sync_mode, key_cols, scope_cols, value_cols, resolver, order_no, enabled, remark) VALUES ('SERIES_PRICE_STAT', 'ptds_cap_stg_series_price_stat', 'ptds_market_series_price_stat', 'UPSERT', 'market_code,series_code,trade_date,point_no', NULL, 'trade_type,price_high,price_low,price_weight,price_median,trade_qty,source_type', 'SERIES', 44, 'Y', '');
INSERT INTO ptds_cap_mapping (mapping_code, stg_table, target_table, sync_mode, key_cols, scope_cols, value_cols, resolver, order_no, enabled, remark) VALUES ('COAL_PRICE', 'ptds_cap_stg_coal_price', 'ptds_market_coal_price', 'UPSERT', 'coal_trade_type,calorific,stat_date', NULL, 'price,source_type', NULL, 45, 'Y', '');
INSERT INTO ptds_cap_mapping (mapping_code, stg_table, target_table, sync_mode, key_cols, scope_cols, value_cols, resolver, order_no, enabled, remark) VALUES ('CONTRACT', 'ptds_cap_stg_contract', 'ptds_decision_contract', 'EXPAND', NULL, NULL, NULL, NULL, 50, 'Y', '一份合约按售电方、购电方名称匹配本方交易单元后展开成多行，同时算方向、对手、总电量电费均价');
INSERT INTO ptds_cap_mapping (mapping_code, stg_table, target_table, sync_mode, key_cols, scope_cols, value_cols, resolver, order_no, enabled, remark) VALUES ('CONTRACT_CURVE', 'ptds_cap_stg_contract_curve', 'ptds_decision_contract_curve', 'EXPAND', NULL, NULL, NULL, NULL, 51, 'Y', '按 contract_code 找到展开后的每个 contract_id，各写一份曲线');
INSERT INTO ptds_cap_mapping (mapping_code, stg_table, target_table, sync_mode, key_cols, scope_cols, value_cols, resolver, order_no, enabled, remark) VALUES ('ML_DEAL', 'ptds_cap_stg_ml_deal', 'ptds_settlement_ml_deal', 'EXPAND', NULL, NULL, NULL, NULL, 52, 'Y', '写入时用本方交易单元和成员名称做包含匹配，回填 seller_unit_code、buyer_unit_code');
INSERT INTO ptds_cap_mapping (mapping_code, stg_table, target_table, sync_mode, key_cols, scope_cols, value_cols, resolver, order_no, enabled, remark) VALUES ('ML_DECLARE', 'ptds_cap_stg_ml_declare', 'ptds_settlement_ml_declare', 'EXPAND', NULL, NULL, NULL, NULL, 53, 'Y', '写入时按交易单元名称匹配，回填 trade_unit_code');
INSERT INTO ptds_cap_mapping (mapping_code, stg_table, target_table, sync_mode, key_cols, scope_cols, value_cols, resolver, order_no, enabled, remark) VALUES ('BILL_FILE', 'ptds_cap_stg_bill_file', 'ptds_settlement_bill', 'EXPAND', NULL, NULL, NULL, NULL, 54, 'Y', '按名称匹配交易单元；file_rel_path 原样写入 file_path；识别状态置 NONE');
INSERT INTO ptds_cap_mapping (mapping_code, stg_table, target_table, sync_mode, key_cols, scope_cols, value_cols, resolver, order_no, enabled, remark) VALUES ('MEMBER', 'ptds_cap_stg_member', NULL, 'READ_ONLY', NULL, NULL, NULL, NULL, 60, 'Y', 'Cgn-Ptds 的机组配置页通过接口直接读，不同步进配置表');
INSERT INTO ptds_cap_mapping (mapping_code, stg_table, target_table, sync_mode, key_cols, scope_cols, value_cols, resolver, order_no, enabled, remark) VALUES ('UNIT', 'ptds_cap_stg_unit', NULL, 'READ_ONLY', NULL, NULL, NULL, NULL, 61, 'Y', '同上');
INSERT INTO ptds_cap_mapping (mapping_code, stg_table, target_table, sync_mode, key_cols, scope_cols, value_cols, resolver, order_no, enabled, remark) VALUES ('TRADE_UNIT', 'ptds_cap_stg_trade_unit', NULL, 'READ_ONLY', NULL, NULL, NULL, NULL, 62, 'Y', '同上');
INSERT INTO ptds_cap_mapping (mapping_code, stg_table, target_table, sync_mode, key_cols, scope_cols, value_cols, resolver, order_no, enabled, remark) VALUES ('DECLARE_LIMIT', 'ptds_cap_stg_declare_limit', 'ptds_declare_limit', 'REPLACE_SCOPE', NULL, 'market_code,trade_unit_code,trade_type,series_code,period_start', 'trade_category,period_end,point_no,ladder_no,max_qty,month_qty,declared_qty,min_price,max_price,list_qty,pick_qty,sync_time', 'SERIES', 70, 'Y', '空串的 series_code 换成 NULL');
INSERT INTO ptds_cap_mapping (mapping_code, stg_table, target_table, sync_mode, key_cols, scope_cols, value_cols, resolver, order_no, enabled, remark) VALUES ('DECLARE_CENTRAL_PERIOD', 'ptds_cap_stg_declare_central_period', 'ptds_declare_central_period', 'REPLACE_SCOPE', NULL, 'market_code,series_code,period_start', 'period_end,serial_limit_qty,serial_limit_note', 'SERIES', 71, 'Y', '');
INSERT INTO ptds_cap_mapping (mapping_code, stg_table, target_table, sync_mode, key_cols, scope_cols, value_cols, resolver, order_no, enabled, remark) VALUES ('ROLL_QUOTE', 'ptds_cap_stg_declare_roll_quote', 'ptds_declare_roll_quote', 'REPLACE_SCOPE', NULL, 'market_code,series_code,trade_date,point_no', 'direction,level_no,qty,price,latest_price,forecast_price', 'SERIES', 72, 'Y', '');
INSERT INTO ptds_cap_mapping (mapping_code, stg_table, target_table, sync_mode, key_cols, scope_cols, value_cols, resolver, order_no, enabled, remark) VALUES ('ROLL_DEAL', 'ptds_cap_stg_declare_roll_deal', 'ptds_declare_roll_deal', 'REPLACE_SCOPE', NULL, 'market_code,series_code', 'trade_unit_code,trade_unit_name,point_no,direction,deal_qty,deal_price,deal_time', 'SERIES', 73, 'Y', '目标表没有唯一键，按整个序列整批覆盖；暂存表保留该序列的全部成交');
INSERT INTO ptds_cap_mapping (mapping_code, stg_table, target_table, sync_mode, key_cols, scope_cols, value_cols, resolver, order_no, enabled, remark) VALUES ('LISTING_INFO', 'ptds_cap_stg_declare_listing_info', 'ptds_declare_listing_info', 'REPLACE_SCOPE', NULL, 'market_code,series_code', 'trade_unit_name,direction,point_no,member_name,apply_start,apply_end,list_qty,list_price,remain_qty,listing_status', 'SERIES', 74, 'Y', '');
INSERT INTO ptds_cap_mapping (mapping_code, stg_table, target_table, sync_mode, key_cols, scope_cols, value_cols, resolver, order_no, enabled, remark) VALUES ('LISTING_DEAL', 'ptds_cap_stg_declare_listing_deal', 'ptds_declare_listing_deal', 'REPLACE_SCOPE', NULL, 'market_code,series_code', 'list_unit_name,pick_unit_name,point_no,deal_qty,deal_price,deal_time', 'SERIES', 75, 'Y', '目标表没有唯一键，按整个序列整批覆盖');
DROP TABLE IF EXISTS `ptds_cap_stg_ts_day`;
CREATE TABLE `ptds_cap_stg_ts_day` (
  `stg_id` bigint NOT NULL AUTO_INCREMENT COMMENT '暂存自增主键',
  `indicator_code` varchar(32) NOT NULL COMMENT '指标编码，关联 `ptds_common_indicator`',
  `object_type` varchar(16) NOT NULL DEFAULT 'MARKET' COMMENT '对象类型：MARKET 交易市场、UNIT 交易单元、GEN_UNIT 机组',
  `object_code` varchar(64) NOT NULL COMMENT '对象编码：`market_code` / `trade_unit_code` / `unit_code`',
  `data_date` date NOT NULL COMMENT '数据日期',
  `version_code` varchar(8) NOT NULL COMMENT '数据版本：RT、DA、D1 … D7',
  `version_date` date NOT NULL COMMENT '版本发布日期：实时、日前等于 `data_date`；D-n 为 `data_date` 减 n 天',
  `source_type` varchar(16) NOT NULL COMMENT '数据来源，字典 `ptds_data_source`：CRAWLER、GRID',
  `p001` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 1 的值',
  `p002` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 2 的值',
  `p003` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 3 的值',
  `p004` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 4 的值',
  `p005` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 5 的值',
  `p006` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 6 的值',
  `p007` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 7 的值',
  `p008` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 8 的值',
  `p009` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 9 的值',
  `p010` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 10 的值',
  `p011` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 11 的值',
  `p012` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 12 的值',
  `p013` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 13 的值',
  `p014` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 14 的值',
  `p015` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 15 的值',
  `p016` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 16 的值',
  `p017` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 17 的值',
  `p018` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 18 的值',
  `p019` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 19 的值',
  `p020` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 20 的值',
  `p021` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 21 的值',
  `p022` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 22 的值',
  `p023` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 23 的值',
  `p024` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 24 的值',
  `p025` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 25 的值',
  `p026` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 26 的值',
  `p027` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 27 的值',
  `p028` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 28 的值',
  `p029` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 29 的值',
  `p030` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 30 的值',
  `p031` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 31 的值',
  `p032` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 32 的值',
  `p033` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 33 的值',
  `p034` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 34 的值',
  `p035` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 35 的值',
  `p036` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 36 的值',
  `p037` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 37 的值',
  `p038` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 38 的值',
  `p039` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 39 的值',
  `p040` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 40 的值',
  `p041` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 41 的值',
  `p042` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 42 的值',
  `p043` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 43 的值',
  `p044` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 44 的值',
  `p045` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 45 的值',
  `p046` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 46 的值',
  `p047` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 47 的值',
  `p048` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 48 的值',
  `p049` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 49 的值',
  `p050` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 50 的值',
  `p051` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 51 的值',
  `p052` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 52 的值',
  `p053` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 53 的值',
  `p054` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 54 的值',
  `p055` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 55 的值',
  `p056` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 56 的值',
  `p057` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 57 的值',
  `p058` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 58 的值',
  `p059` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 59 的值',
  `p060` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 60 的值',
  `p061` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 61 的值',
  `p062` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 62 的值',
  `p063` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 63 的值',
  `p064` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 64 的值',
  `p065` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 65 的值',
  `p066` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 66 的值',
  `p067` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 67 的值',
  `p068` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 68 的值',
  `p069` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 69 的值',
  `p070` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 70 的值',
  `p071` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 71 的值',
  `p072` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 72 的值',
  `p073` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 73 的值',
  `p074` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 74 的值',
  `p075` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 75 的值',
  `p076` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 76 的值',
  `p077` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 77 的值',
  `p078` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 78 的值',
  `p079` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 79 的值',
  `p080` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 80 的值',
  `p081` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 81 的值',
  `p082` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 82 的值',
  `p083` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 83 的值',
  `p084` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 84 的值',
  `p085` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 85 的值',
  `p086` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 86 的值',
  `p087` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 87 的值',
  `p088` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 88 的值',
  `p089` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 89 的值',
  `p090` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 90 的值',
  `p091` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 91 的值',
  `p092` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 92 的值',
  `p093` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 93 的值',
  `p094` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 94 的值',
  `p095` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 95 的值',
  `p096` decimal(16, 6) NULL DEFAULT NULL COMMENT '时点 96 的值',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `run_id` bigint NULL DEFAULT NULL COMMENT '产生这条记录的运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '暂存更新时间；Cgn-Ptds 的同步任务按它增量取数',
  PRIMARY KEY (`stg_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_stg_ts_day_key`(`indicator_code` ASC, `object_type` ASC, `object_code` ASC, `data_date` ASC, `version_code` ASC, `version_date` ASC, `source_type` ASC) USING BTREE,
   INDEX `idx_ptds_cap_stg_ts_day_upd`(`stg_updated_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存：96 点时序' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_stg_announcement`;
CREATE TABLE `ptds_cap_stg_announcement` (
  `stg_id` bigint NOT NULL AUTO_INCREMENT COMMENT '暂存自增主键',
  `market_code` varchar(64) NOT NULL COMMENT '交易市场编码，关联 `ptds_config_market`',
  `title` varchar(500) NOT NULL COMMENT '标题',
  `platform_module` varchar(8) NOT NULL COMMENT '平台模块，字典 `ptds_announce_module`',
  `publish_org` varchar(200) NULL DEFAULT NULL COMMENT '发布单位',
  `publish_time` datetime NULL DEFAULT NULL COMMENT '发布时间',
  `data_date` date NOT NULL COMMENT '数据日期',
  `content` text NULL COMMENT '正文',
  `attach_url` varchar(1000) NULL DEFAULT NULL COMMENT '附件相对路径，多个用逗号分隔',
  `source_url` varchar(500) NULL DEFAULT NULL COMMENT '源站公告链接',
  `source_key` varchar(128) NOT NULL COMMENT '源站公告唯一标识',
  `source_type` varchar(16) NOT NULL DEFAULT 'CRAWLER' COMMENT '数据来源，字典 `ptds_data_source`',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `run_id` bigint NULL DEFAULT NULL COMMENT '产生这条记录的运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '暂存更新时间；Cgn-Ptds 的同步任务按它增量取数',
  PRIMARY KEY (`stg_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_stg_announcement_key`(`market_code` ASC, `source_key` ASC) USING BTREE,
   INDEX `idx_ptds_cap_stg_announcement_upd`(`stg_updated_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存：交易公告' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_stg_trade_series`;
CREATE TABLE `ptds_cap_stg_trade_series` (
  `stg_id` bigint NOT NULL AUTO_INCREMENT COMMENT '暂存自增主键',
  `market_code` varchar(64) NOT NULL COMMENT '交易市场编码',
  `series_code` varchar(64) NOT NULL COMMENT '序列编码；有源站交易编号时用源站编号，否则按「市场编码 + 交易名称 + 交易开始时间」生成',
  `series_name` varchar(200) NOT NULL COMMENT '交易序列名称（交易名称）',
  `trade_type` varchar(8) NOT NULL COMMENT '交易方式，字典 `ptds_trade_type`；抓取服务按序列名称关键字判定，判不出来记错误、不入暂存',
  `apply_start_time` datetime NULL DEFAULT NULL COMMENT '申报开始时间',
  `apply_end_time` datetime NULL DEFAULT NULL COMMENT '申报结束（截止）时间',
  `trade_start_time` datetime NULL DEFAULT NULL COMMENT '交易时间起',
  `trade_end_time` datetime NULL DEFAULT NULL COMMENT '交易时间止',
  `exec_start_date` date NULL DEFAULT NULL COMMENT '执行时间起',
  `exec_end_date` date NULL DEFAULT NULL COMMENT '执行时间止',
  `announce_source_key` varchar(128) NOT NULL COMMENT '来源公告的 `source_key`，同步时换成 `announcement_id`',
  `source_type` varchar(16) NOT NULL DEFAULT 'CRAWLER' COMMENT '数据来源，字典 `ptds_data_source`',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `run_id` bigint NULL DEFAULT NULL COMMENT '产生这条记录的运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '暂存更新时间；Cgn-Ptds 的同步任务按它增量取数',
  PRIMARY KEY (`stg_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_stg_trade_series_key`(`market_code` ASC, `series_code` ASC) USING BTREE,
   INDEX `idx_ptds_cap_stg_trade_series_upd`(`stg_updated_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存：交易序列' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_stg_trade_series_unit`;
CREATE TABLE `ptds_cap_stg_trade_series_unit` (
  `stg_id` bigint NOT NULL AUTO_INCREMENT COMMENT '暂存自增主键',
  `market_code` varchar(64) NOT NULL COMMENT '交易市场编码',
  `series_code` varchar(64) NOT NULL COMMENT '序列编码',
  `unit_name_raw` varchar(200) NOT NULL COMMENT '公告里出现的交易单元名称，原文',
  `trade_unit_code` varchar(64) NULL DEFAULT NULL COMMENT '按名称匹配到的本方交易单元编码；匹配不上为空',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `run_id` bigint NULL DEFAULT NULL COMMENT '产生这条记录的运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '暂存更新时间；Cgn-Ptds 的同步任务按它增量取数',
  PRIMARY KEY (`stg_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_stg_trade_series_unit_key`(`market_code` ASC, `series_code` ASC, `unit_name_raw` ASC) USING BTREE,
   INDEX `idx_ptds_cap_stg_trade_series_unit_upd`(`stg_updated_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存：交易序列相关交易单元' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_stg_wechat_article`;
CREATE TABLE `ptds_cap_stg_wechat_article` (
  `stg_id` bigint NOT NULL AUTO_INCREMENT COMMENT '暂存自增主键',
  `source_name` varchar(100) NOT NULL COMMENT '信息来源，如「山东电力交易中心」',
  `market_code` varchar(64) NULL DEFAULT NULL COMMENT '交易市场编码，由信息来源映射',
  `title` varchar(500) NOT NULL COMMENT '文章标题',
  `publish_time` datetime NOT NULL COMMENT '发布时间',
  `content_url` varchar(1000) NOT NULL COMMENT '原文链接',
  `source_key` varchar(128) NOT NULL COMMENT '源站文章唯一标识',
  `source_type` varchar(16) NOT NULL DEFAULT 'CRAWLER' COMMENT '数据来源，字典 `ptds_data_source`',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `run_id` bigint NULL DEFAULT NULL COMMENT '产生这条记录的运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '暂存更新时间；Cgn-Ptds 的同步任务按它增量取数',
  PRIMARY KEY (`stg_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_stg_wechat_article_key`(`source_key` ASC) USING BTREE,
   INDEX `idx_ptds_cap_stg_wechat_article_upd`(`stg_updated_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存：公众号文章' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_stg_inter_clear`;
CREATE TABLE `ptds_cap_stg_inter_clear` (
  `stg_id` bigint NOT NULL AUTO_INCREMENT COMMENT '暂存自增主键',
  `trade_date` date NOT NULL COMMENT '交易日',
  `side` varchar(8) NOT NULL COMMENT '购售方，字典 `ptds_trade_direction`',
  `company_code` varchar(32) NOT NULL COMMENT '电网公司编码，关联 `ptds_market_inter_company.company_code`',
  `spot_type` varchar(8) NOT NULL COMMENT '现货模式，字典 `ptds_spot_type`：DA 日前、RT 实时',
  `point_no` tinyint NOT NULL COMMENT '时点序号 1–96',
  `clear_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '出清电量 MWh',
  `clear_price` decimal(12, 2) NULL DEFAULT NULL COMMENT '出清电价 元/MWh',
  `source_type` varchar(16) NOT NULL DEFAULT 'CRAWLER' COMMENT '数据来源，字典 `ptds_data_source`',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `run_id` bigint NULL DEFAULT NULL COMMENT '产生这条记录的运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '暂存更新时间；Cgn-Ptds 的同步任务按它增量取数',
  PRIMARY KEY (`stg_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_stg_inter_clear_key`(`trade_date` ASC, `side` ASC, `company_code` ASC, `spot_type` ASC, `point_no` ASC) USING BTREE,
   INDEX `idx_ptds_cap_stg_inter_clear_upd`(`stg_updated_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存：省间现货出清' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_stg_inter_tie_flow`;
CREATE TABLE `ptds_cap_stg_inter_tie_flow` (
  `stg_id` bigint NOT NULL AUTO_INCREMENT COMMENT '暂存自增主键',
  `trade_date` date NOT NULL COMMENT '数据日期',
  `channel_code` varchar(32) NOT NULL COMMENT '通道编码，关联 `ptds_market_inter_channel.channel_code`',
  `point_no` tinyint NOT NULL COMMENT '时点序号 1–96',
  `load_value` decimal(14, 4) NULL DEFAULT NULL COMMENT '电力负荷 MW',
  `source_type` varchar(16) NOT NULL DEFAULT 'CRAWLER' COMMENT '数据来源，字典 `ptds_data_source`',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `run_id` bigint NULL DEFAULT NULL COMMENT '产生这条记录的运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '暂存更新时间；Cgn-Ptds 的同步任务按它增量取数',
  PRIMARY KEY (`stg_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_stg_inter_tie_flow_key`(`trade_date` ASC, `channel_code` ASC, `point_no` ASC) USING BTREE,
   INDEX `idx_ptds_cap_stg_inter_tie_flow_upd`(`stg_updated_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存：省间联络线通道输电' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_stg_section_overlimit`;
CREATE TABLE `ptds_cap_stg_section_overlimit` (
  `stg_id` bigint NOT NULL AUTO_INCREMENT COMMENT '暂存自增主键',
  `market_code` varchar(64) NOT NULL COMMENT '交易市场编码；当前仅山西',
  `section_name` varchar(100) NOT NULL COMMENT '断面名称，交易中心披露的名称',
  `data_date` date NOT NULL COMMENT '数据日期',
  `point_no` tinyint NOT NULL COMMENT '时点序号 1–96',
  `spot_type` varchar(8) NOT NULL COMMENT '现货类型，字典 `ptds_spot_type`：DA 日前越限、RT 实时越限',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `run_id` bigint NULL DEFAULT NULL COMMENT '产生这条记录的运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '暂存更新时间；Cgn-Ptds 的同步任务按它增量取数',
  PRIMARY KEY (`stg_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_stg_section_overlimit_key`(`market_code` ASC, `section_name` ASC, `data_date` ASC, `point_no` ASC, `spot_type` ASC) USING BTREE,
   INDEX `idx_ptds_cap_stg_section_overlimit_upd`(`stg_updated_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存：断面越限' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_stg_unit_run_status`;
CREATE TABLE `ptds_cap_stg_unit_run_status` (
  `stg_id` bigint NOT NULL AUTO_INCREMENT COMMENT '暂存自增主键',
  `market_code` varchar(64) NOT NULL COMMENT '交易市场编码',
  `unit_name` varchar(100) NOT NULL COMMENT '机组名称，交易中心披露的名称',
  `data_date` date NOT NULL COMMENT '目标日',
  `run_status` char(1) NOT NULL DEFAULT '1' COMMENT '开停机状态，字典 `ptds_unit_run_status`：0 关机、1 开机',
  `source_type` varchar(16) NOT NULL DEFAULT 'CRAWLER' COMMENT '数据来源，字典 `ptds_data_source`',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `run_id` bigint NULL DEFAULT NULL COMMENT '产生这条记录的运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '暂存更新时间；Cgn-Ptds 的同步任务按它增量取数',
  PRIMARY KEY (`stg_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_stg_unit_run_status_key`(`market_code` ASC, `unit_name` ASC, `data_date` ASC) USING BTREE,
   INDEX `idx_ptds_cap_stg_unit_run_status_upd`(`stg_updated_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存：机组开停机状态' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_stg_series_price_stat`;
CREATE TABLE `ptds_cap_stg_series_price_stat` (
  `stg_id` bigint NOT NULL AUTO_INCREMENT COMMENT '暂存自增主键',
  `market_code` varchar(64) NOT NULL COMMENT '交易市场编码',
  `series_code` varchar(64) NOT NULL COMMENT '序列编码，同步时换成 `series_id`',
  `trade_type` varchar(8) NULL DEFAULT NULL COMMENT '交易品种，字典 `ptds_trade_type`',
  `trade_date` date NOT NULL COMMENT '交易日期',
  `point_no` tinyint NOT NULL COMMENT '时点序号 1–96',
  `price_high` decimal(12, 2) NULL DEFAULT NULL COMMENT '最高价格 元/MWh',
  `price_low` decimal(12, 2) NULL DEFAULT NULL COMMENT '最低价格 元/MWh',
  `price_weight` decimal(12, 2) NULL DEFAULT NULL COMMENT '加权价格 元/MWh',
  `price_median` decimal(12, 2) NULL DEFAULT NULL COMMENT '中位数价格 元/MWh',
  `trade_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '该时点成交电量 MWh',
  `source_type` varchar(16) NOT NULL DEFAULT 'CRAWLER' COMMENT '数据来源，字典 `ptds_data_source`',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `run_id` bigint NULL DEFAULT NULL COMMENT '产生这条记录的运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '暂存更新时间；Cgn-Ptds 的同步任务按它增量取数',
  PRIMARY KEY (`stg_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_stg_series_price_stat_key`(`market_code` ASC, `series_code` ASC, `trade_date` ASC, `point_no` ASC) USING BTREE,
   INDEX `idx_ptds_cap_stg_series_price_stat_upd`(`stg_updated_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存：历史序列价格统计' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_stg_coal_price`;
CREATE TABLE `ptds_cap_stg_coal_price` (
  `stg_id` bigint NOT NULL AUTO_INCREMENT COMMENT '暂存自增主键',
  `coal_trade_type` varchar(8) NOT NULL COMMENT '交易类型，字典 `ptds_coal_trade_type`',
  `calorific` varchar(8) NOT NULL COMMENT '热值，字典 `ptds_coal_calorific`',
  `stat_date` date NOT NULL COMMENT '统计日期；年度长协为月度，存当月 1 日',
  `price` decimal(10, 2) NOT NULL COMMENT '价格 元/吨',
  `source_type` varchar(16) NOT NULL DEFAULT 'CRAWLER' COMMENT '数据来源，字典 `ptds_data_source`',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `run_id` bigint NULL DEFAULT NULL COMMENT '产生这条记录的运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '暂存更新时间；Cgn-Ptds 的同步任务按它增量取数',
  PRIMARY KEY (`stg_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_stg_coal_price_key`(`coal_trade_type` ASC, `calorific` ASC, `stat_date` ASC) USING BTREE,
   INDEX `idx_ptds_cap_stg_coal_price_upd`(`stg_updated_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存：动力煤价格' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_stg_contract`;
CREATE TABLE `ptds_cap_stg_contract` (
  `stg_id` bigint NOT NULL AUTO_INCREMENT COMMENT '暂存自增主键',
  `market_code` varchar(64) NOT NULL COMMENT '交易市场编码',
  `contract_code` varchar(64) NOT NULL COMMENT '交易中心合同编号',
  `contract_name` varchar(255) NOT NULL COMMENT '合约名称',
  `contract_type_name` varchar(100) NULL DEFAULT NULL COMMENT '合约类型名称，如「合同转让」',
  `seller_name` varchar(255) NULL DEFAULT NULL COMMENT '售电方名称，交易中心原文',
  `buyer_name` varchar(255) NULL DEFAULT NULL COMMENT '购电方名称，交易中心原文',
  `start_date` date NOT NULL COMMENT '执行开始日期',
  `end_date` date NOT NULL COMMENT '执行结束日期',
  `raw_total_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '执行期总电量 MWh，爬虫原值',
  `raw_total_cost` decimal(18, 2) NULL DEFAULT NULL COMMENT '执行期总电费 元，爬虫原值',
  `parent_contract_code` varchar(64) NULL DEFAULT NULL COMMENT '合约转让的父合约编号，没有为空',
  `sync_time` datetime NULL DEFAULT NULL COMMENT '交易中心的数据时间',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `run_id` bigint NULL DEFAULT NULL COMMENT '产生这条记录的运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '暂存更新时间；Cgn-Ptds 的同步任务按它增量取数',
  PRIMARY KEY (`stg_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_stg_contract_key`(`market_code` ASC, `contract_code` ASC) USING BTREE,
   INDEX `idx_ptds_cap_stg_contract_upd`(`stg_updated_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存：中长期合约' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_stg_contract_curve`;
CREATE TABLE `ptds_cap_stg_contract_curve` (
  `stg_id` bigint NOT NULL AUTO_INCREMENT COMMENT '暂存自增主键',
  `market_code` varchar(64) NOT NULL COMMENT '交易市场编码',
  `contract_code` varchar(64) NOT NULL COMMENT '交易中心合同编号',
  `data_date` date NOT NULL COMMENT '曲线日期',
  `point_no` tinyint NOT NULL COMMENT '时点序号 1–96',
  `qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '该时点电量 MWh，爬虫原值',
  `price` decimal(12, 2) NULL DEFAULT NULL COMMENT '该时点电价 元/MWh',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `run_id` bigint NULL DEFAULT NULL COMMENT '产生这条记录的运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '暂存更新时间；Cgn-Ptds 的同步任务按它增量取数',
  PRIMARY KEY (`stg_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_stg_contract_curve_key`(`market_code` ASC, `contract_code` ASC, `data_date` ASC, `point_no` ASC) USING BTREE,
   INDEX `idx_ptds_cap_stg_contract_curve_upd`(`stg_updated_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存：中长期合约量价曲线' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_stg_ml_deal`;
CREATE TABLE `ptds_cap_stg_ml_deal` (
  `stg_id` bigint NOT NULL AUTO_INCREMENT COMMENT '暂存自增主键',
  `market_code` varchar(64) NOT NULL COMMENT '交易市场编码',
  `series_name` varchar(200) NOT NULL COMMENT '交易序列名称（合约名称）',
  `trade_type` varchar(8) NULL DEFAULT NULL COMMENT '交易品种，字典 `ptds_trade_type`',
  `trade_date` date NOT NULL COMMENT '交易日期（合约执行日）',
  `point_no` tinyint NOT NULL DEFAULT 0 COMMENT '时点号 1–96；不分时点的记录填 0',
  `seller_member_name` varchar(200) NOT NULL COMMENT '售方市场成员名称，交易中心原文',
  `buyer_member_name` varchar(200) NOT NULL COMMENT '购方市场成员名称，交易中心原文',
  `deal_qty` decimal(15, 3) NOT NULL DEFAULT 0.000 COMMENT '成交电量 MWh',
  `deal_price` decimal(12, 2) NULL DEFAULT NULL COMMENT '成交电价 元/MWh',
  `source_type` varchar(16) NOT NULL DEFAULT 'CRAWLER' COMMENT '数据来源，字典 `ptds_data_source`',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `run_id` bigint NULL DEFAULT NULL COMMENT '产生这条记录的运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '暂存更新时间；Cgn-Ptds 的同步任务按它增量取数',
  PRIMARY KEY (`stg_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_stg_ml_deal_key`(`market_code` ASC, `series_name` ASC, `seller_member_name` ASC, `buyer_member_name` ASC, `trade_date` ASC, `point_no` ASC) USING BTREE,
   INDEX `idx_ptds_cap_stg_ml_deal_upd`(`stg_updated_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存：中长期成交明细' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_stg_ml_declare`;
CREATE TABLE `ptds_cap_stg_ml_declare` (
  `stg_id` bigint NOT NULL AUTO_INCREMENT COMMENT '暂存自增主键',
  `market_code` varchar(64) NOT NULL COMMENT '交易市场编码',
  `trade_unit_name` varchar(200) NOT NULL COMMENT '申报的交易单元名称，交易中心原文',
  `series_name` varchar(200) NOT NULL COMMENT '交易序列名称（合约名称）',
  `trade_type` varchar(8) NULL DEFAULT NULL COMMENT '交易品种，字典 `ptds_trade_type`',
  `trade_date` date NOT NULL COMMENT '交易日期',
  `point_no` tinyint NOT NULL DEFAULT 0 COMMENT '时点号 1–96；不分时点的记录填 0',
  `declare_qty` decimal(15, 3) NOT NULL DEFAULT 0.000 COMMENT '申报电量 MWh',
  `declare_price` decimal(12, 2) NULL DEFAULT NULL COMMENT '申报电价 元/MWh',
  `source_type` varchar(16) NOT NULL DEFAULT 'CRAWLER' COMMENT '数据来源，字典 `ptds_data_source`',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `run_id` bigint NULL DEFAULT NULL COMMENT '产生这条记录的运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '暂存更新时间；Cgn-Ptds 的同步任务按它增量取数',
  PRIMARY KEY (`stg_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_stg_ml_declare_key`(`market_code` ASC, `trade_unit_name` ASC, `series_name` ASC, `trade_date` ASC, `point_no` ASC) USING BTREE,
   INDEX `idx_ptds_cap_stg_ml_declare_upd`(`stg_updated_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存：中长期申报明细' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_stg_bill_file`;
CREATE TABLE `ptds_cap_stg_bill_file` (
  `stg_id` bigint NOT NULL AUTO_INCREMENT COMMENT '暂存自增主键',
  `market_code` varchar(64) NOT NULL COMMENT '交易市场编码',
  `trade_unit_name` varchar(200) NOT NULL COMMENT '文件归属的交易单元（场站）名称，交易中心原文',
  `bill_type` varchar(8) NOT NULL COMMENT '单据类型，字典 `ptds_settlement_bill_type`',
  `side_type` varchar(8) NOT NULL COMMENT '侧别，字典 `ptds_settlement_side`',
  `settle_period` char(6) NOT NULL COMMENT '结算期 yyyyMM',
  `settle_date` date NULL DEFAULT NULL COMMENT '结算日期，日清分精确到日；月度单据为空',
  `file_name` varchar(255) NOT NULL COMMENT '源文件名，交易中心原始文件名',
  `file_rel_path` varchar(500) NOT NULL COMMENT '文件相对路径，相对 `cgn-ptds.profile` 目录；抓取服务写到共享目录 upload/capture/bill/ 下',
  `file_sha256` char(64) NOT NULL COMMENT '文件内容哈希，内容不变时不重复同步',
  `file_size` int NOT NULL DEFAULT 0 COMMENT '文件大小，字节',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `run_id` bigint NULL DEFAULT NULL COMMENT '产生这条记录的运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '暂存更新时间；Cgn-Ptds 的同步任务按它增量取数',
  PRIMARY KEY (`stg_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_stg_bill_file_key`(`market_code` ASC, `trade_unit_name` ASC, `file_name` ASC) USING BTREE,
   INDEX `idx_ptds_cap_stg_bill_file_upd`(`stg_updated_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存：结算单文件' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_stg_member`;
CREATE TABLE `ptds_cap_stg_member` (
  `stg_id` bigint NOT NULL AUTO_INCREMENT COMMENT '暂存自增主键',
  `market_code` varchar(64) NOT NULL COMMENT '交易市场编码',
  `member_name` varchar(200) NOT NULL COMMENT '市场成员全称，交易中心原文',
  `short_name` varchar(100) NULL DEFAULT NULL COMMENT '简称',
  `credit_code` varchar(18) NULL DEFAULT NULL COMMENT '统一社会信用代码',
  `exchange_code` varchar(64) NULL DEFAULT NULL COMMENT '交易中心编码',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `run_id` bigint NULL DEFAULT NULL COMMENT '产生这条记录的运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '暂存更新时间；Cgn-Ptds 的同步任务按它增量取数',
  PRIMARY KEY (`stg_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_stg_member_key`(`market_code` ASC, `member_name` ASC) USING BTREE,
   INDEX `idx_ptds_cap_stg_member_upd`(`stg_updated_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存：市场成员（交易中心镜像）' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_stg_unit`;
CREATE TABLE `ptds_cap_stg_unit` (
  `stg_id` bigint NOT NULL AUTO_INCREMENT COMMENT '暂存自增主键',
  `market_code` varchar(64) NOT NULL COMMENT '交易市场编码',
  `unit_name` varchar(200) NOT NULL COMMENT '机组全称，交易中心原文',
  `short_name` varchar(100) NULL DEFAULT NULL COMMENT '机组简称',
  `member_name` varchar(200) NULL DEFAULT NULL COMMENT '所属市场成员名称',
  `exchange_code` varchar(64) NULL DEFAULT NULL COMMENT '交易中心编码',
  `gen_type` varchar(20) NULL DEFAULT NULL COMMENT '发电类型',
  `capacity` decimal(14, 4) NULL DEFAULT NULL COMMENT '装机容量 MW',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `run_id` bigint NULL DEFAULT NULL COMMENT '产生这条记录的运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '暂存更新时间；Cgn-Ptds 的同步任务按它增量取数',
  PRIMARY KEY (`stg_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_stg_unit_key`(`market_code` ASC, `unit_name` ASC) USING BTREE,
   INDEX `idx_ptds_cap_stg_unit_upd`(`stg_updated_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存：机组（交易中心镜像）' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_stg_trade_unit`;
CREATE TABLE `ptds_cap_stg_trade_unit` (
  `stg_id` bigint NOT NULL AUTO_INCREMENT COMMENT '暂存自增主键',
  `market_code` varchar(64) NOT NULL COMMENT '交易市场编码',
  `full_name` varchar(200) NOT NULL COMMENT '交易单元全称，交易中心原文',
  `exchange_code` varchar(64) NULL DEFAULT NULL COMMENT '交易中心编码',
  `member_name` varchar(200) NULL DEFAULT NULL COMMENT '所属市场成员名称',
  `trade_category` varchar(20) NULL DEFAULT NULL COMMENT '交易类别，字典 `ptds_trade_category`：MLT、SPOT、INTER',
  `plant_name` varchar(200) NULL DEFAULT NULL COMMENT '电厂名称',
  `capacity` decimal(14, 4) NULL DEFAULT NULL COMMENT '装机容量 MW',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `run_id` bigint NULL DEFAULT NULL COMMENT '产生这条记录的运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '暂存更新时间；Cgn-Ptds 的同步任务按它增量取数',
  PRIMARY KEY (`stg_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_stg_trade_unit_key`(`market_code` ASC, `full_name` ASC) USING BTREE,
   INDEX `idx_ptds_cap_stg_trade_unit_upd`(`stg_updated_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存：交易单元（交易中心镜像）' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_stg_declare_limit`;
CREATE TABLE `ptds_cap_stg_declare_limit` (
  `stg_id` bigint NOT NULL AUTO_INCREMENT COMMENT '暂存自增主键',
  `market_code` varchar(64) NOT NULL COMMENT '交易市场',
  `trade_unit_code` varchar(64) NOT NULL COMMENT '交易单元编码',
  `trade_category` varchar(8) NOT NULL COMMENT '交易类别，字典 `ptds_trade_category`',
  `trade_type` varchar(8) NOT NULL COMMENT '交易品种，字典 `ptds_trade_type`',
  `series_code` varchar(64) NOT NULL DEFAULT '' COMMENT '交易序列编码；按日取限额、没有序列时为空串，同步时换成 `series_id` 或 NULL',
  `period_start` date NOT NULL COMMENT '适用期起（按日为当天，按月为月初）',
  `period_end` date NULL DEFAULT NULL COMMENT '适用期止',
  `point_no` tinyint NOT NULL COMMENT '时点：96 点为 1–96，24 时段为 1–24',
  `ladder_no` tinyint NOT NULL DEFAULT 1 COMMENT '阶梯段：集中竞价 1–3，其余 1',
  `max_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '可申报电量上限 / 限额电量 MWh',
  `month_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '月限额 MWh',
  `declared_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '累计已申报电量 MWh',
  `min_price` decimal(12, 2) NULL DEFAULT NULL COMMENT '可申报电价下限 元/MWh',
  `max_price` decimal(12, 2) NULL DEFAULT NULL COMMENT '可申报电价上限 元/MWh',
  `list_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '挂牌限额 MWh',
  `pick_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '摘牌限额 MWh',
  `sync_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '从交易中心获取的时间',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `run_id` bigint NULL DEFAULT NULL COMMENT '产生这条记录的运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '暂存更新时间；Cgn-Ptds 的同步任务按它增量取数',
  PRIMARY KEY (`stg_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_stg_declare_limit_key`(`market_code` ASC, `trade_unit_code` ASC, `trade_type` ASC, `series_code` ASC, `period_start` ASC, `point_no` ASC, `ladder_no` ASC) USING BTREE,
   INDEX `idx_ptds_cap_stg_declare_limit_upd`(`stg_updated_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存：交易限额' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_stg_declare_central_period`;
CREATE TABLE `ptds_cap_stg_declare_central_period` (
  `stg_id` bigint NOT NULL AUTO_INCREMENT COMMENT '暂存自增主键',
  `market_code` varchar(64) NOT NULL COMMENT '交易市场',
  `series_code` varchar(64) NOT NULL COMMENT '序列编码，同步时换成 `series_id`',
  `period_start` date NOT NULL COMMENT '时间段起（月初）',
  `period_end` date NOT NULL COMMENT '时间段止（月末）',
  `serial_limit_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '序列限额 MWh；空表示无上下限',
  `serial_limit_note` varchar(100) NULL DEFAULT NULL COMMENT '序列限额说明',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `run_id` bigint NULL DEFAULT NULL COMMENT '产生这条记录的运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '暂存更新时间；Cgn-Ptds 的同步任务按它增量取数',
  PRIMARY KEY (`stg_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_stg_declare_central_period_key`(`market_code` ASC, `series_code` ASC, `period_start` ASC) USING BTREE,
   INDEX `idx_ptds_cap_stg_declare_central_period_upd`(`stg_updated_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存：集中竞价申报时间段' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_stg_declare_roll_quote`;
CREATE TABLE `ptds_cap_stg_declare_roll_quote` (
  `stg_id` bigint NOT NULL AUTO_INCREMENT COMMENT '暂存自增主键',
  `market_code` varchar(64) NOT NULL COMMENT '交易市场',
  `series_code` varchar(64) NOT NULL COMMENT '序列编码，同步时换成 `series_id`',
  `trade_date` date NOT NULL COMMENT '交易日期',
  `point_no` tinyint NOT NULL COMMENT '时点 1–24',
  `direction` varchar(8) NOT NULL COMMENT '买方 / 卖方，字典 `ptds_trade_direction`',
  `level_no` tinyint NOT NULL COMMENT '档位 1–5',
  `qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '该档挂单量 MWh',
  `price` decimal(12, 2) NULL DEFAULT NULL COMMENT '该档价格 元/MWh',
  `latest_price` decimal(12, 2) NULL DEFAULT NULL COMMENT '最新价 元/MWh（仅第 1 档行填）',
  `forecast_price` decimal(12, 2) NULL DEFAULT NULL COMMENT '预测价格 元/MWh（仅第 1 档行填）',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `run_id` bigint NULL DEFAULT NULL COMMENT '产生这条记录的运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '暂存更新时间；Cgn-Ptds 的同步任务按它增量取数',
  PRIMARY KEY (`stg_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_stg_declare_roll_quote_key`(`market_code` ASC, `series_code` ASC, `trade_date` ASC, `point_no` ASC, `direction` ASC, `level_no` ASC) USING BTREE,
   INDEX `idx_ptds_cap_stg_declare_roll_quote_upd`(`stg_updated_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存：滚动撮合行情' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_stg_declare_roll_deal`;
CREATE TABLE `ptds_cap_stg_declare_roll_deal` (
  `stg_id` bigint NOT NULL AUTO_INCREMENT COMMENT '暂存自增主键',
  `market_code` varchar(64) NOT NULL COMMENT '交易市场',
  `series_code` varchar(64) NOT NULL COMMENT '序列编码，同步时换成 `series_id`',
  `trade_date` date NOT NULL COMMENT '成交日期',
  `trade_unit_code` varchar(64) NULL DEFAULT NULL COMMENT '本方交易单元编码；匹配不上为空',
  `trade_unit_name` varchar(100) NULL DEFAULT NULL COMMENT '交易单元名称',
  `point_no` tinyint NOT NULL COMMENT '时段 1–24',
  `direction` varchar(8) NOT NULL COMMENT '买入 / 卖出，字典 `ptds_trade_direction`',
  `deal_qty` decimal(15, 3) NOT NULL COMMENT '成交电量 MWh',
  `deal_price` decimal(12, 2) NOT NULL COMMENT '成交电价 元/MWh',
  `deal_time` datetime NOT NULL COMMENT '成交时间',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `run_id` bigint NULL DEFAULT NULL COMMENT '产生这条记录的运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '暂存更新时间；Cgn-Ptds 的同步任务按它增量取数',
  PRIMARY KEY (`stg_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_stg_declare_roll_deal_key`(`market_code` ASC, `series_code` ASC, `trade_date` ASC, `trade_unit_code` ASC, `point_no` ASC, `direction` ASC, `deal_time` ASC, `deal_price` ASC) USING BTREE,
   INDEX `idx_ptds_cap_stg_declare_roll_deal_upd`(`stg_updated_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存：滚动撮合成交' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_stg_declare_listing_info`;
CREATE TABLE `ptds_cap_stg_declare_listing_info` (
  `stg_id` bigint NOT NULL AUTO_INCREMENT COMMENT '暂存自增主键',
  `market_code` varchar(64) NOT NULL COMMENT '交易市场',
  `series_code` varchar(64) NOT NULL COMMENT '序列编码，同步时换成 `series_id`',
  `trade_unit_name` varchar(100) NOT NULL COMMENT '交易单元名称（交易中心挂牌列表）',
  `direction` varchar(8) NOT NULL COMMENT '购售方，字典 `ptds_trade_direction`',
  `point_no` tinyint NOT NULL COMMENT '时段类型 1–24',
  `member_name` varchar(100) NULL DEFAULT NULL COMMENT '市场成员',
  `apply_start` datetime NULL DEFAULT NULL COMMENT '申报开始时间',
  `apply_end` datetime NULL DEFAULT NULL COMMENT '申报截止时间',
  `list_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '挂牌电量 MWh',
  `list_price` decimal(12, 2) NULL DEFAULT NULL COMMENT '挂牌电价 元/MWh',
  `remain_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '剩余挂牌量 MWh',
  `listing_status` varchar(16) NOT NULL COMMENT '挂牌状态，字典 `ptds_declare_listing_status`',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `run_id` bigint NULL DEFAULT NULL COMMENT '产生这条记录的运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '暂存更新时间；Cgn-Ptds 的同步任务按它增量取数',
  PRIMARY KEY (`stg_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_stg_declare_listing_info_key`(`market_code` ASC, `series_code` ASC, `trade_unit_name` ASC, `direction` ASC, `point_no` ASC) USING BTREE,
   INDEX `idx_ptds_cap_stg_declare_listing_info_upd`(`stg_updated_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存：挂牌信息' ROW_FORMAT = DYNAMIC;

DROP TABLE IF EXISTS `ptds_cap_stg_declare_listing_deal`;
CREATE TABLE `ptds_cap_stg_declare_listing_deal` (
  `stg_id` bigint NOT NULL AUTO_INCREMENT COMMENT '暂存自增主键',
  `market_code` varchar(64) NOT NULL COMMENT '交易市场',
  `series_code` varchar(64) NOT NULL COMMENT '序列编码，同步时换成 `series_id`',
  `trade_date` date NOT NULL COMMENT '成交日期',
  `list_unit_name` varchar(100) NOT NULL COMMENT '【挂牌方】交易单元名称',
  `pick_unit_name` varchar(100) NOT NULL COMMENT '【摘牌方】交易单元名称',
  `point_no` tinyint NOT NULL COMMENT '时段类型 1–24',
  `deal_qty` decimal(15, 3) NOT NULL COMMENT '成交电量 MWh',
  `deal_price` decimal(12, 2) NOT NULL COMMENT '成交电价 元/MWh',
  `deal_time` datetime NOT NULL COMMENT '成交时间',
  `batch_no` varchar(40) NOT NULL COMMENT '采集批次号',
  `run_id` bigint NULL DEFAULT NULL COMMENT '产生这条记录的运行记录，关联 `ptds_cap_job_run.run_id`',
  `stg_updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '暂存更新时间；Cgn-Ptds 的同步任务按它增量取数',
  PRIMARY KEY (`stg_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_cap_stg_declare_listing_deal_key`(`market_code` ASC, `series_code` ASC, `trade_date` ASC, `list_unit_name` ASC, `pick_unit_name` ASC, `point_no` ASC, `deal_time` ASC) USING BTREE,
   INDEX `idx_ptds_cap_stg_declare_listing_deal_upd`(`stg_updated_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂存：摘牌成交记录' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- 四、Cgn-Ptds 一侧：新增同步水位表
-- ----------------------------

DROP TABLE IF EXISTS `ptds_common_sync_cursor`;
CREATE TABLE `ptds_common_sync_cursor` (
  `table_name` varchar(64) NOT NULL COMMENT '暂存表名；主键',
  `cursor_time` datetime(6) NOT NULL DEFAULT '1970-01-01 00:00:00.000000' COMMENT '已同步到的暂存更新时间水位',
  `last_batch_no` varchar(40) NULL DEFAULT NULL COMMENT '最近一次同步读到的采集批次号',
  `last_rows` int NOT NULL DEFAULT 0 COMMENT '最近一次同步写入的行数',
  `last_sync_time` datetime NULL DEFAULT NULL COMMENT '最近一次同步成功的时间',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`table_name`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '同步水位（Cgn-Ptds 的同步任务使用）' ROW_FORMAT = DYNAMIC;

-- 同步水位表的初始行：每张要同步的暂存表一行

INSERT INTO ptds_common_sync_cursor (table_name) VALUES ('ptds_cap_stg_ts_day');
INSERT INTO ptds_common_sync_cursor (table_name) VALUES ('ptds_cap_stg_announcement');
INSERT INTO ptds_common_sync_cursor (table_name) VALUES ('ptds_cap_stg_trade_series');
INSERT INTO ptds_common_sync_cursor (table_name) VALUES ('ptds_cap_stg_trade_series_unit');
INSERT INTO ptds_common_sync_cursor (table_name) VALUES ('ptds_cap_stg_wechat_article');
INSERT INTO ptds_common_sync_cursor (table_name) VALUES ('ptds_cap_stg_inter_clear');
INSERT INTO ptds_common_sync_cursor (table_name) VALUES ('ptds_cap_stg_inter_tie_flow');
INSERT INTO ptds_common_sync_cursor (table_name) VALUES ('ptds_cap_stg_section_overlimit');
INSERT INTO ptds_common_sync_cursor (table_name) VALUES ('ptds_cap_stg_unit_run_status');
INSERT INTO ptds_common_sync_cursor (table_name) VALUES ('ptds_cap_stg_series_price_stat');
INSERT INTO ptds_common_sync_cursor (table_name) VALUES ('ptds_cap_stg_coal_price');
INSERT INTO ptds_common_sync_cursor (table_name) VALUES ('ptds_cap_stg_contract');
INSERT INTO ptds_common_sync_cursor (table_name) VALUES ('ptds_cap_stg_contract_curve');
INSERT INTO ptds_common_sync_cursor (table_name) VALUES ('ptds_cap_stg_ml_deal');
INSERT INTO ptds_common_sync_cursor (table_name) VALUES ('ptds_cap_stg_ml_declare');
INSERT INTO ptds_common_sync_cursor (table_name) VALUES ('ptds_cap_stg_bill_file');
INSERT INTO ptds_common_sync_cursor (table_name) VALUES ('ptds_cap_stg_declare_limit');
INSERT INTO ptds_common_sync_cursor (table_name) VALUES ('ptds_cap_stg_declare_central_period');
INSERT INTO ptds_common_sync_cursor (table_name) VALUES ('ptds_cap_stg_declare_roll_quote');
INSERT INTO ptds_common_sync_cursor (table_name) VALUES ('ptds_cap_stg_declare_roll_deal');
INSERT INTO ptds_common_sync_cursor (table_name) VALUES ('ptds_cap_stg_declare_listing_info');
INSERT INTO ptds_common_sync_cursor (table_name) VALUES ('ptds_cap_stg_declare_listing_deal');

-- -----------------------------------------------------------------------------
-- 账号与权限（模板：密码和来源主机按实际填写后再执行）
-- MySQL 的表级授权不支持通配，抓取服务自己的表要逐张列出；新增 ptds_cap_ 表后要补授权。
-- 下面的查询用来生成这些授权语句：
--   SELECT CONCAT('GRANT SELECT, INSERT, UPDATE, DELETE ON cgn_ptds.`', TABLE_NAME,
--                 '` TO ''cgn_ptds_capture''@''%'';')
--   FROM information_schema.TABLES
--   WHERE TABLE_SCHEMA = 'cgn_ptds' AND TABLE_NAME LIKE 'ptds\_cap\_%' ORDER BY TABLE_NAME;
-- 另外只读的主数据（生成交易单元下拉、按名称匹配时用）：
--   GRANT SELECT ON cgn_ptds.ptds_config_market   TO 'cgn_ptds_capture'@'%';
--   GRANT SELECT ON cgn_ptds.ptds_config_member   TO 'cgn_ptds_capture'@'%';
--   GRANT SELECT ON cgn_ptds.ptds_config_trade_unit TO 'cgn_ptds_capture'@'%';
--   GRANT SELECT ON cgn_ptds.ptds_config_unit     TO 'cgn_ptds_capture'@'%';
--   GRANT SELECT ON cgn_ptds.ptds_common_indicator TO 'cgn_ptds_capture'@'%';
-- 其余 ptds_* 业务表不授权：抓取服务不直连，数据靠同步任务和回执接口进入。
-- -----------------------------------------------------------------------------

