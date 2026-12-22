-- ----------------------------
-- 清理若依框架自带的示例数据
-- 在 cgn_ptds_20261117.sql、quartz.sql 之后执行一次
-- ----------------------------

-- 1. 左侧菜单「若依官网」（指向外部网站）
delete from sys_menu where menu_id = 4 and menu_name = '若依官网';

-- 2. 示例通知公告
delete from sys_notice where notice_id in (1, 2, 3) and notice_title like '%若依%';

-- 3. 演示账号 ry（若依自带的普通角色测试账号），不需要时执行
delete ur from sys_user_role ur join sys_user u on u.user_id = ur.user_id where u.user_id = 2 and u.user_name = 'ry';
delete from sys_user where user_id = 2 and user_name = 'ry';

-- 4. 管理员昵称（原为「若依」）
update sys_user set nick_name = '管理员' where user_id = 1 and user_name = 'admin' and nick_name = '若依';

-- 5. 演示定时任务（「系统默认（无参/有参/多参）」，调用的是演示类 RyTask）
delete from sys_job where job_id in (1, 2, 3) and invoke_target like 'ryTask.%';
delete from sys_job_log where invoke_target like 'ryTask.%';
