package com.cgn.ptds.sms.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import com.cgn.ptds.sms.config.properties.SmsProperties;
import com.cgn.ptds.sms.security.AdminTokenAuthenticationFilter;
import com.cgn.ptds.sms.security.JsonAuthenticationEntryPoint;

/**
 * Spring Security 配置
 *
 * 发送验证码允许匿名访问（频率由限流注解和服务层的间隔限制控制），其余接口都要携带管理令牌。
 */
@Configuration(proxyBeanMethods = false)
public class SecurityConfig
{
    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http, SmsProperties smsProperties,
            JsonAuthenticationEntryPoint authenticationEntryPoint) throws Exception
    {
        // 配置了 sms.cors.allowed-origins 才接入跨域支持（规则见 CorsConfig）。
        // 不配置时不接入，连预检请求都保持原来的行为：落到下面的鉴权链上按未认证处理
        if (smsProperties.getCors().isConfigured())
        {
            http.cors(Customizer.withDefaults());
        }
        return http
            // 用令牌认证，不用会话和表单
            .csrf(csrf -> csrf.disable())
            .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
            .authorizeHttpRequests(requests -> requests
                // 出错时容器会转发到 /error，放行它才能拿到真实的错误信息
                .requestMatchers("/error").permitAll()
                // POST 是发送短信的接口本身；GET 是内置演示页（浏览器地址栏只能发 GET，
                // 直接打开时能看到可点击的演示，GET 本身不触发任何业务逻辑）
                .requestMatchers(HttpMethod.GET, "/sms/sendCode").permitAll()
                .requestMatchers(HttpMethod.POST, "/sms/sendCode").permitAll()
                .anyRequest().authenticated())
            // 管理令牌过滤器不注册为 Bean，只挂在安全过滤链里，避免每个请求执行两遍
            .addFilterBefore(new AdminTokenAuthenticationFilter(smsProperties), UsernamePasswordAuthenticationFilter.class)
            .exceptionHandling(exception -> exception.authenticationEntryPoint(authenticationEntryPoint))
            .build();
    }
}
