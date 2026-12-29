package com.cgn.ptds.sms.web.controller;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.CoreMatchers.containsString;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.lang.reflect.Method;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import com.cgn.ptds.sms.annotation.RateLimiter;
import com.cgn.ptds.sms.config.SecurityConfig;
import com.cgn.ptds.sms.config.properties.SmsProperties;
import com.cgn.ptds.sms.core.domain.model.SmsCodeBody;
import com.cgn.ptds.sms.enums.LimitType;
import com.cgn.ptds.sms.exception.ServiceException;
import com.cgn.ptds.sms.security.JsonAuthenticationEntryPoint;
import com.cgn.ptds.sms.service.ISmsService;

/**
 * 短信接口测试：请求参数处理、统一返回结构，以及哪些接口匿名、哪些需要管理令牌
 *
 * 切片测试里没有 Redis，所以限流注解不生效；限流本身见 RateLimiterAspectTest。
 */
@WebMvcTest(controllers = SmsController.class, properties = "sms.admin-token=unit-test-admin-token")
@EnableConfigurationProperties(SmsProperties.class)
@Import({ SecurityConfig.class, JsonAuthenticationEntryPoint.class })
class SmsControllerTest
{
    /** 与上面注解里配置的管理令牌相同。类上的注解不能引用类里定义的常量，所以写成两份 */
    private static final String ADMIN_TOKEN = "unit-test-admin-token";

    private static final String PHONE = "13800138000";

    private static final String SEND_CODE_URL = "/sms/sendCode";

    private static final String VALIDATE_CODE_URL = "/sms/validateCode";

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private ISmsService smsService;

    /**
     * 发送验证码不需要登录：返回操作成功，手机号原样交给服务层
     */
    @Test
    void sendCode_isAnonymousAndReturnsSuccess() throws Exception
    {
        mockMvc.perform(post(SEND_CODE_URL).contentType(MediaType.APPLICATION_JSON)
                        .content("{\"phonenumber\":\"" + PHONE + "\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(200))
                .andExpect(jsonPath("$.msg").value("操作成功"));

        verify(smsService).sendCode(PHONE);
    }

    /**
     * 浏览器地址栏直接打开发送接口（GET）：返回内置演示页，不触发任何业务逻辑。
     * 页面与接口同源，演示页里的 fetch 不依赖 CORS 配置
     */
    @Test
    void sendCode_getReturnsDemoPageWithoutCallingService() throws Exception
    {
        mockMvc.perform(get(SEND_CODE_URL))
                .andExpect(status().isOk())
                .andExpect(content().contentTypeCompatibleWith(MediaType.TEXT_HTML))
                .andExpect(content().string(containsString("POST /sms/sendCode 浏览器演示")));

        verify(smsService, never()).sendCode(any());
    }

    /**
     * 服务层拒绝（例如短信功能未启用）：按统一格式返回错误信息
     */
    @Test
    void sendCode_returnsServiceError() throws Exception
    {
        doThrow(new ServiceException("短信服务未启用")).when(smsService).sendCode(PHONE);

        mockMvc.perform(post(SEND_CODE_URL).contentType(MediaType.APPLICATION_JSON)
                        .content("{\"phonenumber\":\"" + PHONE + "\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(500))
                .andExpect(jsonPath("$.msg").value("短信服务未启用"));
    }

    /**
     * 手机号为空：参数校验直接拦下，不进入服务层
     */
    @Test
    void sendCode_rejectsBlankPhonenumber() throws Exception
    {
        mockMvc.perform(post(SEND_CODE_URL).contentType(MediaType.APPLICATION_JSON)
                        .content("{\"phonenumber\":\"\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(500))
                .andExpect(jsonPath("$.msg").value("手机号不能为空"));

        verify(smsService, never()).sendCode(any());
    }

    /**
     * 请求体不是 JSON：返回明确的提示
     */
    @Test
    void sendCode_rejectsMalformedJson() throws Exception
    {
        mockMvc.perform(post(SEND_CODE_URL).contentType(MediaType.APPLICATION_JSON).content("not json"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(500))
                .andExpect(jsonPath("$.msg").value("请求体必须是合法的 JSON"));
    }

    /**
     * 查询套餐余量需要管理令牌：不带或带错都返回 401
     */
    @Test
    void remainCount_requiresAdminToken() throws Exception
    {
        mockMvc.perform(get("/sms/remainCount"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.code").value(401))
                .andExpect(jsonPath("$.msg").value(JsonAuthenticationEntryPoint.UNAUTHORIZED_MESSAGE));

        mockMvc.perform(get("/sms/remainCount").header("Authorization", "Bearer wrong-token"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.code").value(401));

        // 发送验证码是匿名的，带着错误的令牌也不受影响
        mockMvc.perform(post(SEND_CODE_URL).header("Authorization", "Bearer wrong-token")
                        .contentType(MediaType.APPLICATION_JSON).content("{\"phonenumber\":\"" + PHONE + "\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(200));

        verify(smsService, never()).remainCount();
    }

    /**
     * 带上正确的管理令牌后，剩余条数放在 data 里返回
     */
    @Test
    void remainCount_returnsCountInDataWithAdminToken() throws Exception
    {
        when(smsService.remainCount()).thenReturn(700L);

        mockMvc.perform(get("/sms/remainCount").header("Authorization", "Bearer " + ADMIN_TOKEN))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(200))
                .andExpect(jsonPath("$.data").value(700));
    }

    /**
     * 校验验证码需要管理令牌：不带时返回 401，不进入服务层
     */
    @Test
    void validateCode_requiresAdminToken() throws Exception
    {
        mockMvc.perform(post(VALIDATE_CODE_URL).contentType(MediaType.APPLICATION_JSON)
                        .content("{\"phonenumber\":\"" + PHONE + "\",\"code\":\"123456\"}"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.code").value(401));

        verify(smsService, never()).validateCode(any(), any());
    }

    /**
     * 带上正确的管理令牌：手机号和验证码交给服务层校验
     */
    @Test
    void validateCode_passesPhoneAndCodeToServiceWithAdminToken() throws Exception
    {
        mockMvc.perform(post(VALIDATE_CODE_URL).header("Authorization", "Bearer " + ADMIN_TOKEN)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"phonenumber\":\"" + PHONE + "\",\"code\":\"123456\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(200))
                .andExpect(jsonPath("$.msg").value("操作成功"));

        verify(smsService).validateCode(PHONE, "123456");
    }

    /**
     * 验证码错误：服务层抛出的提示原样返回
     */
    @Test
    void validateCode_returnsServiceError() throws Exception
    {
        doThrow(new ServiceException("验证码错误")).when(smsService).validateCode(PHONE, "654321");

        mockMvc.perform(post(VALIDATE_CODE_URL).header("Authorization", "Bearer " + ADMIN_TOKEN)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"phonenumber\":\"" + PHONE + "\",\"code\":\"654321\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(500))
                .andExpect(jsonPath("$.msg").value("验证码错误"));
    }

    /**
     * 验证码为空：参数校验直接拦下
     */
    @Test
    void validateCode_rejectsBlankCode() throws Exception
    {
        mockMvc.perform(post(VALIDATE_CODE_URL).header("Authorization", "Bearer " + ADMIN_TOKEN)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"phonenumber\":\"" + PHONE + "\",\"code\":\" \"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(500))
                .andExpect(jsonPath("$.msg").value("验证码不能为空"));

        verify(smsService, never()).validateCode(any(), any());
    }

    /**
     * 请求不存在的接口：返回结构里的 code 是 404
     */
    @Test
    void unknownEndpoint_returns404InBody() throws Exception
    {
        mockMvc.perform(get("/sms/notExists").header("Authorization", "Bearer " + ADMIN_TOKEN))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(404))
                .andExpect(jsonPath("$.msg").value("接口不存在"));
    }

    /**
     * 发送接口按请求方 IP 限流：每分钟 10 次
     */
    @Test
    void sendCode_isRateLimitedByIp() throws Exception
    {
        Method sendCode = SmsController.class.getMethod("sendCode", SmsCodeBody.class);
        RateLimiter rateLimiter = sendCode.getAnnotation(RateLimiter.class);
        assertThat(rateLimiter).isNotNull();
        assertThat(rateLimiter.time()).isEqualTo(60);
        assertThat(rateLimiter.count()).isEqualTo(10);
        assertThat(rateLimiter.limitType()).isEqualTo(LimitType.IP);
    }
}
