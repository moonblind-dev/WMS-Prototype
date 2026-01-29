import { defineStore } from 'pinia'
import { ref } from 'vue'

export const useAppStore = defineStore('app', () => {
  const sidebarVisible = ref(true)
  const loading = ref(false)
  const loadingMessage = ref('')

  function toggleSidebar() {
    sidebarVisible.value = !sidebarVisible.value
  }

  function showSidebar() {
    sidebarVisible.value = true
  }

  function hideSidebar() {
    sidebarVisible.value = false
  }

  function startLoading(message = '처리 중...') {
    loading.value = true
    loadingMessage.value = message
  }

  function stopLoading() {
    loading.value = false
    loadingMessage.value = ''
  }

  return {
    sidebarVisible,
    loading,
    loadingMessage,
    toggleSidebar,
    showSidebar,
    hideSidebar,
    startLoading,
    stopLoading
  }
})
