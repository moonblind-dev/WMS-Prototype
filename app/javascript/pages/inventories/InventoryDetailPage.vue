<template>
  <div class="inventory-detail">
    <div class="flex items-center gap-4 mb-6">
      <Button icon="pi pi-arrow-left" severity="secondary" text @click="goBack" />
      <h1 class="text-2xl font-bold text-gray-800">재고 상세</h1>
    </div>

    <div v-if="loading" class="text-center py-8">
      <i class="pi pi-spin pi-spinner text-2xl"></i>
    </div>

    <div v-else-if="inventory" class="grid grid-cols-1 lg:grid-cols-2 gap-6">
      <div class="card">
        <h2 class="text-lg font-semibold text-gray-700 mb-4">품목 정보</h2>
        <div class="info-grid">
          <div class="info-item">
            <span class="info-label">품목코드</span>
            <span class="info-value">{{ inventory.item?.item_code }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">품목명</span>
            <span class="info-value">{{ inventory.item?.name }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">단위</span>
            <span class="info-value">{{ inventory.item?.unit }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">카테고리</span>
            <span class="info-value">{{ inventory.item?.category || '-' }}</span>
          </div>
        </div>
      </div>

      <div class="card">
        <h2 class="text-lg font-semibold text-gray-700 mb-4">로케이션 정보</h2>
        <div class="info-grid">
          <div class="info-item">
            <span class="info-label">로케이션코드</span>
            <span class="info-value">{{ inventory.location?.location_code }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">존</span>
            <span class="info-value">{{ inventory.location?.zone }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">로케이션 타입</span>
            <span class="info-value">{{ inventory.location?.location_type }}</span>
          </div>
        </div>
      </div>

      <div class="card lg:col-span-2">
        <h2 class="text-lg font-semibold text-gray-700 mb-4">재고 정보</h2>
        <div class="grid grid-cols-2 md:grid-cols-4 gap-4">
          <div class="stat-box">
            <span class="stat-label">현재고</span>
            <span class="stat-value text-blue-600">{{ inventory.quantity }}</span>
          </div>
          <div class="stat-box">
            <span class="stat-label">할당수량</span>
            <span class="stat-value text-orange-600">{{ inventory.allocated_quantity }}</span>
          </div>
          <div class="stat-box">
            <span class="stat-label">가용재고</span>
            <span class="stat-value" :class="inventory.available_quantity > 0 ? 'text-green-600' : 'text-red-600'">
              {{ inventory.available_quantity }}
            </span>
          </div>
          <div class="stat-box">
            <span class="stat-label">상태</span>
            <Tag :severity="getStatusSeverity(inventory.status)">
              {{ getStatusLabel(inventory.status) }}
            </Tag>
          </div>
        </div>

        <div class="info-grid mt-4">
          <div class="info-item">
            <span class="info-label">로트번호</span>
            <span class="info-value">{{ inventory.lot_number || '-' }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">유효기한</span>
            <span class="info-value">{{ inventory.expiry_date || '-' }}</span>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import api from '@/services/api'
import Button from 'primevue/button'
import Tag from 'primevue/tag'

const route = useRoute()
const router = useRouter()

const inventory = ref(null)
const loading = ref(false)

const statusLabels = {
  available: '가용',
  reserved: '예약',
  hold: '보류',
  damaged: '불량'
}

function getStatusLabel(status) {
  return statusLabels[status] || status
}

function getStatusSeverity(status) {
  const severities = {
    available: 'success',
    reserved: 'info',
    hold: 'warn',
    damaged: 'danger'
  }
  return severities[status] || 'secondary'
}

async function fetchInventory() {
  loading.value = true
  try {
    const response = await api.get(`/api/v1/inventories/${route.params.id}`)
    inventory.value = response.data.data
  } catch (error) {
    console.error('Failed to fetch inventory:', error)
  } finally {
    loading.value = false
  }
}

function goBack() {
  router.push('/inventories')
}

onMounted(() => {
  fetchInventory()
})
</script>

<style scoped>
.info-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 1rem;
}

.info-item {
  display: flex;
  flex-direction: column;
  gap: 0.25rem;
}

.info-label {
  font-size: 0.875rem;
  color: #6b7280;
}

.info-value {
  font-weight: 500;
  color: #1f2937;
}

.stat-box {
  background: #f8fafc;
  padding: 1rem;
  border-radius: 0.5rem;
  text-align: center;
}

.stat-box .stat-label {
  display: block;
  font-size: 0.875rem;
  color: #6b7280;
  margin-bottom: 0.5rem;
}

.stat-box .stat-value {
  font-size: 1.5rem;
  font-weight: 700;
}
</style>
