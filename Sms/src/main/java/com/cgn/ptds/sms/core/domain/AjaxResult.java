package com.cgn.ptds.sms.core.domain;

import org.springframework.http.HttpStatus;
import com.fasterxml.jackson.annotation.JsonInclude;

/**
 * 接口统一返回结构：code 为状态码（200 成功，500 失败），msg 为提示信息，data 为数据
 *
 * 结构与 Cgn-Ptds 主应用的返回一致，方便前端或主应用按同样的方式解析。
 */
@JsonInclude(JsonInclude.Include.NON_NULL)
public class AjaxResult
{
    /** 成功状态码 */
    public static final int SUCCESS = HttpStatus.OK.value();

    /** 失败状态码 */
    public static final int ERROR = HttpStatus.INTERNAL_SERVER_ERROR.value();

    /** 未认证 */
    public static final int UNAUTHORIZED = HttpStatus.UNAUTHORIZED.value();

    private int code;

    private String msg;

    private Object data;

    private AjaxResult(int code, String msg, Object data)
    {
        this.code = code;
        this.msg = msg;
        this.data = data;
    }

    /**
     * 返回成功消息
     */
    public static AjaxResult success()
    {
        return new AjaxResult(SUCCESS, "操作成功", null);
    }

    /**
     * 返回成功消息，附带数据
     */
    public static AjaxResult success(Object data)
    {
        return new AjaxResult(SUCCESS, "操作成功", data);
    }

    /**
     * 返回失败消息
     */
    public static AjaxResult error(String msg)
    {
        return new AjaxResult(ERROR, msg, null);
    }

    /**
     * 返回指定状态码的失败消息
     */
    public static AjaxResult error(int code, String msg)
    {
        return new AjaxResult(code, msg, null);
    }

    public int getCode()
    {
        return code;
    }

    public String getMsg()
    {
        return msg;
    }

    public Object getData()
    {
        return data;
    }
}
