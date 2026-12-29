package com.cgn.ptds.sms.config.properties;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import java.util.ArrayList;
import java.util.List;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;
import org.springframework.validation.annotation.Validated;

/**
 * 短信服务配置，对应 application.yml 里 sms 开头的配置项
 */
@Component
@Validated
@ConfigurationProperties(prefix = "sms")
public class SmsProperties
{
    /** 管理令牌。请求头 Authorization: Bearer <令牌> 与它一致时，才能访问需要授权的接口 */
    private String adminToken;

    /** 是否信任反向代理传来的 X-Forwarded-For、X-Real-IP 请求头。本服务直接对外时保持 false，放在 Nginx 等代理后面时改为 true */
    private boolean trustProxyHeaders = false;

    /** 是否启用短信功能 */
    private boolean enabled = false;

    /** 腾讯云短信 */
    private Tencent tencent = new Tencent();

    /** 浏览器跨源（CORS）访问配置 */
    private Cors cors = new Cors();

    /** 验证码有效期（分钟） */
    @Min(1)
    private int codeExpireMinutes = 120;

    /** 同一手机号两次发送验证码的最短间隔（秒），0 表示不限制 */
    @Min(0)
    private int sendIntervalSeconds = 60;

    /** 验证码位数 */
    @Min(4)
    @Max(9)
    private int codeLength = 6;

    /** 同一验证码允许输错的最多次数，达到后验证码作废，0 表示不限制 */
    @Min(0)
    private int maxErrorCount = 5;

    public String getAdminToken()
    {
        return adminToken;
    }

    public void setAdminToken(String adminToken)
    {
        this.adminToken = adminToken;
    }

    public boolean isTrustProxyHeaders()
    {
        return trustProxyHeaders;
    }

    public void setTrustProxyHeaders(boolean trustProxyHeaders)
    {
        this.trustProxyHeaders = trustProxyHeaders;
    }

    public boolean isEnabled()
    {
        return enabled;
    }

    public void setEnabled(boolean enabled)
    {
        this.enabled = enabled;
    }

    public Tencent getTencent()
    {
        return tencent;
    }

    public void setTencent(Tencent tencent)
    {
        this.tencent = tencent;
    }

    public Cors getCors()
    {
        return cors;
    }

    public void setCors(Cors cors)
    {
        this.cors = cors;
    }

    public int getCodeExpireMinutes()
    {
        return codeExpireMinutes;
    }

    public void setCodeExpireMinutes(int codeExpireMinutes)
    {
        this.codeExpireMinutes = codeExpireMinutes;
    }

    public int getSendIntervalSeconds()
    {
        return sendIntervalSeconds;
    }

    public void setSendIntervalSeconds(int sendIntervalSeconds)
    {
        this.sendIntervalSeconds = sendIntervalSeconds;
    }

    public int getCodeLength()
    {
        return codeLength;
    }

    public void setCodeLength(int codeLength)
    {
        this.codeLength = codeLength;
    }

    public int getMaxErrorCount()
    {
        return maxErrorCount;
    }

    public void setMaxErrorCount(int maxErrorCount)
    {
        this.maxErrorCount = maxErrorCount;
    }

    /**
     * 腾讯云短信配置
     */
    public static class Tencent
    {
        /** 短信应用 SDK AppID */
        private Integer sdkAppId;

        /** 短信应用 AppKey，发送短信用 */
        private String appKey;

        /** 验证码短信模板 ID，模板只需一个参数（验证码） */
        private Integer templateId;

        /** 短信签名内容 */
        private String signName;

        /** 查询套餐余量用的接口密钥 SecretId */
        private String secretId;

        /** 查询套餐余量用的接口密钥 SecretKey */
        private String secretKey;

        /** 接口地域。腾讯云短信不区分地域，保持默认即可 */
        private String region = "ap-guangzhou";

        /** 接口域名 */
        private String endpoint = "sms.tencentcloudapi.com";

        /** 套餐查询的起始时间（yyyyMMddHH，北京时间），与原系统保持一致 */
        private String statisticsBeginTime = "2021031511";

        public Integer getSdkAppId()
        {
            return sdkAppId;
        }

        public void setSdkAppId(Integer sdkAppId)
        {
            this.sdkAppId = sdkAppId;
        }

        public String getAppKey()
        {
            return appKey;
        }

        public void setAppKey(String appKey)
        {
            this.appKey = appKey;
        }

        public Integer getTemplateId()
        {
            return templateId;
        }

        public void setTemplateId(Integer templateId)
        {
            this.templateId = templateId;
        }

        public String getSignName()
        {
            return signName;
        }

        public void setSignName(String signName)
        {
            this.signName = signName;
        }

        public String getSecretId()
        {
            return secretId;
        }

        public void setSecretId(String secretId)
        {
            this.secretId = secretId;
        }

        public String getSecretKey()
        {
            return secretKey;
        }

        public void setSecretKey(String secretKey)
        {
            this.secretKey = secretKey;
        }

        public String getRegion()
        {
            return region;
        }

        public void setRegion(String region)
        {
            this.region = region;
        }

        public String getEndpoint()
        {
            return endpoint;
        }

        public void setEndpoint(String endpoint)
        {
            this.endpoint = endpoint;
        }

        public String getStatisticsBeginTime()
        {
            return statisticsBeginTime;
        }

        public void setStatisticsBeginTime(String statisticsBeginTime)
        {
            this.statisticsBeginTime = statisticsBeginTime;
        }

        /**
         * 发送短信所需的配置是否齐全
         *
         * @return 是否齐全
         */
        public boolean isSendConfigured()
        {
            return sdkAppId != null && hasText(appKey) && templateId != null && hasText(signName);
        }

        /**
         * 查询套餐余量所需的配置是否齐全
         *
         * @return 是否齐全
         */
        public boolean isStatisticsConfigured()
        {
            return sdkAppId != null && hasText(secretId) && hasText(secretKey);
        }

        private static boolean hasText(String value)
        {
            return value != null && !value.isBlank();
        }
    }

    /**
     * 跨域（CORS）配置
     */
    public static class Cors
    {
        /** 允许跨源访问的来源列表。为空表示不启用（接口行为与未配置时完全一样），"*" 表示允许任意来源 */
        private List<String> allowedOrigins = new ArrayList<>();

        public List<String> getAllowedOrigins()
        {
            return allowedOrigins;
        }

        public void setAllowedOrigins(List<String> allowedOrigins)
        {
            this.allowedOrigins = allowedOrigins;
        }

        /**
         * 是否配置了允许跨源的来源（忽略首尾空格后仍有条目）
         *
         * @return 是否配置了
         */
        public boolean isConfigured()
        {
            return allowedOrigins.stream().anyMatch(origin -> !origin.isBlank());
        }
    }
}
