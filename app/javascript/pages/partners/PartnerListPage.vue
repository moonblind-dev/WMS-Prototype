<template>
  <div class="partner-list">
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-2xl font-bold text-gray-800">거래처 관리</h1>
      <Button label="신규 거래처" icon="pi pi-plus" @click="goToCreate" />
    </div>

    <div class="card">
      <DataTableLazy
        :data="partners"
        :total-records="totalRecords"
        :loading="loading"
        :per-page="perPage"
        :current-page="currentPage"
        @page-change="handlePageChange"
      >
        <Column field="partner_code" header="거래처코드" sortable />
        <Column field="name" header="상호명" sortable />
        <Column field="partner_type" header="구분">
          <template #body="{ data }">
            <Tag :severity="getTypeSeverity(data.partner_type)">
              {{ getTypeLabel(data.partner_type) }}
            </Tag>
          </template>
        </Column>
        <Column field="contact_name" header="담당자" />
        <Column field="contact_phone" header="연락처" />
        <Column field="contact_email" header="이메일" />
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

const partners = ref([])
const loading = ref(false)
const totalRecords = ref(0)
const currentPage = ref(1)
const perPage = ref(20)

const typeLabels = {
  supplier: '공급사',
  customer: '고객',
  both: '공급/고객'
}

function getTypeLabel(type) {
  return typeLabels[type] || type
}

function getTypeSeverity(type) {
  const severities = {
    supplier: 'info',
    customer: 'success',
    both: 'warn'
  }
  return severities[type] || 'secondary'
}

async function fetchPartners() {
  loading.value = true
  try {
    const response = await api.get('/api/v1/partners', {
      params: { page: currentPage.value, per_page: perPage.value }
    })
    partners.value = response.data.data
    totalRecords.value = response.data.meta?.total_count || 0
  } catch (error) {
    console.error('Failed to fetch partners:', error)
  } finally {
    loading.value = false
  }
}

function handlePageChange({ page, perPage: newPerPage }) {
  currentPage.value = page
  perPage.value = newPerPage
  fetchPartners()
}

function goToCreate() {
  router.push({ name: 'partner-create' })
}

function goToEdit(id) {
  router.push({ name: 'partner-edit', params: { id } })
}

onMounted(() => {
  fetchPartners()
})
</script>
