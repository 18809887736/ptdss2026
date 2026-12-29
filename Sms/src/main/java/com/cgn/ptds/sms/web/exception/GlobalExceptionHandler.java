package com.cgn.ptds.sms.web.exception;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.web.HttpRequestMethodNotSupportedException;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.servlet.resource.NoResourceFoundException;
import com.cgn.ptds.sms.core.domain.AjaxResult;
import com.cgn.ptds.sms.exception.ServiceException;

/**
 * 全局异常处理器（改写自若依的 GlobalExceptionHandler）
 *
 * 所有接口出错时 HTTP 状态码仍是 200，错误放在返回结构的 code 和 msg 里，与 Cgn-Ptds 主应用一致。
 *
 * @author ruoyi
 */
@RestControllerAdvice
public class GlobalExceptionHandler
{
    private static final Logger log = LoggerFactory.getLogger(GlobalExceptionHandler.class);

    /**
     * 业务异常：提示信息可以直接给调用方看
     */
    @ExceptionHandler(ServiceException.class)
    public AjaxResult handleServiceException(ServiceException e)
    {
        log.warn("请求被拒绝：{}", e.getMessage());
        return AjaxResult.error(e.getMessage());
    }

    /**
     * 请求体不符合参数校验规则
     */
    @ExceptionHandler(MethodArgumentNotValidException.class)
    public AjaxResult handleMethodArgumentNotValidException(MethodArgumentNotValidException e)
    {
        String message = e.getBindingResult().getFieldError() == null ? "参数校验失败"
                : e.getBindingResult().getFieldError().getDefaultMessage();
        log.warn("参数校验失败：{}", message);
        return AjaxResult.error(message);
    }

    /**
     * 请求体不是合法的 JSON
     */
    @ExceptionHandler(HttpMessageNotReadableException.class)
    public AjaxResult handleHttpMessageNotReadableException(HttpMessageNotReadableException e)
    {
        log.warn("请求体无法解析：{}", e.getMessage());
        return AjaxResult.error("请求体必须是合法的 JSON");
    }

    /**
     * 请求方式不支持
     */
    @ExceptionHandler(HttpRequestMethodNotSupportedException.class)
    public AjaxResult handleHttpRequestMethodNotSupportedException(HttpRequestMethodNotSupportedException e)
    {
        return AjaxResult.error("不支持的请求方式：" + e.getMethod());
    }

    /**
     * 请求的接口不存在
     */
    @ExceptionHandler(NoResourceFoundException.class)
    public AjaxResult handleNoResourceFoundException(NoResourceFoundException e)
    {
        return AjaxResult.error(HttpStatus.NOT_FOUND.value(), "接口不存在");
    }

    /**
     * 其他未预期的异常：详细原因只记日志，不返回给调用方
     */
    @ExceptionHandler(Exception.class)
    public AjaxResult handleException(Exception e)
    {
        log.error("发生未知异常", e);
        return AjaxResult.error("系统异常，请联系管理员");
    }
}
