package com.cgn.ptds.sms.sender;

import java.io.IOException;
import java.time.Instant;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import org.json.JSONException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import com.cgn.ptds.sms.config.properties.SmsProperties;
import com.cgn.ptds.sms.exception.ServiceException;
import com.github.qcloudsms.SmsSingleSender;
import com.github.qcloudsms.SmsSingleSenderResult;
import com.github.qcloudsms.httpclient.HTTPException;
import com.tencentcloudapi.common.Credential;
import com.tencentcloudapi.common.exception.TencentCloudSDKException;
import com.tencentcloudapi.common.profile.ClientProfile;
import com.tencentcloudapi.common.profile.HttpProfile;
import com.tencentcloudapi.sms.v20210111.SmsClient;
import com.tencentcloudapi.sms.v20210111.models.SmsPackagesStatistics;
import com.tencentcloudapi.sms.v20210111.models.SmsPackagesStatisticsRequest;
import com.tencentcloudapi.sms.v20210111.models.SmsPackagesStatisticsResponse;

/**
 * 腾讯云短信发送实现
 *
 * 发送短信沿用原系统的 qcloudsms SDK，查询套餐余量沿用腾讯云 API 3.0 的 SDK。
 */
@Component
public class TencentSmsSender implements SmsSender
{
    private static final Logger log = LoggerFactory.getLogger(TencentSmsSender.class);

    /** 中国大陆国家码 */
    private static final String NATION_CODE = "86";

    /** 套餐查询每页条数，与原系统一致 */
    private static final long PACKAGE_PAGE_SIZE = 20L;

    /** 套餐查询的时间格式，精确到小时。腾讯云接口按北京时间取值，不跟随容器的时区 */
    private static final DateTimeFormatter PACKAGE_TIME_FORMATTER = DateTimeFormatter.ofPattern("yyyyMMddHH")
            .withZone(ZoneId.of("Asia/Shanghai"));

    private final SmsProperties smsProperties;

    public TencentSmsSender(SmsProperties smsProperties)
    {
        this.smsProperties = smsProperties;
    }

    /**
     * 发送短信
     */
    @Override
    public void send(String phonenumber, String[] templateParams)
    {
        SmsProperties.Tencent tencent = smsProperties.getTencent();
        String maskedPhone = mask(phonenumber);
        try
        {
            SmsSingleSender ssender = createSingleSender(tencent.getSdkAppId(), tencent.getAppKey());
            SmsSingleSenderResult result = ssender.sendWithParam(NATION_CODE, phonenumber, tencent.getTemplateId(),
                    templateParams, tencent.getSignName(), "", "");
            if (result == null || result.result != 0)
            {
                log.error("短信发送失败 phonenumber={}, result={}, errMsg={}", maskedPhone,
                        result == null ? null : result.result, result == null ? null : result.errMsg);
                throw new ServiceException("短信发送失败，请稍后重试");
            }
            log.info("短信发送成功 phonenumber={}, sid={}, fee={}", maskedPhone, result.sid, result.fee);
        }
        catch (HTTPException | JSONException | IOException e)
        {
            log.error("短信发送异常 phonenumber={}", maskedPhone, e);
            throw new ServiceException("短信发送失败，请稍后重试");
        }
    }

    /**
     * 查询短信套餐剩余条数，只统计尚未过期的套餐包
     */
    @Override
    public long remainCount()
    {
        SmsProperties.Tencent tencent = smsProperties.getTencent();
        try
        {
            SmsPackagesStatisticsRequest request = new SmsPackagesStatisticsRequest();
            request.setSmsSdkAppId(String.valueOf(tencent.getSdkAppId()));
            request.setLimit(PACKAGE_PAGE_SIZE);
            request.setOffset(0L);
            request.setBeginTime(tencent.getStatisticsBeginTime());
            request.setEndTime(PACKAGE_TIME_FORMATTER.format(Instant.now()));

            SmsPackagesStatisticsResponse response = createSmsClient(tencent).SmsPackagesStatistics(request);

            long now = System.currentTimeMillis() / 1000;
            long remainCount = 0;
            SmsPackagesStatistics[] packages = response.getSmsPackagesStatisticsSet();
            if (packages != null)
            {
                for (SmsPackagesStatistics smsPackage : packages)
                {
                    Long expiredTime = smsPackage.getPackageExpiredTime();
                    if (expiredTime != null && expiredTime > now)
                    {
                        remainCount += Math.max(0,
                                nvl(smsPackage.getPackageAmount()) - nvl(smsPackage.getCurrentUsage()));
                    }
                }
            }
            log.info("短信套餐剩余条数 {}", remainCount);
            return remainCount;
        }
        catch (TencentCloudSDKException e)
        {
            log.error("查询短信套餐余量失败", e);
            throw new ServiceException("查询短信套餐余量失败，请联系管理员");
        }
    }

    /**
     * 创建短信发送器，每次发送新建一个，与原系统的用法一致
     *
     * @param sdkAppId 短信应用 SDK AppID
     * @param appKey 短信应用 AppKey
     * @return 短信发送器
     */
    protected SmsSingleSender createSingleSender(int sdkAppId, String appKey)
    {
        return new SmsSingleSender(sdkAppId, appKey);
    }

    /**
     * 创建套餐查询客户端
     *
     * @param tencent 腾讯云短信配置
     * @return 套餐查询客户端
     */
    protected SmsClient createSmsClient(SmsProperties.Tencent tencent)
    {
        Credential cred = new Credential(tencent.getSecretId(), tencent.getSecretKey());
        HttpProfile httpProfile = new HttpProfile();
        httpProfile.setEndpoint(tencent.getEndpoint());
        ClientProfile clientProfile = new ClientProfile();
        clientProfile.setHttpProfile(httpProfile);
        return new SmsClient(cred, tencent.getRegion(), clientProfile);
    }

    private long nvl(Long value)
    {
        return value == null ? 0 : value;
    }

    /**
     * 手机号脱敏，日志里不输出完整手机号
     */
    private String mask(String phonenumber)
    {
        if (phonenumber == null || phonenumber.length() < 7)
        {
            return "***";
        }
        return phonenumber.substring(0, 3) + "****" + phonenumber.substring(phonenumber.length() - 4);
    }
}
