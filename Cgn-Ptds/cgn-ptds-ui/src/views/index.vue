<template>
  <div class="app-container home">
    <el-card shadow="never" class="welcome-card">
      <div class="welcome-title">{{ title }}</div>
      <div class="welcome-greeting">{{ nickName }}，欢迎登录</div>
      <div class="welcome-desc">市场分析 · 交易决策 · 交易申报 · 出清结算 · 复盘分析</div>
    </el-card>
  </div>
</template>

<script setup>
import useUserStore from '@/store/modules/user'

const title = import.meta.env.VITE_APP_TITLE
const userStore = useUserStore()
const nickName = computed(() => userStore.nickName)
</script>

<style lang="scss" scoped>
.home {
  min-height: calc(100vh - 84px);
  display: flex;
  align-items: center;
  justify-content: center;
}

.welcome-card {
  text-align: center;
  padding: 40px 24px;

  .welcome-title {
    font-size: 28px;
    font-weight: bold;
    color: var(--el-text-color-primary);
  }

  .welcome-greeting {
    margin-top: 16px;
    font-size: 16px;
    color: var(--el-text-color-regular);
  }

  .welcome-desc {
    margin-top: 8px;
    font-size: 14px;
    color: var(--el-text-color-secondary);
  }
}
</style>
