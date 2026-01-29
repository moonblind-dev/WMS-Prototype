<template>
  <div class="item-list">
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-2xl font-bold text-gray-800">품목 관리</h1>
      <Button label="신규 품목" icon="pi pi-plus" @click="goToCreate" />
    </div>

    <div class="card">
      <DataTableLazy
        :data="items"
        :total-records="totalRecords"
        :loading="loading"
        :per-page="perPage"
        :current-page="currentPage"
        @page-change="handlePageChange"
      >
        <Column field="item_code" header="품목코드" sortable />
        <Column field="barcode" header="바코드" />
        <Column field="name" header="품목명" sortable />
        <Column field="unit" header="단위" />
        <Column field="category" header="카테고리" />
        <Column field="brand" header="브랜드" />
        <Column field="active" header="상태">
          <template #body="{ data }">
            <Tag :severity="data.active ? 'success' : 'danger'">
              {{ data.active ? '활성' : '비활성' }}
            </Tag>
          </template>
        </Column>
        <Column header="액션" style="width: 100px">
          <template #body="{ data }">
            <Button
              icon="pi pi-pencil"
              size="small"
              text
              @click="goToEdit(data.id)"
            />
          </template>
        </Column>
      </DataTableLazy>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import api from '@/services/api'
import DataTableLazy from '@/components/common/DataTableLazy.vue'
import Button from 'primevue/button'
import Column from 'primevue/column'
import Tag from 'primevue/tag'

const router = useRouter()

const items = ref([])
const loading = ref(false)
const totalRecords = ref(0)
const currentPage = ref(1)
const perPage = ref(20)

async function fetchItems() {
  loading.value = true
  try {
    const response = await api.get('/api/v1/items', {
      params: { page: currentPage.value, per_page: perPage.value }
    })
    items.value = response.data.data
    totalRecords.value = response.data.meta?.total_count || 0
  } catch (error) {
    console.error('Failed to fetch items:', error)
  } finally {
    loading.value = false
  }
}

function handlePageChange({ page, perPage: newPerPage }) {
  currentPage.value = page
  perPage.value = newPerPage
  fetchItems()
}

function goToCreate() {
  router.push({ name: 'item-create' })
}

function goToEdit(id) {
  router.push({ name: 'item-edit', params: { id } })
}

onMounted(() => {
  fetchItems()
})
</script>
