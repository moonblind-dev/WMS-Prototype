<template>
  <header class="topbar">
    <div class="topbar-left">
      <button class="menu-toggle" @click="$emit('toggle-sidebar')">
        <i class="pi pi-bars"></i>
      </button>
      <span class="logo">WMS</span>
    </div>
    <div class="topbar-right">
      <span class="user-name">{{ authStore.user?.name }}</span>
      <span class="user-role">{{ roleLabel }}</span>
      <Button
        icon="pi pi-sign-out"
        severity="secondary"
        text
        @click="handleLogout"
      />
    </div>
  </header>
</template>

<script setup>
import { computed } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import Button from 'primevue/button'

defineEmits(['toggle-sidebar'])

const router = useRouter()
const authStore = useAuthStore()

const roleLabels = {
  admin: '관리자',
  manager: '매니저',
  receiver: '입고담당',
  picker: '피킹담당',
  packer: '포장담당'
}

const roleLabel = computed(() => roleLabels[authStore.user?.role] || '')

async function handleLogout() {
  await authStore.logout()
  router.push('/login')
}
</script>

<style scoped>
.topbar {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  height: 60px;
  background: white;
  border-bottom: 1px solid #e2e8f0;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0 1rem;
  z-index: 1000;
}

.topbar-left {
  display: flex;
  align-items: center;
  gap: 1rem;
}

.menu-toggle {
  background: none;
  border: none;
  padding: 0.5rem;
  cursor: pointer;
  font-size: 1.25rem;
  color: #64748b;
}

.menu-toggle:hover {
  color: #1e40af;
}

.logo {
  font-size: 1.5rem;
  font-weight: 700;
  color: #1e40af;
}

.topbar-right {
  display: flex;
  align-items: center;
  gap: 1rem;
}

.user-name {
  font-weight: 600;
  color: #334155;
}

.user-role {
  font-size: 0.875rem;
  color: #64748b;
  padding: 0.25rem 0.5rem;
  background: #f1f5f9;
  border-radius: 0.25rem;
}
</style>
