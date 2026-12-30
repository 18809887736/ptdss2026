/*
 Navicat Premium Data Transfer

 Source Server         : 10.0.0.159
 Source Server Type    : MySQL
 Source Server Version : 80043 (8.0.43-0kylin0.20.04.1+esm1k0.1)
 Source Host           : 10.0.0.159:13306
 Source Schema         : cgn_ptds

 Target Server Type    : MySQL
 Target Server Version : 80043 (8.0.43-0kylin0.20.04.1+esm1k0.1)
 File Encoding         : 65001

 Date: 30/12/2026 15:07:48
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for gen_table
-- ----------------------------
DROP TABLE IF EXISTS `gen_table`;
CREATE TABLE `gen_table`  (
  `table_id` bigint NOT NULL AUTO_INCREMENT COMMENT '编号',
  `table_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '表名称',
  `table_comment` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '表描述',
  `sub_table_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '关联子表的表名',
  `sub_table_fk_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '子表关联的外键名',
  `class_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '实体类名称',
  `tpl_category` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'crud' COMMENT '使用的模板（crud单表操作 tree树表操作）',
  `tpl_web_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '前端模板类型（element-ui模版 element-plus模版）',
  `package_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '生成包路径',
  `module_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '生成模块名',
  `business_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '生成业务名',
  `function_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '生成功能名',
  `function_author` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '生成功能作者',
  `form_col_num` int NULL DEFAULT 1 COMMENT '表单布局（单列 双列 三列）',
  `gen_type` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '生成代码方式（0zip压缩包 1自定义路径）',
  `gen_path` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '/' COMMENT '生成路径（不填默认项目路径）',
  `options` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '其它生成选项',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`table_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '代码生成业务表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for gen_table_column
-- ----------------------------
DROP TABLE IF EXISTS `gen_table_column`;
CREATE TABLE `gen_table_column`  (
  `column_id` bigint NOT NULL AUTO_INCREMENT COMMENT '编号',
  `table_id` bigint NULL DEFAULT NULL COMMENT '归属表编号',
  `column_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '列名称',
  `column_comment` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '列描述',
  `column_type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '列类型',
  `java_type` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT 'JAVA类型',
  `java_field` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT 'JAVA字段名',
  `is_pk` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '是否主键（1是）',
  `is_increment` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '是否自增（1是）',
  `is_required` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '是否必填（1是）',
  `is_insert` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '是否为插入字段（1是）',
  `is_edit` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '是否编辑字段（1是）',
  `is_list` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '是否列表字段（1是）',
  `is_query` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '是否查询字段（1是）',
  `query_type` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'EQ' COMMENT '查询方式（等于、不等于、大于、小于、范围）',
  `html_type` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '显示类型（文本框、文本域、下拉框、复选框、单选框、日期控件）',
  `dict_type` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '字典类型',
  `sort` int NULL DEFAULT NULL COMMENT '排序',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`column_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '代码生成业务表字段' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_common_indicator
-- ----------------------------
DROP TABLE IF EXISTS `ptds_common_indicator`;
CREATE TABLE `ptds_common_indicator`  (
  `indicator_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `indicator_code` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '指标编码，全局唯一，如 `SPOT_PRICE_DA`',
  `indicator_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '指标名称，如「现货日前出清价格」',
  `category` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '分类：PRICE 价格、POWER 负荷出力、CLEAR 出清、CALC 公式计算',
  `unit` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '单位：元/MWh、MW、MWh、%',
  `object_types` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '适用对象类型，逗号分隔：MARKET 交易市场、UNIT 交易单元、GEN_UNIT 机组',
  `agg_method` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'AVG' COMMENT '96→24 的聚合方式，字典 `ptds_agg_method`',
  `source_types` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '允许的数据来源，逗号分隔，字典 `ptds_data_source`',
  `decimal_places` tinyint NOT NULL DEFAULT 2 COMMENT '界面展示的小数位',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '状态：0 正常、1 停用',
  `sort` int NULL DEFAULT 0 COMMENT '排序',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '计算公式或其他说明',
  PRIMARY KEY (`indicator_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_common_indicator_code`(`indicator_code` ASC, `active_key` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '指标字典' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_common_sync_log
-- ----------------------------
DROP TABLE IF EXISTS `ptds_common_sync_log`;
CREATE TABLE `ptds_common_sync_log`  (
  `sync_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `source_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '来源，字典 `ptds_data_source`',
  `batch_no` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '批次号，`yyyyMMddHHmmss` 加序号',
  `table_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '写入的表名',
  `date_start` date NULL DEFAULT NULL COMMENT '数据日期起',
  `date_end` date NULL DEFAULT NULL COMMENT '数据日期止',
  `row_count` int NULL DEFAULT 0 COMMENT '读取行数',
  `ok_count` int NULL DEFAULT 0 COMMENT '成功行数',
  `fail_count` int NULL DEFAULT 0 COMMENT '失败行数',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '结果：0 成功、1 失败',
  `error_msg` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '失败原因',
  `start_time` datetime NULL DEFAULT NULL COMMENT '开始时间',
  `end_time` datetime NULL DEFAULT NULL COMMENT '结束时间',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`sync_id`) USING BTREE,
  INDEX `idx_ptds_common_sync_log_batch`(`batch_no` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '同步日志' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_common_ts_day
-- ----------------------------
DROP TABLE IF EXISTS `ptds_common_ts_day`;
CREATE TABLE `ptds_common_ts_day`  (
  `ts_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `indicator_code` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '指标编码，关联 `ptds_common_indicator`',
  `object_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'MARKET' COMMENT '对象类型：MARKET 交易市场、UNIT 交易单元、GEN_UNIT 机组',
  `object_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '对象编码：`market_code` / `trade_unit_code` / `unit_code`',
  `data_date` date NOT NULL COMMENT '数据日期',
  `version_code` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '数据版本，字典 `ptds_data_version`：RT、DA、D1 … D7、FC（算法预测，配合 `version_date` 区分 D-15 … D-1）',
  `version_date` date NOT NULL COMMENT '版本发布日期：实时、日前等于 `data_date`；D-n 为 `data_date` 减 n 天；算法预测为预测发布日（原文截图里的 0331、0306 这类版本号）',
  `source_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '数据来源，字典 `ptds_data_source`',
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
  `sync_time` datetime NULL DEFAULT NULL COMMENT '入库时间',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`ts_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_common_ts_day`(`indicator_code` ASC, `object_type` ASC, `object_code` ASC, `data_date` ASC, `version_code` ASC, `version_date` ASC, `source_type` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_common_ts_day_object`(`object_type` ASC, `object_code` ASC, `data_date` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '时序数据宽表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_config_bill_recognize
-- ----------------------------
DROP TABLE IF EXISTS `ptds_config_bill_recognize`;
CREATE TABLE `ptds_config_bill_recognize`  (
  `recognize_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `batch_no` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '识别批次号，一次识别生成一个',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易市场编码，关联 `ptds_config_market`',
  `trade_unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易单元编码，关联 `ptds_config_trade_unit`',
  `settle_period` char(6) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '结算月份，`yyyyMM`',
  `bill_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '结算单类型，字典 `ptds_settlement_bill_type`（本页只有月结算 MONTH、月调整 ADJUST）',
  `data_source_no` int NOT NULL COMMENT '数据源序号 1、2、3…；底色按序号循环取色',
  `data_source_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '数据源名称，取结算单上该数据源对应的交易单元或电厂名称',
  `subject_code` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '识别出的科目编码',
  `subject_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '识别出的结算科目名称',
  `settle_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '结算电量，MWh',
  `settle_price` decimal(12, 2) NULL DEFAULT NULL COMMENT '结算电价，元/MWh',
  `settle_fee` decimal(18, 2) NULL DEFAULT NULL COMMENT '结算电费，元',
  `other_fee` decimal(18, 2) NULL DEFAULT NULL COMMENT '其他费用，元',
  `recognize_source` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '识别方式，字典 `ptds_bill_recognize_source`',
  `source_file` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '识别凭证文件（PDF）相对路径',
  `file_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '识别凭证原始文件名',
  `selected_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'N' COMMENT '是否被选为填报数据源，字典 `sys_yes_no`',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`recognize_id`) USING BTREE,
  INDEX `idx_ptds_config_bill_recognize_batch`(`batch_no` ASC, `data_source_no` ASC) USING BTREE,
  INDEX `idx_ptds_config_bill_recognize_unit`(`trade_unit_code` ASC, `settle_period` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '结算单识别结果（暂存）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_config_grid_channel
-- ----------------------------
DROP TABLE IF EXISTS `ptds_config_grid_channel`;
CREATE TABLE `ptds_config_grid_channel`  (
  `channel_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '所属省份，取起点网点的省份',
  `from_point_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '起点网点编码，关联 `ptds_config_grid_point.point_code`',
  `to_point_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '终点网点编码',
  `channel_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '通道类型，字典 `ptds_grid_channel_type`',
  `channel_qty` int NOT NULL COMMENT '通道数量，正整数',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`channel_id`) USING BTREE,
  INDEX `idx_ptds_config_grid_channel_from`(`from_point_code` ASC, `to_point_code` ASC) USING BTREE,
  INDEX `idx_ptds_config_grid_channel_to`(`to_point_code` ASC, `from_point_code` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '通道' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_config_grid_point
-- ----------------------------
DROP TABLE IF EXISTS `ptds_config_grid_point`;
CREATE TABLE `ptds_config_grid_point`  (
  `point_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `point_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '网点编码，全局唯一',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '所属省份，对应交易市场编码，关联 `ptds_config_market`',
  `point_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '网点名称，同一省内唯一',
  `point_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '网点类型，字典 `ptds_grid_point_type`',
  `lng` decimal(10, 6) NOT NULL COMMENT '东经，十进制度',
  `lat` decimal(10, 6) NOT NULL COMMENT '北纬，十进制度',
  `address` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '地址，地址搜索或地图选点时的地址文字',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`point_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_config_grid_point_code`(`point_code` ASC, `active_key` ASC) USING BTREE,
  UNIQUE INDEX `uk_ptds_config_grid_point_name`(`market_code` ASC, `point_name` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_config_grid_point_type`(`market_code` ASC, `point_type` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '网点' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_config_market
-- ----------------------------
DROP TABLE IF EXISTS `ptds_config_market`;
CREATE TABLE `ptds_config_market`  (
  `market_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场编码（省编码），2 位大写字母，如 `SX` 陕西；全局唯一，一经使用不再修改',
  `market_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场名称，如陕西、山西、河北南网、蒙西',
  `sort_no` int NOT NULL DEFAULT 0 COMMENT '排序，第一个为各页面默认选中的市场',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`market_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_config_market_code`(`market_code` ASC, `active_key` ASC) USING BTREE,
  UNIQUE INDEX `uk_ptds_config_market_name`(`market_name` ASC, `active_key` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 18 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '交易市场' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_config_member
-- ----------------------------
DROP TABLE IF EXISTS `ptds_config_member`;
CREATE TABLE `ptds_config_member`  (
  `member_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `member_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '市场成员编码，全局唯一；原文未给规则，暂用交易中心编码',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '所属交易市场编码，关联 `ptds_config_market`',
  `credit_code` varchar(18) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '统一社会信用代码',
  `member_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '市场成员全称',
  `short_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '市场成员简称',
  `exchange_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易中心编码',
  `member_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '市场成员类型，字典 `ptds_member_type`',
  `group_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '所属发电集团名称，供对标分析按集团归类',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`member_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_config_member_code`(`member_code` ASC, `active_key` ASC) USING BTREE,
  UNIQUE INDEX `uk_ptds_config_member_credit`(`market_code` ASC, `credit_code` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_config_member_market`(`market_code` ASC, `group_name` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 383 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '市场成员' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_config_oper_log
-- ----------------------------
DROP TABLE IF EXISTS `ptds_config_oper_log`;
CREATE TABLE `ptds_config_oper_log`  (
  `log_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `biz_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '日志业务类型，字典 `ptds_config_log_biz`',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易市场编码',
  `biz_key` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '业务键：结算单为「交易单元编码-结算月份」；科目为版本 ID；机组配置为交易单元或机组编码',
  `oper_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '操作类型，按 `biz_type` 分别使用字典 `ptds_bill_log_type`、`ptds_subject_log_type`、`ptds_unit_log_type`',
  `oper_dim` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '操作维度（仅机组配置），字典 `ptds_unit_log_dim`',
  `oper_info` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '操作信息摘要，如操作对象名称',
  `before_data` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '变更前数据（JSON），新增时为空',
  `after_data` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '变更后数据（JSON），删除时为空',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`log_id`) USING BTREE,
  INDEX `idx_ptds_config_oper_log_biz`(`biz_type` ASC, `biz_key` ASC) USING BTREE,
  INDEX `idx_ptds_config_oper_log_market`(`market_code` ASC, `oper_type` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '配置操作日志（事件35、36、38 共用）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_config_param
-- ----------------------------
DROP TABLE IF EXISTS `ptds_config_param`;
CREATE TABLE `ptds_config_param`  (
  `param_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `param_code` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '参数编码，系统唯一，规则「XTCS + 顺序码四位」',
  `param_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '参数名称，如项目性质',
  `param_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'GLOBAL' COMMENT '参数类型，字典 `ptds_param_type`',
  `sort_no` int NOT NULL DEFAULT 0 COMMENT '排序',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`param_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_config_param_code`(`param_code` ASC, `active_key` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 30 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '参数' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_config_param_value
-- ----------------------------
DROP TABLE IF EXISTS `ptds_config_param_value`;
CREATE TABLE `ptds_config_param_value`  (
  `value_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `param_code` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '参数编码，关联 `ptds_config_param.param_code`',
  `param_value_code` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '参数值编码：四位大写字母 + 四位数字，同一参数下不可重复，保存时生成',
  `param_value` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '参数值，不限制输入类型，最多 20 个字符',
  `market_codes` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '适用交易市场编码，多选，逗号分隔；全局型参数为空',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`value_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_config_param_value`(`param_code` ASC, `param_value_code` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_config_param_value_param`(`param_code` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 60 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '参数值' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_config_power_forecast
-- ----------------------------
DROP TABLE IF EXISTS `ptds_config_power_forecast`;
CREATE TABLE `ptds_config_power_forecast`  (
  `forecast_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场编码，关联 `ptds_config_market`（冗余，便于按市场过滤）',
  `trade_unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易单元编码，关联 `ptds_config_trade_unit`，页面上的「场站」',
  `data_date` date NOT NULL COMMENT '配置日期',
  `point_no` tinyint NOT NULL COMMENT '时点序号 1–96，第 n 点为 `[(n−1)×15, n×15)` 时段',
  `forecast_value` decimal(14, 4) NULL DEFAULT NULL COMMENT '预测出力，单位 MW，必须为正数',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`forecast_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_config_power_forecast`(`trade_unit_code` ASC, `data_date` ASC, `point_no` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_config_power_forecast_market`(`market_code` ASC, `data_date` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '功率预测数据（一行一个时点）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_config_price_limit
-- ----------------------------
DROP TABLE IF EXISTS `ptds_config_price_limit`;
CREATE TABLE `ptds_config_price_limit`  (
  `limit_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场编码，关联 `ptds_config_market`',
  `limit_month` char(6) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '配置月份，格式 `yyyyMM`',
  `point_no` tinyint NOT NULL COMMENT '时点 1–24，n 代表当日的第 n 个小时',
  `ref_price` decimal(12, 2) NULL DEFAULT NULL COMMENT '参考价，元/MWh，由后台算法生成，页面只读',
  `lower_price` decimal(12, 2) NOT NULL COMMENT '下限价，元/MWh，报价不能低于该值',
  `upper_price` decimal(12, 2) NOT NULL COMMENT '上限价，元/MWh，报价不能高于该值',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`limit_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_config_price_limit`(`market_code` ASC, `limit_month` ASC, `point_no` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_config_price_limit_market`(`market_code` ASC, `limit_month` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '分时段交易限价（一行一个时点）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_config_region
-- ----------------------------
DROP TABLE IF EXISTS `ptds_config_region`;
CREATE TABLE `ptds_config_region`  (
  `region_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '所属交易市场编码（省）',
  `city_code` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '城市编码，2 位大写字母，与市场编码拼成机组编码的「省市编码」',
  `city_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '城市名称，一级行政市或行政区',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`region_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_config_region_code`(`market_code` ASC, `city_code` ASC, `active_key` ASC) USING BTREE,
  UNIQUE INDEX `uk_ptds_config_region_name`(`market_code` ASC, `city_name` ASC, `active_key` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 11 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '行政区划（所在城市下拉）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_config_settle_subject
-- ----------------------------
DROP TABLE IF EXISTS `ptds_config_settle_subject`;
CREATE TABLE `ptds_config_settle_subject`  (
  `subject_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `version_id` bigint NOT NULL COMMENT '所属结算单版本，关联 `ptds_config_settle_version.version_id`',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场编码（冗余）',
  `subject_code` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '科目编码：一级 2 位、二级 4 位、三级 6 位、四级 8 位、五级 10 位，纯数字，前缀继承父级',
  `subject_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '结算科目名称，仅允许中文',
  `parent_code` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '上级科目编码，一级科目为 `0`',
  `ancestors` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '祖先科目编码链，逗号分隔，如 `01,0101`；一级科目为 `0`',
  `level_no` tinyint NOT NULL COMMENT '层级 1–5',
  `include_qty` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'Y' COMMENT '是否计入会计电量，字典 `sys_yes_no`',
  `include_fee` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'Y' COMMENT '是否计入会计电费，字典 `sys_yes_no`',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`subject_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_config_settle_subject`(`version_id` ASC, `subject_code` ASC, `active_key` ASC) USING BTREE,
  UNIQUE INDEX `uk_ptds_config_settle_subject_name`(`version_id` ASC, `parent_code` ASC, `subject_name` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_config_settle_subject_market`(`market_code` ASC, `subject_code` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '结算科目' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_config_settle_version
-- ----------------------------
DROP TABLE IF EXISTS `ptds_config_settle_version`;
CREATE TABLE `ptds_config_settle_version`  (
  `version_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '所属交易市场编码，关联 `ptds_config_market`',
  `side_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '侧别，字典 `ptds_settlement_side`（只取发电侧 GEN、用电侧 USE）',
  `version_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '结算单版本名称，格式「YYYY年M月版本」',
  `effective_month` char(6) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '版本生效时间（结算期次），`yyyyMM`',
  `expire_month` char(6) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '版本失效时间，`yyyyMM`；当前生效版本为空',
  `version_status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '版本状态，字典 `ptds_settle_version_status`',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`version_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_config_settle_version`(`market_code` ASC, `side_type` ASC, `effective_month` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_config_settle_version_market`(`market_code` ASC, `side_type` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '结算单版本' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_config_trade_unit
-- ----------------------------
DROP TABLE IF EXISTS `ptds_config_trade_unit`;
CREATE TABLE `ptds_config_trade_unit`  (
  `trade_unit_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `trade_unit_code` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易单元编码，规则见业务规则第 4 条；全局唯一，生成后不可修改',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '所属交易市场编码',
  `member_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '所属市场成员编码，关联 `ptds_config_member`',
  `trade_category` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易类别，字典 `ptds_trade_category`：MLT 交易单元（中长期）、SPOT 申报机组（省内现货）、INTER 申报单元（省间现货）',
  `full_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '全称（交易中心交易单元全称）',
  `short_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '简称；联动组件展示的就是简称',
  `plant_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '电厂名称（仅交易单元（中长期））',
  `project_nature` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '项目性质，多选，存参数「项目性质」的参数值编码，逗号分隔',
  `unit_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易单元类型，字典 `ptds_trade_unit_type`',
  `coal_benchmark_price` decimal(12, 2) NULL DEFAULT NULL COMMENT '燃煤标杆电价，元/MWh',
  `mechanism_price` decimal(12, 2) NULL DEFAULT NULL COMMENT '机制电价，元/MWh',
  `subsidy_price` decimal(12, 2) NULL DEFAULT NULL COMMENT '补贴电价，元/MWh',
  `matching_power_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '是否配套电源，字典 `sys_yes_no`',
  `ownership_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'INTERNAL' COMMENT '归属类型，字典 `ptds_tu_ownership`',
  `listed_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'Y' COMMENT '是否上市，字典 `sys_yes_no`：Y 上市、N 非上市（原文默认值写作「是」）',
  `monitor_flag` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '监控标记，字典 `ptds_tu_monitor`',
  `algo_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '算法标识，字典 `sys_yes_no`',
  `lng` decimal(10, 6) NULL DEFAULT NULL COMMENT '东经，十进制度；网架热力图画场站点用',
  `lat` decimal(10, 6) NULL DEFAULT NULL COMMENT '北纬，十进制度',
  `exchange_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易中心编码；售电公司为编码（交易中心）',
  `retail_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '售电公司类型，字典 `ptds_retail_type`（仅售电公司）',
  `retail_categories` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '售电公司选择类别，多选，存 `ptds_trade_category` 键值，逗号分隔（仅售电公司）',
  `capacity` decimal(14, 4) NULL DEFAULT NULL COMMENT '装机容量，MW，= 所含机组装机容量之和，保存时冗余写入；供事件14、20、28 取数（售电公司为空）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`trade_unit_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_config_trade_unit_code`(`trade_unit_code` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_config_trade_unit_market`(`market_code` ASC, `trade_category` ASC) USING BTREE,
  INDEX `idx_ptds_config_trade_unit_member`(`member_code` ASC) USING BTREE,
  INDEX `idx_ptds_config_trade_unit_type`(`unit_type` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 131242 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '交易单元' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_config_trade_unit_unit
-- ----------------------------
DROP TABLE IF EXISTS `ptds_config_trade_unit_unit`;
CREATE TABLE `ptds_config_trade_unit_unit`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `trade_unit_code` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易单元编码，关联 `ptds_config_trade_unit`',
  `unit_code` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '机组编码，关联 `ptds_config_unit`',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_config_trade_unit_unit`(`trade_unit_code` ASC, `unit_code` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_config_trade_unit_unit_unit`(`unit_code` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 342 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '交易单元包含的机组' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_config_unit
-- ----------------------------
DROP TABLE IF EXISTS `ptds_config_unit`;
CREATE TABLE `ptds_config_unit`  (
  `unit_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `unit_code` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '机组编码：省市编码 4 位 + 顺序码 3 位，如 `SXXA001`；全局唯一，生成后不可修改',
  `member_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '所属市场成员编码，关联 `ptds_config_member`',
  `unit_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '机组全称',
  `short_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '机组简称',
  `exchange_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易中心编码',
  `gen_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '发电类型，字典 `ptds_trade_unit_type`（火电、水电、风电、光伏、独立储能）',
  `capacity` decimal(14, 4) NOT NULL COMMENT '装机容量，MW',
  `city_code` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '所在城市编码，关联 `ptds_config_region.city_code`',
  `market_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '是否可参与市场化交易，字典 `sys_yes_no`',
  `voltage_level` decimal(10, 2) NULL DEFAULT NULL COMMENT '电压等级，kV',
  `aux_power_rate` decimal(10, 4) NULL DEFAULT NULL COMMENT '用电率（厂用电率），%',
  `marginal_cost` decimal(16, 2) NULL DEFAULT NULL COMMENT '边际成本',
  `unit_cap_fee` decimal(16, 2) NULL DEFAULT NULL COMMENT '单位容量电费',
  `cap_gain_factor` decimal(10, 4) NULL DEFAULT NULL COMMENT '容量获得系数',
  `cap_price` decimal(16, 2) NULL DEFAULT NULL COMMENT '容量电价',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`unit_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_config_unit_code`(`unit_code` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_config_unit_member`(`member_code` ASC) USING BTREE,
  INDEX `idx_ptds_config_unit_type`(`gen_type` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 341 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '机组' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_decision_bidding_strategy
-- ----------------------------
DROP TABLE IF EXISTS `ptds_decision_bidding_strategy`;
CREATE TABLE `ptds_decision_bidding_strategy`  (
  `strategy_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场编码，关联 `ptds_config_market`；与配置日期一起唯一标识一份报价策略',
  `config_date` date NOT NULL COMMENT '配置日期',
  `tip_content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '当日业务提示信息，展示在页面左侧；来源待定',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`strategy_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_decision_bidding_strategy`(`market_code` ASC, `config_date` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_decision_bidding_strategy_date`(`config_date` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '现货报价策略主表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_decision_bidding_strategy_detail
-- ----------------------------
DROP TABLE IF EXISTS `ptds_decision_bidding_strategy_detail`;
CREATE TABLE `ptds_decision_bidding_strategy_detail`  (
  `detail_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `strategy_id` bigint NOT NULL COMMENT '策略 ID，关联 `ptds_decision_bidding_strategy.strategy_id`',
  `unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '机组编码，关联 `ptds_config_unit`',
  `unit_switch` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'Y' COMMENT '机组总开关，字典 `sys_yes_no`：Y 开启、N 关闭；同一机组各行保持一致',
  `seg_no` int NOT NULL COMMENT '时段序号，从 1 起',
  `start_time` char(5) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '时段开始时间 `HH:mm`',
  `end_time` char(5) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '时段截止时间 `HH:mm`，当日结束记为 24:00',
  `join_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'Y' COMMENT '时段参与标识（是否参与），字典 `sys_yes_no`：Y 是、N 否',
  `price` decimal(18, 2) NULL DEFAULT NULL COMMENT '时段报价，元/兆瓦，0～1000，保留 2 位小数；不参与的时段为空',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`detail_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_decision_bidding_strategy_detail`(`strategy_id` ASC, `unit_code` ASC, `seg_no` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_decision_bidding_strategy_detail_unit`(`unit_code` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '报价策略时段明细（一行一个机组时段）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_decision_contract
-- ----------------------------
DROP TABLE IF EXISTS `ptds_decision_contract`;
CREATE TABLE `ptds_decision_contract`  (
  `contract_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场编码，关联 `ptds_config_market`，与合约主体交易单元的市场一致',
  `trade_unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '合约主体交易单元编码，关联 `ptds_config_trade_unit`',
  `contract_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '爬虫合约编号（交易中心合同编号）',
  `contract_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '合约名称，取爬虫的合约名称',
  `contract_type_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '合约类型，取爬虫的合同类型名称（如 合同转让）；开放取值，不建字典',
  `trade_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易品种，字典 `ptds_trade_type`；同步时按事件14 的关键词规则由合约名称归类',
  `trade_direction` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易方向（对合约主体交易单元而言），字典 `ptds_trade_direction`：售电方为本交易单元为 SELL，购电方为本交易单元为 BUY',
  `seller_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '售电方名称（爬虫）',
  `buyer_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '购电方名称（爬虫）',
  `counterparty_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易对手名称：非本交易单元的售电方或购电方',
  `start_date` date NOT NULL COMMENT '执行开始日期',
  `end_date` date NOT NULL COMMENT '执行结束日期；执行期展示为 `yyyymmdd-yyyymmdd`，由起止日期拼出',
  `total_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '执行期内总交易电量，MWh，已按交易方向和合约类型修正正负号',
  `total_cost` decimal(18, 2) NULL DEFAULT NULL COMMENT '执行期内总电费，元',
  `avg_price` decimal(12, 2) NULL DEFAULT NULL COMMENT '均价，元/MWh = 总电费 / 总电量（加权平均）',
  `relation_type` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'NONE' COMMENT '关联情况，字典 `ptds_decision_contract_relation`',
  `parent_contract_id` bigint NULL DEFAULT NULL COMMENT '父合约 ID（合约转让的父子关系），无则为空',
  `sync_time` datetime NULL DEFAULT NULL COMMENT '数据同步时间',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`contract_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_decision_contract`(`market_code` ASC, `trade_unit_code` ASC, `contract_code` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_decision_contract_unit`(`trade_unit_code` ASC, `start_date` ASC, `end_date` ASC) USING BTREE,
  INDEX `idx_ptds_decision_contract_name`(`contract_name` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '合约主表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_decision_contract_curve
-- ----------------------------
DROP TABLE IF EXISTS `ptds_decision_contract_curve`;
CREATE TABLE `ptds_decision_contract_curve`  (
  `curve_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `contract_id` bigint NOT NULL COMMENT '合约 ID，关联 `ptds_decision_contract.contract_id`',
  `data_date` date NOT NULL COMMENT '曲线日期',
  `point_no` tinyint NOT NULL COMMENT '时点序号 1–96，每 15 分钟一点',
  `qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '该时点电量，MWh（爬虫原值）',
  `price` decimal(12, 2) NULL DEFAULT NULL COMMENT '该时点电价，元/MWh',
  `sync_time` datetime NULL DEFAULT NULL COMMENT '数据同步时间',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`curve_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_decision_contract_curve`(`contract_id` ASC, `data_date` ASC, `point_no` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_decision_contract_curve_date`(`contract_id` ASC, `data_date` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '合约量价曲线（一行一个时点）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_declare_bill
-- ----------------------------
DROP TABLE IF EXISTS `ptds_declare_bill`;
CREATE TABLE `ptds_declare_bill`  (
  `bill_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `bill_no` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '申报单号，规则：交易类别码 + yyyyMMdd + 4 位序号（设计）',
  `batch_no` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '批次号；一次操作多个交易单元时按单元拆单，用批次号关联',
  `page_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '来源页面代码：spot-declare、inter-spot-declare、centralized-bidding-declare、rolling-match-declare、listing-declare',
  `trade_category` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易类别，字典 `ptds_trade_category`',
  `trade_type` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易品种，字典 `ptds_trade_type`；中长期申报必填，现货为空',
  `spot_type` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日前 / 实时（日内），字典 `ptds_spot_type`',
  `action_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '申报动作，字典 `ptds_declare_action_type`',
  `strategy_type` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '策略类型，字典 `ptds_declare_strategy_type`；仅省内现货',
  `direction` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '购售方向，字典 `ptds_trade_direction`；挂牌、摘牌、委托填写',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场，关联 `ptds_config_market`',
  `trade_unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易单元，关联 `ptds_config_trade_unit`',
  `series_id` bigint NULL DEFAULT NULL COMMENT '交易序列，关联 `ptds_market_trade_series`；中长期申报填写',
  `ref_id` bigint NULL DEFAULT NULL COMMENT '关联对象：摘牌时为被摘的挂牌信息 `ptds_declare_listing_info.listing_id`',
  `declare_date` date NOT NULL COMMENT '申报日期：省内现货为运行日，省间现货为标的日，中长期为申报日',
  `period_start` date NULL DEFAULT NULL COMMENT '申报时间段起（集中竞价按月）；按日申报为空',
  `period_end` date NULL DEFAULT NULL COMMENT '申报时间段止',
  `granularity` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '96' COMMENT '数据粒度，字典 `ptds_data_granularity`',
  `scheme_id` bigint NULL DEFAULT NULL COMMENT '关联方案 `ptds_declare_spot_scheme.scheme_id`；其他页面为空',
  `scheme_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '申报方案名称；集中竞价方案可改名',
  `timer_time` datetime NULL DEFAULT NULL COMMENT '定时申报时间（集中竞价）',
  `accept_adjust` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '接受限额调剂，字典 `sys_yes_no`（集中竞价）',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'DRAFT' COMMENT '申报单状态，字典 `ptds_declare_status`',
  `exec_status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'PENDING' COMMENT '申报执行状态（爬虫回执），字典 `ptds_declare_exec_status`',
  `submit_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '提交人',
  `submit_time` datetime NULL DEFAULT NULL COMMENT '提交时间',
  `audit_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '审核人',
  `audit_time` datetime NULL DEFAULT NULL COMMENT '审核时间',
  `audit_remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '审核意见',
  `push_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '推送人；定时、AI 自动推送为「系统」',
  `push_time` datetime NULL DEFAULT NULL COMMENT '推送时间',
  `task_no` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '爬虫任务号',
  `receipt_msg` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '爬虫回执信息（成功、失败原因）',
  `receipt_time` datetime NULL DEFAULT NULL COMMENT '回执时间',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`bill_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_declare_bill_no`(`bill_no` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_declare_bill_unit`(`market_code` ASC, `trade_unit_code` ASC, `declare_date` ASC) USING BTREE,
  INDEX `idx_ptds_declare_bill_batch`(`batch_no` ASC) USING BTREE,
  INDEX `idx_ptds_declare_bill_timer`(`status` ASC, `timer_time` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '申报单主表（5 个申报页共用）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_declare_central_period
-- ----------------------------
DROP TABLE IF EXISTS `ptds_declare_central_period`;
CREATE TABLE `ptds_declare_central_period`  (
  `period_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `series_id` bigint NOT NULL COMMENT '交易序列，关联 `ptds_market_trade_series`',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场',
  `period_start` date NOT NULL COMMENT '时间段起（月初）',
  `period_end` date NOT NULL COMMENT '时间段止（月末）',
  `serial_limit_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '序列限额 MWh；空表示无上下限',
  `serial_limit_note` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '序列限额说明，如「无上下限（兆瓦时）」',
  `sync_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '入库时间',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`period_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_declare_central_period`(`series_id` ASC, `period_start` ASC, `active_key` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '集中竞价申报时间段' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_declare_curve
-- ----------------------------
DROP TABLE IF EXISTS `ptds_declare_curve`;
CREATE TABLE `ptds_declare_curve`  (
  `curve_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `bill_id` bigint NULL DEFAULT NULL COMMENT '申报单，关联 `ptds_declare_bill`',
  `scheme_id` bigint NULL DEFAULT NULL COMMENT '方案，关联 `ptds_declare_spot_scheme`',
  `trade_unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易单元；多交易单元申报单按单元分行',
  `side` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '发用电侧，字典 `ptds_declare_side`；仅省内现货',
  `spot_type` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日前 / 实时策略，字典 `ptds_spot_type`',
  `period_start` date NULL DEFAULT NULL COMMENT '申报时间段起；按日申报为空',
  `period_end` date NULL DEFAULT NULL COMMENT '申报时间段止',
  `point_no` tinyint NOT NULL COMMENT '时点序号：96 点为 1–96，24 时段为 1–24',
  `ladder_no` tinyint NOT NULL DEFAULT 1 COMMENT '阶梯段：集中竞价为 1–3，其余为 1',
  `join_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '该时点是否参与，字典 `sys_yes_no`',
  `qty_strategy` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '申报电量策略，字典 `ptds_declare_qty_strategy`（定义见事件19）',
  `ratio` decimal(10, 4) NULL DEFAULT NULL COMMENT '比例 %',
  `price_strategy` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '申报电价策略，字典 `ptds_declare_price_strategy`（定义见事件19）',
  `declare_power` decimal(14, 4) NULL DEFAULT NULL COMMENT '申报电力 MW（省内现货）',
  `declare_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '申报电量 MWh',
  `price` decimal(12, 2) NULL DEFAULT NULL COMMENT '申报电价 元/MWh',
  `deal_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '成交电量 MWh（爬虫回读）',
  `cancel_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '撤牌电量 MWh',
  `undeal_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '未成交电量 MWh',
  `match_status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '成交状态，字典 `ptds_declare_match_status`（定义见事件21）',
  `listing_status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '挂牌状态，字典 `ptds_declare_listing_status`（定义见事件22）',
  `exec_status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '该时点执行状态，字典 `ptds_declare_exec_status`；集中竞价按时段回执',
  `exec_msg` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '回执信息',
  `sim_revenue` decimal(18, 2) NULL DEFAULT NULL COMMENT '该时点预测放电收益（发电侧）或预测充电成本（用电侧）元，算法提供；仅省内现货方案的曲线行',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`curve_id`) USING BTREE,
  INDEX `idx_ptds_declare_curve_bill`(`bill_id` ASC) USING BTREE,
  INDEX `idx_ptds_declare_curve_scheme`(`scheme_id` ASC) USING BTREE,
  INDEX `idx_ptds_declare_curve_unit`(`trade_unit_code` ASC, `point_no` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '申报曲线明细（一行一个时点，5 个申报页共用）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_declare_inter_rule
-- ----------------------------
DROP TABLE IF EXISTS `ptds_declare_inter_rule`;
CREATE TABLE `ptds_declare_inter_rule`  (
  `rule_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场',
  `spot_type` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '日前 `DA` / 日内 `RT`，字典 `ptds_spot_type`',
  `apply_time_rule` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '申报时间说明：交易日11:00-11:30、交易日11点前、日内按窗口表',
  `target_rule` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '标的日规则：友情提示日期 / 当日',
  `apply_path` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易中心申报路径：省间现货交易-日前交易申报 / 日内交易申报',
  `clear_path` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '出清路径：省间现货交易-省内单元出清结果',
  `qty_mode` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '电量申报方式，字典 `ptds_declare_inter_qty_mode`',
  `no_limit_action` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '无法获取限额时的处理，字典 `ptds_declare_no_limit_action`',
  `default_price` decimal(12, 2) NULL DEFAULT NULL COMMENT '电价申报默认值：山西 0、甘肃 40',
  `default_qty_strategy` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '默认电量策略，字典 `ptds_declare_qty_strategy`',
  `default_price_strategy` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '默认电价策略，字典 `ptds_declare_price_strategy`',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`rule_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_declare_inter_rule`(`market_code` ASC, `spot_type` ASC, `active_key` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '省间现货申报规则' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_declare_inter_window
-- ----------------------------
DROP TABLE IF EXISTS `ptds_declare_inter_window`;
CREATE TABLE `ptds_declare_inter_window`  (
  `window_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场',
  `spot_type` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '日前 `DA` / 日内 `RT`',
  `window_no` tinyint NOT NULL COMMENT '窗口序号，日内 1–12',
  `day_offset` tinyint NOT NULL DEFAULT 0 COMMENT '窗口开始日相对标的日的天数：-1 前一日、0 当日',
  `start_minute` int NOT NULL COMMENT '窗口开始时刻（当日分钟数），如 21:55 为 1315',
  `end_minute` int NOT NULL COMMENT '窗口结束时刻，如 22:10 为 1330',
  `point_start` tinyint NOT NULL COMMENT '交易时段起始时点，如 00:15 为 1',
  `point_end` tinyint NOT NULL COMMENT '交易时段结束时点，如 02:00 为 8',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`window_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_declare_inter_window`(`market_code` ASC, `spot_type` ASC, `window_no` ASC, `active_key` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '省间现货申报窗口' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_declare_limit
-- ----------------------------
DROP TABLE IF EXISTS `ptds_declare_limit`;
CREATE TABLE `ptds_declare_limit`  (
  `limit_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场',
  `trade_category` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易类别，字典 `ptds_trade_category`',
  `trade_type` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易品种，字典 `ptds_trade_type`',
  `series_id` bigint NULL DEFAULT NULL COMMENT '交易序列；按序列取限额时填写',
  `trade_unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易单元',
  `period_start` date NOT NULL COMMENT '适用期起（按日为当天，按月为月初）',
  `period_end` date NOT NULL COMMENT '适用期止',
  `point_no` tinyint NOT NULL COMMENT '时点：96 点为 1–96，24 时段为 1–24',
  `ladder_no` tinyint NOT NULL DEFAULT 1 COMMENT '阶梯段：集中竞价 1–3，其余 1',
  `max_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '可申报电量上限 / 限额电量 MWh',
  `month_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '月限额 MWh',
  `declared_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '累计已申报电量 MWh；剩余 = max_qty − declared_qty',
  `min_price` decimal(12, 2) NULL DEFAULT NULL COMMENT '可申报电价下限 元/MWh',
  `max_price` decimal(12, 2) NULL DEFAULT NULL COMMENT '可申报电价上限 元/MWh',
  `list_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '挂牌限额 MWh',
  `pick_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '摘牌限额 MWh',
  `sync_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '从交易中心获取的时间',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`limit_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_declare_limit`(`market_code` ASC, `trade_unit_code` ASC, `trade_type` ASC, `series_id` ASC, `period_start` ASC, `point_no` ASC, `ladder_no` ASC, `active_key` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '交易限额（交易中心返回，一行一个时点，5 个申报页共用）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_declare_listing_deal
-- ----------------------------
DROP TABLE IF EXISTS `ptds_declare_listing_deal`;
CREATE TABLE `ptds_declare_listing_deal`  (
  `deal_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `series_id` bigint NULL DEFAULT NULL COMMENT '交易序列',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场',
  `list_unit_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '【挂牌方】交易单元名称',
  `list_unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '挂牌方为本方交易单元时的编码',
  `pick_unit_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '【摘牌方】交易单元名称',
  `pick_unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '摘牌方为本方交易单元时的编码',
  `point_no` tinyint NOT NULL COMMENT '时段类型 1–24',
  `deal_qty` decimal(15, 3) NOT NULL COMMENT '成交电量 MWh',
  `deal_price` decimal(12, 2) NOT NULL COMMENT '成交电价 元/MWh',
  `deal_time` datetime NOT NULL COMMENT '成交时间',
  `sync_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '入库时间',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`deal_id`) USING BTREE,
  INDEX `idx_ptds_declare_listing_deal_pick`(`pick_unit_code` ASC, `deal_time` ASC) USING BTREE,
  INDEX `idx_ptds_declare_listing_deal_list`(`list_unit_code` ASC, `deal_time` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '摘牌成交记录 / 成交记录' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_declare_listing_info
-- ----------------------------
DROP TABLE IF EXISTS `ptds_declare_listing_info`;
CREATE TABLE `ptds_declare_listing_info`  (
  `listing_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `series_id` bigint NOT NULL COMMENT '交易序列',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场',
  `apply_start` datetime NULL DEFAULT NULL COMMENT '申报开始时间',
  `apply_end` datetime NULL DEFAULT NULL COMMENT '申报截止时间',
  `direction` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '购售方，字典 `ptds_trade_direction`',
  `member_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '市场成员',
  `trade_unit_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易单元名称（交易中心挂牌列表）',
  `point_no` tinyint NOT NULL COMMENT '时段类型 1–24',
  `list_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '挂牌电量 MWh',
  `list_price` decimal(12, 2) NULL DEFAULT NULL COMMENT '挂牌电价 元/MWh',
  `remain_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '剩余挂牌量 MWh',
  `listing_status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '挂牌状态，字典 `ptds_declare_listing_status`',
  `sync_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '入库时间',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`listing_id`) USING BTREE,
  INDEX `idx_ptds_declare_listing_info_series`(`series_id` ASC, `listing_status` ASC, `point_no` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '挂牌信息列表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_declare_log
-- ----------------------------
DROP TABLE IF EXISTS `ptds_declare_log`;
CREATE TABLE `ptds_declare_log`  (
  `log_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `page_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '来源页面代码',
  `bill_id` bigint NULL DEFAULT NULL COMMENT '申报单',
  `scheme_id` bigint NULL DEFAULT NULL COMMENT '方案（省内现货）',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易市场',
  `trade_unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易单元',
  `declare_date` date NULL DEFAULT NULL COMMENT '运行日 / 申报日',
  `series_id` bigint NULL DEFAULT NULL COMMENT '交易序列（集中竞价、挂牌、滚动撮合）',
  `op_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '操作类型，字典 `ptds_declare_op_type`',
  `op_detail` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '操作内容：方案内容快照、定时时间、撤单明细等，JSON 文本',
  `result_msg` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '结果说明（成功条数、失败原因）',
  `op_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
  `operator` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '操作人姓名；系统自动操作为「系统」',
  `operator_type` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '操作人类型：0 用户、1 系统',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`log_id`) USING BTREE,
  INDEX `idx_ptds_declare_log_unit`(`market_code` ASC, `trade_unit_code` ASC, `declare_date` ASC, `op_time` ASC) USING BTREE,
  INDEX `idx_ptds_declare_log_bill`(`bill_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '申报操作日志（5 个申报页共用）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_declare_roll_deal
-- ----------------------------
DROP TABLE IF EXISTS `ptds_declare_roll_deal`;
CREATE TABLE `ptds_declare_roll_deal`  (
  `deal_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `series_id` bigint NULL DEFAULT NULL COMMENT '交易序列',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场',
  `trade_unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易单元',
  `trade_unit_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易单元名称',
  `point_no` tinyint NOT NULL COMMENT '时段 1–24',
  `direction` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '买入 / 卖出，字典 `ptds_trade_direction`',
  `deal_qty` decimal(15, 3) NOT NULL COMMENT '成交电量 MWh',
  `deal_price` decimal(12, 2) NOT NULL COMMENT '成交电价 元/MWh',
  `deal_time` datetime NOT NULL COMMENT '成交时间',
  `sync_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '入库时间',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`deal_id`) USING BTREE,
  INDEX `idx_ptds_declare_roll_deal_unit`(`trade_unit_code` ASC, `deal_time` ASC) USING BTREE,
  INDEX `idx_ptds_declare_roll_deal_series`(`series_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '滚动撮合成交信息' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_declare_roll_quote
-- ----------------------------
DROP TABLE IF EXISTS `ptds_declare_roll_quote`;
CREATE TABLE `ptds_declare_roll_quote`  (
  `quote_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `series_id` bigint NOT NULL COMMENT '交易序列',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场',
  `trade_date` date NOT NULL COMMENT '交易日期',
  `point_no` tinyint NOT NULL COMMENT '时点 1–24',
  `direction` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '买方 / 卖方，字典 `ptds_trade_direction`',
  `level_no` tinyint NOT NULL COMMENT '档位 1–5；买一为买方挂单最高、卖一为卖方挂单最低',
  `qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '该档挂单量 MWh',
  `price` decimal(12, 2) NULL DEFAULT NULL COMMENT '该档价格 元/MWh',
  `latest_price` decimal(12, 2) NULL DEFAULT NULL COMMENT '最新价 元/MWh（仅第 1 档行填）',
  `forecast_price` decimal(12, 2) NULL DEFAULT NULL COMMENT '预测价格 元/MWh（仅第 1 档行填）',
  `sync_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '入库时间',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`quote_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_declare_roll_quote`(`series_id` ASC, `trade_date` ASC, `point_no` ASC, `direction` ASC, `level_no` ASC, `active_key` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '滚动撮合行情快照' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_declare_spot_param
-- ----------------------------
DROP TABLE IF EXISTS `ptds_declare_spot_param`;
CREATE TABLE `ptds_declare_spot_param`  (
  `param_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `trade_unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易单元',
  `ai_auto_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'N' COMMENT 'AI 连续申报开关，字典 `sys_yes_no`：Y 开启、N 关闭',
  `soc_init` decimal(10, 4) NULL DEFAULT NULL COMMENT 'SOC 初始值 %',
  `soc_max` decimal(10, 4) NULL DEFAULT NULL COMMENT 'SOC 最高值 %',
  `soc_min` decimal(10, 4) NULL DEFAULT NULL COMMENT 'SOC 最低值 %',
  `charge_power_limit` decimal(14, 4) NULL DEFAULT NULL COMMENT '充电出力上限 MW',
  `soc_upper` decimal(10, 4) NULL DEFAULT NULL COMMENT '荷电状态上限 %',
  `min_charge_duration` int NULL DEFAULT NULL COMMENT '最小连续充电时间 min',
  `discharge_power_limit` decimal(14, 4) NULL DEFAULT NULL COMMENT '放电出力上限 MW',
  `soc_lower` decimal(10, 4) NULL DEFAULT NULL COMMENT '荷电状态下限 %',
  `min_discharge_duration` int NULL DEFAULT NULL COMMENT '最小连续放电时间 min',
  `soc_expect_end` decimal(10, 4) NULL DEFAULT NULL COMMENT '结束时期望荷电状态 %',
  `efficiency` decimal(10, 4) NULL DEFAULT NULL COMMENT '系统综合转换效率 %',
  `charge_interval` int NULL DEFAULT NULL COMMENT '充放电间隔 min',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`param_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_declare_spot_param`(`trade_unit_code` ASC, `active_key` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '场站典型参数配置（含 AI 连续申报开关）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_declare_spot_scheme
-- ----------------------------
DROP TABLE IF EXISTS `ptds_declare_spot_scheme`;
CREATE TABLE `ptds_declare_spot_scheme`  (
  `scheme_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场',
  `trade_unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易单元',
  `run_date` date NOT NULL COMMENT '运行日',
  `strategy_type` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'MANUAL' COMMENT '策略类型，字典 `ptds_declare_strategy_type`',
  `scheme_no` int NOT NULL COMMENT '方案序号；人工方案 1 起，页面显示为方案一、方案二…；AI 策略为参与方式组合序号',
  `ref_type` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '引用来源，字典 `ptds_declare_ref_type`；手工填写为空',
  `ref_scheme_id` bigint NULL DEFAULT NULL COMMENT '引用的方案 `scheme_id`（历史方案或 AI 策略）',
  `gen_da_join` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'Y' COMMENT '发电侧日前是否参与，字典 `sys_yes_no`',
  `gen_rt_join` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'BOTH' COMMENT '发电侧实时参与市场类型，字典 `ptds_declare_rt_join_type`',
  `load_da_join` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'Y' COMMENT '用电侧日前是否参与，字典 `sys_yes_no`',
  `load_rt_join` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'Y' COMMENT '用电侧实时是否参与，字典 `sys_yes_no`',
  `soc_init` decimal(10, 4) NULL DEFAULT NULL COMMENT 'SOC 初始值 %',
  `soc_max` decimal(10, 4) NULL DEFAULT NULL COMMENT 'SOC 最高值 %',
  `soc_min` decimal(10, 4) NULL DEFAULT NULL COMMENT 'SOC 最低值 %',
  `fm_price` decimal(12, 2) NULL DEFAULT NULL COMMENT '调频报价 元/MW',
  `fm_rate` decimal(14, 4) NULL DEFAULT NULL COMMENT '调频速率 MW/min；AI 策略行供次日同步',
  `revenue_total` decimal(18, 2) NULL DEFAULT NULL COMMENT '预测总收益 元',
  `revenue_discharge` decimal(18, 2) NULL DEFAULT NULL COMMENT '预测放电收益 元',
  `cost_charge` decimal(18, 2) NULL DEFAULT NULL COMMENT '预测充电成本 元（存负值）',
  `qty_discharge` decimal(15, 3) NULL DEFAULT NULL COMMENT '预测放电量 MWh',
  `qty_charge` decimal(15, 3) NULL DEFAULT NULL COMMENT '预测充电量 MWh',
  `latest_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '最新申报标识：0 否、1 是',
  `ai_best_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT 'AI 策略行：是否预测总收益最大的组合',
  `ai_saved_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT 'AI 策略行：是否已保存（09:20 自动申报用）',
  `version_date` date NULL DEFAULT NULL COMMENT 'AI 策略行：算法发布日期',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`scheme_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_declare_spot_scheme`(`trade_unit_code` ASC, `run_date` ASC, `strategy_type` ASC, `scheme_no` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_declare_spot_scheme_date`(`run_date` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '省内现货申报方案（人工方案 + AI 策略）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_market_announcement
-- ----------------------------
DROP TABLE IF EXISTS `ptds_market_announcement`;
CREATE TABLE `ptds_market_announcement`  (
  `announcement_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场编码，关联 `ptds_config_market`',
  `title` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '标题，交易市场公布的交易公告名称',
  `platform_module` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '平台模块，字典 `ptds_announce_module`',
  `publish_org` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '发布单位',
  `publish_time` datetime NULL DEFAULT NULL COMMENT '发布时间',
  `data_date` date NOT NULL COMMENT '数据日期，列表「日期」列',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '正文',
  `attach_url` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '附件相对路径，多个用逗号分隔',
  `source_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '源站公告链接',
  `source_key` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '源站公告唯一标识，用于去重',
  `source_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'CRAWLER' COMMENT '数据来源，字典 `ptds_data_source`',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`announcement_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_market_announcement_key`(`market_code` ASC, `source_key` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_market_announcement_date`(`data_date` ASC) USING BTREE,
  INDEX `idx_ptds_market_announcement_module`(`market_code` ASC, `platform_module` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '交易公告' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_market_calendar_auto_remind
-- ----------------------------
DROP TABLE IF EXISTS `ptds_market_calendar_auto_remind`;
CREATE TABLE `ptds_market_calendar_auto_remind`  (
  `auto_remind_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` bigint NOT NULL COMMENT '被提醒人员，关联 `sys_user.user_id`',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场编码',
  `platform_remind` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1' COMMENT '平台提醒：0 不提醒、1 提醒',
  `sms_remind` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1' COMMENT '短信提醒：0 不提醒、1 提醒',
  `remind_offset` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '10' COMMENT '提醒时间，字典 `ptds_remind_offset`，默认前10分钟',
  `edit_perm` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1' COMMENT '编辑权限：0 无、1 有（含义待确认）',
  `auto_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1' COMMENT '自动提醒：0 关闭、1 开启',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`auto_remind_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_market_calendar_auto_remind`(`user_id` ASC, `market_code` ASC, `active_key` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '日历自动提醒设置' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_market_calendar_todo
-- ----------------------------
DROP TABLE IF EXISTS `ptds_market_calendar_todo`;
CREATE TABLE `ptds_market_calendar_todo`  (
  `todo_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '名称 / 待办内容；由公告创建时默认为公告内容',
  `announcement_id` bigint NULL DEFAULT NULL COMMENT '来源公告，关联 `ptds_market_announcement.announcement_id`；手工创建为空',
  `start_datetime` datetime NOT NULL COMMENT '开始时间',
  `end_datetime` datetime NOT NULL COMMENT '结束时间，需晚于开始时间，可跨日',
  `remind_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1' COMMENT '是否提醒：0 不提醒、1 提醒',
  `remind_offsets` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '提醒时间，字典 `ptds_remind_offset` 键值，多个用逗号分隔',
  `remind_types` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '提醒方式，字典 `ptds_remind_type` 键值，多个用逗号分隔',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`todo_id`) USING BTREE,
  INDEX `idx_ptds_market_calendar_todo_time`(`start_datetime` ASC, `end_datetime` ASC) USING BTREE,
  INDEX `idx_ptds_market_calendar_todo_ann`(`announcement_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '日历待办（自建日历）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_market_calendar_todo_unit
-- ----------------------------
DROP TABLE IF EXISTS `ptds_market_calendar_todo_unit`;
CREATE TABLE `ptds_market_calendar_todo_unit`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `todo_id` bigint NOT NULL COMMENT '待办 ID',
  `trade_unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易单元编码，关联 `ptds_config_trade_unit`',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_market_calendar_todo_unit`(`todo_id` ASC, `trade_unit_code` ASC, `active_key` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '日历待办关联交易单元' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_market_calendar_todo_user
-- ----------------------------
DROP TABLE IF EXISTS `ptds_market_calendar_todo_user`;
CREATE TABLE `ptds_market_calendar_todo_user`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `todo_id` bigint NOT NULL COMMENT '待办 ID，关联 `ptds_market_calendar_todo.todo_id`',
  `user_id` bigint NOT NULL COMMENT '关联人员，关联 `sys_user.user_id`',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_market_calendar_todo_user`(`todo_id` ASC, `user_id` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_market_calendar_todo_user_uid`(`user_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '日历待办关联人员' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_market_coal_price
-- ----------------------------
DROP TABLE IF EXISTS `ptds_market_coal_price`;
CREATE TABLE `ptds_market_coal_price`  (
  `coal_price_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `coal_trade_type` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易类型，字典 `ptds_coal_trade_type`',
  `calorific` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '热值，字典 `ptds_coal_calorific`',
  `stat_date` date NOT NULL COMMENT '统计日期；综合交易、现货交易为日度，年度长协为月度（存当月 1 日）',
  `price` decimal(10, 2) NOT NULL COMMENT '价格，元/吨',
  `source_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'CRAWLER' COMMENT '数据来源，字典 `ptds_data_source`',
  `sync_time` datetime NULL DEFAULT NULL COMMENT '入库时间',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`coal_price_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_market_coal_price`(`coal_trade_type` ASC, `calorific` ASC, `stat_date` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_market_coal_price_date`(`stat_date` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '动力煤价格（秦皇岛）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_market_inter_channel
-- ----------------------------
DROP TABLE IF EXISTS `ptds_market_inter_channel`;
CREATE TABLE `ptds_market_inter_channel`  (
  `channel_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `channel_code` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '通道编码，全局唯一',
  `channel_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '通道名称，如 吉泉直流',
  `voltage_level` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '电压等级，如 ±800（kV），数据表「电压等级」列',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '状态：0 正常、1 停用',
  `sort` int NULL DEFAULT 0 COMMENT '排序，按原文清单顺序',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`channel_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_market_inter_channel_code`(`channel_code` ASC, `active_key` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '省间联络线通道目录' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_market_inter_clear
-- ----------------------------
DROP TABLE IF EXISTS `ptds_market_inter_clear`;
CREATE TABLE `ptds_market_inter_clear`  (
  `clear_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `trade_date` date NOT NULL COMMENT '交易日',
  `side` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '购售方，字典 `ptds_trade_direction`',
  `company_code` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '电网公司编码，关联 `ptds_market_inter_company.company_code`',
  `spot_type` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '现货模式，字典 `ptds_spot_type`：DA 日前、RT 实时',
  `point_no` tinyint NOT NULL COMMENT '时点序号 1–96',
  `clear_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '出清电量，单位 MWh',
  `clear_price` decimal(12, 2) NULL DEFAULT NULL COMMENT '出清电价，单位 元/MWh',
  `source_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'CRAWLER' COMMENT '数据来源，字典 `ptds_data_source`',
  `sync_time` datetime NULL DEFAULT NULL COMMENT '入库时间',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`clear_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_market_inter_clear_key`(`trade_date` ASC, `side` ASC, `company_code` ASC, `spot_type` ASC, `point_no` ASC, `active_key` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '省间现货出清数据' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_market_inter_company
-- ----------------------------
DROP TABLE IF EXISTS `ptds_market_inter_company`;
CREATE TABLE `ptds_market_inter_company`  (
  `company_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `company_code` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '电网公司编码，全局唯一',
  `company_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '电网公司名称，如 甘肃东部、四川主网',
  `side` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '购售方，字典 `ptds_trade_direction`',
  `province_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '所属省份，汇总表格「省份」列用',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '状态：0 正常、1 停用',
  `sort` int NULL DEFAULT 0 COMMENT '排序，按原文清单顺序',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`company_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_market_inter_company_code`(`company_code` ASC, `active_key` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '省间现货电网公司目录' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_market_inter_tie_flow
-- ----------------------------
DROP TABLE IF EXISTS `ptds_market_inter_tie_flow`;
CREATE TABLE `ptds_market_inter_tie_flow`  (
  `flow_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `trade_date` date NOT NULL COMMENT '数据日期',
  `channel_code` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '通道编码，关联 `ptds_market_inter_channel.channel_code`',
  `point_no` tinyint NOT NULL COMMENT '时点序号 1–96',
  `load_value` decimal(14, 4) NULL DEFAULT NULL COMMENT '电力负荷，单位 MW',
  `source_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'CRAWLER' COMMENT '数据来源，字典 `ptds_data_source`',
  `sync_time` datetime NULL DEFAULT NULL COMMENT '入库时间',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`flow_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_market_inter_tie_flow_key`(`trade_date` ASC, `channel_code` ASC, `point_no` ASC, `active_key` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '省间联络线通道输电数据' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_market_line
-- ----------------------------
DROP TABLE IF EXISTS `ptds_market_line`;
CREATE TABLE `ptds_market_line`  (
  `line_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `line_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '线路编码，全局唯一',
  `line_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '线路名称，如「甘肃」「西北分部」「灵绍直流」「华东分部」',
  `line_type` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '类型属性，字典 `ptds_line_type`；线路 1 必须为「省份」',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '类型为「省份」时对应的交易市场（送出省份）',
  `loss_rate` decimal(10, 4) NOT NULL DEFAULT 0.0000 COMMENT '网损率，单位 %，如 2.0300 表示 2.03%',
  `trans_price` decimal(12, 2) NOT NULL DEFAULT 0.00 COMMENT '输配电价（单位待确认，见表后说明）',
  `price_cut` decimal(14, 4) NOT NULL DEFAULT 0.0000 COMMENT '降价额度（单位待确认）',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '状态：0 正常、1 停用',
  `sort` int NULL DEFAULT 0 COMMENT '排序',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`line_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_market_line_code`(`line_code` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_market_line_type`(`line_type` ASC, `market_code` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '线路主数据' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_market_section_overlimit
-- ----------------------------
DROP TABLE IF EXISTS `ptds_market_section_overlimit`;
CREATE TABLE `ptds_market_section_overlimit`  (
  `overlimit_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场编码，关联 `ptds_config_market.market_code`；当前仅山西',
  `section_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '断面名称，交易中心披露的断面名称',
  `data_date` date NOT NULL COMMENT '数据日期',
  `point_no` tinyint NOT NULL COMMENT '时点序号 1–96，交易中心按 15 分钟披露；按小时展示时由服务层换算',
  `spot_type` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '现货类型，字典 `ptds_spot_type`：DA 日前越限、RT 实时越限',
  `sync_time` datetime NULL DEFAULT NULL COMMENT '入库时间',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`overlimit_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_market_section_overlimit`(`market_code` ASC, `section_name` ASC, `data_date` ASC, `point_no` ASC, `spot_type` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_market_section_overlimit_date`(`market_code` ASC, `data_date` ASC, `spot_type` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '断面越限记录' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_market_series_price_stat
-- ----------------------------
DROP TABLE IF EXISTS `ptds_market_series_price_stat`;
CREATE TABLE `ptds_market_series_price_stat`  (
  `stat_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `series_id` bigint NOT NULL COMMENT '交易序列，关联 `ptds_market_trade_series.series_id`',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场编码',
  `trade_type` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易品种，字典 `ptds_trade_type`',
  `trade_date` date NOT NULL COMMENT '交易日期',
  `point_no` tinyint NOT NULL COMMENT '时点序号 1–96，一行一个时点',
  `price_high` decimal(12, 2) NULL DEFAULT NULL COMMENT '最高价格，元/MWh',
  `price_low` decimal(12, 2) NULL DEFAULT NULL COMMENT '最低价格，元/MWh',
  `price_weight` decimal(12, 2) NULL DEFAULT NULL COMMENT '加权价格，元/MWh',
  `price_median` decimal(12, 2) NULL DEFAULT NULL COMMENT '中位数价格，元/MWh',
  `trade_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '该时点成交电量，MWh',
  `source_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'CRAWLER' COMMENT '数据来源，字典 `ptds_data_source`',
  `sync_time` datetime NULL DEFAULT NULL COMMENT '入库时间',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`stat_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_market_series_price_stat`(`series_id` ASC, `trade_date` ASC, `point_no` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_market_series_price_stat_type`(`market_code` ASC, `trade_type` ASC, `trade_date` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '历史序列价格统计' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_market_similar_day
-- ----------------------------
DROP TABLE IF EXISTS `ptds_market_similar_day`;
CREATE TABLE `ptds_market_similar_day`  (
  `similar_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场编码',
  `trade_unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易单元编码',
  `target_date` date NOT NULL COMMENT '目标日期',
  `similar_date` date NOT NULL COMMENT '相似日日期',
  `sim_total` decimal(5, 2) NOT NULL COMMENT '综合相似度，0～100',
  `sim_weather` decimal(5, 2) NULL DEFAULT NULL COMMENT '天气匹配度，%',
  `sim_bidspace` decimal(5, 2) NULL DEFAULT NULL COMMENT '竞价空间匹配度，%',
  `sim_re` decimal(5, 2) NULL DEFAULT NULL COMMENT '新能源出力匹配度，%',
  `sim_load` decimal(5, 2) NULL DEFAULT NULL COMMENT '负荷匹配度，%',
  `batch_no` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '算法批次号，同一目标日期取最大批次为最新结果',
  `calc_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '计算时间',
  `source_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'ALGO' COMMENT '数据来源，字典 `ptds_data_source`',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`similar_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_market_similar_day`(`market_code` ASC, `trade_unit_code` ASC, `target_date` ASC, `batch_no` ASC, `similar_date` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_market_similar_day_target`(`target_date` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '相似日匹配结果' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_market_thermal_unit
-- ----------------------------
DROP TABLE IF EXISTS `ptds_market_thermal_unit`;
CREATE TABLE `ptds_market_thermal_unit`  (
  `thermal_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场编码，关联 `ptds_config_market.market_code`；每个省份对应一份数据',
  `unit_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '系统名称（机组名称），与机组开停机状态按相同机组名称匹配；同一省份内唯一',
  `capacity` decimal(14, 4) NULL DEFAULT NULL COMMENT '装机容量，单位 MW',
  `min_output` decimal(14, 4) NULL DEFAULT NULL COMMENT '最小出力，单位 MW',
  `sort` int NULL DEFAULT 0 COMMENT '序号',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`thermal_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_market_thermal_unit_name`(`market_code` ASC, `unit_name` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_market_thermal_unit_market`(`market_code` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '火电机组导入数据' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_market_trade_series
-- ----------------------------
DROP TABLE IF EXISTS `ptds_market_trade_series`;
CREATE TABLE `ptds_market_trade_series`  (
  `series_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `series_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '序列编码，全局唯一；有源站交易编号时用源站编号，否则按「市场编码 + 交易名称 + 交易开始时间」生成',
  `series_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易序列名称（交易名称），如「2026年1月月度集中竞价交易」',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场编码',
  `trade_type` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易方式，字典 `ptds_trade_type`，按序列名称关键字判定',
  `apply_start_time` datetime NULL DEFAULT NULL COMMENT '申报开始时间',
  `apply_end_time` datetime NULL DEFAULT NULL COMMENT '申报结束（截止）时间',
  `trade_start_time` datetime NULL DEFAULT NULL COMMENT '交易时间起，日历块显示的时间段',
  `trade_end_time` datetime NULL DEFAULT NULL COMMENT '交易时间止',
  `exec_start_date` date NULL DEFAULT NULL COMMENT '执行时间起',
  `exec_end_date` date NULL DEFAULT NULL COMMENT '执行时间止',
  `announcement_id` bigint NULL DEFAULT NULL COMMENT '来源公告，关联 `ptds_market_announcement.announcement_id`',
  `source_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'CRAWLER' COMMENT '数据来源，字典 `ptds_data_source`',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '状态：0 正常、1 停用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`series_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_market_trade_series_code`(`series_code` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_market_trade_series_time`(`market_code` ASC, `trade_start_time` ASC, `trade_end_time` ASC) USING BTREE,
  INDEX `idx_ptds_market_trade_series_type`(`market_code` ASC, `trade_type` ASC) USING BTREE,
  INDEX `idx_ptds_market_trade_series_ann`(`announcement_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '交易序列（交易中心的序列待办）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_market_trade_series_unit
-- ----------------------------
DROP TABLE IF EXISTS `ptds_market_trade_series_unit`;
CREATE TABLE `ptds_market_trade_series_unit`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `series_id` bigint NOT NULL COMMENT '序列 ID，关联 `ptds_market_trade_series.series_id`',
  `trade_unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '相关交易单元编码，关联 `ptds_config_trade_unit`',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_market_trade_series_unit`(`series_id` ASC, `trade_unit_code` ASC, `active_key` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '交易序列相关交易单元' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_market_unit_run_status
-- ----------------------------
DROP TABLE IF EXISTS `ptds_market_unit_run_status`;
CREATE TABLE `ptds_market_unit_run_status`  (
  `status_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场编码，机组所在省份',
  `unit_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '机组名称，爬虫披露的名称，与火电机组导入数据的系统名称匹配',
  `data_date` date NOT NULL COMMENT '目标日',
  `run_status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '开停机状态，字典 `ptds_unit_run_status`：0 关机、1 开机',
  `source_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'CRAWLER' COMMENT '数据来源，字典 `ptds_data_source`；原文为爬虫，公共模型 5.4 写的是内部系统接口，两种来源都落本表',
  `sync_time` datetime NULL DEFAULT NULL COMMENT '入库时间',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`status_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_market_unit_run_status_key`(`market_code` ASC, `unit_name` ASC, `data_date` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_market_unit_run_status_date`(`data_date` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '机组开停机状态' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_market_wechat_article
-- ----------------------------
DROP TABLE IF EXISTS `ptds_market_wechat_article`;
CREATE TABLE `ptds_market_wechat_article`  (
  `article_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易市场编码，由信息来源（交易中心）映射',
  `source_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '信息来源，如「山东电力交易中心」',
  `title` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '文章标题',
  `publish_time` datetime NOT NULL COMMENT '发布时间',
  `content_url` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '原文链接，网页嵌套用',
  `source_key` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '源站文章唯一标识，用于去重',
  `source_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'CRAWLER' COMMENT '数据来源，字典 `ptds_data_source`',
  `sync_time` datetime NULL DEFAULT NULL COMMENT '入库时间',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`article_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_market_wechat_article_key`(`source_key` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_market_wechat_article_time`(`market_code` ASC, `publish_time` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '公众号文章' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_review_power_adjust
-- ----------------------------
DROP TABLE IF EXISTS `ptds_review_power_adjust`;
CREATE TABLE `ptds_review_power_adjust`  (
  `adjust_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场编码，关联 `ptds_config_market.market_code`',
  `trade_unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易单元编码，关联 `ptds_config_trade_unit.trade_unit_code`',
  `adjust_date` date NOT NULL COMMENT '调整日期（功率调整以日为维度）',
  `operator_type` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '操作类型，字典 `ptds_review_operator_type`：TRADER、SYSTEM、AI',
  `operator_id` bigint NULL DEFAULT NULL COMMENT '交易员用户 ID，关联 `sys_user.user_id`；系统或 AI 自动发送时为空',
  `operator_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易员名称；系统自动发送时为「系统」',
  `send_status` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '下发状态，字典 `ptds_review_send_status`：SUCCESS 成功、FAIL 失败',
  `send_time` datetime NULL DEFAULT NULL COMMENT '下发时间',
  `fail_reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '下发失败原因',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`adjust_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_review_power_adjust_unit_date`(`market_code` ASC, `trade_unit_code` ASC, `adjust_date` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_review_power_adjust_status`(`send_status` ASC) USING BTREE,
  INDEX `idx_ptds_review_power_adjust_operator`(`operator_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '功率调整下发记录（一行一个交易单元一天）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_review_power_adjust_metric
-- ----------------------------
DROP TABLE IF EXISTS `ptds_review_power_adjust_metric`;
CREATE TABLE `ptds_review_power_adjust_metric`  (
  `metric_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `adjust_id` bigint NOT NULL COMMENT '调整记录 ID，关联 `ptds_review_power_adjust.adjust_id`',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场编码',
  `trade_unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易单元编码',
  `data_date` date NOT NULL COMMENT '数据日期，等于调整日期',
  `caliber` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1' COMMENT '数据口径，字典 `ptds_data_caliber`：1 测算、2 结算',
  `adjust_stage` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '调节阶段，字典 `ptds_review_adjust_stage`：BEFORE 调节前、AFTER 调节后',
  `point_no` tinyint NOT NULL COMMENT '时点序号 1–96，一行一个时点',
  `contract_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '合约电量，MWh',
  `contract_fee` decimal(18, 2) NULL DEFAULT NULL COMMENT '合约收入，元',
  `base_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '基数电量，MWh，按调节阶段',
  `base_fee` decimal(18, 2) NULL DEFAULT NULL COMMENT '基数电量收入，元；中长期收入 = 合约收入+基数电量收入',
  `da_declare_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '日前申报电量，MWh，按调节阶段',
  `da_settle_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '日前结算电量，MWh，按调节阶段',
  `da_settle_fee` decimal(18, 2) NULL DEFAULT NULL COMMENT '日前结算收入，元，按调节阶段',
  `ongrid_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '上网电量，MWh，不分调节前后',
  `rt_settle_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '实时结算电量，MWh，按调节阶段',
  `rt_settle_fee` decimal(18, 2) NULL DEFAULT NULL COMMENT '实时结算收入，元，按调节阶段',
  `excess_profit_fee` decimal(18, 2) NULL DEFAULT NULL COMMENT '超额获利回收，元，按调节阶段',
  `ml_excess_fee` decimal(18, 2) NULL DEFAULT NULL COMMENT '中长期超额回收，元，按调节阶段',
  `acc_forecast_fee` decimal(18, 2) NULL DEFAULT NULL COMMENT '预测精度考核，元，按调节阶段',
  `acc_abs_error_fee` decimal(18, 2) NULL DEFAULT NULL COMMENT '绝对误差考核，元（双细则考核），按调节阶段',
  `total_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '综合电量，MWh，不分调节前后',
  `total_fee` decimal(18, 2) NULL DEFAULT NULL COMMENT '综合扣费收入，元，按调节阶段',
  `sync_time` datetime NULL DEFAULT NULL COMMENT '入库时间',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`metric_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_review_power_adjust_metric`(`adjust_id` ASC, `caliber` ASC, `adjust_stage` ASC, `point_no` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_review_power_adjust_metric_unit_date`(`market_code` ASC, `trade_unit_code` ASC, `data_date` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '功率调整调节前/后指标（一行一个时点）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_review_scheme
-- ----------------------------
DROP TABLE IF EXISTS `ptds_review_scheme`;
CREATE TABLE `ptds_review_scheme`  (
  `scheme_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `page_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '页面代码：mid-long-strategy-review、spot-review、power-adjust-review',
  `scheme_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '复盘名称',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场编码，关联 `ptds_config_market.market_code`',
  `query_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '查询条件快照：交易单元、时间范围、聚合维度、粒度及页面特有参数（模拟剔除、数据口径等）',
  `result_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '结果快照：聚合表各行、图表序列、指标卡（JSON）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`scheme_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_review_scheme_name`(`page_code` ASC, `market_code` ASC, `scheme_name` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_review_scheme_create`(`create_time` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '复盘结果快照（保存的复盘方案）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_settlement_bench_data
-- ----------------------------
DROP TABLE IF EXISTS `ptds_settlement_bench_data`;
CREATE TABLE `ptds_settlement_bench_data`  (
  `data_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场编码，关联 `ptds_config_market`',
  `member_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '市场成员编码，关联 `ptds_config_member`；本方主体填写，外部主体没有主数据时为空',
  `member_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '市场成员（对标主体）名称',
  `trade_unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易单元编码，关联 `ptds_config_trade_unit`；按主体汇总的数据为空',
  `stat_month` char(6) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '统计月份 yyyyMM',
  `metric_code` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '对标指标，字典 `ptds_settlement_bench_metric`',
  `metric_value` decimal(18, 6) NULL DEFAULT NULL COMMENT '指标值，单位随指标：元、元/MWh、%',
  `source_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '数据来源，字典 `ptds_data_source`：本方计算为 CALC，外部主体为 CRAWLER 或 MANUAL',
  `sync_batch_no` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '同步批次号',
  `sync_time` datetime NULL DEFAULT NULL COMMENT '入库时间',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`data_id`) USING BTREE,
  INDEX `idx_ptds_settlement_bench_data_key`(`market_code` ASC, `stat_month` ASC, `metric_code` ASC) USING BTREE,
  INDEX `idx_ptds_settlement_bench_data_member`(`member_name` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '对标指标数据' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_settlement_bill
-- ----------------------------
DROP TABLE IF EXISTS `ptds_settlement_bill`;
CREATE TABLE `ptds_settlement_bill`  (
  `bill_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场编码，关联 `ptds_config_market`',
  `trade_unit_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '文件归属的交易单元（场站）名称，交易中心原文',
  `trade_unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '对应的交易单元编码，关联 `ptds_config_trade_unit`；匹配不上为空',
  `bill_type` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '单据类型，字典 `ptds_settlement_bill_type`',
  `side_type` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '侧别，字典 `ptds_settlement_side`',
  `settle_period` char(6) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '结算期 yyyyMM',
  `settle_date` date NULL DEFAULT NULL COMMENT '结算日期，日清分精确到日；月度单据为空',
  `file_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '源文件名，交易中心原始文件名',
  `file_path` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '文件存储相对路径（`cgn-ptds.profile` 目录下）',
  `recognize_status` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'NONE' COMMENT '识别状态，字典 `ptds_settlement_recognize_status`',
  `recognize_time` datetime NULL DEFAULT NULL COMMENT '最近一次识别确认时间',
  `sync_batch_no` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '爬虫同步批次号，关联 `ptds_common_sync_log.batch_no`；入库时间取审计字段 `create_time`',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`bill_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_settlement_bill_file`(`market_code` ASC, `trade_unit_name` ASC, `file_name` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_settlement_bill_key`(`market_code` ASC, `trade_unit_code` ASC, `settle_period` ASC, `bill_type` ASC) USING BTREE,
  INDEX `idx_ptds_settlement_bill_unit`(`trade_unit_code` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '结算单主表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_settlement_bill_detail
-- ----------------------------
DROP TABLE IF EXISTS `ptds_settlement_bill_detail`;
CREATE TABLE `ptds_settlement_bill_detail`  (
  `detail_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `bill_id` bigint NULL DEFAULT NULL COMMENT '结算单 ID，关联事件27 的 `ptds_settlement_bill.bill_id`；本地导入的文件为空',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场编码，关联 `ptds_config_market`',
  `trade_unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易单元编码，关联 `ptds_config_trade_unit`',
  `settle_period` char(6) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '结算月份，`yyyyMM`',
  `bill_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'MONTH' COMMENT '结算单类型，字典 `ptds_settlement_bill_type`（本页只有月结算 MONTH、月调整 ADJUST）',
  `subject_code` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '结算科目编码，关联 `ptds_config_settle_subject.subject_code`',
  `subject_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '结算科目名称',
  `settle_qty` decimal(15, 3) NULL DEFAULT NULL COMMENT '结算电量，MWh，可为负',
  `settle_price` decimal(12, 2) NULL DEFAULT NULL COMMENT '结算电价，元/MWh',
  `settle_fee` decimal(18, 2) NULL DEFAULT NULL COMMENT '结算电费，元，可为负',
  `data_source_no` int NULL DEFAULT NULL COMMENT '选定的数据源序号',
  `source_file` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '识别凭证文件相对路径',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`detail_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_settlement_bill_detail`(`trade_unit_code` ASC, `settle_period` ASC, `bill_type` ASC, `subject_code` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_settlement_bill_detail_market`(`market_code` ASC, `settle_period` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '结算单明细' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_settlement_bill_fee
-- ----------------------------
DROP TABLE IF EXISTS `ptds_settlement_bill_fee`;
CREATE TABLE `ptds_settlement_bill_fee`  (
  `fee_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `bill_id` bigint NULL DEFAULT NULL COMMENT '结算单 ID，关联事件27 的 `ptds_settlement_bill.bill_id`；本地导入的文件为空',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场编码，关联 `ptds_config_market`',
  `trade_unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易单元编码，关联 `ptds_config_trade_unit`',
  `settle_period` char(6) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '结算月份，`yyyyMM`',
  `bill_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'MONTH' COMMENT '结算单类型，字典 `ptds_settlement_bill_type`（本页只有月结算 MONTH、月调整 ADJUST）',
  `subject_code` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '其他费用科目编码，关联 `ptds_config_settle_subject.subject_code`',
  `subject_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '其他费用科目名称，如华北调峰辅助服务费用',
  `fee_amount` decimal(18, 2) NOT NULL COMMENT '其他费用金额，元，可为负',
  `data_source_no` int NULL DEFAULT NULL COMMENT '选定的数据源序号',
  `source_file` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '识别凭证文件相对路径',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`fee_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_settlement_bill_fee`(`trade_unit_code` ASC, `settle_period` ASC, `bill_type` ASC, `subject_code` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_settlement_bill_fee_market`(`market_code` ASC, `settle_period` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '结算单其他费用' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_settlement_bill_recognize_log
-- ----------------------------
DROP TABLE IF EXISTS `ptds_settlement_bill_recognize_log`;
CREATE TABLE `ptds_settlement_bill_recognize_log`  (
  `log_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `bill_id` bigint NOT NULL COMMENT '结算单 ID，关联 `ptds_settlement_bill.bill_id`',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易市场编码（冗余，便于按市场查日志）',
  `bill_type` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '单据类型，字典 `ptds_settlement_bill_type`',
  `recognize_mode` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '识别方式，字典 `ptds_settlement_recognize_mode`',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '结果：0 成功、1 失败',
  `subject_count` int NULL DEFAULT 0 COMMENT '识别出的结算科目行数',
  `conflict_count` int NULL DEFAULT 0 COMMENT '冲突科目数（编码一致名称不一致，或名称一致编码不一致）',
  `duration` int NULL DEFAULT NULL COMMENT '耗时，毫秒',
  `error_msg` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '失败原因',
  `start_time` datetime NULL DEFAULT NULL COMMENT '开始时间；结束时间 = 开始时间 + 耗时',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`log_id`) USING BTREE,
  INDEX `idx_ptds_settlement_bill_recognize_log_bill`(`bill_id` ASC) USING BTREE,
  INDEX `idx_ptds_settlement_bill_recognize_log_time`(`start_time` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '结算单识别日志' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_settlement_ml_deal
-- ----------------------------
DROP TABLE IF EXISTS `ptds_settlement_ml_deal`;
CREATE TABLE `ptds_settlement_ml_deal`  (
  `deal_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场编码，关联 `ptds_config_market`',
  `series_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易序列名称（合约名称），与申报明细按名称关联',
  `trade_type` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易品种，字典 `ptds_trade_type`；同步时按序列名称关键词归类',
  `trade_date` date NOT NULL COMMENT '交易日期（合约执行日）',
  `point_no` tinyint NOT NULL DEFAULT 0 COMMENT '时点号 1–96，取时段末点；不分时点的记录填 0',
  `seller_member_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '售方市场成员名称，交易中心原文',
  `buyer_member_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '购方市场成员名称，交易中心原文',
  `deal_qty` decimal(15, 3) NOT NULL DEFAULT 0.000 COMMENT '成交电量（售方电量），MWh',
  `deal_price` decimal(12, 2) NULL DEFAULT NULL COMMENT '成交电价（售方电价），元/MWh',
  `seller_unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '售方命中的本方交易单元编码，关联 `ptds_config_trade_unit`；不是本方为空',
  `buyer_unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '购方命中的本方交易单元编码；不是本方为空',
  `source_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'CRAWLER' COMMENT '数据来源，字典 `ptds_data_source`',
  `sync_batch_no` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '同步批次号，关联 `ptds_common_sync_log.batch_no`；入库时间取审计字段 `create_time`',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`deal_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_settlement_ml_deal_key`(`market_code` ASC, `series_name` ASC, `seller_member_name` ASC, `buyer_member_name` ASC, `trade_date` ASC, `point_no` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_settlement_ml_deal_seller`(`seller_unit_code` ASC, `trade_date` ASC) USING BTREE,
  INDEX `idx_ptds_settlement_ml_deal_buyer`(`buyer_unit_code` ASC, `trade_date` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '中长期成交明细' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ptds_settlement_ml_declare
-- ----------------------------
DROP TABLE IF EXISTS `ptds_settlement_ml_declare`;
CREATE TABLE `ptds_settlement_ml_declare`  (
  `declare_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `market_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易市场编码，关联 `ptds_config_market`',
  `trade_unit_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '申报的交易单元名称，交易中心原文',
  `trade_unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '对应的本方交易单元编码，关联 `ptds_config_trade_unit`；匹配不上为空',
  `series_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易序列名称（合约名称）',
  `trade_type` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易品种，字典 `ptds_trade_type`',
  `trade_date` date NOT NULL COMMENT '交易日期',
  `point_no` tinyint NOT NULL DEFAULT 0 COMMENT '时点号 1–96；不分时点的记录填 0',
  `declare_qty` decimal(15, 3) NOT NULL DEFAULT 0.000 COMMENT '申报电量，MWh',
  `declare_price` decimal(12, 2) NULL DEFAULT NULL COMMENT '申报电价，元/MWh',
  `source_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'CRAWLER' COMMENT '数据来源，字典 `ptds_data_source`',
  `sync_batch_no` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '同步批次号，关联 `ptds_common_sync_log.batch_no`；入库时间取审计字段 `create_time`',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`declare_id`) USING BTREE,
  UNIQUE INDEX `uk_ptds_settlement_ml_declare_key`(`market_code` ASC, `trade_unit_name` ASC, `series_name` ASC, `trade_date` ASC, `point_no` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_ptds_settlement_ml_declare_unit`(`trade_unit_code` ASC, `trade_date` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '中长期申报明细' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for qrtz_blob_triggers
-- ----------------------------
DROP TABLE IF EXISTS `qrtz_blob_triggers`;
CREATE TABLE `qrtz_blob_triggers`  (
  `sched_name` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '调度名称',
  `trigger_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'qrtz_triggers表trigger_name的外键',
  `trigger_group` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'qrtz_triggers表trigger_group的外键',
  `blob_data` blob NULL COMMENT '存放持久化Trigger对象',
  PRIMARY KEY (`sched_name`, `trigger_name`, `trigger_group`) USING BTREE,
  CONSTRAINT `qrtz_blob_triggers_ibfk_1` FOREIGN KEY (`sched_name`, `trigger_name`, `trigger_group`) REFERENCES `qrtz_triggers` (`sched_name`, `trigger_name`, `trigger_group`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = 'Blob类型的触发器表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for qrtz_calendars
-- ----------------------------
DROP TABLE IF EXISTS `qrtz_calendars`;
CREATE TABLE `qrtz_calendars`  (
  `sched_name` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '调度名称',
  `calendar_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '日历名称',
  `calendar` blob NOT NULL COMMENT '存放持久化calendar对象',
  PRIMARY KEY (`sched_name`, `calendar_name`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '日历信息表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for qrtz_cron_triggers
-- ----------------------------
DROP TABLE IF EXISTS `qrtz_cron_triggers`;
CREATE TABLE `qrtz_cron_triggers`  (
  `sched_name` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '调度名称',
  `trigger_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'qrtz_triggers表trigger_name的外键',
  `trigger_group` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'qrtz_triggers表trigger_group的外键',
  `cron_expression` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'cron表达式',
  `time_zone_id` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '时区',
  PRIMARY KEY (`sched_name`, `trigger_name`, `trigger_group`) USING BTREE,
  CONSTRAINT `qrtz_cron_triggers_ibfk_1` FOREIGN KEY (`sched_name`, `trigger_name`, `trigger_group`) REFERENCES `qrtz_triggers` (`sched_name`, `trigger_name`, `trigger_group`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = 'Cron类型的触发器表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for qrtz_fired_triggers
-- ----------------------------
DROP TABLE IF EXISTS `qrtz_fired_triggers`;
CREATE TABLE `qrtz_fired_triggers`  (
  `sched_name` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '调度名称',
  `entry_id` varchar(95) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '调度器实例id',
  `trigger_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'qrtz_triggers表trigger_name的外键',
  `trigger_group` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'qrtz_triggers表trigger_group的外键',
  `instance_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '调度器实例名',
  `fired_time` bigint NOT NULL COMMENT '触发的时间',
  `sched_time` bigint NOT NULL COMMENT '定时器制定的时间',
  `priority` int NOT NULL COMMENT '优先级',
  `state` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '状态',
  `job_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '任务名称',
  `job_group` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '任务组名',
  `is_nonconcurrent` varchar(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '是否并发',
  `requests_recovery` varchar(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '是否接受恢复执行',
  PRIMARY KEY (`sched_name`, `entry_id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '已触发的触发器表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for qrtz_job_details
-- ----------------------------
DROP TABLE IF EXISTS `qrtz_job_details`;
CREATE TABLE `qrtz_job_details`  (
  `sched_name` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '调度名称',
  `job_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '任务名称',
  `job_group` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '任务组名',
  `description` varchar(250) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '相关介绍',
  `job_class_name` varchar(250) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '执行任务类名称',
  `is_durable` varchar(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '是否持久化',
  `is_nonconcurrent` varchar(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '是否并发',
  `is_update_data` varchar(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '是否更新数据',
  `requests_recovery` varchar(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '是否接受恢复执行',
  `job_data` blob NULL COMMENT '存放持久化job对象',
  PRIMARY KEY (`sched_name`, `job_name`, `job_group`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '任务详细信息表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for qrtz_locks
-- ----------------------------
DROP TABLE IF EXISTS `qrtz_locks`;
CREATE TABLE `qrtz_locks`  (
  `sched_name` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '调度名称',
  `lock_name` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '悲观锁名称',
  PRIMARY KEY (`sched_name`, `lock_name`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '存储的悲观锁信息表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for qrtz_paused_trigger_grps
-- ----------------------------
DROP TABLE IF EXISTS `qrtz_paused_trigger_grps`;
CREATE TABLE `qrtz_paused_trigger_grps`  (
  `sched_name` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '调度名称',
  `trigger_group` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'qrtz_triggers表trigger_group的外键',
  PRIMARY KEY (`sched_name`, `trigger_group`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '暂停的触发器表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for qrtz_scheduler_state
-- ----------------------------
DROP TABLE IF EXISTS `qrtz_scheduler_state`;
CREATE TABLE `qrtz_scheduler_state`  (
  `sched_name` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '调度名称',
  `instance_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '实例名称',
  `last_checkin_time` bigint NOT NULL COMMENT '上次检查时间',
  `checkin_interval` bigint NOT NULL COMMENT '检查间隔时间',
  PRIMARY KEY (`sched_name`, `instance_name`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '调度器状态表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for qrtz_simple_triggers
-- ----------------------------
DROP TABLE IF EXISTS `qrtz_simple_triggers`;
CREATE TABLE `qrtz_simple_triggers`  (
  `sched_name` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '调度名称',
  `trigger_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'qrtz_triggers表trigger_name的外键',
  `trigger_group` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'qrtz_triggers表trigger_group的外键',
  `repeat_count` bigint NOT NULL COMMENT '重复的次数统计',
  `repeat_interval` bigint NOT NULL COMMENT '重复的间隔时间',
  `times_triggered` bigint NOT NULL COMMENT '已经触发的次数',
  PRIMARY KEY (`sched_name`, `trigger_name`, `trigger_group`) USING BTREE,
  CONSTRAINT `qrtz_simple_triggers_ibfk_1` FOREIGN KEY (`sched_name`, `trigger_name`, `trigger_group`) REFERENCES `qrtz_triggers` (`sched_name`, `trigger_name`, `trigger_group`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '简单触发器的信息表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for qrtz_simprop_triggers
-- ----------------------------
DROP TABLE IF EXISTS `qrtz_simprop_triggers`;
CREATE TABLE `qrtz_simprop_triggers`  (
  `sched_name` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '调度名称',
  `trigger_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'qrtz_triggers表trigger_name的外键',
  `trigger_group` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'qrtz_triggers表trigger_group的外键',
  `str_prop_1` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT 'String类型的trigger的第一个参数',
  `str_prop_2` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT 'String类型的trigger的第二个参数',
  `str_prop_3` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT 'String类型的trigger的第三个参数',
  `int_prop_1` int NULL DEFAULT NULL COMMENT 'int类型的trigger的第一个参数',
  `int_prop_2` int NULL DEFAULT NULL COMMENT 'int类型的trigger的第二个参数',
  `long_prop_1` bigint NULL DEFAULT NULL COMMENT 'long类型的trigger的第一个参数',
  `long_prop_2` bigint NULL DEFAULT NULL COMMENT 'long类型的trigger的第二个参数',
  `dec_prop_1` decimal(13, 4) NULL DEFAULT NULL COMMENT 'decimal类型的trigger的第一个参数',
  `dec_prop_2` decimal(13, 4) NULL DEFAULT NULL COMMENT 'decimal类型的trigger的第二个参数',
  `bool_prop_1` varchar(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT 'Boolean类型的trigger的第一个参数',
  `bool_prop_2` varchar(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT 'Boolean类型的trigger的第二个参数',
  PRIMARY KEY (`sched_name`, `trigger_name`, `trigger_group`) USING BTREE,
  CONSTRAINT `qrtz_simprop_triggers_ibfk_1` FOREIGN KEY (`sched_name`, `trigger_name`, `trigger_group`) REFERENCES `qrtz_triggers` (`sched_name`, `trigger_name`, `trigger_group`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '同步机制的行锁表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for qrtz_triggers
-- ----------------------------
DROP TABLE IF EXISTS `qrtz_triggers`;
CREATE TABLE `qrtz_triggers`  (
  `sched_name` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '调度名称',
  `trigger_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '触发器的名字',
  `trigger_group` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '触发器所属组的名字',
  `job_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'qrtz_job_details表job_name的外键',
  `job_group` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'qrtz_job_details表job_group的外键',
  `description` varchar(250) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '相关介绍',
  `next_fire_time` bigint NULL DEFAULT NULL COMMENT '上一次触发时间（毫秒）',
  `prev_fire_time` bigint NULL DEFAULT NULL COMMENT '下一次触发时间（默认为-1表示不触发）',
  `priority` int NULL DEFAULT NULL COMMENT '优先级',
  `trigger_state` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '触发器状态',
  `trigger_type` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '触发器的类型',
  `start_time` bigint NOT NULL COMMENT '开始时间',
  `end_time` bigint NULL DEFAULT NULL COMMENT '结束时间',
  `calendar_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日程表名称',
  `misfire_instr` smallint NULL DEFAULT NULL COMMENT '补偿执行的策略',
  `job_data` blob NULL COMMENT '存放持久化job对象',
  PRIMARY KEY (`sched_name`, `trigger_name`, `trigger_group`) USING BTREE,
  INDEX `sched_name`(`sched_name` ASC, `job_name` ASC, `job_group` ASC) USING BTREE,
  CONSTRAINT `qrtz_triggers_ibfk_1` FOREIGN KEY (`sched_name`, `job_name`, `job_group`) REFERENCES `qrtz_job_details` (`sched_name`, `job_name`, `job_group`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '触发器详细信息表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for sys_config
-- ----------------------------
DROP TABLE IF EXISTS `sys_config`;
CREATE TABLE `sys_config`  (
  `config_id` int NOT NULL AUTO_INCREMENT COMMENT '参数主键',
  `config_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '参数名称',
  `config_key` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '参数键名',
  `config_value` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '参数键值',
  `config_type` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'N' COMMENT '系统内置（Y是 N否）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`config_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 100 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '参数配置表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for sys_dept
-- ----------------------------
DROP TABLE IF EXISTS `sys_dept`;
CREATE TABLE `sys_dept`  (
  `dept_id` bigint NOT NULL AUTO_INCREMENT COMMENT '部门id',
  `parent_id` bigint NULL DEFAULT 0 COMMENT '父部门id',
  `ancestors` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '祖级列表',
  `dept_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '部门名称',
  `order_num` int NULL DEFAULT 0 COMMENT '显示顺序',
  `leader` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '负责人',
  `phone` varchar(11) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '联系电话',
  `email` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '邮箱',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '部门状态（0正常 1停用）',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '删除标志（0代表存在 2代表删除）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`dept_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 201 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '部门表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for sys_dict_data
-- ----------------------------
DROP TABLE IF EXISTS `sys_dict_data`;
CREATE TABLE `sys_dict_data`  (
  `dict_code` bigint NOT NULL AUTO_INCREMENT COMMENT '字典编码',
  `dict_sort` int NULL DEFAULT 0 COMMENT '字典排序',
  `dict_label` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '字典标签',
  `dict_value` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '字典键值',
  `dict_type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '字典类型',
  `css_class` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '样式属性（其他样式扩展）',
  `list_class` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '表格回显样式',
  `is_default` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'N' COMMENT '是否默认（Y是 N否）',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '状态（0正常 1停用）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`dict_code`) USING BTREE,
  UNIQUE INDEX `uk_dict_type_value`(`dict_type` ASC, `dict_value` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 303 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '字典数据表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for sys_dict_type
-- ----------------------------
DROP TABLE IF EXISTS `sys_dict_type`;
CREATE TABLE `sys_dict_type`  (
  `dict_id` bigint NOT NULL AUTO_INCREMENT COMMENT '字典主键',
  `dict_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '字典名称',
  `dict_type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '字典类型',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '状态（0正常 1停用）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`dict_id`) USING BTREE,
  UNIQUE INDEX `dict_type`(`dict_type` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 100 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '字典类型表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for sys_job
-- ----------------------------
DROP TABLE IF EXISTS `sys_job`;
CREATE TABLE `sys_job`  (
  `job_id` bigint NOT NULL AUTO_INCREMENT COMMENT '任务ID',
  `job_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '' COMMENT '任务名称',
  `job_group` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'DEFAULT' COMMENT '任务组名',
  `invoke_target` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '调用目标字符串',
  `cron_expression` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT 'cron执行表达式',
  `misfire_policy` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '3' COMMENT '计划执行错误策略（1立即执行 2执行一次 3放弃执行）',
  `concurrent` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '是否并发执行（0允许 1禁止）',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '状态（0正常 1暂停）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '备注信息',
  PRIMARY KEY (`job_id`, `job_name`, `job_group`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 100 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '定时任务调度表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for sys_job_log
-- ----------------------------
DROP TABLE IF EXISTS `sys_job_log`;
CREATE TABLE `sys_job_log`  (
  `job_log_id` bigint NOT NULL AUTO_INCREMENT COMMENT '任务日志ID',
  `job_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '任务名称',
  `job_group` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '任务组名',
  `invoke_target` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '调用目标字符串',
  `job_message` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日志信息',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '执行状态（0正常 1失败）',
  `exception_info` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '异常信息',
  `start_time` datetime NULL DEFAULT NULL COMMENT '执行开始时间',
  `end_time` datetime NULL DEFAULT NULL COMMENT '执行结束时间',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  PRIMARY KEY (`job_log_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '定时任务调度日志表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for sys_logininfor
-- ----------------------------
DROP TABLE IF EXISTS `sys_logininfor`;
CREATE TABLE `sys_logininfor`  (
  `info_id` bigint NOT NULL AUTO_INCREMENT COMMENT '访问ID',
  `user_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '用户账号',
  `ipaddr` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '登录IP地址',
  `login_location` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '登录地点',
  `browser` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '浏览器类型',
  `os` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '操作系统',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '登录状态（0成功 1失败）',
  `msg` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '提示消息',
  `login_time` datetime NULL DEFAULT NULL COMMENT '访问时间',
  PRIMARY KEY (`info_id`) USING BTREE,
  INDEX `idx_sys_logininfor_s`(`status` ASC) USING BTREE,
  INDEX `idx_sys_logininfor_lt`(`login_time` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 235 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '系统访问记录' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for sys_menu
-- ----------------------------
DROP TABLE IF EXISTS `sys_menu`;
CREATE TABLE `sys_menu`  (
  `menu_id` bigint NOT NULL AUTO_INCREMENT COMMENT '菜单ID',
  `menu_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '菜单名称',
  `parent_id` bigint NULL DEFAULT 0 COMMENT '父菜单ID',
  `order_num` int NULL DEFAULT 0 COMMENT '显示顺序',
  `path` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '路由地址',
  `component` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '组件路径',
  `query` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '路由参数',
  `route_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '路由名称',
  `is_frame` int NULL DEFAULT 1 COMMENT '是否为外链（0是 1否）',
  `is_cache` int NULL DEFAULT 0 COMMENT '是否缓存（0缓存 1不缓存）',
  `menu_type` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '菜单类型（M目录 C菜单 F按钮）',
  `visible` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '菜单状态（0显示 1隐藏）',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '菜单状态（0正常 1停用）',
  `perms` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '权限标识',
  `icon` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '#' COMMENT '菜单图标',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '备注',
  PRIMARY KEY (`menu_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 4000 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '菜单权限表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for sys_notice
-- ----------------------------
DROP TABLE IF EXISTS `sys_notice`;
CREATE TABLE `sys_notice`  (
  `notice_id` int NOT NULL AUTO_INCREMENT COMMENT '公告ID',
  `notice_title` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '公告标题',
  `notice_type` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '公告类型（1通知 2公告）',
  `notice_content` longblob NULL COMMENT '公告内容',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '公告状态（0正常 1关闭）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`notice_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 10 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '通知公告表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for sys_notice_read
-- ----------------------------
DROP TABLE IF EXISTS `sys_notice_read`;
CREATE TABLE `sys_notice_read`  (
  `read_id` bigint NOT NULL AUTO_INCREMENT COMMENT '已读主键',
  `notice_id` int NOT NULL COMMENT '公告id',
  `user_id` bigint NOT NULL COMMENT '用户id',
  `read_time` datetime NOT NULL COMMENT '阅读时间',
  PRIMARY KEY (`read_id`) USING BTREE,
  UNIQUE INDEX `uk_user_notice`(`user_id` ASC, `notice_id` ASC) USING BTREE COMMENT '同一用户同一公告只记录一次'
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '公告已读记录表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for sys_oper_log
-- ----------------------------
DROP TABLE IF EXISTS `sys_oper_log`;
CREATE TABLE `sys_oper_log`  (
  `oper_id` bigint NOT NULL AUTO_INCREMENT COMMENT '日志主键',
  `title` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '模块标题',
  `business_type` int NULL DEFAULT 0 COMMENT '业务类型（0其它 1新增 2修改 3删除）',
  `method` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '方法名称',
  `request_method` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '请求方式',
  `operator_type` int NULL DEFAULT 0 COMMENT '操作类别（0其它 1后台用户 2手机端用户）',
  `oper_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '操作人员',
  `dept_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '部门名称',
  `oper_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '请求URL',
  `oper_ip` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '主机地址',
  `oper_location` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '操作地点',
  `oper_param` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '请求参数',
  `json_result` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '返回参数',
  `status` int NULL DEFAULT 0 COMMENT '操作状态（0正常 1异常）',
  `error_msg` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '错误消息',
  `oper_time` datetime NULL DEFAULT NULL COMMENT '操作时间',
  `cost_time` bigint NULL DEFAULT 0 COMMENT '消耗时间',
  PRIMARY KEY (`oper_id`) USING BTREE,
  INDEX `idx_sys_oper_log_bt`(`business_type` ASC) USING BTREE,
  INDEX `idx_sys_oper_log_s`(`status` ASC) USING BTREE,
  INDEX `idx_sys_oper_log_ot`(`oper_time` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 760 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '操作日志记录' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for sys_post
-- ----------------------------
DROP TABLE IF EXISTS `sys_post`;
CREATE TABLE `sys_post`  (
  `post_id` bigint NOT NULL AUTO_INCREMENT COMMENT '岗位ID',
  `post_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '岗位编码',
  `post_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '岗位名称',
  `post_sort` int NOT NULL COMMENT '显示顺序',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '状态（0正常 1停用）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`post_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '岗位信息表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for sys_role
-- ----------------------------
DROP TABLE IF EXISTS `sys_role`;
CREATE TABLE `sys_role`  (
  `role_id` bigint NOT NULL AUTO_INCREMENT COMMENT '角色ID',
  `role_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '角色名称',
  `role_key` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '角色权限字符串',
  `role_type` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1' COMMENT '权限类型，字典 ptds_role_type',
  `role_sort` int NOT NULL COMMENT '显示顺序',
  `data_scope` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '数据范围（1：全部数据权限 2：自定数据权限 3：本部门数据权限 4：本部门及以下数据权限 5：仅本人数据权限）',
  `menu_check_strictly` tinyint(1) NULL DEFAULT 1 COMMENT '菜单树选择项是否关联显示',
  `dept_check_strictly` tinyint(1) NULL DEFAULT 1 COMMENT '部门树选择项是否关联显示',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '角色状态（0正常 1停用）',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '删除标志（0代表存在 2代表删除）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`role_id`) USING BTREE,
  UNIQUE INDEX `uk_sys_role_key`(`role_key` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 102 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '角色信息表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for sys_role_dept
-- ----------------------------
DROP TABLE IF EXISTS `sys_role_dept`;
CREATE TABLE `sys_role_dept`  (
  `role_id` bigint NOT NULL COMMENT '角色ID',
  `dept_id` bigint NOT NULL COMMENT '部门ID',
  PRIMARY KEY (`role_id`, `dept_id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '角色和部门关联表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for sys_role_menu
-- ----------------------------
DROP TABLE IF EXISTS `sys_role_menu`;
CREATE TABLE `sys_role_menu`  (
  `role_id` bigint NOT NULL COMMENT '角色ID',
  `menu_id` bigint NOT NULL COMMENT '菜单ID',
  PRIMARY KEY (`role_id`, `menu_id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '角色和菜单关联表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for sys_role_trade_unit
-- ----------------------------
DROP TABLE IF EXISTS `sys_role_trade_unit`;
CREATE TABLE `sys_role_trade_unit`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `role_id` bigint NOT NULL COMMENT '角色 ID，关联 `sys_role.role_id`',
  `trade_unit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易单元编码，关联 `ptds_config_trade_unit.trade_unit_code`',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '删除标志：0 存在、2 已删除',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  `active_key` tinyint GENERATED ALWAYS AS (if((`del_flag` = _utf8mb4'0'),1,NULL)) VIRTUAL COMMENT '唯一索引用的生成列：未删除为 1、已删除为 NULL，唯一索引带上它就只约束未删除的行' NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_sys_role_trade_unit`(`role_id` ASC, `trade_unit_code` ASC, `active_key` ASC) USING BTREE,
  INDEX `idx_sys_role_trade_unit_role_id`(`role_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '角色数据权限（交易单元）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for sys_user
-- ----------------------------
DROP TABLE IF EXISTS `sys_user`;
CREATE TABLE `sys_user`  (
  `user_id` bigint NOT NULL AUTO_INCREMENT COMMENT '用户ID',
  `dept_id` bigint NULL DEFAULT NULL COMMENT '部门ID',
  `user_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '用户账号',
  `nick_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '用户昵称',
  `user_type` varchar(2) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '00' COMMENT '用户类型（00系统用户）',
  `email` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '用户邮箱',
  `phonenumber` varchar(11) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '手机号码',
  `sex` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '用户性别（0男 1女 2未知）',
  `avatar` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '头像地址',
  `password` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '密码',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '账号状态（0正常 1停用）',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '删除标志（0代表存在 2代表删除）',
  `login_ip` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '最后登录IP',
  `login_date` datetime NULL DEFAULT NULL COMMENT '最后登录时间',
  `pwd_update_date` datetime NULL DEFAULT NULL COMMENT '密码最后更新时间',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `delete_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '删除人',
  `delete_time` datetime NULL DEFAULT NULL COMMENT '删除时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`user_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 107 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '用户信息表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for sys_user_post
-- ----------------------------
DROP TABLE IF EXISTS `sys_user_post`;
CREATE TABLE `sys_user_post`  (
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `post_id` bigint NOT NULL COMMENT '岗位ID',
  PRIMARY KEY (`user_id`, `post_id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '用户与岗位关联表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for sys_user_role
-- ----------------------------
DROP TABLE IF EXISTS `sys_user_role`;
CREATE TABLE `sys_user_role`  (
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `role_id` bigint NOT NULL COMMENT '角色ID',
  PRIMARY KEY (`user_id`, `role_id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '用户和角色关联表' ROW_FORMAT = DYNAMIC;

SET FOREIGN_KEY_CHECKS = 1;
