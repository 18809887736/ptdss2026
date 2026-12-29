package com.cgn.ptds.sms.util;

import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;
import jakarta.servlet.http.HttpServletRequest;

/**
 * 请求方 IP 工具
 */
public class IpUtils
{
    private IpUtils()
    {
    }

    /**
     * 获取当前请求方的 IP，不在 Web 请求里时返回 unknown
     *
     * @param trustProxyHeaders 是否信任反向代理传来的 X-Forwarded-For、X-Real-IP 请求头
     * @return 请求方 IP
     */
    public static String getIpAddr(boolean trustProxyHeaders)
    {
        if (RequestContextHolder.getRequestAttributes() instanceof ServletRequestAttributes attributes)
        {
            return getIpAddr(attributes.getRequest(), trustProxyHeaders);
        }
        return "unknown";
    }

    /**
     * 获取请求方的 IP
     *
     * 代理请求头可以被调用方随意伪造，所以只有本服务确实放在可信的反向代理后面时才应该信任它；
     * 否则一律取 TCP 连接对端的地址。
     *
     * @param request 请求
     * @param trustProxyHeaders 是否信任反向代理传来的 X-Forwarded-For、X-Real-IP 请求头
     * @return 请求方 IP
     */
    public static String getIpAddr(HttpServletRequest request, boolean trustProxyHeaders)
    {
        if (trustProxyHeaders)
        {
            String ip = firstIp(request.getHeader("X-Forwarded-For"));
            if (ip == null)
            {
                ip = firstIp(request.getHeader("X-Real-IP"));
            }
            if (ip != null)
            {
                return ip;
            }
        }
        return request.getRemoteAddr();
    }

    /**
     * X-Forwarded-For 的格式是 "调用方, 代理1, 代理2"，取第一个
     */
    private static String firstIp(String header)
    {
        if (header == null || header.isBlank())
        {
            return null;
        }
        String ip = header.split(",")[0].trim();
        return ip.isEmpty() ? null : ip;
    }
}
