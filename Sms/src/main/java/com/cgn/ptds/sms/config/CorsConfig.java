package com.cgn.ptds.sms.config;

import java.util.Arrays;
import java.util.List;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Condition;
import org.springframework.context.annotation.ConditionContext;
import org.springframework.context.annotation.Conditional;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.type.AnnotatedTypeMetadata;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;
import com.cgn.ptds.sms.config.properties.SmsProperties;

/**
 * 跨域（CORS）规则
 *
 * 来源列表（环境变量 SMS_CORS_ALLOWED_ORIGINS）配置了才生效：列表内来源的预检请求直接放行、
 * 实际请求的响应会带上 Access-Control-Allow-Origin，浏览器才能读到返回体；列表外来源返回 403。
 * 列表为空时不创建这个 Bean——Spring Security 只要发现这个 Bean 就会接入 CORS 过滤器，
 * 没有它时预检请求才会像以前一样交给鉴权链按未认证处理（HTTP 401）。
 */
@Configuration(proxyBeanMethods = false)
@Conditional(CorsConfig.CorsConfiguredCondition.class)
public class CorsConfig
{
    /** 配置项：允许跨源访问的来源列表 */
    static final String ALLOWED_ORIGINS_PROPERTY = "sms.cors.allowed-origins";

    /** 预检结果的缓存时间（秒）。接口只有 GET 和 POST 且不常变动，缓存久一点可以减少预检请求 */
    private static final long PREFLIGHT_MAX_AGE_SECONDS = 3600;

    @Bean
    public CorsConfigurationSource corsConfigurationSource(SmsProperties smsProperties)
    {
        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        // 环境变量的值按逗号拆成列表，条目可能有首尾空格，先整理再判断
        List<String> origins = smsProperties.getCors().getAllowedOrigins().stream()
                .map(String::trim)
                .filter(origin -> !origin.isEmpty())
                .toList();
        if (!origins.isEmpty())
        {
            CorsConfiguration config = new CorsConfiguration();
            // "*" 表示允许任意来源。本服务无 Cookie、无会话，不涉及带凭据（credentials）的跨源请求
            config.setAllowedOrigins(origins);
            config.setAllowedMethods(List.of("GET", "POST"));
            config.setAllowedHeaders(List.of("*"));
            config.setMaxAge(PREFLIGHT_MAX_AGE_SECONDS);
            source.registerCorsConfiguration("/**", config);
        }
        return source;
    }

    /**
     * 配置项没填（或只有空白条目）时不创建上面的 Bean
     */
    static class CorsConfiguredCondition implements Condition
    {
        @Override
        public boolean matches(ConditionContext context, AnnotatedTypeMetadata metadata)
        {
            String value = context.getEnvironment().getProperty(ALLOWED_ORIGINS_PROPERTY);
            return value != null && Arrays.stream(value.split(",")).anyMatch(origin -> !origin.isBlank());
        }
    }
}
