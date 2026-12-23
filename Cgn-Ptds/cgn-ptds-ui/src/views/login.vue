<template>
  <div class="login">
    <!-- 背景粒子连线动画 -->
    <particle-network class="bg-layer" />
    <!-- 左上角 logo -->
    <img :src="logo" class="login-logo" alt="" />
    <!-- 左侧系统介绍 -->
    <div class="login-hero">
      <h1 class="hero-title">中广核电力交易<br />辅助决策系统</h1>
      <div class="hero-divider"><i></i></div>
      <p class="hero-slogan">让交易更智能，让决策更从容</p>
    </div>
    <el-form ref="loginRef" :model="loginForm" :rules="loginRules" class="login-form">
      <h3 class="title">用户登录</h3>
      <el-form-item prop="username">
        <el-input
          v-model="loginForm.username"
          type="text"
          size="large"
          auto-complete="off"
          placeholder="账号"
        >
          <template #prefix>
            <svg-icon icon-class="user" class="input-icon" />
          </template>
        </el-input>
      </el-form-item>
      <el-form-item prop="password">
        <el-input
          v-model="loginForm.password"
          type="password"
          size="large"
          auto-complete="off"
          placeholder="密码"
          @keyup.enter="handleLogin"
        >
          <template #prefix>
            <svg-icon icon-class="password" class="input-icon" />
          </template>
        </el-input>
      </el-form-item>
      <el-form-item prop="code" v-if="captchaEnabled">
        <el-input
          v-model="loginForm.code"
          size="large"
          auto-complete="off"
          placeholder="验证码"
          style="width: 63%"
          @keyup.enter="handleLogin"
        >
          <template #prefix>
            <svg-icon icon-class="validCode" class="input-icon" />
          </template>
        </el-input>
        <div class="login-code">
          <img :src="codeUrl" @click="getCode" class="login-code-img" />
        </div>
      </el-form-item>
      <div class="row-remember">
        <el-checkbox v-model="loginForm.rememberMe">记住密码</el-checkbox>
        <div style="float: right;" v-if="register">
          <router-link class="link-type" :to="'/register'">立即注册</router-link>
        </div>
      </div>
      <el-form-item style="width:100%;">
        <el-button
          :loading="loading"
          size="large"
          type="primary"
          style="width:100%;"
          @click.prevent="handleLogin"
        >
          <span v-if="!loading">登 录</span>
          <span v-else>登 录 中...</span>
        </el-button>
      </el-form-item>
    </el-form>
    <div class="el-login-footer">
      <span>{{ footerContent }}</span>
    </div>
  </div>
</template>

<script setup>
import { getCodeImg } from "@/api/login"
import Cookies from "js-cookie"
import { encrypt, decrypt } from "@/utils/jsencrypt"
import useUserStore from '@/store/modules/user'
import defaultSettings from '@/settings'
import ParticleNetwork from '@/components/ParticleNetwork'
import logo from '@/assets/logo/logo.png'
import { ref, watch, getCurrentInstance } from 'vue'
import { useRoute, useRouter } from 'vue-router'

const title = import.meta.env.VITE_APP_TITLE
const footerContent = defaultSettings.footerContent
const userStore = useUserStore()
const route = useRoute()
const router = useRouter()
const { proxy } = getCurrentInstance()

const loginForm = ref({
  username: "admin",
  password: "admin123",
  rememberMe: false,
  code: "",
  uuid: ""
})

const loginRules = {
  username: [{ required: true, trigger: "blur", message: "请输入您的账号" }],
  password: [{ required: true, trigger: "blur", message: "请输入您的密码" }],
  code: [{ required: true, trigger: "change", message: "请输入验证码" }]
}

const codeUrl = ref("")
const loading = ref(false)
const captchaEnabled = ref(true)
const register = ref(false)
const redirect = ref(undefined)

watch(route, (newRoute) => {
  redirect.value = newRoute.query && newRoute.query.redirect
}, { immediate: true })

function handleLogin() {
  proxy.$refs.loginRef.validate(valid => {
    if (valid) {
      loading.value = true
      if (loginForm.value.rememberMe) {
        Cookies.set("username", loginForm.value.username, { expires: 30 })
        Cookies.set("password", encrypt(loginForm.value.password), { expires: 30 })
        Cookies.set("rememberMe", loginForm.value.rememberMe, { expires: 30 })
      } else {
        Cookies.remove("username")
        Cookies.remove("password")
        Cookies.remove("rememberMe")
      }
      userStore.login(loginForm.value).then(() => {
        const query = route.query
        const otherQueryParams = Object.keys(query).reduce((acc, cur) => {
          if (cur !== "redirect") {
            acc[cur] = query[cur]
          }
          return acc
        }, {})
        router.push({ path: redirect.value || "/", query: otherQueryParams })
      }).catch(() => {
        loading.value = false
        if (captchaEnabled.value) {
          getCode()
        }
      })
    }
  })
}

function getCode() {
  getCodeImg().then(res => {
    captchaEnabled.value = res.captchaEnabled === undefined ? true : res.captchaEnabled
    if (captchaEnabled.value) {
      codeUrl.value = "data:image/gif;base64," + res.img
      loginForm.value.uuid = res.uuid
    }
  })
}

function getCookie() {
  const username = Cookies.get("username")
  const password = Cookies.get("password")
  const rememberMe = Cookies.get("rememberMe")
  loginForm.value = {
    username: username === undefined ? loginForm.value.username : username,
    password: password === undefined ? loginForm.value.password : decrypt(password),
    rememberMe: rememberMe === undefined ? false : Boolean(rememberMe)
  }
}

getCode()
getCookie()
</script>

<style lang='scss' scoped>
.login {
  position: relative;
  // 两行两列：左侧介绍跨两行，右上是登录卡片，右下是版权
  display: grid;
  grid-template-columns: minmax(0, 1fr) auto;
  grid-template-rows: auto auto;
  align-content: center;
  column-gap: 64px;
  // 内容区最宽 1240px，两侧留白并整体居中
  padding: 0 max(48px, calc((100% - 1240px) / 2));
  box-sizing: border-box;
  height: 100%;
  background: radial-gradient(ellipse at 45% 40%, #10305a 0%, #0a1c38 45%, #060f20 100%);
  overflow: hidden;
}
.bg-layer {
  position: absolute;
  inset: 0;
  z-index: 0;
}
.login-logo {
  position: absolute;
  top: 20px;
  left: 32px;
  z-index: 2;
  height: 40px;
}
.login-hero {
  grid-column: 1;
  grid-row: 1 / 3;
  align-self: center;
  justify-self: center;
  width: 100%;
  max-width: 600px;
  z-index: 1;
  text-align: center;
  .hero-title {
    margin: 0;
    color: #ffffff;
    font-size: 46px;
    line-height: 1.3;
    font-weight: 700;
    letter-spacing: 3px;
  }
  .hero-divider {
    display: flex;
    align-items: center;
    width: 220px;
    margin: 22px auto;
    &::before,
    &::after {
      content: "";
      flex: 1;
      height: 1px;
    }
    &::before {
      background: linear-gradient(90deg, transparent, rgba(56, 189, 248, 0.7));
    }
    &::after {
      background: linear-gradient(90deg, rgba(56, 189, 248, 0.7), transparent);
    }
    i {
      width: 8px;
      height: 8px;
      margin: 0 4px;
      border-radius: 50%;
      background: #7dd3fc;
      box-shadow: 0 0 12px 2px rgba(56, 189, 248, 0.8);
    }
  }
  .hero-slogan {
    margin: 26px 0 0;
    color: rgba(255, 255, 255, 0.92);
    font-size: 24px;
    letter-spacing: 3px;
  }
}
.title {
  margin: 0 auto 32px;
  text-align: center;
  color: #ffffff;
  font-size: 24px;
  font-weight: 600;
  letter-spacing: 2px;
}
.login-form {
  width: 420px;
  padding: 36px 32px 20px;
  border-radius: 16px;
  background: rgba(255, 255, 255, 0.08);
  backdrop-filter: blur(12px);
  box-shadow: 0 8px 32px rgba(0, 90, 180, 0.25);
  border: 1px solid rgba(255, 255, 255, 0.12);
  z-index: 1;
  grid-column: 2;
  grid-row: 1;

  :deep(.el-form-item) {
    margin-bottom: 20px;
  }
  :deep(.el-input__wrapper) {
    background: rgba(255, 255, 255, 0.06);
    box-shadow: none;
    border: 1px solid rgba(255, 255, 255, 0.15);
    border-radius: 10px;
    transition: 0.25s;
    &:hover, &.is-focus {
      border-color: #0094ff;
      box-shadow: 0 0 12px rgba(0, 148, 255, 0.22);
    }
  }
  :deep(.el-input__inner) {
    color: #fff;
    background: transparent;
    &::placeholder {
      color: rgba(255, 255, 255, 0.55);
    }
  }
  .input-icon {
    color: rgba(255, 255, 255, 0.65);
    width: 16px;
    height: 16px;
  }
  :deep(.el-button) {
    border-radius: 10px;
    height: 46px;
    font-size: 16px;
    background: linear-gradient(90deg, #0078e7, #00a3ff);
    border: none;
    box-shadow: 0 4px 16px rgba(0, 130, 255, 0.35);
  }
}
.row-remember {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 24px;
  color: #fff;
  font-size: 14px;
  :deep(.el-checkbox__label) {
    color: rgba(255, 255, 255, 0.8);
  }
  .link-type {
    color: #5ac8ff;
  }
}
.login-code {
  width: 33%;
  height: 40px;
  float: right;
  img {
    cursor: pointer;
    border-radius: 8px;
    height: 100%;
  }
}
.login-code-img {
  height: 40px;
  padding-left: 10px;
}
.el-login-footer {
  grid-column: 2;
  grid-row: 2;
  z-index: 1;
  margin-top: 16px;
  text-align: center;
  color: rgba(255, 255, 255, 0.65);
  font-size: 12px;
  letter-spacing: 1px;
}

html.dark .login {
  background: radial-gradient(ellipse at 50% 40%, #0c2344 0%, #071429 50%, #030914 100%);
  .login-form {
    background: rgba(20, 30, 48, 0.45);
    border: 1px solid rgba(255, 255, 255, 0.08);
  }
}

// 窄屏：隐藏左侧介绍，卡片和版权居中
@media (max-width: 991px) {
  .login {
    grid-template-columns: min(420px, 100%);
    justify-content: center;
    padding: 0 16px;
  }
  .login-hero {
    display: none;
  }
  .login-logo {
    top: 14px;
    left: 16px;
    height: 32px;
  }
  .login-form,
  .el-login-footer {
    grid-column: 1;
  }
  .login-form {
    width: 100%;
  }
}
</style>
