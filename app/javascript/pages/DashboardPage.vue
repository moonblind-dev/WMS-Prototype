<template>
  <div class="dashboard">
    <h1 class="text-2xl font-bold text-gray-800 mb-6">대시보드</h1>

    <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
      <div class="stat-card">
        <div class="stat-icon bg-blue-100 text-blue-600">
          <i class="pi pi-box text-2xl"></i>
        </div>
        <div class="stat-content">
          <span class="stat-value">{{ stats.totalInventory }}</span>
          <span class="stat-label">총 재고</span>
        </div>
      </div>

      <div class="stat-card">
        <div class="stat-icon bg-green-100 text-green-600">
          <i class="pi pi-download text-2xl"></i>
        </div>
        <div class="stat-content">
          <span class="stat-value">{{ stats.pendingInbounds }}</span>
          <span class="stat-label">입고 대기</span>
        </div>
      </div>

      <div class="stat-card">
        <div class="stat-icon bg-orange-100 text-orange-600">
          <i class="pi pi-upload text-2xl"></i>
        </div>
        <div class="stat-content">
          <span class="stat-value">{{ stats.pendingOutbounds }}</span>
          <span class="stat-label">출고 대기</span>
        </div>
      </div>

      <div class="stat-card">
        <div class="stat-icon bg-red-100 text-red-600">
          <i class="pi pi-exclamation-triangle text-2xl"></i>
        </div>
        <div class="stat-content">
          <span class="stat-value">{{ stats.lowStock }}</span>
          <span class="stat-label">재고 부족</span>
        </div>
      </div>
    </div>

    <div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
      <div class="card">
        <h2 class="text-lg font-semibold text-gray-700 mb-4">최근 입고</h2>
        <p class="text-gray-500">데이터가 없습니다.</p>
      </div>

      <div class="card">
        <h2 class="text-lg font-semibold text-gray-700 mb-4">최근 출고</h2>
        <p class="text-gray-500">데이터가 없습니다.</p>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'

const stats = ref({
  totalInventory: 0,
  pendingInbounds: 0,
  pendingOutbounds: 0,
  lowStock: 0
})

onMounted(async () => {
  // TODO: API에서 통계 데이터 로드
})
</script>

<style scoped>
.stat-card {
  background: white;
  border-radius: 0.5rem;
  padding: 1.5rem;
  display: flex;
  align-items: center;
  gap: 1rem;
  box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
}

.stat-icon {
  width: 3.5rem;
  height: 3.5rem;
  border-radius: 0.5rem;
  display: flex;
  align-items: center;
  justify-content: center;
}

.stat-content {
  display: flex;
  flex-direction: column;
}

.stat-value {
  font-size: 1.5rem;
  font-weight: 700;
  color: #1f2937;
}

.stat-label {
  font-size: 0.875rem;
  color: #6b7280;
}
</style>
