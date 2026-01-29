import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import api from '@/services/api'

export const useAuthStore = defineStore('auth', () => {
  const user = ref(null)
  const loading = ref(false)
  const error = ref(null)

  const isAuthenticated = computed(() => !!user.value)
  const isAdmin = computed(() => user.value?.role === 'admin')
  const isManager = computed(() => user.value?.role === 'manager')
  const isReceiver = computed(() => user.value?.role === 'receiver')
  const isPicker = computed(() => user.value?.role === 'picker')
  const isPacker = computed(() => user.value?.role === 'packer')

  const canManage = computed(() => isAdmin.value || isManager.value)

  async function login(email, password) {
    loading.value = true
    error.value = null

    try {
      const response = await api.post('/users/sign_in', {
        user: { email, password }
      })
      user.value = response.data.data
      localStorage.setItem('user', JSON.stringify(user.value))
      return true
    } catch (err) {
      error.value = err.response?.data?.error || '로그인에 실패했습니다.'
      return false
    } finally {
      loading.value = false
    }
  }

  async function logout() {
    loading.value = true
    try {
      await api.delete('/users/sign_out')
    } catch (err) {
      console.error('Logout error:', err)
    } finally {
      user.value = null
      localStorage.removeItem('user')
      loading.value = false
    }
  }

  async function checkAuth() {
    const savedUser = localStorage.getItem('user')
    if (savedUser) {
      try {
        user.value = JSON.parse(savedUser)
        // 서버에서 현재 사용자 정보 확인
        const response = await api.get('/api/v1/me')
        user.value = response.data.data
        localStorage.setItem('user', JSON.stringify(user.value))
      } catch (err) {
        // 인증 실패 시 로컬 스토리지 클리어
        user.value = null
        localStorage.removeItem('user')
      }
    }
  }

  function hasRole(...roles) {
    return user.value && roles.includes(user.value.role)
  }

  return {
    user,
    loading,
    error,
    isAuthenticated,
    isAdmin,
    isManager,
    isReceiver,
    isPicker,
    isPacker,
    canManage,
    login,
    logout,
    checkAuth,
    hasRole
  }
})
