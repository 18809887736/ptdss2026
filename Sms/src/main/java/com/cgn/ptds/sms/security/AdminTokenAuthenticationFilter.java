package com.cgn.ptds.sms.security;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.List;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.filter.OncePerRequestFilter;
import com.cgn.ptds.sms.config.properties.SmsProperties;

/**
 * 管理令牌认证过滤器
 *
 * 请求头 Authorization: Bearer <令牌> 与配置的管理令牌一致时，认为请求来自管理员。
 */
public class AdminTokenAuthenticationFilter extends OncePerRequestFilter
{
    private static final Logger log = LoggerFactory.getLogger(AdminTokenAuthenticationFilter.class);

    /** 管理令牌对应的身份名称 */
    public static final String PRINCIPAL = "sms-admin";

    public static final String AUTHORITY = "ROLE_SMS_ADMIN";

    private static final String BEARER_PREFIX = "Bearer ";

    private final String adminToken;

    public AdminTokenAuthenticationFilter(SmsProperties smsProperties)
    {
        this.adminToken = smsProperties.getAdminToken();
        if (!hasText(adminToken))
        {
            log.warn("没有配置管理令牌（sms.admin-token），需要授权的接口将无法访问");
        }
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws ServletException, IOException
    {
        String token = resolveToken(request);
        if (token != null && matches(token))
        {
            UsernamePasswordAuthenticationToken authentication = new UsernamePasswordAuthenticationToken(PRINCIPAL, null,
                    List.of(new SimpleGrantedAuthority(AUTHORITY)));
            SecurityContextHolder.getContext().setAuthentication(authentication);
        }
        chain.doFilter(request, response);
    }

    /**
     * 从请求头里取出 Bearer 令牌
     */
    private String resolveToken(HttpServletRequest request)
    {
        String authorization = request.getHeader("Authorization");
        if (authorization == null || !authorization.regionMatches(true, 0, BEARER_PREFIX, 0, BEARER_PREFIX.length()))
        {
            return null;
        }
        String token = authorization.substring(BEARER_PREFIX.length()).trim();
        return token.isEmpty() ? null : token;
    }

    /**
     * 用恒定时间的比较，避免通过响应时间推测令牌
     */
    private boolean matches(String token)
    {
        return hasText(adminToken) && MessageDigest.isEqual(adminToken.getBytes(StandardCharsets.UTF_8),
                token.getBytes(StandardCharsets.UTF_8));
    }

    private static boolean hasText(String value)
    {
        return value != null && !value.isBlank();
    }
}
