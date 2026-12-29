package com.cgn.ptds.sms.config.properties;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;

import org.junit.jupiter.api.Test;
import org.springframework.boot.autoconfigure.AutoConfigurations;
import org.springframework.boot.autoconfigure.context.ConfigurationPropertiesAutoConfiguration;
import org.springframework.boot.autoconfigure.validation.ValidationAutoConfiguration;
import org.springframework.boot.test.context.runner.ApplicationContextRunner;
import org.springframework.data.redis.core.StringRedisTemplate;
import com.cgn.ptds.sms.sender.SmsSender;
import com.cgn.ptds.sms.sender.TencentSmsSender;
import com.cgn.ptds.sms.service.ISmsService;
import com.cgn.ptds.sms.service.impl.SmsServiceImpl;

/**
 * 短信相关 Bean 的装配测试：配置项能绑定到 SmsProperties，非法配置会让应用启动失败
 */
class SmsConfigurationTest
{
    private final ApplicationContextRunner contextRunner = new ApplicationContextRunner()
            .withConfiguration(AutoConfigurations.of(ConfigurationPropertiesAutoConfiguration.class,
                    ValidationAutoConfiguration.class))
            .withBean(StringRedisTemplate.class, () -> mock(StringRedisTemplate.class))
            .withUserConfiguration(SmsProperties.class, TencentSmsSender.class, SmsServiceImpl.class);

    /**
     * 不配置任何 sms 参数时使用默认值：短信功能关闭、没有管理令牌、不信任代理请求头，应用照常启动
     */
    @Test
    void startsWithDefaultConfigAndSmsDisabled()
    {
        contextRunner.run(context -> {
            assertThat(context).hasNotFailed();
            assertThat(context).hasSingleBean(SmsSender.class);
            assertThat(context.getBean(SmsSender.class)).isInstanceOf(TencentSmsSender.class);
            ISmsService smsService = context.getBean(ISmsService.class);
            assertThat(smsService.isEnabled()).isFalse();
            SmsProperties properties = context.getBean(SmsProperties.class);
            assertThat(properties.getAdminToken()).isNull();
            assertThat(properties.isTrustProxyHeaders()).isFalse();
        });
    }

    /**
     * application.yml 里的配置项名称能正确绑定到 SmsProperties
     */
    @Test
    void bindsPropertiesFromConfiguration()
    {
        contextRunner.withPropertyValues("sms.admin-token=unit-test-admin-token", "sms.trust-proxy-headers=true",
                "sms.enabled=true", "sms.tencent.sdk-app-id=1400000000",
                "sms.tencent.app-key=unit-test-app-key", "sms.tencent.template-id=123456",
                "sms.tencent.sign-name=单元测试签名", "sms.tencent.secret-id=AKIDunittest",
                "sms.tencent.secret-key=unit-test-secret-key", "sms.code-expire-minutes=5",
                "sms.send-interval-seconds=90", "sms.code-length=4", "sms.max-error-count=3")
                .run(context -> {
                    assertThat(context).hasNotFailed();
                    SmsProperties properties = context.getBean(SmsProperties.class);
                    SmsProperties.Tencent tencent = properties.getTencent();
                    assertThat(properties.getAdminToken()).isEqualTo("unit-test-admin-token");
                    assertThat(properties.isTrustProxyHeaders()).isTrue();
                    assertThat(properties.isEnabled()).isTrue();
                    assertThat(tencent.getSdkAppId()).isEqualTo(1400000000);
                    assertThat(tencent.getAppKey()).isEqualTo("unit-test-app-key");
                    assertThat(tencent.getTemplateId()).isEqualTo(123456);
                    assertThat(tencent.getSignName()).isEqualTo("单元测试签名");
                    assertThat(tencent.getSecretId()).isEqualTo("AKIDunittest");
                    assertThat(tencent.getSecretKey()).isEqualTo("unit-test-secret-key");
                    assertThat(tencent.isSendConfigured()).isTrue();
                    assertThat(tencent.isStatisticsConfigured()).isTrue();
                    assertThat(properties.getCodeExpireMinutes()).isEqualTo(5);
                    assertThat(properties.getSendIntervalSeconds()).isEqualTo(90);
                    assertThat(properties.getCodeLength()).isEqualTo(4);
                    assertThat(properties.getMaxErrorCount()).isEqualTo(3);
                });
    }

    /**
     * 密钥在 application.yml 里写成 ${SMS_APP_KEY:} 这样的占位符，环境变量不存在时取到的是空串，不能因此启动失败
     */
    @Test
    void blankSecretsBindWithoutFailing()
    {
        contextRunner.withPropertyValues("sms.admin-token=", "sms.tencent.sdk-app-id=", "sms.tencent.app-key=",
                "sms.tencent.template-id=", "sms.tencent.sign-name=", "sms.tencent.secret-id=",
                "sms.tencent.secret-key=").run(context -> {
                    assertThat(context).hasNotFailed();
                    SmsProperties properties = context.getBean(SmsProperties.class);
                    assertThat(properties.getAdminToken()).isEmpty();
                    SmsProperties.Tencent tencent = properties.getTencent();
                    assertThat(tencent.getSdkAppId()).isNull();
                    assertThat(tencent.getTemplateId()).isNull();
                    assertThat(tencent.getAppKey()).isEmpty();
                    assertThat(tencent.isSendConfigured()).isFalse();
                    assertThat(tencent.isStatisticsConfigured()).isFalse();
                });
    }

    /**
     * 配置取值不合法（例如验证码位数超出 4 到 9）时，应用启动直接失败并指出是哪个配置项
     */
    @Test
    void failsStartupOnInvalidConfig()
    {
        contextRunner.withPropertyValues("sms.code-length=10").run(context -> {
            assertThat(context).hasFailed();
            assertThat(context.getStartupFailure()).hasStackTraceContaining("sms.codeLength");
        });
    }
}
