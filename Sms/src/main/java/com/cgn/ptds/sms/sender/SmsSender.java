package com.cgn.ptds.sms.sender;

/**
 * 短信发送接口，屏蔽具体短信服务商
 */
public interface SmsSender
{
    /**
     * 使用配置的模板和签名发送短信
     *
     * @param phonenumber 手机号
     * @param templateParams 模板参数
     */
    public void send(String phonenumber, String[] templateParams);

    /**
     * 查询短信套餐剩余条数
     *
     * @return 剩余条数
     */
    public long remainCount();
}
