package com.cgn.ptds.sms;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.ApplicationContext;
import com.cgn.ptds.sms.config.properties.SmsProperties;
import com.cgn.ptds.sms.service.ISmsService;

/**
 * 应用整体装配测试：不配置任何环境变量时，完整的应用上下文能正常启动
 *
 * Redis 在启动时不会建立连接，所以这个测试不需要真实的 Redis。
 */
@SpringBootTest
class SmsApplicationTests
{
    @Autowired
    private ApplicationContext applicationContext;

    @Test
    void contextLoadsWithSmsDisabledByDefault()
    {
        ISmsService smsService = applicationContext.getBean(ISmsService.class);
        assertThat(smsService.isEnabled()).isFalse();

        SmsProperties smsProperties = applicationContext.getBean(SmsProperties.class);
        // application.yml 里管理令牌写成 ${SMS_ADMIN_TOKEN:}，没注入环境变量时是空串
        assertThat(smsProperties.getAdminToken()).isEmpty();
        assertThat(smsProperties.isTrustProxyHeaders()).isFalse();
        assertThat(smsProperties.getTencent().isSendConfigured()).isFalse();
    }
}
