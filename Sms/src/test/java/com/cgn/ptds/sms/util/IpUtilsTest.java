package com.cgn.ptds.sms.util;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.lenient;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;
import jakarta.servlet.http.HttpServletRequest;

/**
 * 请求方 IP 工具单元测试
 */
@ExtendWith(MockitoExtension.class)
class IpUtilsTest
{
    @Mock
    private HttpServletRequest request;

    @BeforeEach
    @AfterEach
    void resetRequestContext()
    {
        // 每个测试前后都清掉线程里的请求上下文，避免互相影响
        RequestContextHolder.resetRequestAttributes();
    }

    @Test
    void usesRemoteAddrWhenProxyHeadersAreNotTrusted()
    {
        when(request.getRemoteAddr()).thenReturn("10.0.0.8");
        // 不信任代理请求头时这个请求头根本不会被读取，所以桩声明成宽松的
        lenient().when(request.getHeader("X-Forwarded-For")).thenReturn("1.2.3.4");

        assertThat(IpUtils.getIpAddr(request, false)).isEqualTo("10.0.0.8");
        verify(request, never()).getHeader("X-Forwarded-For");
    }

    @Test
    void takesFirstIpOfForwardedForWhenTrusted()
    {
        when(request.getHeader("X-Forwarded-For")).thenReturn("1.2.3.4 , 10.0.0.1");

        assertThat(IpUtils.getIpAddr(request, true)).isEqualTo("1.2.3.4");
    }

    @Test
    void fallsBackToRealIpThenRemoteAddrWhenTrusted()
    {
        when(request.getHeader("X-Forwarded-For")).thenReturn(" , 10.0.0.1");
        when(request.getHeader("X-Real-IP")).thenReturn("5.6.7.8");
        assertThat(IpUtils.getIpAddr(request, true)).isEqualTo("5.6.7.8");

        when(request.getHeader("X-Real-IP")).thenReturn("");
        when(request.getRemoteAddr()).thenReturn("192.168.1.9");
        assertThat(IpUtils.getIpAddr(request, true)).isEqualTo("192.168.1.9");
    }

    @Test
    void readsRequestFromCurrentThread()
    {
        when(request.getRemoteAddr()).thenReturn("10.0.0.8");
        RequestContextHolder.setRequestAttributes(new ServletRequestAttributes(request));

        assertThat(IpUtils.getIpAddr(false)).isEqualTo("10.0.0.8");
    }

    @Test
    void returnsUnknownOutsideWebRequest()
    {
        assertThat(IpUtils.getIpAddr(true)).isEqualTo("unknown");
        assertThat(IpUtils.getIpAddr(false)).isEqualTo("unknown");
    }
}
