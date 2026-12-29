package com.cgn.ptds.sms.aspectj;

import java.util.Collections;
import org.aspectj.lang.JoinPoint;
import org.aspectj.lang.annotation.Aspect;
import org.aspectj.lang.annotation.Before;
import org.aspectj.lang.reflect.MethodSignature;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.data.redis.core.script.DefaultRedisScript;
import org.springframework.data.redis.core.script.RedisScript;
import org.springframework.stereotype.Component;
import com.cgn.ptds.sms.annotation.RateLimiter;
import com.cgn.ptds.sms.config.properties.SmsProperties;
import com.cgn.ptds.sms.enums.LimitType;
import com.cgn.ptds.sms.exception.ServiceException;
import com.cgn.ptds.sms.util.IpUtils;

/**
 * 限流切面（改写自若依的 RateLimiterAspect）
 *
 * 用 Redis 脚本做固定时间窗口计数：窗口内的第一次请求开始计时，超过允许的次数就拒绝。
 *
 * @author ruoyi
 */
@Aspect
@Component
public class RateLimiterAspect
{
    private static final Logger log = LoggerFactory.getLogger(RateLimiterAspect.class);

    /**
     * 参数依次是 KEYS[1] 计数 key、ARGV[1] 允许的次数、ARGV[2] 窗口秒数；返回窗口内已发生的请求数
     */
    static final String RATE_LIMIT_SCRIPT_TEXT = "local key = KEYS[1]\n"
            + "local count = tonumber(ARGV[1])\n"
            + "local time = tonumber(ARGV[2])\n"
            + "local current = redis.call('get', key);\n"
            + "if current and tonumber(current) > count then\n"
            + "    return tonumber(current);\n"
            + "end\n"
            + "current = redis.call('incr', key)\n"
            + "if tonumber(current) == 1 then\n"
            + "    redis.call('expire', key, time)\n"
            + "end\n"
            + "return tonumber(current);";

    public static final RedisScript<Long> RATE_LIMIT_SCRIPT = new DefaultRedisScript<>(RATE_LIMIT_SCRIPT_TEXT, Long.class);

    private final StringRedisTemplate redisTemplate;

    private final SmsProperties smsProperties;

    public RateLimiterAspect(StringRedisTemplate redisTemplate, SmsProperties smsProperties)
    {
        this.redisTemplate = redisTemplate;
        this.smsProperties = smsProperties;
    }

    @Before("@annotation(rateLimiter)")
    public void doBefore(JoinPoint point, RateLimiter rateLimiter)
    {
        String combineKey = getCombineKey(rateLimiter, point);
        Long number;
        try
        {
            // StringRedisTemplate 只接受字符串参数
            number = redisTemplate.execute(RATE_LIMIT_SCRIPT, Collections.singletonList(combineKey),
                    String.valueOf(rateLimiter.count()), String.valueOf(rateLimiter.time()));
        }
        catch (Exception e)
        {
            log.error("限流计数失败 key={}", combineKey, e);
            throw new RuntimeException("服务器限流异常，请稍候再试");
        }
        if (number == null || number > rateLimiter.count())
        {
            throw new ServiceException("访问过于频繁，请稍候再试");
        }
        log.debug("限流统计 key={} 本次是窗口内第 {} 个请求", combineKey, number);
    }

    /**
     * 拼接限流 key：注解上的 key + 按 IP 限流时的请求方 IP + 类名 + 方法名
     */
    public String getCombineKey(RateLimiter rateLimiter, JoinPoint point)
    {
        StringBuilder key = new StringBuilder(rateLimiter.key());
        if (rateLimiter.limitType() == LimitType.IP)
        {
            key.append(IpUtils.getIpAddr(smsProperties.isTrustProxyHeaders())).append("-");
        }
        MethodSignature signature = (MethodSignature) point.getSignature();
        key.append(signature.getDeclaringType().getName()).append("-").append(signature.getMethod().getName());
        return key.toString();
    }
}
