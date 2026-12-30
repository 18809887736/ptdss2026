-- -----------------------------------------------------------------------------
-- 同步任务和任务领取的参考 SQL（已逐条在 MySQL 8.0 上实测通过，2026-12-30）
-- 配套文档：抓取服务规划.md 第 5、7 章；建表脚本：ptds_capture_tables.sql
--
-- 这是一份带样例数据的可执行脚本，用来验证思路并给开发当参考。
-- 只能在测试库上跑。前提是测试库里已经导入 cgn_ptds.sql，并执行过 ptds_capture_tables.sql
-- 和 ptds_declare_bill_claim.sql；本脚本往暂存表里写样例数据。
-- 每一段前面的 SELECT 会打印带编号的结果行（a1、a2 …），括号里写了预期值。
-- -----------------------------------------------------------------------------

USE cgn_ptds;
SELECT '--- a. 时序：写入暂存 2 行' AS step;
INSERT INTO ptds_cap_stg_ts_day (batch_no, indicator_code, object_type, object_code, data_date, version_code, version_date, source_type, p001, p002)
VALUES ('C202612300915001', 'LOAD', 'MARKET', 'SX', '2026-12-29', 'RT', '2026-12-29', 'CRAWLER', 24885.53, 27146.05),
       ('C202612300915001', 'LOAD', 'MARKET', 'SX', '2026-12-30', 'D1',  '2026-12-29', 'GRID',   25469.39, 25288.17);
SET @cur = (SELECT cursor_time FROM ptds_common_sync_cursor WHERE table_name = 'ptds_cap_stg_ts_day');
SET @end = NOW(6);
INSERT INTO ptds_common_ts_day (indicator_code, object_type, object_code, data_date, version_code, version_date, source_type, p001, p002, p003, p004, p005, p006, p007, p008, p009, p010, p011, p012, p013, p014, p015, p016, p017, p018, p019, p020, p021, p022, p023, p024, p025, p026, p027, p028, p029, p030, p031, p032, p033, p034, p035, p036, p037, p038, p039, p040, p041, p042, p043, p044, p045, p046, p047, p048, p049, p050, p051, p052, p053, p054, p055, p056, p057, p058, p059, p060, p061, p062, p063, p064, p065, p066, p067, p068, p069, p070, p071, p072, p073, p074, p075, p076, p077, p078, p079, p080, p081, p082, p083, p084, p085, p086, p087, p088, p089, p090, p091, p092, p093, p094, p095, p096, sync_time, create_by, create_time)
SELECT indicator_code, object_type, object_code, data_date, version_code, version_date, source_type, p001, p002, p003, p004, p005, p006, p007, p008, p009, p010, p011, p012, p013, p014, p015, p016, p017, p018, p019, p020, p021, p022, p023, p024, p025, p026, p027, p028, p029, p030, p031, p032, p033, p034, p035, p036, p037, p038, p039, p040, p041, p042, p043, p044, p045, p046, p047, p048, p049, p050, p051, p052, p053, p054, p055, p056, p057, p058, p059, p060, p061, p062, p063, p064, p065, p066, p067, p068, p069, p070, p071, p072, p073, p074, p075, p076, p077, p078, p079, p080, p081, p082, p083, p084, p085, p086, p087, p088, p089, p090, p091, p092, p093, p094, p095, p096, NOW(), 'capture-sync', NOW() FROM ptds_cap_stg_ts_day
WHERE stg_updated_at > @cur AND stg_updated_at <= @end
ON DUPLICATE KEY UPDATE
  sync_time = VALUES(sync_time),
  p001 = VALUES(p001),
  p002 = VALUES(p002),
  p003 = VALUES(p003),
  p004 = VALUES(p004),
  p005 = VALUES(p005),
  p006 = VALUES(p006),
  p007 = VALUES(p007),
  p008 = VALUES(p008),
  p009 = VALUES(p009),
  p010 = VALUES(p010),
  p011 = VALUES(p011),
  p012 = VALUES(p012),
  p013 = VALUES(p013),
  p014 = VALUES(p014),
  p015 = VALUES(p015),
  p016 = VALUES(p016),
  p017 = VALUES(p017),
  p018 = VALUES(p018),
  p019 = VALUES(p019),
  p020 = VALUES(p020),
  p021 = VALUES(p021),
  p022 = VALUES(p022),
  p023 = VALUES(p023),
  p024 = VALUES(p024),
  p025 = VALUES(p025),
  p026 = VALUES(p026),
  p027 = VALUES(p027),
  p028 = VALUES(p028),
  p029 = VALUES(p029),
  p030 = VALUES(p030),
  p031 = VALUES(p031),
  p032 = VALUES(p032),
  p033 = VALUES(p033),
  p034 = VALUES(p034),
  p035 = VALUES(p035),
  p036 = VALUES(p036),
  p037 = VALUES(p037),
  p038 = VALUES(p038),
  p039 = VALUES(p039),
  p040 = VALUES(p040),
  p041 = VALUES(p041),
  p042 = VALUES(p042),
  p043 = VALUES(p043),
  p044 = VALUES(p044),
  p045 = VALUES(p045),
  p046 = VALUES(p046),
  p047 = VALUES(p047),
  p048 = VALUES(p048),
  p049 = VALUES(p049),
  p050 = VALUES(p050),
  p051 = VALUES(p051),
  p052 = VALUES(p052),
  p053 = VALUES(p053),
  p054 = VALUES(p054),
  p055 = VALUES(p055),
  p056 = VALUES(p056),
  p057 = VALUES(p057),
  p058 = VALUES(p058),
  p059 = VALUES(p059),
  p060 = VALUES(p060),
  p061 = VALUES(p061),
  p062 = VALUES(p062),
  p063 = VALUES(p063),
  p064 = VALUES(p064),
  p065 = VALUES(p065),
  p066 = VALUES(p066),
  p067 = VALUES(p067),
  p068 = VALUES(p068),
  p069 = VALUES(p069),
  p070 = VALUES(p070),
  p071 = VALUES(p071),
  p072 = VALUES(p072),
  p073 = VALUES(p073),
  p074 = VALUES(p074),
  p075 = VALUES(p075),
  p076 = VALUES(p076),
  p077 = VALUES(p077),
  p078 = VALUES(p078),
  p079 = VALUES(p079),
  p080 = VALUES(p080),
  p081 = VALUES(p081),
  p082 = VALUES(p082),
  p083 = VALUES(p083),
  p084 = VALUES(p084),
  p085 = VALUES(p085),
  p086 = VALUES(p086),
  p087 = VALUES(p087),
  p088 = VALUES(p088),
  p089 = VALUES(p089),
  p090 = VALUES(p090),
  p091 = VALUES(p091),
  p092 = VALUES(p092),
  p093 = VALUES(p093),
  p094 = VALUES(p094),
  p095 = VALUES(p095),
  p096 = VALUES(p096);
SELECT 'a1 首次同步后' AS step, COUNT(*) AS rows_in_target FROM ptds_common_ts_day WHERE indicator_code = 'LOAD';
SELECT 'a2 水位推进' AS step, COUNT(*) AS updated FROM ptds_common_sync_cursor WHERE table_name = 'ptds_cap_stg_ts_day';
UPDATE ptds_common_sync_cursor SET cursor_time = @end, last_batch_no = 'C202612300915001', last_rows = 2, last_sync_time = NOW() WHERE table_name = 'ptds_cap_stg_ts_day';
-- 第二批：同一业务键的新值会更新暂存行；内容完全相同的行不动，stg_updated_at 不会变，也就不会被再同步一次
INSERT INTO ptds_cap_stg_ts_day (batch_no, indicator_code, object_type, object_code, data_date, version_code, version_date, source_type, p001, p002)
VALUES ('C202612300930001', 'LOAD', 'MARKET', 'SX', '2026-12-29', 'RT', '2026-12-29', 'CRAWLER', 24885.99, 27146.05)
ON DUPLICATE KEY UPDATE p001 = VALUES(p001), p002 = VALUES(p002);
INSERT INTO ptds_cap_stg_ts_day (batch_no, indicator_code, object_type, object_code, data_date, version_code, version_date, source_type, p001, p002)
VALUES ('C202612300930001', 'LOAD', 'MARKET', 'SX', '2026-12-30', 'D1',  '2026-12-29', 'GRID',   25469.39, 25288.17)
ON DUPLICATE KEY UPDATE p001 = VALUES(p001), p002 = VALUES(p002);
SET @cur = (SELECT cursor_time FROM ptds_common_sync_cursor WHERE table_name = 'ptds_cap_stg_ts_day'); SET @end = NOW(6);
SELECT 'a3 第二批里被判定为变化的暂存行（应为 1）' AS step, COUNT(*) AS changed FROM ptds_cap_stg_ts_day WHERE stg_updated_at > @cur AND stg_updated_at <= @end;
INSERT INTO ptds_common_ts_day (indicator_code, object_type, object_code, data_date, version_code, version_date, source_type, p001, p002, p003, p004, p005, p006, p007, p008, p009, p010, p011, p012, p013, p014, p015, p016, p017, p018, p019, p020, p021, p022, p023, p024, p025, p026, p027, p028, p029, p030, p031, p032, p033, p034, p035, p036, p037, p038, p039, p040, p041, p042, p043, p044, p045, p046, p047, p048, p049, p050, p051, p052, p053, p054, p055, p056, p057, p058, p059, p060, p061, p062, p063, p064, p065, p066, p067, p068, p069, p070, p071, p072, p073, p074, p075, p076, p077, p078, p079, p080, p081, p082, p083, p084, p085, p086, p087, p088, p089, p090, p091, p092, p093, p094, p095, p096, sync_time, create_by, create_time)
SELECT indicator_code, object_type, object_code, data_date, version_code, version_date, source_type, p001, p002, p003, p004, p005, p006, p007, p008, p009, p010, p011, p012, p013, p014, p015, p016, p017, p018, p019, p020, p021, p022, p023, p024, p025, p026, p027, p028, p029, p030, p031, p032, p033, p034, p035, p036, p037, p038, p039, p040, p041, p042, p043, p044, p045, p046, p047, p048, p049, p050, p051, p052, p053, p054, p055, p056, p057, p058, p059, p060, p061, p062, p063, p064, p065, p066, p067, p068, p069, p070, p071, p072, p073, p074, p075, p076, p077, p078, p079, p080, p081, p082, p083, p084, p085, p086, p087, p088, p089, p090, p091, p092, p093, p094, p095, p096, NOW(), 'capture-sync', NOW() FROM ptds_cap_stg_ts_day
WHERE stg_updated_at > @cur AND stg_updated_at <= @end
ON DUPLICATE KEY UPDATE
  sync_time = VALUES(sync_time),
  p001 = VALUES(p001),
  p002 = VALUES(p002),
  p003 = VALUES(p003),
  p004 = VALUES(p004),
  p005 = VALUES(p005),
  p006 = VALUES(p006),
  p007 = VALUES(p007),
  p008 = VALUES(p008),
  p009 = VALUES(p009),
  p010 = VALUES(p010),
  p011 = VALUES(p011),
  p012 = VALUES(p012),
  p013 = VALUES(p013),
  p014 = VALUES(p014),
  p015 = VALUES(p015),
  p016 = VALUES(p016),
  p017 = VALUES(p017),
  p018 = VALUES(p018),
  p019 = VALUES(p019),
  p020 = VALUES(p020),
  p021 = VALUES(p021),
  p022 = VALUES(p022),
  p023 = VALUES(p023),
  p024 = VALUES(p024),
  p025 = VALUES(p025),
  p026 = VALUES(p026),
  p027 = VALUES(p027),
  p028 = VALUES(p028),
  p029 = VALUES(p029),
  p030 = VALUES(p030),
  p031 = VALUES(p031),
  p032 = VALUES(p032),
  p033 = VALUES(p033),
  p034 = VALUES(p034),
  p035 = VALUES(p035),
  p036 = VALUES(p036),
  p037 = VALUES(p037),
  p038 = VALUES(p038),
  p039 = VALUES(p039),
  p040 = VALUES(p040),
  p041 = VALUES(p041),
  p042 = VALUES(p042),
  p043 = VALUES(p043),
  p044 = VALUES(p044),
  p045 = VALUES(p045),
  p046 = VALUES(p046),
  p047 = VALUES(p047),
  p048 = VALUES(p048),
  p049 = VALUES(p049),
  p050 = VALUES(p050),
  p051 = VALUES(p051),
  p052 = VALUES(p052),
  p053 = VALUES(p053),
  p054 = VALUES(p054),
  p055 = VALUES(p055),
  p056 = VALUES(p056),
  p057 = VALUES(p057),
  p058 = VALUES(p058),
  p059 = VALUES(p059),
  p060 = VALUES(p060),
  p061 = VALUES(p061),
  p062 = VALUES(p062),
  p063 = VALUES(p063),
  p064 = VALUES(p064),
  p065 = VALUES(p065),
  p066 = VALUES(p066),
  p067 = VALUES(p067),
  p068 = VALUES(p068),
  p069 = VALUES(p069),
  p070 = VALUES(p070),
  p071 = VALUES(p071),
  p072 = VALUES(p072),
  p073 = VALUES(p073),
  p074 = VALUES(p074),
  p075 = VALUES(p075),
  p076 = VALUES(p076),
  p077 = VALUES(p077),
  p078 = VALUES(p078),
  p079 = VALUES(p079),
  p080 = VALUES(p080),
  p081 = VALUES(p081),
  p082 = VALUES(p082),
  p083 = VALUES(p083),
  p084 = VALUES(p084),
  p085 = VALUES(p085),
  p086 = VALUES(p086),
  p087 = VALUES(p087),
  p088 = VALUES(p088),
  p089 = VALUES(p089),
  p090 = VALUES(p090),
  p091 = VALUES(p091),
  p092 = VALUES(p092),
  p093 = VALUES(p093),
  p094 = VALUES(p094),
  p095 = VALUES(p095),
  p096 = VALUES(p096);
SELECT 'a4 再次同步后（应仍为 2 行，实时那行 p001 应为 24885.99）' AS step, COUNT(*) AS n, MAX(CASE WHEN version_code = 'RT' THEN p001 END) AS rt_p001, MIN(CASE WHEN version_code = 'RT' THEN p001 END) AS rt_p001_min FROM ptds_common_ts_day WHERE indicator_code = 'LOAD';
UPDATE ptds_common_sync_cursor SET cursor_time = @end, last_batch_no = 'C202612300930001', last_rows = 1, last_sync_time = NOW() WHERE table_name = 'ptds_cap_stg_ts_day';
INSERT INTO ptds_common_sync_log (source_type, batch_no, table_name, date_start, date_end, row_count, ok_count, fail_count, status, start_time, end_time, create_by, create_time)
VALUES ('CRAWLER', CONCAT(DATE_FORMAT(NOW(), '%Y%m%d%H%i%s'), '01'), 'ptds_common_ts_day', '2026-12-29', '2026-12-30', 1, 1, 0, '0', @end, NOW(), 'capture-sync', NOW());

SELECT '--- b. 公告：按 market_code + source_key 更新' AS step;
INSERT INTO ptds_cap_stg_announcement (batch_no, market_code, title, platform_module, publish_org, publish_time, data_date, source_url, source_key)
VALUES ('C202612301000001', 'SX', '2027年1月月度集中竞价交易公告', '01', '陕西电力交易中心', '2026-12-30 09:00:00', '2026-12-30', 'https://example.invalid/notice/1', 'SX-NOTICE-1');
SET @cur = (SELECT cursor_time FROM ptds_common_sync_cursor WHERE table_name = 'ptds_cap_stg_announcement'); SET @end = NOW(6);
INSERT INTO ptds_market_announcement (market_code, title, platform_module, publish_org, publish_time, data_date, content, attach_url, source_url, source_key, source_type, create_by, create_time)
SELECT market_code, title, platform_module, publish_org, publish_time, data_date, content, attach_url, source_url, source_key, source_type, 'capture-sync', NOW()
FROM ptds_cap_stg_announcement WHERE stg_updated_at > @cur AND stg_updated_at <= @end
ON DUPLICATE KEY UPDATE title = VALUES(title), platform_module = VALUES(platform_module), publish_org = VALUES(publish_org), publish_time = VALUES(publish_time),
  data_date = VALUES(data_date), content = VALUES(content), attach_url = VALUES(attach_url), source_url = VALUES(source_url), update_by = 'capture-sync', update_time = NOW();
UPDATE ptds_cap_stg_announcement SET title = '2027年1月月度集中竞价交易公告（更正）', batch_no = 'C202612301015001' WHERE market_code = 'SX' AND source_key = 'SX-NOTICE-1';
SET @cur = (SELECT cursor_time FROM ptds_common_sync_cursor WHERE table_name = 'ptds_cap_stg_announcement'); SET @end = NOW(6);
INSERT INTO ptds_market_announcement (market_code, title, platform_module, publish_org, publish_time, data_date, content, attach_url, source_url, source_key, source_type, create_by, create_time)
SELECT market_code, title, platform_module, publish_org, publish_time, data_date, content, attach_url, source_url, source_key, source_type, 'capture-sync', NOW()
FROM ptds_cap_stg_announcement WHERE stg_updated_at > @cur AND stg_updated_at <= @end
ON DUPLICATE KEY UPDATE title = VALUES(title), platform_module = VALUES(platform_module), publish_org = VALUES(publish_org), publish_time = VALUES(publish_time),
  data_date = VALUES(data_date), content = VALUES(content), attach_url = VALUES(attach_url), source_url = VALUES(source_url), update_by = 'capture-sync', update_time = NOW();
UPDATE ptds_common_sync_cursor SET cursor_time = @end WHERE table_name = 'ptds_cap_stg_announcement';
SELECT 'b1 公告（应为 1 行、标题已更正）' AS step, COUNT(*) AS n, MAX(title) AS title FROM ptds_market_announcement;

SELECT '--- c. 断面越限：按范围整批覆盖' AS step;
INSERT INTO ptds_cap_stg_section_overlimit (batch_no, market_code, section_name, data_date, point_no, spot_type)
VALUES ('C202612301000002', 'SX', '断面甲', '2026-12-30', 1, 'DA'), ('C202612301000002', 'SX', '断面乙', '2026-12-30', 1, 'DA');
SET @cur = (SELECT cursor_time FROM ptds_common_sync_cursor WHERE table_name = 'ptds_cap_stg_section_overlimit'); SET @end = NOW(6);
DELETE FROM ptds_market_section_overlimit WHERE (market_code, data_date, spot_type) IN
  (SELECT DISTINCT market_code, data_date, spot_type FROM ptds_cap_stg_section_overlimit WHERE stg_updated_at > @cur AND stg_updated_at <= @end);
INSERT INTO ptds_market_section_overlimit (market_code, section_name, data_date, point_no, spot_type, sync_time, create_by, create_time)
SELECT market_code, section_name, data_date, point_no, spot_type, stg_updated_at, 'capture-sync', NOW() FROM ptds_cap_stg_section_overlimit
WHERE (market_code, data_date, spot_type) IN
  (SELECT DISTINCT market_code, data_date, spot_type FROM ptds_cap_stg_section_overlimit WHERE stg_updated_at > @cur AND stg_updated_at <= @end);
UPDATE ptds_common_sync_cursor SET cursor_time = @end WHERE table_name = 'ptds_cap_stg_section_overlimit';
INSERT INTO ptds_cap_stg_section_overlimit (batch_no, market_code, section_name, data_date, point_no, spot_type)
VALUES ('C202612301015002', 'SX', '断面丙', '2026-12-30', 1, 'DA');
SET @cur = (SELECT cursor_time FROM ptds_common_sync_cursor WHERE table_name = 'ptds_cap_stg_section_overlimit'); SET @end = NOW(6);
DELETE FROM ptds_market_section_overlimit WHERE (market_code, data_date, spot_type) IN
  (SELECT DISTINCT market_code, data_date, spot_type FROM ptds_cap_stg_section_overlimit WHERE stg_updated_at > @cur AND stg_updated_at <= @end);
INSERT INTO ptds_market_section_overlimit (market_code, section_name, data_date, point_no, spot_type, sync_time, create_by, create_time)
SELECT market_code, section_name, data_date, point_no, spot_type, stg_updated_at, 'capture-sync', NOW() FROM ptds_cap_stg_section_overlimit
WHERE (market_code, data_date, spot_type) IN
  (SELECT DISTINCT market_code, data_date, spot_type FROM ptds_cap_stg_section_overlimit WHERE stg_updated_at > @cur AND stg_updated_at <= @end);
UPDATE ptds_common_sync_cursor SET cursor_time = @end WHERE table_name = 'ptds_cap_stg_section_overlimit';
SELECT 'c1 断面越限（应为 3 行：甲、乙、丙）' AS step, COUNT(*) AS n, GROUP_CONCAT(section_name ORDER BY section_name) AS names FROM ptds_market_section_overlimit;

SELECT '--- d. 自然键换内部主键：series_code → series_id' AS step;
INSERT INTO ptds_cap_stg_trade_series (batch_no, market_code, series_code, series_name, trade_type, announce_source_key)
VALUES ('C202612301000003', 'SX', 'SX-2027-01-JJ', '2027年1月月度集中竞价交易', 'JJ', 'SX-NOTICE-1');
SET @cur = (SELECT cursor_time FROM ptds_common_sync_cursor WHERE table_name = 'ptds_cap_stg_trade_series'); SET @end = NOW(6);
INSERT INTO ptds_market_trade_series (series_code, series_name, market_code, trade_type, apply_start_time, apply_end_time, trade_start_time, trade_end_time, exec_start_date, exec_end_date, announcement_id, source_type, create_by, create_time)
SELECT st.series_code, st.series_name, st.market_code, st.trade_type, st.apply_start_time, st.apply_end_time, st.trade_start_time, st.trade_end_time, st.exec_start_date, st.exec_end_date, a.announcement_id, st.source_type, 'capture-sync', NOW()
FROM ptds_cap_stg_trade_series st
LEFT JOIN ptds_market_announcement a ON a.market_code = st.market_code AND a.source_key = st.announce_source_key AND a.del_flag = '0'
WHERE st.stg_updated_at > @cur AND st.stg_updated_at <= @end
ON DUPLICATE KEY UPDATE series_name = VALUES(series_name), trade_type = VALUES(trade_type), apply_start_time = VALUES(apply_start_time), apply_end_time = VALUES(apply_end_time),
  trade_start_time = VALUES(trade_start_time), trade_end_time = VALUES(trade_end_time), exec_start_date = VALUES(exec_start_date), exec_end_date = VALUES(exec_end_date), announcement_id = VALUES(announcement_id), update_time = NOW();
UPDATE ptds_common_sync_cursor SET cursor_time = @end WHERE table_name = 'ptds_cap_stg_trade_series';
INSERT INTO ptds_cap_stg_series_price_stat (batch_no, market_code, series_code, trade_type, trade_date, point_no, price_high, price_low, price_weight)
VALUES ('C202612301000004', 'SX', 'SX-2027-01-JJ', 'JJ', '2026-12-30', 1, 412.30, 380.10, 395.55),
       ('C202612301000004', 'SX', 'SX-2027-01-JJ', 'JJ', '2026-12-30', 2, 410.00, 381.20, 393.00);
SET @cur = (SELECT cursor_time FROM ptds_common_sync_cursor WHERE table_name = 'ptds_cap_stg_series_price_stat'); SET @end = NOW(6);
INSERT INTO ptds_market_series_price_stat (series_id, market_code, trade_type, trade_date, point_no, price_high, price_low, price_weight, price_median, trade_qty, source_type, sync_time, create_by, create_time)
SELECT s.series_id, st.market_code, st.trade_type, st.trade_date, st.point_no, st.price_high, st.price_low, st.price_weight, st.price_median, st.trade_qty, st.source_type, NOW(), 'capture-sync', NOW()
FROM ptds_cap_stg_series_price_stat st
JOIN ptds_market_trade_series s ON s.market_code = st.market_code AND s.series_code = st.series_code AND s.del_flag = '0'
WHERE st.stg_updated_at > @cur AND st.stg_updated_at <= @end
ON DUPLICATE KEY UPDATE price_high = VALUES(price_high), price_low = VALUES(price_low), price_weight = VALUES(price_weight), price_median = VALUES(price_median), trade_qty = VALUES(trade_qty);
UPDATE ptds_common_sync_cursor SET cursor_time = @end WHERE table_name = 'ptds_cap_stg_series_price_stat';
SELECT 'd1 序列（announcement_id 应已带上）' AS step, series_id, announcement_id, series_code FROM ptds_market_trade_series;
SELECT 'd2 序列价格（2 行，series_id 应等于上面的 series_id）' AS step, COUNT(*) AS n, MIN(series_id) AS sid FROM ptds_market_series_price_stat;

SELECT '--- e. 领取申报任务（租约）' AS step;
INSERT INTO ptds_declare_bill (bill_no, page_code, trade_category, action_type, market_code, trade_unit_code, declare_date, status, exec_status, task_no, push_by, push_time, create_by, create_time)
VALUES ('SP202612300001', 'spot-declare', 'SPOT', 'DECLARE', 'SX', 'SXXA001', '2026-12-31', 'PUSHED', 'PENDING', 'T202612300001', 'zhangsan', NOW(), 'zhangsan', NOW()),
      ('SP202612300002', 'spot-declare', 'SPOT', 'DECLARE', 'SX', 'SXXA001', '2026-12-31', 'PUSHED', 'PENDING', 'T202612300002', 'zhangsan', NOW(), 'zhangsan', NOW()),
      ('SP202612300003', 'spot-declare', 'SPOT', 'DECLARE', 'SX', 'SXXA002', '2026-12-31', 'PUSHED', 'PENDING', 'T202612300003', 'lisi', NOW(), 'lisi', NOW());
-- 抓取服务为 SXXA001 这个账号领任务：一次一张，领走后租约 10 分钟
SET @lease = 10;
UPDATE ptds_declare_bill b JOIN (
  SELECT bill_id FROM ptds_declare_bill
  WHERE status = 'PUSHED' AND exec_status = 'PENDING' AND del_flag = '0' AND market_code = 'SX' AND trade_unit_code = 'SXXA001'
    AND (lease_expire IS NULL OR lease_expire < NOW())
  ORDER BY push_time LIMIT 1 FOR UPDATE SKIP LOCKED) t ON b.bill_id = t.bill_id
SET b.claim_by = 'rpa-1', b.claim_time = NOW(), b.lease_expire = DATE_ADD(NOW(), INTERVAL @lease MINUTE), b.attempt_count = b.attempt_count + 1;
SELECT 'e1 第一次领取' AS step, bill_no, claim_by, attempt_count, lease_expire > NOW() AS leased FROM ptds_declare_bill WHERE claim_by IS NOT NULL;
UPDATE ptds_declare_bill b JOIN (
  SELECT bill_id FROM ptds_declare_bill
  WHERE status = 'PUSHED' AND exec_status = 'PENDING' AND del_flag = '0' AND market_code = 'SX' AND trade_unit_code = 'SXXA001'
    AND (lease_expire IS NULL OR lease_expire < NOW())
  ORDER BY push_time LIMIT 1 FOR UPDATE SKIP LOCKED) t ON b.bill_id = t.bill_id
SET b.claim_by = 'rpa-1', b.claim_time = NOW(), b.lease_expire = DATE_ADD(NOW(), INTERVAL @lease MINUTE), b.attempt_count = b.attempt_count + 1;
SELECT 'e2 第二次领取（应为 2 张被领走）' AS step, COUNT(*) AS n FROM ptds_declare_bill WHERE claim_by IS NOT NULL;
SELECT 'e3 这个账号还有没有可领的（应为 0）' AS step, COUNT(*) AS n FROM ptds_declare_bill
WHERE status = 'PUSHED' AND exec_status = 'PENDING' AND del_flag = '0' AND market_code = 'SX' AND trade_unit_code = 'SXXA001' AND (lease_expire IS NULL OR lease_expire < NOW());
SELECT 'e4 另一个账号 SXXA002 的任务仍在等待（应为 1）' AS step, COUNT(*) AS n FROM ptds_declare_bill WHERE trade_unit_code = 'SXXA002' AND claim_by IS NULL;
-- 回执：只有「已推送」且租约有效的申报单接受回执
UPDATE ptds_declare_bill SET exec_status = 'SUCCESS', status = 'FINISHED', receipt_msg = '申报成功', receipt_time = NOW(), lease_expire = NULL
WHERE bill_no = 'SP202612300001' AND task_no = 'T202612300001' AND status = 'PUSHED';
SELECT 'e5 第一次回执后（状态应为 FINISHED）' AS step, bill_no, status, exec_status, receipt_time IS NOT NULL AS has_receipt_time FROM ptds_declare_bill WHERE bill_no = 'SP202612300001';
SET @rt = (SELECT receipt_time FROM ptds_declare_bill WHERE bill_no = 'SP202612300001'); SELECT SLEEP(1) INTO @one;
UPDATE ptds_declare_bill SET exec_status = 'SUCCESS', status = 'FINISHED', receipt_msg = '申报成功', receipt_time = NOW(), lease_expire = NULL
WHERE bill_no = 'SP202612300001' AND task_no = 'T202612300001' AND status = 'PUSHED';
SELECT 'e6 重复回执被忽略（回执时间应没变，unchanged 应为 1）' AS step, receipt_time = @rt AS unchanged FROM ptds_declare_bill WHERE bill_no = 'SP202612300001';
-- 租约过期后可以重新领走
UPDATE ptds_declare_bill SET lease_expire = DATE_SUB(NOW(), INTERVAL 1 MINUTE) WHERE bill_no = 'SP202612300002';
UPDATE ptds_declare_bill b JOIN (
  SELECT bill_id FROM ptds_declare_bill
  WHERE status = 'PUSHED' AND exec_status = 'PENDING' AND del_flag = '0' AND market_code = 'SX' AND trade_unit_code = 'SXXA001'
    AND (lease_expire IS NULL OR lease_expire < NOW())
  ORDER BY push_time LIMIT 1 FOR UPDATE SKIP LOCKED) t ON b.bill_id = t.bill_id
SET b.claim_by = 'rpa-1', b.claim_time = NOW(), b.lease_expire = DATE_ADD(NOW(), INTERVAL @lease MINUTE), b.attempt_count = b.attempt_count + 1;
SELECT 'e7 租约过期后重新领取（attempt_count 应为 2）' AS step, bill_no, attempt_count FROM ptds_declare_bill WHERE bill_no = 'SP202612300002';

SELECT '--- f. 生成表级授权语句（只看前 3 条）' AS step;
SELECT CONCAT('GRANT SELECT, INSERT, UPDATE, DELETE ON cgn_ptds.`', TABLE_NAME, '` TO ''cgn_ptds_capture''@''%'';') AS stmt
FROM information_schema.TABLES WHERE TABLE_SCHEMA = 'cgn_ptds' AND TABLE_NAME LIKE 'ptds\_cap\_%' ORDER BY TABLE_NAME LIMIT 3;
SELECT 'f1 ptds_cap_ 表总数' AS step, COUNT(*) AS n FROM information_schema.TABLES WHERE TABLE_SCHEMA = 'cgn_ptds' AND TABLE_NAME LIKE 'ptds\_cap\_%';
