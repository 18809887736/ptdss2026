package com.cgn.ptds.sms.config;

import static org.hamcrest.CoreMatchers.containsString;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.options;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import com.cgn.ptds.sms.config.properties.SmsProperties;
import com.cgn.ptds.sms.security.JsonAuthenticationEntryPoint;
import com.cgn.ptds.sms.service.ISmsService;
import com.cgn.ptds.sms.web.controller.SmsController;

/**
 * 浏览器跨源（CORS）接入安全链后的行为：配置了 sms.cors.allowed-origins（环境变量
 * SMS_CORS_ALLOWED_ORIGINS）后，列表内来源的预检请求直接放行、实际请求带上放行头，列表外来源被拒绝
 */
@WebMvcTest(controllers = SmsController.class,
        properties = {"sms.admin-token=unit-test-admin-token", "sms.cors.allowed-origins=http://127.0.0.1:8088"})
@EnableConfigurationProperties(SmsProperties.class)
@Import({ SecurityConfig.class, CorsConfig.class, JsonAuthenticationEntryPoint.class })
class SmsCorsTest
{
    private static final String ALLOWED_ORIGIN = "http://127.0.0.1:8088";

    private static final String SEND_CODE_URL = "/sms/sendCode";

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private ISmsService smsService;

    /**
     * 列表内来源的预检请求直接放行：不需要管理令牌，响应带 Access-Control-Allow-Origin
     */
    @Test
    void preflightFromAllowedOriginIsAcceptedWithoutToken() throws Exception
    {
        mockMvc.perform(options(SEND_CODE_URL)
                        .header(HttpHeaders.ORIGIN, ALLOWED_ORIGIN)
                        .header(HttpHeaders.ACCESS_CONTROL_REQUEST_METHOD, "POST")
                        .header(HttpHeaders.ACCESS_CONTROL_REQUEST_HEADERS, "content-type"))
                .andExpect(status().isOk())
                .andExpect(header().string(HttpHeaders.ACCESS_CONTROL_ALLOW_ORIGIN, ALLOWED_ORIGIN))
                .andExpect(header().string(HttpHeaders.ACCESS_CONTROL_ALLOW_METHODS, containsString("POST")));
    }

    /**
     * 列表内来源的实际请求：响应同样带上放行头，浏览器才能读到返回体
     */
    @Test
    void actualRequestFromAllowedOriginCarriesAllowOriginHeader() throws Exception
    {
        mockMvc.perform(post(SEND_CODE_URL)
                        .header(HttpHeaders.ORIGIN, ALLOWED_ORIGIN)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"phonenumber\":\"13800138000\"}"))
                .andExpect(status().isOk())
                .andExpect(header().string(HttpHeaders.ACCESS_CONTROL_ALLOW_ORIGIN, ALLOWED_ORIGIN));
    }

    /**
     * 列表外来源：预检被拒绝（Invalid CORS request），浏览器不会放行
     */
    @Test
    void preflightFromUnlistedOriginIsRejected() throws Exception
    {
        mockMvc.perform(options(SEND_CODE_URL)
                        .header(HttpHeaders.ORIGIN, "http://evil.example.com")
                        .header(HttpHeaders.ACCESS_CONTROL_REQUEST_METHOD, "POST"))
                .andExpect(status().isForbidden());
    }
}
