package com.cgn.ptds.sms.config;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.AnnotationConfigApplicationContext;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.env.MapPropertySource;
import org.springframework.http.HttpMethod;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;
import com.cgn.ptds.sms.config.properties.SmsProperties;

/**
 * 跨域（CORS）规则测试：来源列表为空时不注册任何放行规则，配置后只放行列表内的来源
 */
class CorsConfigTest
{
    private final CorsConfig corsConfig = new CorsConfig();

    /**
     * 没有配置允许的来源：不注册任何规则，SecurityConfig 也不会接入 CORS
     */
    @Test
    void noRulesWhenAllowedOriginsNotConfigured()
    {
        UrlBasedCorsConfigurationSource source =
                (UrlBasedCorsConfigurationSource) corsConfig.corsConfigurationSource(new SmsProperties());

        assertThat(source.getCorsConfigurations()).isEmpty();
    }

    /**
     * 配置了来源列表：条目先去掉首尾空格再放行，只放行列表内的来源，方法只放开 GET 和 POST
     */
    @Test
    void onlyListedOriginsAreAllowed()
    {
        SmsProperties properties = new SmsProperties();
        properties.getCors().setAllowedOrigins(List.of(" http://127.0.0.1:8088 ", "https://ptds.example.com", " "));
        UrlBasedCorsConfigurationSource source =
                (UrlBasedCorsConfigurationSource) corsConfig.corsConfigurationSource(properties);

        assertThat(source.getCorsConfigurations()).containsOnlyKeys("/**");
        CorsConfiguration config = source.getCorsConfigurations().get("/**");
        assertThat(config.checkOrigin("http://127.0.0.1:8088")).isEqualTo("http://127.0.0.1:8088");
        assertThat(config.checkOrigin("https://ptds.example.com")).isEqualTo("https://ptds.example.com");
        assertThat(config.checkOrigin("http://other.example.com")).isNull();
        assertThat(config.checkHttpMethod(HttpMethod.POST)).isNotEmpty();
        assertThat(config.checkHttpMethod(HttpMethod.GET)).isNotEmpty();
        assertThat(config.checkHttpMethod(HttpMethod.DELETE)).isNull();
        assertThat(config.checkHeaders(List.of("content-type"))).isNotEmpty();
        assertThat(config.checkHeaders(List.of("X-Unknown-Header"))).isNotEmpty();
    }

    /**
     * 来源填 * ：任意来源都放行。本服务无 Cookie、无会话，不涉及带凭据的跨源请求
     */
    @Test
    void wildcardAllowsEveryOrigin()
    {
        SmsProperties properties = new SmsProperties();
        properties.getCors().setAllowedOrigins(List.of("*"));
        UrlBasedCorsConfigurationSource source =
                (UrlBasedCorsConfigurationSource) corsConfig.corsConfigurationSource(properties);

        assertThat(source.getCorsConfigurations().get("/**").checkOrigin("https://any.example.com")).isEqualTo("*");
    }

    /**
     * Bean 由条件创建：配置了来源才创建（Spring Security 只在 Bean 存在时才接入 CORS 过滤器），
     * 没配置或只有空白条目时不创建，接口保持没有 CORS 时的行为
     */
    @Test
    void beanIsCreatedOnlyWhenAllowedOriginsConfigured()
    {
        assertThat(contextContainsCorsSource(" http://127.0.0.1:8088,http://127.0.0.1:8099 ")).isTrue();
        assertThat(contextContainsCorsSource("  , ")).isFalse();
    }

    private boolean contextContainsCorsSource(String allowedOrigins)
    {
        AnnotationConfigApplicationContext context = new AnnotationConfigApplicationContext();
        context.getEnvironment().getPropertySources().addFirst(
                new MapPropertySource("unit-test", Map.of(CorsConfig.ALLOWED_ORIGINS_PROPERTY, allowedOrigins)));
        context.register(BeanHolder.class, CorsConfig.class);
        try
        {
            context.refresh();
            return context.containsBean("corsConfigurationSource");
        }
        finally
        {
            context.close();
        }
    }

    /**
     * 让 CORS 的 Bean 依赖的 SmsProperties 在最小上下文里可用
     */
    @Configuration
    @EnableConfigurationProperties(SmsProperties.class)
    static class BeanHolder
    {
    }
}
