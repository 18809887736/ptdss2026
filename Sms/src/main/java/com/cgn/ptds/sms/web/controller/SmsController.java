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
    /**
     * GET /sms/sendCode 返回的演示页。自包含单文件，与接口同源，页面里的 fetch 不依赖 CORS 配置
     */
    private static final String DEMO_PAGE = """
            <!doctype html>
            <html lang="zh">
            <head>
            <meta charset="utf-8">
            <meta name="viewport" content="width=device-width,initial-scale=1">
            <title>短信发送接口演示</title>
            <style>
              body { font-family:system-ui,'Microsoft YaHei',sans-serif; background:#f5f6f8; color:#24292f; margin:0; padding:36px; }
              h1 { font-size:21px; margin:0 0 4px; }
              .sub { color:#6a737d; font-size:14px; margin-bottom:24px; }
              .card { background:#fff; border:1px solid #d8dee4; border-radius:8px; padding:16px 20px; margin:14px 0; max-width:760px; }
              .label { color:#0969da; font-size:14px; margin-bottom:8px; }
              pre { font-family:Consolas,monospace; font-size:16px; white-space:pre-wrap; margin:0; }
              .muted { color:#8b949e; }
              input { font-size:15px; padding:6px 10px; width:180px; border:1px solid #d8dee4; border-radius:6px; }
              button { font-size:15px; padding:6px 18px; margin-left:8px; border:0; border-radius:6px; background:#0969da; color:#fff; cursor:pointer; }
              small { color:#8b949e; font-size:12px; }
            </style>
            </head>
            <body>
            <h1>POST /sms/sendCode 浏览器演示</h1>
            <div class="sub">本页面由短信服务自身返回。页面里的 JavaScript 用 fetch 发出真正的 POST 请求，返回结果原样显示。</div>

            <div class="card">
              <div class="label">页面打开时已自动发出的真实请求：手机号 0000000000（格式不合法）</div>
              <pre id="auto" class="muted">请求中…</pre>
            </div>

            <div class="card">
              <div class="label">换成别的号码再试。格式合法时会走真实发送流程：服务端已启用短信时，该号码会收到验证码短信（产生费用，同一手机号 60 秒只能发一次）；未启用或密钥未配时返回相应提示，不会产生费用</div>
              <input id="phone" value="13800138000" maxlength="11">
              <button onclick="call(document.getElementById('phone').value.trim(), document.getElementById('out'))">发送</button>
              <pre id="out" class="muted">还没发送</pre>
            </div>

            <p><small>GET 打开本页面不会发送短信；发送接口只接受 POST，且有每手机号 60 秒、每 IP 每分钟 10 次的限制。响应 code=200 只表示腾讯云受理成功，短信是否到达以手机实际收到为准。</small></p>

            <script>
            async function call(phone, el) {
              el.textContent = '请求中…';
              try {
                const r = await fetch('/sms/sendCode', {
                  method: 'POST',
                  headers: { 'Content-Type': 'application/json' },
                  body: JSON.stringify({ phonenumber: phone })
                });
                const j = await r.json();
                el.textContent = 'HTTP ' + r.status + '   ' + JSON.stringify(j);
              } catch (e) {
                el.textContent = '请求失败：' + e;
              }
            }
            call('0000000000', document.getElementById('auto'));
            </script>
            </body>
            </html>
            """;

    private final ISmsService smsService;

    public SmsController(ISmsService smsService)
    {
        this.smsService = smsService;
    }

    /**
     * 内置演示页。浏览器地址栏只能发 GET，直接打开 /sms/sendCode 时返回这个自包含页面：
     * 页面加载后自动发出一次真实请求（格式不合法的手机号，不会产生任何副作用），
     * 页面里的 JavaScript 再用 fetch 发出真正的 POST 并显示返回结果。
     * GET 本身不会发送短信，发送仍只接受 POST。
     */
    @GetMapping(value = "/sendCode", produces = "text/html;charset=UTF-8")
    public String sendCodeDemoPage()
    {
        return DEMO_PAGE;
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
