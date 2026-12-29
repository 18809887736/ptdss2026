package com.cgn.ptds.sms.config.properties;

import static org.assertj.core.api.Assertions.assertThat;

import java.io.IOException;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.boot.context.properties.bind.Bindable;
import org.springframework.boot.context.properties.bind.Binder;
import org.springframework.boot.env.YamlPropertySourceLoader;
import org.springframework.core.env.MapPropertySource;
import org.springframework.core.env.PropertySource;
import org.springframework.core.env.StandardEnvironment;
import org.springframework.core.io.ClassPathResource;

/**
 * application.yml 中短信配置的绑定测试
 */
class SmsPropertiesBindingTest
{
    /**
     * 不注入环境变量时：短信功能默认关闭，密钥和管理令牌都是空的，其余为默认值
     */
    @Test
    void applicationYmlBindsToSmsPropertiesWithDefaults() throws IOException
    {
        SmsProperties properties = bindApplicationYml(Map.of());

        // 默认关闭；密钥不写在仓库里，未注入环境变量时为空
        assertThat(properties.isEnabled()).isFalse();
        assertThat(properties.getAdminToken()).isEmpty();
        assertThat(properties.isTrustProxyHeaders()).isFalse();
        SmsProperties.Tencent tencent = properties.getTencent();
        assertThat(tencent.getSdkAppId()).isNull();
        assertThat(tencent.getAppKey()).isEmpty();
        assertThat(tencent.getTemplateId()).isNull();
        assertThat(tencent.getSignName()).isEmpty();
        assertThat(tencent.getSecretId()).isEmpty();
        assertThat(tencent.getSecretKey()).isEmpty();
        assertThat(tencent.isSendConfigured()).isFalse();
        assertThat(tencent.getEndpoint()).isEqualTo("sms.tencentcloudapi.com");

        assertThat(properties.getCodeExpireMinutes()).isEqualTo(120);
        assertThat(properties.getSendIntervalSeconds()).isEqualTo(60);
        assertThat(properties.getCodeLength()).isEqualTo(6);
        assertThat(properties.getMaxErrorCount()).isEqualTo(5);
        assertThat(properties.getCors().getAllowedOrigins()).isEmpty();
        assertThat(properties.getCors().isConfigured()).isFalse();
    }

    /**
     * 密钥和管理令牌通过环境变量注入后能绑定到对应的配置项
     */
    @Test
    void secretsAreInjectedFromEnvironmentVariables() throws IOException
    {
        SmsProperties properties = bindApplicationYml(Map.of("SMS_ADMIN_TOKEN", "unit-test-admin-token",
                "SMS_TRUST_PROXY_HEADERS", "true", "SMS_ENABLED", "true", "SMS_SDK_APP_ID", "1400000000",
                "SMS_APP_KEY", "unit-test-app-key", "SMS_TEMPLATE_ID", "123456", "SMS_SIGN_NAME", "单元测试签名",
                "SMS_SECRET_ID", "AKIDunittest", "SMS_SECRET_KEY", "unit-test-secret-key",
                "SMS_CORS_ALLOWED_ORIGINS", "http://127.0.0.1:8088,http://127.0.0.1:8099"));

        assertThat(properties.getAdminToken()).isEqualTo("unit-test-admin-token");
        assertThat(properties.isTrustProxyHeaders()).isTrue();
        assertThat(properties.isEnabled()).isTrue();
        assertThat(properties.getCors().getAllowedOrigins())
                .containsExactly("http://127.0.0.1:8088", "http://127.0.0.1:8099");
        assertThat(properties.getCors().isConfigured()).isTrue();
        SmsProperties.Tencent tencent = properties.getTencent();
        assertThat(tencent.getSdkAppId()).isEqualTo(1400000000);
        assertThat(tencent.getAppKey()).isEqualTo("unit-test-app-key");
        assertThat(tencent.getTemplateId()).isEqualTo(123456);
        assertThat(tencent.getSignName()).isEqualTo("单元测试签名");
        assertThat(tencent.getSecretId()).isEqualTo("AKIDunittest");
        assertThat(tencent.getSecretKey()).isEqualTo("unit-test-secret-key");
        assertThat(tencent.isSendConfigured()).isTrue();
        assertThat(tencent.isStatisticsConfigured()).isTrue();
    }

    /**
     * 读取 classpath 上的 application.yml（与应用启动时用的是同一个文件），把 sms 开头的配置绑定到 SmsProperties
     */
    private SmsProperties bindApplicationYml(Map<String, Object> environmentVariables) throws IOException
    {
        StandardEnvironment environment = new StandardEnvironment();
        for (PropertySource<?> propertySource : new YamlPropertySourceLoader()
                .load("application.yml", new ClassPathResource("application.yml")))
        {
            environment.getPropertySources().addLast(propertySource);
        }
        environment.getPropertySources().addFirst(new MapPropertySource("unit-test-environment", environmentVariables));
        return Binder.get(environment).bind("sms", Bindable.of(SmsProperties.class)).get();
    }
}
