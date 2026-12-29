package com.cgn.ptds.sms.sender;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doAnswer;
import static org.mockito.Mockito.doReturn;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.spy;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.time.Instant;
import java.time.ZoneId;
import java.time.ZoneOffset;
import java.time.format.DateTimeFormatter;
import java.util.TimeZone;
import java.util.concurrent.atomic.AtomicReference;
import org.json.JSONObject;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import com.cgn.ptds.sms.config.properties.SmsProperties;
import com.cgn.ptds.sms.exception.ServiceException;
import com.github.qcloudsms.SmsSingleSender;
import com.github.qcloudsms.SmsSingleSenderResult;
import com.github.qcloudsms.httpclient.HTTPClient;
import com.github.qcloudsms.httpclient.HTTPRequest;
import com.github.qcloudsms.httpclient.HTTPResponse;
import com.tencentcloudapi.common.exception.TencentCloudSDKException;
import com.tencentcloudapi.sms.v20210111.SmsClient;
import com.tencentcloudapi.sms.v20210111.models.SmsPackagesStatisticsRequest;
import com.tencentcloudapi.sms.v20210111.models.SmsPackagesStatisticsResponse;

/**
 * 腾讯云短信发送实现单元测试
 *
 * 不访问网络：发送短信时让 SDK 把请求交给一个假的 HTTP 客户端，查询套餐时替换掉腾讯云客户端。
 */
class TencentSmsSenderTest
{
    private static final int SDK_APP_ID = 1400000000;

    private static final String APP_KEY = "unit-test-app-key";

    private static final int TEMPLATE_ID = 123456;

    private static final String SIGN_NAME = "单元测试签名";

    private static final String PHONE = "13800138000";

    /** 与被测代码约定一致：查询时间用北京时间 */
    private static final DateTimeFormatter BEIJING_HOUR = DateTimeFormatter.ofPattern("yyyyMMddHH")
            .withZone(ZoneId.of("Asia/Shanghai"));

    private SmsProperties smsProperties;

    private TencentSmsSender sender;

    @BeforeEach
    void setUp()
    {
        smsProperties = new SmsProperties();
        smsProperties.setEnabled(true);
        smsProperties.getTencent().setSdkAppId(SDK_APP_ID);
        smsProperties.getTencent().setAppKey(APP_KEY);
        smsProperties.getTencent().setTemplateId(TEMPLATE_ID);
        smsProperties.getTencent().setSignName(SIGN_NAME);
        smsProperties.getTencent().setSecretId("AKIDunittest");
        smsProperties.getTencent().setSecretKey("unit-test-secret-key");

        sender = spy(new TencentSmsSender(smsProperties));
    }

    /**
     * 发送短信时，国家码、手机号、模板 ID、模板参数、签名都要按配置原样交给 SDK
     */
    @Test
    void send_passesConfiguredTemplateAndSignToSdk() throws Exception
    {
        SmsSingleSender sdkSender = mock(SmsSingleSender.class);
        doReturn(sdkSender).when(sender).createSingleSender(SDK_APP_ID, APP_KEY);
        SmsSingleSenderResult success = new SmsSingleSenderResult();
        success.result = 0;
        success.errMsg = "OK";
        when(sdkSender.sendWithParam("86", PHONE, TEMPLATE_ID, new String[] { "123456" }, SIGN_NAME, "", ""))
                .thenReturn(success);

        sender.send(PHONE, new String[] { "123456" });

        verify(sdkSender).sendWithParam("86", PHONE, TEMPLATE_ID, new String[] { "123456" }, SIGN_NAME, "", "");
    }

    /**
     * 走真实的 SDK 发送一次（HTTP 请求被假客户端截下），确认请求内容来自配置，成功响应能被正确解析
     */
    @Test
    void send_goesThroughRealSdkAndParsesSuccessResponse() throws Exception
    {
        FakeHttpClient http = new FakeHttpClient(200,
                "{\"result\":0,\"errmsg\":\"OK\",\"ext\":\"\",\"sid\":\"unit-test-sid\",\"fee\":1}");
        doReturn(new SmsSingleSender(SDK_APP_ID, APP_KEY, http)).when(sender).createSingleSender(SDK_APP_ID, APP_KEY);

        sender.send(PHONE, new String[] { "123456" });

        HTTPRequest request = http.request;
        assertThat(request.url).isEqualTo("https://yun.tim.qq.com/v5/tlssmssvr/sendsms");
        assertThat(request.parameters).containsEntry("sdkappid", String.valueOf(SDK_APP_ID));
        JSONObject body = new JSONObject(request.body);
        assertThat(body.getJSONObject("tel").getString("nationcode")).isEqualTo("86");
        assertThat(body.getJSONObject("tel").getString("mobile")).isEqualTo(PHONE);
        assertThat(body.getInt("tpl_id")).isEqualTo(TEMPLATE_ID);
        assertThat(body.getJSONArray("params").toList()).containsExactly("123456");
        assertThat(body.getString("sign")).isEqualTo(SIGN_NAME);
        assertThat(body.getString("sig")).isNotEmpty();
    }

    /**
     * 腾讯云返回失败结果时抛业务异常；失败原因只记日志，不返回给调用方
     */
    @Test
    void send_failsWhenTencentReturnsErrorResult() throws Exception
    {
        FakeHttpClient http = new FakeHttpClient(200,
                "{\"result\":1004,\"errmsg\":\"sdk app id invalid\",\"ext\":\"\",\"sid\":\"\"}");
        doReturn(new SmsSingleSender(SDK_APP_ID, APP_KEY, http)).when(sender).createSingleSender(SDK_APP_ID, APP_KEY);

        assertThatThrownBy(() -> sender.send(PHONE, new String[] { "123456" }))
                .isInstanceOf(ServiceException.class)
                .hasMessage("短信发送失败，请稍后重试");
    }

    /**
     * HTTP 请求本身失败时抛业务异常
     */
    @Test
    void send_failsWhenHttpRequestFails() throws Exception
    {
        FakeHttpClient http = new FakeHttpClient(503, "");
        doReturn(new SmsSingleSender(SDK_APP_ID, APP_KEY, http)).when(sender).createSingleSender(SDK_APP_ID, APP_KEY);

        assertThatThrownBy(() -> sender.send(PHONE, new String[] { "123456" }))
                .isInstanceOf(ServiceException.class)
                .hasMessage("短信发送失败，请稍后重试");
    }

    /**
     * 套餐余量 = 所有未过期套餐包的（总量 - 已用量）之和；已过期、过期时间缺失的套餐包不计入
     */
    @Test
    void remainCount_sumsUnusedMessagesOfUnexpiredPackages() throws Exception
    {
        long now = System.currentTimeMillis() / 1000;
        AtomicReference<SmsPackagesStatisticsRequest> capturedRequest = new AtomicReference<>();
        useSmsClientReturning(packagesJson(now), capturedRequest);
        String hourBefore = BEIJING_HOUR.format(Instant.now());

        assertThat(sender.remainCount()).isEqualTo(700L);

        String hourAfter = BEIJING_HOUR.format(Instant.now());
        SmsPackagesStatisticsRequest request = capturedRequest.get();
        assertThat(request.getSmsSdkAppId()).isEqualTo("1400000000");
        assertThat(request.getLimit()).isEqualTo(20L);
        assertThat(request.getOffset()).isEqualTo(0L);
        assertThat(request.getBeginTime()).isEqualTo("2021031511");
        assertThat(request.getEndTime()).isIn(hourBefore, hourAfter);
    }

    /**
     * 查询时间按北京时间生成，不跟随运行环境的时区（容器里的时区不一定是中国时间）
     */
    @Test
    void remainCount_usesBeijingTimeRegardlessOfDefaultTimeZone() throws Exception
    {
        TimeZone original = TimeZone.getDefault();
        try
        {
            // 萨摩亚比北京慢 19 小时，同一个时刻在两种时区下的 yyyyMMddHH 一定不同
            TimeZone.setDefault(TimeZone.getTimeZone(ZoneOffset.ofHours(-11)));
            String hourBefore = BEIJING_HOUR.format(Instant.now());
            AtomicReference<SmsPackagesStatisticsRequest> capturedRequest = new AtomicReference<>();
            useSmsClientReturning("{\"SmsPackagesStatisticsSet\":[]}", capturedRequest);

            sender.remainCount();

            String hourAfter = BEIJING_HOUR.format(Instant.now());
            String endTime = capturedRequest.get().getEndTime();
            assertThat(endTime).isIn(hourBefore, hourAfter);
            assertThat(endTime).isNotEqualTo(DateTimeFormatter.ofPattern("yyyyMMddHH").withZone(ZoneId.systemDefault())
                    .format(Instant.now()));
        }
        finally
        {
            TimeZone.setDefault(original);
        }
    }

    /**
     * 没有套餐包时余量为 0
     */
    @Test
    void remainCount_returnsZeroWhenThereIsNoPackage() throws Exception
    {
        useSmsClientReturning("{\"SmsPackagesStatisticsSet\":[],\"RequestId\":\"unit-test-request-id\"}",
                new AtomicReference<>());
        assertThat(sender.remainCount()).isZero();

        useSmsClientReturning("{\"RequestId\":\"unit-test-request-id\"}", new AtomicReference<>());
        assertThat(sender.remainCount()).isZero();
    }

    /**
     * 腾讯云接口报错时抛业务异常
     */
    @Test
    void remainCount_failsWhenTencentApiFails() throws Exception
    {
        SmsClient smsClient = mock(SmsClient.class);
        doReturn(smsClient).when(sender).createSmsClient(smsProperties.getTencent());
        when(smsClient.SmsPackagesStatistics(any())).thenThrow(new TencentCloudSDKException("secret id invalid"));

        assertThatThrownBy(() -> sender.remainCount()).isInstanceOf(ServiceException.class)
                .hasMessage("查询短信套餐余量失败，请联系管理员");
    }

    /**
     * 让发送实现使用一个假的腾讯云客户端，查询套餐时返回 responseJson 对应的响应
     */
    private void useSmsClientReturning(String responseJson,
            AtomicReference<SmsPackagesStatisticsRequest> capturedRequest) throws TencentCloudSDKException
    {
        SmsClient smsClient = mock(SmsClient.class);
        doReturn(smsClient).when(sender).createSmsClient(smsProperties.getTencent());
        doAnswer(invocation -> {
            capturedRequest.set(invocation.getArgument(0));
            return SmsPackagesStatisticsResponse.fromJsonString(responseJson, SmsPackagesStatisticsResponse.class);
        }).when(smsClient).SmsPackagesStatistics(any());
    }

    /**
     * 模拟腾讯云返回的套餐列表：两个未过期的套餐包分别剩 700 条、0 条，另有一个已过期、一个过期时间缺失，都不应计入
     */
    private String packagesJson(long now)
    {
        return "{\"RequestId\":\"unit-test-request-id\",\"SmsPackagesStatisticsSet\":["
                + "{\"PackageId\":1,\"PackageAmount\":1000,\"CurrentUsage\":300,\"PackageExpiredTime\":" + (now + 3600) + "},"
                + "{\"PackageId\":2,\"PackageAmount\":500,\"CurrentUsage\":500,\"PackageExpiredTime\":" + (now + 3600) + "},"
                + "{\"PackageId\":3,\"PackageAmount\":1000,\"CurrentUsage\":0,\"PackageExpiredTime\":" + (now - 3600) + "},"
                + "{\"PackageId\":4,\"PackageAmount\":2000,\"CurrentUsage\":0}"
                + "]}";
    }

    /**
     * 替代 SDK 默认的 HTTP 客户端：不真正发网络请求，直接返回预设的响应，并记下 SDK 发出的请求
     */
    private static class FakeHttpClient implements HTTPClient
    {
        private final int statusCode;

        private final String body;

        private HTTPRequest request;

        FakeHttpClient(int statusCode, String body)
        {
            this.statusCode = statusCode;
            this.body = body;
        }

        @Override
        public HTTPResponse fetch(HTTPRequest request)
        {
            this.request = request;
            // 构造方法的参数依次是状态码、响应体、状态说明
            return new HTTPResponse(statusCode, body, "unit-test");
        }

        @Override
        public void close()
        {
        }
    }
}
