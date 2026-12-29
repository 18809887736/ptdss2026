package com.cgn.ptds.sms;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * 短信服务启动程序
 */
@SpringBootApplication
public class SmsApplication
{
    public static void main(String[] args)
    {
        SpringApplication.run(SmsApplication.class, args);
    }
}
