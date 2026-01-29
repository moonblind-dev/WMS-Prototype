<template>
  <div class="search-panel card mb-4">
    <div class="flex items-center justify-between mb-4">
      <h3 class="text-lg font-semibold text-gray-700">
        <i class="pi pi-search mr-2"></i>검색 조건
      </h3>
      <div class="flex gap-2">
        <Button
          label="초기화"
          severity="secondary"
          size="small"
          outlined
          @click="handleReset"
        />
        <Button
          label="검색"
          severity="primary"
          size="small"
          @click="handleSearch"
        />
      </div>
    </div>
    <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
      <slot />
    </div>
  </div>
</template>

<script setup>
import Button from 'primevue/button'

const emit = defineEmits(['search', 'reset'])

function handleSearch() {
  emit('search')
}

function handleReset() {
  emit('reset')
}
</script>

<style scoped>
.search-panel {
  background: white;
  border-radius: 0.5rem;
  padding: 1rem;
  box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
}
</style>
