<template>
  <div class="login-page">
    <div class="login-card">
      <div class="login-header">
        <h1 class="text-2xl font-bold text-blue-800">WMS</h1>
        <p class="text-gray-600">창고관리시스템</p>
      </div>

      <form @submit.prevent="handleLogin" class="login-form">
        <div class="form-field">
          <label for="email" class="form-label">이메일</label>
          <InputText
            id="email"
            v-model="email"
            type="email"
            placeholder="이메일을 입력하세요"
            class="w-full"
            :disabled="loading"
          />
        </div>

        <div class="form-field">
          <label for="password" class="form-label">비밀번호</label>
          <Password
            id="password"
            v-model="password"
            placeholder="비밀번호를 입력하세요"
            class="w-full"
            :feedback="false"
            toggleMask
            :disabled="loading"
          />
        </div>

        <Message v-if="error" severity="error" class="mb-4">
          {{ error }}
        </Message>

        <Button
          type="submit"
          label="로그인"
          class="w-full"
          :loading="loading"
        />
      </form>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import InputText from 'primevue/inputtext'
import Password from 'primevue/password'
import Button from 'primevue/button'
import Message from 'primevue/message'

const router = useRouter()
const route = useRoute()
const authStore = useAuthStore()

const email = ref('')
const password = ref('')
const loading = ref(false)
const error = ref('')

async function handleLogin() {
  if (!email.value || !password.value) {
    error.value = '이메일과 비밀번호를 입력해주세요.'
    return
  }

  loading.value = true
  error.value = ''

  const success = await authStore.login(email.value, password.value)

  if (success) {
    const redirect = route.query.redirect || '/'
    router.push(redirect)
  } else {
    error.value = authStore.error
  }

  loading.value = false
}
</script>

<style scoped>
.login-page {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 1rem;
}

.login-card {
  background: white;
  border-radius: 1rem;
  padding: 2rem;
  width: 100%;
  max-width: 400px;
  box-shadow: 0 10px 25px rgba(0, 0, 0, 0.2);
}

.login-header {
  text-align: center;
  margin-bottom: 2rem;
}

.login-form .form-field {
  margin-bottom: 1.5rem;
}

.form-label {
  display: block;
  margin-bottom: 0.5rem;
  font-weight: 500;
  color: #374151;
}

:deep(.p-password) {
  width: 100%;
}

:deep(.p-password-input) {
  width: 100%;
}
</style>
