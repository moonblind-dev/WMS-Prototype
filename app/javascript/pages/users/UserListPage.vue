<template>
  <div class="user-list">
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-2xl font-bold text-gray-800">사용자 관리</h1>
      <Button
        label="사용자 추가"
        icon="pi pi-plus"
        @click="goToCreate"
      />
    </div>

    <SearchPanel @search="handleSearch" @reset="handleReset">
      <div class="form-field">
        <label class="form-label">이름</label>
        <InputText v-model="filters.name" placeholder="이름" class="w-full" />
      </div>
      <div class="form-field">
        <label class="form-label">이메일</label>
        <InputText v-model="filters.email" placeholder="이메일" class="w-full" />
      </div>
      <div class="form-field">
        <label class="form-label">역할</label>
        <Dropdown
          v-model="filters.role"
          :options="roleOptions"
          optionLabel="label"
          optionValue="value"
          placeholder="전체"
          class="w-full"
        />
      </div>
      <div class="form-field">
        <label class="form-label">상태</label>
        <Dropdown
          v-model="filters.active"
          :options="activeOptions"
          optionLabel="label"
          optionValue="value"
          placeholder="전체"
          class="w-full"
        />
      </div>
    </SearchPanel>

    <div class="card">
      <DataTableLazy
        :data="users"
        :total-records="totalRecords"
        :loading="loading"
        :per-page="perPage"
        :current-page="currentPage"
        @page-change="handlePageChange"
      >
        <Column field="name" header="이름" sortable />
        <Column field="email" header="이메일" sortable />
        <Column field="role" header="역할" sortable>
          <template #body="{ data }">
            <Tag :severity="getRoleSeverity(data.role)">
              {{ getRoleLabel(data.role) }}
            </Tag>
          </template>
        </Column>
        <Column field="sign_in_count" header="로그인 횟수" sortable />
        <Column field="last_sign_in_at" header="마지막 로그인" sortable>
          <template #body="{ data }">
            {{ formatDateTime(data.last_sign_in_at) }}
          </template>
        </Column>
        <Column field="active" header="상태" style="width: 100px">
          <template #body="{ data }">
            <Tag :severity="data.active ? 'success' : 'danger'">
              {{ data.active ? '활성' : '비활성' }}
            </Tag>
          </template>
        </Column>
        <Column header="작업" style="width: 150px">
          <template #body="{ data }">
            <div class="flex gap-2">
              <Button
                icon="pi pi-pencil"
                size="small"
                text
                @click="goToEdit(data.id)"
              />
              <Button
                icon="pi pi-trash"
                size="small"
                severity="danger"
                text
                @click="confirmDelete(data)"
                :disabled="data.id === currentUser?.id"
              />
            </div>
          </template>
        </Column>
      </DataTableLazy>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useConfirm } from 'primevue/useconfirm'
import { useToast } from 'primevue/usetoast'
import { useAuthStore } from '@/stores/auth'
import api from '@/services/api'
import SearchPanel from '@/components/common/SearchPanel.vue'
import DataTableLazy from '@/components/common/DataTableLazy.vue'
import InputText from 'primevue/inputtext'
import Dropdown from 'primevue/dropdown'
import Button from 'primevue/button'
import Column from 'primevue/column'
import Tag from 'primevue/tag'

const router = useRouter()
const confirm = useConfirm()
const toast = useToast()
const authStore = useAuthStore()

const users = ref([])
const loading = ref(false)
const totalRecords = ref(0)
const currentPage = ref(1)
const perPage = ref(20)

const currentUser = computed(() => authStore.user)

const filters = ref({
  name: '',
  email: '',
  role: null,
  active: null
})

const roleOptions = [
  { label: '전체', value: null },
  { label: '관리자', value: 'admin' },
  { label: '매니저', value: 'manager' },
  { label: '입고담당', value: 'receiver' },
  { label: '피커', value: 'picker' },
  { label: '패커', value: 'packer' }
]

const activeOptions = [
  { label: '전체', value: null },
  { label: '활성', value: true },
  { label: '비활성', value: false }
]

function getRoleLabel(role) {
  const labels = {
    admin: '관리자',
    manager: '매니저',
    receiver: '입고담당',
    picker: '피커',
    packer: '패커'
  }
  return labels[role] || role
}

function getRoleSeverity(role) {
  const severities = {
    admin: 'danger',
    manager: 'warn',
    receiver: 'info',
    picker: 'success',
    packer: 'success'
  }
  return severities[role] || 'secondary'
}

function formatDateTime(datetime) {
  if (!datetime) return '-'
  return new Date(datetime).toLocaleString('ko-KR')
}

async function fetchUsers() {
  loading.value = true
  try {
    const params = {
      page: currentPage.value,
      per_page: perPage.value,
      q: {}
    }

    if (filters.value.name) {
      params.q['name_cont'] = filters.value.name
    }
    if (filters.value.email) {
      params.q['email_cont'] = filters.value.email
    }
    if (filters.value.role) {
      params.q['role_eq'] = filters.value.role
    }
    if (filters.value.active !== null) {
      params.q['active_eq'] = filters.value.active
    }

    const response = await api.get('/api/v1/users', { params })
    users.value = response.data.data
    totalRecords.value = response.data.meta?.total_count || 0
  } catch (error) {
    console.error('Failed to fetch users:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '사용자 목록 조회에 실패했습니다.',
      life: 3000
    })
  } finally {
    loading.value = false
  }
}

function handleSearch() {
  currentPage.value = 1
  fetchUsers()
}

function handleReset() {
  filters.value = {
    name: '',
    email: '',
    role: null,
    active: null
  }
  currentPage.value = 1
  fetchUsers()
}

function handlePageChange({ page, perPage: newPerPage }) {
  currentPage.value = page
  perPage.value = newPerPage
  fetchUsers()
}

function goToCreate() {
  router.push({ name: 'user-create' })
}

function goToEdit(id) {
  router.push({ name: 'user-edit', params: { id } })
}

function confirmDelete(user) {
  confirm.require({
    message: `${user.name} 사용자를 삭제하시겠습니까?`,
    header: '삭제 확인',
    icon: 'pi pi-exclamation-triangle',
    acceptLabel: '삭제',
    rejectLabel: '취소',
    accept: () => deleteUser(user.id)
  })
}

async function deleteUser(id) {
  try {
    await api.delete(`/api/v1/users/${id}`)

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '사용자가 삭제되었습니다.',
      life: 3000
    })

    fetchUsers()
  } catch (error) {
    console.error('Failed to delete user:', error)

    if (error.response?.data?.error) {
      toast.add({
        severity: 'error',
        summary: '오류',
        detail: error.response.data.error,
        life: 5000
      })
    } else {
      toast.add({
        severity: 'error',
        summary: '오류',
        detail: '사용자 삭제에 실패했습니다.',
        life: 3000
      })
    }
  }
}

onMounted(() => {
  fetchUsers()
})
</script>
