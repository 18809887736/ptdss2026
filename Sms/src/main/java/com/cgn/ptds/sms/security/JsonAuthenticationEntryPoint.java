package com.cgn.ptds.sms.security;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.security.core.AuthenticationException;
import org.springframework.security.web.AuthenticationEntryPoint;
import org.springframework.stereotype.Component;
import com.cgn.ptds.sms.core.domain.AjaxResult;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * 认证入口：未携带有效管理令牌时返回 JSON 格式的 401，与本服务其他接口的返回结构一致
 */
@Component
public class JsonAuthenticationEntryPoint implements AuthenticationEntryPoint
{
    public static final String UNAUTHORIZED_MESSAGE = "未认证：请在请求头 Authorization 里携带管理令牌";

    private final ObjectMapper objectMapper;

    public JsonAuthenticationEntryPoint(ObjectMapper objectMapper)
    {
        this.objectMapper = objectMapper;
    }

    @Override
    public void commence(HttpServletRequest request, HttpServletResponse response, AuthenticationException authException)
            throws IOException
    {
        response.setStatus(HttpStatus.UNAUTHORIZED.value());
        response.setContentType(MediaType.APPLICATION_JSON_VALUE);
        response.setCharacterEncoding(StandardCharsets.UTF_8.name());
        objectMapper.writeValue(response.getWriter(), AjaxResult.error(AjaxResult.UNAUTHORIZED, UNAUTHORIZED_MESSAGE));
    }
}
