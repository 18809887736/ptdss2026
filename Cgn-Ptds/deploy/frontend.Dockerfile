# syntax=docker/dockerfile:1
# Cgn-Ptds 前端镜像：第一阶段用 Node 构建 cgn-ptds-ui，第二阶段用 Nginx 提供静态页面并把接口请求转给后端。
# 构建上下文是仓库根目录 Cgn-Ptds/（见 compose.build.yml），本文件放在 deploy/ 下。
ARG NODE_IMAGE=node:22-alpine
ARG NGINX_IMAGE=nginx:stable-alpine

FROM ${NODE_IMAGE} AS build
ARG NPM_REGISTRY=https://registry.npmmirror.com
# 使用国内 npm 源；把 NPM_REGISTRY 设为空字符串则改用官方源
ENV CI=true
RUN if [ -n "$NPM_REGISTRY" ]; then npm config set registry "$NPM_REGISTRY"; fi
WORKDIR /app
COPY cgn-ptds-ui/ . .
# npm 缓存放在 /root/.npm，多次构建之间保留
RUN --mount=type=cache,target=/root/.npm \
    npm install --no-audit --no-fund
# 产物目录由 vite.config.js 决定（dist）；没有 index.html 就让构建失败
RUN npm run build:prod \
    && test -f dist/index.html

FROM ${NGINX_IMAGE}
# 模板里的 ${API_PREFIX}、${BACKEND_UPSTREAM} 由 Nginx 镜像启动时用环境变量替换
ENV API_PREFIX=/prod-api \
    BACKEND_UPSTREAM=http://backend:8080
COPY deploy/nginx/default.conf.template /etc/nginx/templates/default.conf.template
RUN rm -f /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 80
