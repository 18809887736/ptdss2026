package com.cgn.ptds.sms.service.impl;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.concurrent.TimeUnit;
import java.util.regex.Pattern;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.data.redis.core.ValueOperations;
import org.springframework.stereotype.Service;
import com.cgn.ptds.sms.config.properties.SmsProperties;
import com.cgn.ptds.sms.constant.CacheConstants;
import com.cgn.ptds.sms.exception.ServiceException;
import com.cgn.ptds.sms.sender.SmsSender;
import com.cgn.ptds.sms.service.ISmsService;

/**
 * 短信验证码 服务层实现
 *
 * 验证码保存在 Redis 中并带过期时间，到期自动删除，不需要像原系统那样用定时任务清理 sms 表。
 */
@Service
public class SmsServiceImpl implements ISmsService
{
    private static final Logger log = LoggerFactory.getLogger(SmsServiceImpl.class);

    private static final SecureRandom RANDOM = new SecureRandom();

    /** 中国大陆手机号 */
    private static final Pattern MOBILE_PHONE_PATTERN = Pattern.compile("^1[3-9]\\d{9}$");

    private final SmsProperties smsProperties;

    private final SmsSender smsSender;

    private final StringRedisTemplate redisTemplate;

    public SmsServiceImpl(SmsProperties smsProperties, SmsSender smsSender, StringRedisTemplate redisTemplate)
    {
        this.smsProperties = smsProperties;
        this.smsSender = smsSender;
        this.redisTemplate = redisTemplate;
    }

    /**
     * 短信功能是否启用
     */
    @Override
    public boolean isEnabled()
    {
        return smsProperties.isEnabled();
    }

    /**
     * 发送验证码短信并保存验证码
     */
    @Override
    public void sendCode(String phonenumber)
    {
        String phone = checkPhonenumber(phonenumber);
        if (!smsProperties.isEnabled())
        {
            throw new ServiceException("短信服务未启用");
        }
        if (!smsProperties.getTencent().isSendConfigured())
        {
            log.error("短信服务配置不完整，请检查 sms.tencent 开头的 SDK AppID、AppKey、模板 ID 和签名配置");
            throw new ServiceException("短信服务配置不完整，请联系管理员");
        }

        ValueOperations<String, String> ops = redisTemplate.opsForValue();
        int interval = smsProperties.getSendIntervalSeconds();
        // 间隔限制先占位再发送，同一手机号同时发来的多个请求也只会发出一条短信
        String limitKey = interval > 0 ? CacheConstants.SMS_CODE_LIMIT_KEY + phone : null;
        if (limitKey != null && !Boolean.TRUE.equals(ops.setIfAbsent(limitKey, String.valueOf(interval), interval, TimeUnit.SECONDS)))
        {
            throw new ServiceException("验证码发送过于频繁，请稍后再试");
        }

        String code = generateCode();
        try
        {
            smsSender.send(phone, new String[] { code });
        }
        catch (RuntimeException e)
        {
            // 发送失败时解除间隔限制，用户可以立即重试
            if (limitKey != null)
            {
                redisTemplate.delete(limitKey);
            }
            throw e;
        }
        // 发送成功后再保存验证码，发送失败时旧的验证码不受影响
        ops.set(CacheConstants.SMS_CODE_KEY + phone, code, smsProperties.getCodeExpireMinutes(), TimeUnit.MINUTES);
        redisTemplate.delete(CacheConstants.SMS_CODE_ERR_CNT_KEY + phone);
    }

    /**
     * 校验验证码。校验通过后验证码立即失效，不通过则抛出业务异常
     */
    @Override
    public void validateCode(String phonenumber, String code)
    {
        String phone = checkPhonenumber(phonenumber);
        if (code == null || code.isBlank())
        {
            throw new ServiceException("验证码不能为空");
        }

        ValueOperations<String, String> ops = redisTemplate.opsForValue();
        String codeKey = CacheConstants.SMS_CODE_KEY + phone;
        String cachedCode = ops.get(codeKey);
        if (cachedCode == null)
        {
            throw new ServiceException("验证码已失效，请重新获取");
        }
        if (!MessageDigest.isEqual(cachedCode.getBytes(StandardCharsets.UTF_8), code.getBytes(StandardCharsets.UTF_8)))
        {
            // 总会抛出异常
            recordError(ops, codeKey, phone);
        }
        redisTemplate.delete(codeKey);
        redisTemplate.delete(CacheConstants.SMS_CODE_ERR_CNT_KEY + phone);
    }

    /**
     * 查询短信套餐剩余条数
     */
    @Override
    public long remainCount()
    {
        if (!smsProperties.isEnabled() || !smsProperties.getTencent().isStatisticsConfigured())
        {
            throw new ServiceException("短信服务未启用或配置不完整");
        }
        return smsSender.remainCount();
    }

    /**
     * 记录一次校验错误，输错次数达到上限时验证码作废
     */
    private void recordError(ValueOperations<String, String> ops, String codeKey, String phone)
    {
        int maxErrorCount = smsProperties.getMaxErrorCount();
        if (maxErrorCount <= 0)
        {
            throw new ServiceException("验证码错误");
        }
        String errKey = CacheConstants.SMS_CODE_ERR_CNT_KEY + phone;
        Long errorCount = ops.increment(errKey);
        if (errorCount != null && errorCount == 1)
        {
            redisTemplate.expire(errKey, smsProperties.getCodeExpireMinutes(), TimeUnit.MINUTES);
        }
        if (errorCount == null || errorCount >= maxErrorCount)
        {
            redisTemplate.delete(codeKey);
            redisTemplate.delete(errKey);
            throw new ServiceException("验证码错误次数过多，请重新获取");
        }
        throw new ServiceException("验证码错误");
    }

    /**
     * 校验手机号格式并去掉首尾空格
     */
    private String checkPhonenumber(String phonenumber)
    {
        String phone = phonenumber == null ? "" : phonenumber.trim();
        if (phone.isEmpty())
        {
            throw new ServiceException("手机号不能为空");
        }
        if (!MOBILE_PHONE_PATTERN.matcher(phone).matches())
        {
            throw new ServiceException("手机号格式不正确");
        }
        return phone;
    }

    /**
     * 生成数字验证码，不足位数时前面补 0
     */
    private String generateCode()
    {
        int length = smsProperties.getCodeLength();
        return String.format("%0" + length + "d", RANDOM.nextInt((int) Math.pow(10, length)));
    }
}
