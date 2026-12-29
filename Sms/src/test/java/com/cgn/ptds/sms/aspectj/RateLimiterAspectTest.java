package com.cgn.ptds.sms.aspectj;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyList;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.lenient;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.util.List;
import org.aspectj.lang.JoinPoint;
import org.aspectj.lang.reflect.MethodSignature;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.redis.RedisConnectionFailureException;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.data.redis.core.script.RedisScript;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;
import com.cgn.ptds.sms.annotation.RateLimiter;
import com.cgn.ptds.sms.config.properties.SmsProperties;
import com.cgn.ptds.sms.enums.LimitType;
import com.cgn.ptds.sms.exception.ServiceException;
import jakarta.servlet.http.HttpServletRequest;

/**
 * 限流切面单元测试
 */
@ExtendWith(MockitoExtension.class)
class RateLimiterAspectTest
{
    /** 样例类和它所在的外部类名，用来拼出预期的限流 key */
    private static final String SAMPLE_CLASS = Sample.class.getName();

    @Mock
    private StringRedisTemplate redisTemplate;

    @Mock
    private JoinPoint point;

    @Mock
    private MethodSignature signature;

    @Mock
    private HttpServletRequest request;

    private SmsProperties smsProperties;

    private RateLimiterAspect aspect;

    @BeforeEach
    void setUp() throws Exception
    {
        smsProperties = new SmsProperties();
        aspect = new RateLimiterAspect(redisTemplate, smsProperties);
        lenient().when(point.getSignature()).thenReturn(signature);
        lenient().when(signature.getDeclaringType()).thenReturn(Sample.class);
        lenient().when(request.getRemoteAddr()).thenReturn("10.0.0.8");
        RequestContextHolder.setRequestAttributes(new ServletRequestAttributes(request));
    }

    @AfterEach
    void tearDown()
    {
        RequestContextHolder.resetRequestAttributes();
    }

    /**
     * 按 IP 限流：key 里带上请求方 IP、类名、方法名；次数没超时放行
     */
    @Test
    void countsByCallerIpAndPassesWithinLimit() throws Exception
    {
        useSampleMethod("byIp");
        when(redisTemplate.execute(eq(RateLimiterAspect.RATE_LIMIT_SCRIPT), anyList(), eq("2"), eq("60"))).thenReturn(2L);

        aspect.doBefore(point, rateLimiterOn("byIp"));

        verify(redisTemplate).execute(eq(RateLimiterAspect.RATE_LIMIT_SCRIPT),
                eq(List.of("rate_limit:sample:10.0.0.8-" + SAMPLE_CLASS + "-byIp")), eq("2"), eq("60"));
    }

    /**
     * 次数超过上限时拒绝
     */
    @Test
    void rejectsWhenCountExceedsLimit() throws Exception
    {
        useSampleMethod("byIp");
        when(redisTemplate.execute(anyScript(), anyList(), eq("2"), eq("60"))).thenReturn(3L);

        assertThatThrownBy(() -> aspect.doBefore(point, rateLimiterOn("byIp")))
                .isInstanceOf(ServiceException.class)
                .hasMessage("访问过于频繁，请稍候再试");
    }

    /**
     * 脚本没有返回结果（例如返回类型不对）时也拒绝，宁可少发不可多发
     */
    @Test
    void rejectsWhenScriptReturnsNoResult() throws Exception
    {
        useSampleMethod("byIp");
        when(redisTemplate.execute(anyScript(), anyList(), eq("2"), eq("60"))).thenReturn(null);

        assertThatThrownBy(() -> aspect.doBefore(point, rateLimiterOn("byIp"))).hasMessage("访问过于频繁，请稍候再试");
    }

    /**
     * Redis 不可用时拒绝请求，而不是放行
     */
    @Test
    void failsClosedWhenRedisIsUnavailable() throws Exception
    {
        useSampleMethod("byIp");
        when(redisTemplate.execute(anyScript(), anyList(), eq("2"), eq("60")))
                .thenThrow(new RedisConnectionFailureException("连接不上 Redis"));

        assertThatThrownBy(() -> aspect.doBefore(point, rateLimiterOn("byIp")))
                .isInstanceOf(RuntimeException.class)
                .hasMessage("服务器限流异常，请稍候再试");
    }

    /**
     * 全局限流：key 里不带 IP，所有调用方共用一个计数
     */
    @Test
    void countsAllCallersTogetherForGlobalLimit() throws Exception
    {
        useSampleMethod("globally");
        when(redisTemplate.execute(anyScript(), anyList(), eq("2"), eq("60"))).thenReturn(1L);

        assertThatCode(() -> aspect.doBefore(point, rateLimiterOn("globally"))).doesNotThrowAnyException();

        verify(redisTemplate).execute(anyScript(),
                eq(List.of("rate_limit:sample:" + SAMPLE_CLASS + "-globally")), eq("2"), eq("60"));
    }

    /**
     * 默认不信任代理请求头：带着伪造的 X-Forwarded-For 仍然按连接对端的 IP 计数
     */
    @Test
    void ignoresForwardedForHeaderUnlessProxyHeadersAreTrusted() throws Exception
    {
        useSampleMethod("byIp");
        // 不信任代理请求头时这个请求头根本不会被读取，所以桩声明成宽松的
        lenient().when(request.getHeader("X-Forwarded-For")).thenReturn("1.2.3.4, 10.0.0.1");
        when(redisTemplate.execute(anyScript(), anyList(), eq("2"), eq("60"))).thenReturn(1L);

        aspect.doBefore(point, rateLimiterOn("byIp"));

        verify(redisTemplate).execute(anyScript(),
                eq(List.of("rate_limit:sample:10.0.0.8-" + SAMPLE_CLASS + "-byIp")), eq("2"), eq("60"));
        verify(request, never()).getHeader("X-Forwarded-For");
    }

    /**
     * 配置为信任代理请求头后：取 X-Forwarded-For 里的第一个 IP 作为请求方 IP
     */
    @Test
    void usesFirstForwardedIpWhenProxyHeadersAreTrusted() throws Exception
    {
        useSampleMethod("byIp");
        smsProperties.setTrustProxyHeaders(true);
        when(request.getHeader("X-Forwarded-For")).thenReturn("1.2.3.4, 10.0.0.1");
        when(redisTemplate.execute(anyScript(), anyList(), eq("2"), eq("60"))).thenReturn(1L);

        aspect.doBefore(point, rateLimiterOn("byIp"));

        verify(redisTemplate).execute(anyScript(),
                eq(List.of("rate_limit:sample:1.2.3.4-" + SAMPLE_CLASS + "-byIp")), eq("2"), eq("60"));
    }

    private void useSampleMethod(String methodName) throws Exception
    {
        lenient().when(signature.getMethod()).thenReturn(Sample.class.getMethod(methodName));
    }

    private RateLimiter rateLimiterOn(String methodName) throws Exception
    {
        RateLimiter rateLimiter = Sample.class.getMethod(methodName).getAnnotation(RateLimiter.class);
        assertThat(rateLimiter).isNotNull();
        return rateLimiter;
    }

    /**
     * 限流脚本的匹配器。execute 的参数类型是泛型 RedisScript，直接用 any() 会有原始类型的警告
     */
    private static <T> RedisScript<T> anyScript()
    {
        return any();
    }

    static class Sample
    {
        @RateLimiter(key = "rate_limit:sample:", time = 60, count = 2, limitType = LimitType.IP)
        public void byIp()
        {
        }

        @RateLimiter(key = "rate_limit:sample:", time = 60, count = 2, limitType = LimitType.DEFAULT)
        public void globally()
        {
        }
    }
}
