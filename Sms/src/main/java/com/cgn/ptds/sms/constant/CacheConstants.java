package com.cgn.ptds.sms.constant;

/**
 * 缓存的 key 常量
 */
public class CacheConstants
{
    /**
     * 限流 redis key
     */
    public static final String RATE_LIMIT_KEY = "rate_limit:";

    /**
     * 短信验证码 redis key
     */
    public static final String SMS_CODE_KEY = "sms_codes:";

    /**
     * 短信验证码发送间隔 redis key
     */
    public static final String SMS_CODE_LIMIT_KEY = "sms_code_limits:";

    /**
     * 短信验证码校验错误次数 redis key
     */
    public static final String SMS_CODE_ERR_CNT_KEY = "sms_code_err_cnt:";
}
