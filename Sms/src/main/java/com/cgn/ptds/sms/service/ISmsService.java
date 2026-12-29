package com.cgn.ptds.sms.service;

/**
 * 短信验证码 服务层
 */
public interface ISmsService
{
    /**
     * 短信功能是否启用
     *
     * @return 是否启用
     */
    public boolean isEnabled();

    /**
     * 发送验证码短信并保存验证码
     *
     * @param phonenumber 手机号
     */
    public void sendCode(String phonenumber);

    /**
     * 校验验证码。校验通过后验证码立即失效，不通过则抛出业务异常
     *
     * @param phonenumber 手机号
     * @param code 用户输入的验证码
     */
    public void validateCode(String phonenumber, String code);

    /**
     * 查询短信套餐剩余条数
     *
     * @return 剩余条数
     */
    public long remainCount();
}
