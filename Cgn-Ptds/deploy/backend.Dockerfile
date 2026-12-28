# syntax=docker/dockerfile:1
# Cgn-Ptds 后端镜像：第一阶段用 Maven 和 JDK 17 构建，第二阶段只保留 JRE 17 和可运行的 jar。
# 构建上下文是仓库根目录 Cgn-Ptds/（见 compose.build.yml），本文件放在 deploy/ 下。
ARG MAVEN_IMAGE=maven:3.9-eclipse-temurin-17
ARG JRE_IMAGE=eclipse-temurin:17-jre

FROM ${MAVEN_IMAGE} AS build
ARG MAVEN_MIRROR_URL=https://maven.aliyun.com/repository/public
# 使用国内 Maven 镜像源；把 MAVEN_MIRROR_URL 设为空字符串则改用 Maven 中央仓库
RUN if [ -n "$MAVEN_MIRROR_URL" ]; then mkdir -p /root/.m2 && printf '%s\n' \
        '<?xml version="1.0" encoding="UTF-8"?>' \
        '<settings xmlns="http://maven.apache.org/SETTINGS/1.0.0">' \
        '  <mirrors>' \
        '    <mirror>' \
        '      <id>mirror</id>' \
        '      <mirrorOf>central</mirrorOf>' \
        '      <url>'"$MAVEN_MIRROR_URL"'</url>' \
        '    </mirror>' \
        '  </mirrors>' \
        '</settings>' > /root/.m2/settings.xml; \
    fi
WORKDIR /build
COPY . .
# Maven 的本地仓库放在缓存里，多次构建之间保留，不必重复下载依赖
RUN --mount=type=cache,target=/root/.m2/repository \
    mvn -B -ntp package -DskipTests

FROM ${JRE_IMAGE}
ARG UBUNTU_MIRROR=mirrors.aliyun.com
ENV TZ=Asia/Shanghai \
    JAVA_OPTS="-Xms512m -Xmx1024m"
# 验证码用 AWT 绘制文字，镜像里没有字体会报错。基础镜像自带字体时跳过这一步；
# 缺字体时才安装，软件源可换成国内镜像。
RUN if fc-list 2>/dev/null | grep -q .; then \
        echo "fonts already present"; \
    else \
        if [ -n "$UBUNTU_MIRROR" ]; then \
            find /etc/apt -type f \( -name 'sources.list' -o -name '*.sources' \) -exec sed -i \
                -e "s#http://archive.ubuntu.com/ubuntu#https://$UBUNTU_MIRROR/ubuntu#g" \
                -e "s#http://security.ubuntu.com/ubuntu#https://$UBUNTU_MIRROR/ubuntu#g" {} + ; \
        fi \
        && apt-get update \
        && apt-get install -y --no-install-recommends fontconfig fonts-dejavu-core \
        && rm -rf /var/lib/apt/lists/*; \
    fi \
    && ln -snf "/usr/share/zoneinfo/$TZ" /etc/localtime \
    && echo "$TZ" > /etc/timezone
WORKDIR /app
RUN mkdir -p /app/upload /home/cgn-ptds/logs
COPY --from=build /build/cgn-ptds-admin/target/cgn-ptds-admin.jar /app/app.jar
EXPOSE 8080
# JVM 参数由 compose 里的 JAVA_OPTS 覆盖
ENTRYPOINT ["sh", "-c", "exec java $JAVA_OPTS -Djava.security.egd=file:/dev/./urandom -Djava.awt.headless=true -jar /app/app.jar"]
