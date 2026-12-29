package com.cgn.ptds.sms.service.impl;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.lenient;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

import java.util.concurrent.TimeUnit;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.data.redis.core.ValueOperations;
import com.cgn.ptds.sms.config.properties.SmsProperties;
import com.cgn.ptds.sms.constant.CacheConstants;
import com.cgn.ptds.sms.exception.ServiceException;
import com.cgn.ptds.sms.sender.SmsSender;

/**
 * 短信验证码服务单元测试
 */
@ExtendWith(MockitoExtension.class)
class SmsServiceImplTest
{
    private static final String PHONE = "13800138000";

    private static final String CODE_KEY = CacheConstants.SMS_CODE_KEY + PHONE;

    private static final String LIMIT_KEY = CacheConstants.SMS_CODE_LIMIT_KEY + PHONE;

    private static final String ERR_KEY = CacheConstants.SMS_CODE_ERR_CNT_KEY + PHONE;

    @Mock
    private SmsSender smsSender;

    @Mock
    private StringRedisTemplate redisTemplate;

    @Mock
    private ValueOperations<String, String> valueOperations;

    private SmsProperties smsProperties;

    private SmsServiceImpl smsService;

    @BeforeEach
    void setUp()
    {
        smsProperties = new SmsProperties();
        smsProperties.setEnabled(true);
        smsProperties.getTencent().setSdkAppId(1400000000);
        smsProperties.getTencent().setAppKey("unit-test-app-key");
        smsProperties.getTencent().setTemplateId(123456);
        smsProperties.getTencent().setSignName("单元测试签名");

        smsService = new SmsServiceImpl(smsProperties, smsSender, redisTemplate);
        lenient().when(redisTemplate.opsForValue()).thenReturn(valueOperations);
    }

    /**
     * 发送验证码：服务端生成 6 位数字验证码，发送成功后按配置的有效期保存，并清掉之前的输错次数
     */
    @Test
    void sendCode_sendsSixDigitCodeAndCachesItForExpireMinutes()
    {
        when(valueOperations.setIfAbsent(LIMIT_KEY, "60", 60, TimeUnit.SECONDS)).thenReturn(true);

        // 首尾带空格的手机号也能正常处理
        smsService.sendCode(" 13800138000 ");

        ArgumentCaptor<String[]> params = ArgumentCaptor.forClass(String[].class);
        verify(smsSender).send(eq(PHONE), params.capture());
        assertThat(params.getValue()).hasSize(1);
        assertThat(params.getValue()[0]).matches("\\d{6}");
        verify(valueOperations).set(eq(CODE_KEY), eq(params.getValue()[0]), eq(120L), eq(TimeUnit.MINUTES));
        verify(redisTemplate).delete(ERR_KEY);
    }

    /**
     * 手机号格式不正确时直接拒绝，不调用短信服务商也不写缓存
     */
    @ParameterizedTest
    @ValueSource(strings = { "", "12345", "1380013800", "138001380001", "23800138000", "1380013800a" })
    void sendCode_rejectsInvalidPhonenumber(String phonenumber)
    {
        assertThatThrownBy(() -> smsService.sendCode(phonenumber)).isInstanceOf(ServiceException.class)
                .hasMessageContaining("手机号");
        verifyNoInteractions(smsSender, redisTemplate);
    }

    /**
     * 手机号为 null 时也不能发送
     */
    @Test
    void sendCode_rejectsNullPhonenumber()
    {
        assertThatThrownBy(() -> smsService.sendCode(null)).isInstanceOf(ServiceException.class)
                .hasMessage("手机号不能为空");
        verifyNoInteractions(smsSender, redisTemplate);
    }

    /**
     * 短信功能未启用时不能发送
     */
    @Test
    void sendCode_rejectsWhenSmsDisabled()
    {
        smsProperties.setEnabled(false);

        assertThatThrownBy(() -> smsService.sendCode(PHONE)).isInstanceOf(ServiceException.class)
                .hasMessage("短信服务未启用");
        verifyNoInteractions(smsSender, redisTemplate);
    }

    /**
     * 腾讯云配置不完整时不能发送
     */
    @Test
    void sendCode_rejectsWhenTencentConfigIncomplete()
    {
        smsProperties.getTencent().setAppKey("  ");

        assertThatThrownBy(() -> smsService.sendCode(PHONE)).isInstanceOf(ServiceException.class)
                .hasMessage("短信服务配置不完整，请联系管理员");
        verifyNoInteractions(smsSender, redisTemplate);
    }

    /**
     * 同一手机号在发送间隔内再次请求时拒绝
     */
    @Test
    void sendCode_rejectsWhenWithinSendInterval()
    {
        when(valueOperations.setIfAbsent(LIMIT_KEY, "60", 60, TimeUnit.SECONDS)).thenReturn(false);

        assertThatThrownBy(() -> smsService.sendCode(PHONE)).isInstanceOf(ServiceException.class)
                .hasMessage("验证码发送过于频繁，请稍后再试");
        verifyNoInteractions(smsSender);
        verify(valueOperations, never()).set(any(), any(), anyLong(), any());
    }

    /**
     * 发送间隔配置为 0 时不做间隔限制
     */
    @Test
    void sendCode_skipsIntervalLimitWhenConfiguredAsZero()
    {
        smsProperties.setSendIntervalSeconds(0);

        smsService.sendCode(PHONE);

        verify(valueOperations, never()).setIfAbsent(any(), any(), anyLong(), any());
        verify(smsSender).send(eq(PHONE), any(String[].class));
    }

    /**
     * 短信发送失败时不保存验证码，并解除间隔限制让用户可以重试
     */
    @Test
    void sendCode_doesNotCacheCodeWhenSendFails()
    {
        when(valueOperations.setIfAbsent(LIMIT_KEY, "60", 60, TimeUnit.SECONDS)).thenReturn(true);
        doThrow(new ServiceException("短信发送失败，请稍后重试")).when(smsSender).send(eq(PHONE), any(String[].class));

        assertThatThrownBy(() -> smsService.sendCode(PHONE)).hasMessage("短信发送失败，请稍后重试");
        verify(valueOperations, never()).set(any(), any(), anyLong(), any());
        verify(redisTemplate).delete(LIMIT_KEY);
    }

    /**
     * 校验通过后验证码立即失效
     */
    @Test
    void validateCode_passesAndInvalidatesCode()
    {
        when(valueOperations.get(CODE_KEY)).thenReturn("123456");

        smsService.validateCode(PHONE, "123456");

        verify(redisTemplate).delete(CODE_KEY);
        verify(redisTemplate).delete(ERR_KEY);
    }

    /**
     * 验证码输错时报错并记一次错误，验证码仍然有效
     */
    @Test
    void validateCode_failsOnWrongCodeAndCountsError()
    {
        when(valueOperations.get(CODE_KEY)).thenReturn("123456");
        when(valueOperations.increment(ERR_KEY)).thenReturn(1L);

        assertThatThrownBy(() -> smsService.validateCode(PHONE, "654321")).isInstanceOf(ServiceException.class)
                .hasMessage("验证码错误");

        verify(redisTemplate).expire(ERR_KEY, 120L, TimeUnit.MINUTES);
        verify(redisTemplate, never()).delete(CODE_KEY);
    }

    /**
     * 输错次数达到上限后验证码作废
     */
    @Test
    void validateCode_invalidatesCodeWhenErrorCountReachesLimit()
    {
        when(valueOperations.get(CODE_KEY)).thenReturn("123456");
        when(valueOperations.increment(ERR_KEY)).thenReturn(5L);

        assertThatThrownBy(() -> smsService.validateCode(PHONE, "000000")).isInstanceOf(ServiceException.class)
                .hasMessage("验证码错误次数过多，请重新获取");

        verify(redisTemplate).delete(CODE_KEY);
        verify(redisTemplate).delete(ERR_KEY);
    }

    /**
     * 配置为不限制输错次数时，只报错不作废
     */
    @Test
    void validateCode_keepsCodeWhenErrorCountIsNotLimited()
    {
        smsProperties.setMaxErrorCount(0);
        when(valueOperations.get(CODE_KEY)).thenReturn("123456");

        assertThatThrownBy(() -> smsService.validateCode(PHONE, "654321")).isInstanceOf(ServiceException.class)
                .hasMessage("验证码错误");
        verify(valueOperations, never()).increment(any());
        verify(redisTemplate, never()).delete(CODE_KEY);
    }

    /**
     * 验证码过期后不能再使用
     */
    @Test
    void validateCode_failsWhenCodeExpired()
    {
        when(valueOperations.get(CODE_KEY)).thenReturn(null);

        assertThatThrownBy(() -> smsService.validateCode(PHONE, "123456")).isInstanceOf(ServiceException.class)
                .hasMessage("验证码已失效，请重新获取");
        verify(valueOperations, never()).increment(any());
    }

    /**
     * 验证码为空时不访问缓存
     */
    @Test
    void validateCode_failsOnBlankCode()
    {
        assertThatThrownBy(() -> smsService.validateCode(PHONE, " ")).isInstanceOf(ServiceException.class)
                .hasMessage("验证码不能为空");
        assertThatThrownBy(() -> smsService.validateCode(PHONE, null)).isInstanceOf(ServiceException.class)
                .hasMessage("验证码不能为空");
        verifyNoInteractions(redisTemplate);
    }

    /**
     * 手机号格式不正确时不能校验
     */
    @Test
    void validateCode_rejectsInvalidPhonenumber()
    {
        assertThatThrownBy(() -> smsService.validateCode("12345", "123456")).isInstanceOf(ServiceException.class)
                .hasMessage("手机号格式不正确");
        verifyNoInteractions(redisTemplate);
    }

    /**
     * 查询套餐余量：交给短信发送接口去查
     */
    @Test
    void remainCount_delegatesToSmsSender()
    {
        smsProperties.getTencent().setSecretId("AKIDunittest");
        smsProperties.getTencent().setSecretKey("unit-test-secret-key");
        when(smsSender.remainCount()).thenReturn(700L);

        assertThat(smsService.remainCount()).isEqualTo(700L);
    }

    /**
     * 短信功能未启用或查询套餐的密钥没配置时不能查询
     */
    @Test
    void remainCount_rejectsWhenDisabledOrNotConfigured()
    {
        smsProperties.getTencent().setSecretId("AKIDunittest");
        smsProperties.getTencent().setSecretKey("unit-test-secret-key");

        smsProperties.setEnabled(false);
        assertThatThrownBy(() -> smsService.remainCount()).isInstanceOf(ServiceException.class)
                .hasMessage("短信服务未启用或配置不完整");

        smsProperties.setEnabled(true);
        smsProperties.getTencent().setSecretKey("");
        assertThatThrownBy(() -> smsService.remainCount()).isInstanceOf(ServiceException.class)
                .hasMessage("短信服务未启用或配置不完整");

        verifyNoInteractions(smsSender);
    }

    /**
     * 是否启用跟随配置
     */
    @Test
    void isEnabled_followsConfiguration()
    {
        assertThat(smsService.isEnabled()).isTrue();
        smsProperties.setEnabled(false);
        assertThat(smsService.isEnabled()).isFalse();
    }
}
