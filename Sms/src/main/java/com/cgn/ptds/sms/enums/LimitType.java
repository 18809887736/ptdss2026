package com.cgn.ptds.sms.enums;

/**
 * 限流类型
 */
public enum LimitType
{
    /**
     * 全局限流：所有请求共用一个计数
     */
    DEFAULT,

    /**
     * 按请求方 IP 限流
     */
    IP
}
