package com.cgn.ptds.sms.exception;

/**
 * 业务异常：由接口统一转换成失败的返回结构，提示信息可以直接给调用方看
 */
public class ServiceException extends RuntimeException
{
    private static final long serialVersionUID = 1L;

    public ServiceException(String message)
    {
        super(message);
    }
}
