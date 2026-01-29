<template>
  <router-view />
  <Toast position="top-right" />
</template>

<script setup>
import { onMounted } from 'vue'
import { useAuthStore } from '@/stores/auth'
import Toast from 'primevue/toast'

const authStore = useAuthStore()

onMounted(async () => {
  // 저장된 인증 상태 복원
  await authStore.checkAuth()
})
</script>
