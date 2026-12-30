-- -----------------------------------------------------------------------------
-- 给 ptds_declare_bill 加领取任务用的字段（配套 ptds_capture_tables.sql，抓取服务规划 4.2 节）
-- 只能执行一次：MySQL 8.0 的 ALTER TABLE 不支持「列不存在才加」，第二次执行会报列已存在。
-- 申报单推送时已经生成 task_no，这里加的是「谁在什么时候领走、租约到什么时候」。
-- 回退：
--   ALTER TABLE ptds_declare_bill DROP INDEX idx_ptds_declare_bill_claim,
--     DROP COLUMN claim_by, DROP COLUMN claim_time, DROP COLUMN lease_expire, DROP COLUMN attempt_count;
-- -----------------------------------------------------------------------------
ALTER TABLE ptds_declare_bill
  ADD COLUMN `claim_by` varchar(64) NULL DEFAULT NULL COMMENT '领走这张申报单的抓取服务实例' AFTER `receipt_time`,
  ADD COLUMN `claim_time` datetime NULL DEFAULT NULL COMMENT '最近一次被领走的时间',
  ADD COLUMN `lease_expire` datetime NULL DEFAULT NULL COMMENT '领取租约到期时间；到期仍未回执，可以被重新领走',
  ADD COLUMN `attempt_count` int NOT NULL DEFAULT 0 COMMENT '被领走的次数，用于判断是否放弃',
  ADD INDEX `idx_ptds_declare_bill_claim`(`status` ASC, `exec_status` ASC, `lease_expire` ASC) USING BTREE;
