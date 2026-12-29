package com.cgn.ptds.sms.core.domain.model;

import jakarta.validation.constraints.NotBlank;

/**
 * 发送短信验证码请求
 */
public class SmsCodeBody
{
    /**
     * 手机号
     */
    @NotBlank(message = "手机号不能为空")
    private String phonenumber;

    public String getPhonenumber()
    {
        return phonenumber;
    }

    public void setPhonenumber(String phonenumber)
    {
        this.phonenumber = phonenumber;
    }
}
