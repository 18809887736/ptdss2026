package com.cgn.ptds.sms.core.domain.model;

import jakarta.validation.constraints.NotBlank;

/**
 * 校验短信验证码请求
 */
public class SmsCodeCheckBody
{
    /**
     * 手机号
     */
    @NotBlank(message = "手机号不能为空")
    private String phonenumber;

    /**
     * 用户输入的验证码
     */
    @NotBlank(message = "验证码不能为空")
    private String code;

    public String getPhonenumber()
    {
        return phonenumber;
    }

    public void setPhonenumber(String phonenumber)
    {
        this.phonenumber = phonenumber;
    }

    public String getCode()
    {
        return code;
    }

    public void setCode(String code)
    {
        this.code = code;
    }
}
