package com.cgn.ptds.sms.annotation;

import java.lang.annotation.Documented;
import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;
import com.cgn.ptds.sms.constant.CacheConstants;
import com.cgn.ptds.sms.enums.LimitType;

/**
 * 限流注解（改写自若依的 RateLimiter）
 *
 * @author ruoyi
 */
@Target(ElementType.METHOD)
@Retention(RetentionPolicy.RUNTIME)
@Documented
public @interface RateLimiter
{
    /**
     * 限流 key
     */
    public String key() default CacheConstants.RATE_LIMIT_KEY;

    /**
     * 限流时间窗口，单位秒
     */
    public int time() default 60;

    /**
     * 时间窗口内允许的请求次数
     */
    public int count() default 100;

    /**
     * 限流类型
     */
    public LimitType limitType() default LimitType.DEFAULT;
}
