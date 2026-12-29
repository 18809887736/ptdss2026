package com.cgn.ptds.sms.web.controller;

import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import com.cgn.ptds.sms.annotation.RateLimiter;
import com.cgn.ptds.sms.constant.CacheConstants;
import com.cgn.ptds.sms.core.domain.AjaxResult;
import com.cgn.ptds.sms.core.domain.model.SmsCodeBody;
import com.cgn.ptds.sms.core.domain.model.SmsCodeCheckBody;
import com.cgn.ptds.sms.enums.LimitType;
import com.cgn.ptds.sms.service.ISmsService;

/**
 * 短信接口
 *
 * 自 StudentSystem2025 的 SmsController 迁移而来，接口对应关系如下：
 * <ul>
 * <li>POST /sendSmsCode → POST /sms/sendCode：验证码改由服务端生成，请求体只需要手机号</li>
 * <li>GET /getStudentUpdateq → GET /sms/remainCount：改为需要携带管理令牌</li>
 * <li>/signUpLogin 里的验证码比对 → POST /sms/validateCode：独立出来，由业务后端调用，需要管理令牌</li>
 * </ul>
 */
@RestController
@RequestMapping("/sms")
public class SmsController
{
    private final ISmsService smsService;

    public SmsController(ISmsService smsService)
    {
        this.smsService = smsService;
    }

    /**
     * 发送验证码短信。不需要登录，按请求方 IP 限流
     */
    @RateLimiter(key = CacheConstants.RATE_LIMIT_KEY + "sms_send_code", time = 60, count = 10, limitType = LimitType.IP)
    @PostMapping("/sendCode")
    public AjaxResult sendCode(@Validated @RequestBody SmsCodeBody smsCodeBody)
    {
        smsService.sendCode(smsCodeBody.getPhonenumber());
        return AjaxResult.success();
    }

    /**
     * 查询短信套餐剩余条数。需要携带管理令牌
     */
    @GetMapping("/remainCount")
    public AjaxResult remainCount()
    {
        return AjaxResult.success(smsService.remainCount());
    }

    /**
     * 校验验证码。需要携带管理令牌，由业务后端在用户提交验证码后调用；校验通过后验证码立即失效
     */
    @PostMapping("/validateCode")
    public AjaxResult validateCode(@Validated @RequestBody SmsCodeCheckBody smsCodeCheckBody)
    {
        smsService.validateCode(smsCodeCheckBody.getPhonenumber(), smsCodeCheckBody.getCode());
        return AjaxResult.success();
    }
}
