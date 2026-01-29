<template>
  <div class="low-stock">
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-2xl font-bold text-gray-800">안전재고 미달 목록</h1>
      <Button label="새로고침" icon="pi pi-refresh" @click="fetchLowStock" :loading="loading" />
    </div>

    <div v-if="loading" class="card text-center py-8">
      <i class="pi pi-spin pi-spinner text-2xl"></i>
    </div>

    <div v-else-if="lowStockItems.length > 0" class="card">
      <DataTable :value="lowStockItems" responsiveLayout="scroll" class="p-datatable-sm">
        <Column field="item.item_code" header="품목코드" sortable />
        <Column field="item.name" header="품목명" sortable />
        <Column field="item.category" header="카테고리" />
        <Column field="current_quantity" header="현재고" sortable>
          <template #body="{ data }">
            <span class="font-semibold text-red-600">{{ data.current_quantity }}</span>
          </template>
        </Column>
        <Column field="safety_stock" header="안전재고" sortable>
          <template #body="{ data }">
            <span class="font-semibold">{{ data.safety_stock }}</span>
          </template>
        </Column>
        <Column field="shortage" header="부족수량" sortable>
          <template #body="{ data }">
            <Tag severity="danger">
              -{{ data.shortage }}
            </Tag>
          </template>
        </Column>
        <Column header="상태">
          <template #body="{ data }">
            <ProgressBar
              :value="(data.current_quantity / data.safety_stock) * 100"
              :showValue="false"
              style="height: 8px"
              :class="getProgressClass(data)"
            />
          </template>
        </Column>
      </DataTable>
    </div>

    <div v-else class="card text-center py-8">
      <i class="pi pi-check-circle text-4xl text-green-500 mb-4"></i>
      <p class="text-gray-600">안전재고 미달 품목이 없습니다.</p>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import api from '@/services/api'
import Button from 'primevue/button'
import DataTable from 'primevue/datatable'
import Column from 'primevue/column'
import Tag from 'primevue/tag'
import ProgressBar from 'primevue/progressbar'

const lowStockItems = ref([])
const loading = ref(false)

function getProgressClass(data) {
  const ratio = data.current_quantity / data.safety_stock
  if (ratio < 0.3) return 'p-progressbar-danger'
  if (ratio < 0.6) return 'p-progressbar-warning'
  return ''
}

async function fetchLowStock() {
  loading.value = true
  try {
    const response = await api.get('/api/v1/inventories/low_stock')
    lowStockItems.value = response.data.data
  } catch (error) {
    console.error('Failed to fetch low stock items:', error)
  } finally {
    loading.value = false
  }
}

onMounted(() => {
  fetchLowStock()
})
</script>

<style>
.p-progressbar-danger .p-progressbar-value {
  background: #ef4444;
}

.p-progressbar-warning .p-progressbar-value {
  background: #f97316;
}
</style>
