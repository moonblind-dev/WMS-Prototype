<template>
  <div class="layout-wrapper">
    <AppTopbar @toggle-sidebar="toggleSidebar" />
    <div class="layout-body">
      <AppSidebar :visible="sidebarVisible" />
      <main class="layout-main" :class="{ 'sidebar-collapsed': !sidebarVisible }">
        <router-view />
      </main>
    </div>
    <Toast />
    <ConfirmDialog />
    <LoadingOverlay :visible="isLoading" :message="loadingMessage" />
  </div>
</template>

<script setup>
import { computed } from 'vue'
import { useAppStore } from '@/stores/app'
import { useLoading } from '@/composables/useLoading'
import AppTopbar from './AppTopbar.vue'
import AppSidebar from './AppSidebar.vue'
import LoadingOverlay from '@/components/common/LoadingOverlay.vue'
import Toast from 'primevue/toast'
import ConfirmDialog from 'primevue/confirmdialog'

const { isLoading, loadingMessage } = useLoading()

const appStore = useAppStore()
const sidebarVisible = computed(() => appStore.sidebarVisible)

function toggleSidebar() {
  appStore.toggleSidebar()
}
</script>

<style scoped>
.layout-wrapper {
  min-height: 100vh;
  display: flex;
  flex-direction: column;
}

.layout-body {
  display: flex;
  flex: 1;
  padding-top: 60px;
}

.layout-main {
  flex: 1;
  padding: 1.5rem;
  margin-left: 250px;
  transition: margin-left 0.3s ease;
  background-color: #f8fafc;
  min-height: calc(100vh - 60px);
}

.layout-main.sidebar-collapsed {
  margin-left: 0;
}

@media (max-width: 768px) {
  .layout-main {
    margin-left: 0;
  }
}
</style>
