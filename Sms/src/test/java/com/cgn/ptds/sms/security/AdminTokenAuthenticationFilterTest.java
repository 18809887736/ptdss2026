package com.cgn.ptds.sms.security;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import com.cgn.ptds.sms.config.properties.SmsProperties;
import jakarta.servlet.FilterChain;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * 管理令牌认证过滤器单元测试
 */
@ExtendWith(MockitoExtension.class)
class AdminTokenAuthenticationFilterTest
{
    private static final String TOKEN = "unit-test-admin-token";

    @Mock
    private HttpServletRequest request;

    @Mock
    private HttpServletResponse response;

    @Mock
    private FilterChain chain;

    @AfterEach
    void clearSecurityContext()
    {
        SecurityContextHolder.clearContext();
    }

    @Test
    void authenticatesWhenBearerTokenMatches() throws Exception
    {
        when(request.getHeader("Authorization")).thenReturn("bearer " + TOKEN);

        filterWithToken(TOKEN).doFilter(request, response, chain);

        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        assertThat(authentication).isNotNull();
        assertThat(authentication.getPrincipal()).isEqualTo(AdminTokenAuthenticationFilter.PRINCIPAL);
        assertThat(authentication.getAuthorities()).extracting(Object::toString)
                .containsExactly(AdminTokenAuthenticationFilter.AUTHORITY);
        verify(chain).doFilter(request, response);
    }

    @Test
    void doesNotAuthenticateWhenTokenIsWrong() throws Exception
    {
        when(request.getHeader("Authorization")).thenReturn("Bearer wrong-token");

        filterWithToken(TOKEN).doFilter(request, response, chain);

        assertThat(SecurityContextHolder.getContext().getAuthentication()).isNull();
        verify(chain).doFilter(request, response);
    }

    @Test
    void doesNotAuthenticateWhenAuthorizationHeaderIsMissing() throws Exception
    {
        when(request.getHeader("Authorization")).thenReturn("Basic dXNlcjpwYXNz");

        filterWithToken(TOKEN).doFilter(request, response, chain);

        assertThat(SecurityContextHolder.getContext().getAuthentication()).isNull();
    }

    @Test
    void neverAuthenticatesWhenNoTokenIsConfigured() throws Exception
    {
        // 没配置管理令牌时，带任何令牌都不能通过
        when(request.getHeader("Authorization")).thenReturn("Bearer " + TOKEN);

        filterWithToken(null).doFilter(request, response, chain);
        filterWithToken("").doFilter(request, response, chain);

        assertThat(SecurityContextHolder.getContext().getAuthentication()).isNull();
        verify(chain, times(2)).doFilter(request, response);
    }

    private AdminTokenAuthenticationFilter filterWithToken(String adminToken)
    {
        SmsProperties smsProperties = new SmsProperties();
        smsProperties.setAdminToken(adminToken);
        return new AdminTokenAuthenticationFilter(smsProperties);
    }
}
