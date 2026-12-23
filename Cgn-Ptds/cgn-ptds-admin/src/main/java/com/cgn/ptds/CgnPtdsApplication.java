package com.cgn.ptds;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.autoconfigure.jdbc.DataSourceAutoConfiguration;

/**
 * 启动程序
 * 
 * @author ruoyi
 */
@SpringBootApplication(exclude = { DataSourceAutoConfiguration.class })
public class CgnPtdsApplication
{
    public static void main(String[] args)
    {
        // System.setProperty("spring.devtools.restart.enabled", "false");
        SpringApplication.run(CgnPtdsApplication.class, args);
        System.out.println("⚡(♥◠‿◠)ﾉﾞ  中广核电力交易辅助决策系统启动成功   ლ(´ڡ`ლ)ﾞ  \n" +
                "       ⚡\n" +
                "      ⚡⚡\n" +
                "     ⚡⚡⚡\n" +
                "    ⚡⚡⚡⚡⚡⚡⚡⚡\n" +
                "       ⚡⚡⚡⚡\n" +
                "      ⚡⚡⚡\n" +
                "     ⚡⚡\n" +
                "    ⚡\n" );

    }
}
