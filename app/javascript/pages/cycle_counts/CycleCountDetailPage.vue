<template>
  <div class="cycle-count-detail">
    <div class="flex items-center gap-4 mb-6">
      <Button icon="pi pi-arrow-left" severity="secondary" text @click="goBack" />
      <h1 class="text-2xl font-bold text-gray-800">실사 상세</h1>
    </div>

    <div v-if="!cycleCount" class="card">
      <div class="text-center py-8">
        <i class="pi pi-spin pi-spinner text-4xl text-gray-400"></i>
        <p class="text-gray-600 mt-4">실사 정보를 불러오는 중...</p>
      </div>
    </div>

    <template v-else>
      <!-- 실사 정보 -->
      <div class="card mb-4">
        <div class="flex justify-between items-start mb-4">
          <div>
            <h2 class="text-xl font-semibold">{{ cycleCount.count_number }}</h2>
            <Tag :severity="getStatusSeverity(cycleCount.status)" class="mt-2">
              {{ getStatusLabel(cycleCount.status) }}
            </Tag>
          </div>
          <div class="text-right text-sm text-gray-600">
            <div>생성: {{ formatDateTime(cycleCount.created_at) }}</div>
            <div v-if="cycleCount.completed_at">
              완료: {{ formatDateTime(cycleCount.completed_at) }}
            </div>
          </div>
        </div>

        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
          <div class="p-4 border rounded">
            <div class="text-sm text-gray-500 mb-1">실사 일자</div>
            <div class="font-semibold">{{ formatDate(cycleCount.count_date) }}</div>
          </div>

          <div class="p-4 border rounded">
            <div class="text-sm text-gray-500 mb-1">로케이션</div>
            <div class="font-semibold">
              {{ cycleCount.location?.location_code || '전체' }}
            </div>
          </div>

          <div v-if="cycleCount.counted_by" class="p-4 border rounded">
            <div class="text-sm text-gray-500 mb-1">실사자</div>
            <div class="font-semibold">{{ cycleCount.counted_by.name }}</div>
          </div>

          <div class="p-4 border rounded">
            <div class="text-sm text-gray-500 mb-1">진행 상황</div>
            <div class="font-semibold">
              {{ countedLines }} / {{ totalLines }} 완료
              <span v-if="totalLines > 0" class="text-gray-500 text-sm ml-1">
                ({{ Math.round(countedLines / totalLines * 100) }}%)
              </span>
            </div>
          </div>
        </div>

        <div v-if="cycleCount.notes" class="mt-4 p-4 bg-gray-50 rounded">
          <div class="text-sm text-gray-500 mb-1">메모</div>
          <div class="text-gray-700">{{ cycleCount.notes }}</div>
        </div>
      </div>

      <!-- 통계 -->
      <div class="grid grid-cols-1 md:grid-cols-4 gap-4 mb-4">
        <div class="card">
          <div class="text-sm text-gray-500 mb-1">전체 항목</div>
          <div class="text-2xl font-bold">{{ totalLines }}</div>
        </div>
        <div class="card">
          <div class="text-sm text-gray-500 mb-1">일치</div>
          <div class="text-2xl font-bold text-green-600">{{ matchedLines }}</div>
        </div>
        <div class="card">
          <div class="text-sm text-gray-500 mb-1">차이 발생</div>
          <div class="text-2xl font-bold text-orange-600">{{ differenceLines }}</div>
        </div>
        <div class="card">
          <div class="text-sm text-gray-500 mb-1">미실사</div>
          <div class="text-2xl font-bold text-gray-600">{{ pendingLines }}</div>
        </div>
      </div>

      <!-- 액션 버튼 -->
      <div class="flex justify-end gap-2 mb-4">
        <Button
          v-if="cycleCount.status === 'scheduled'"
          label="실사 시작"
          icon="pi pi-play"
          severity="success"
          @click="startCount"
        />
        <Button
          v-if="cycleCount.status === 'in_progress'"
          label="실사 진행"
          icon="pi pi-arrow-right"
          severity="info"
          @click="goToExecute"
        />
        <Button
          v-if="['scheduled', 'in_progress'].includes(cycleCount.status)"
          label="취소"
          icon="pi pi-times"
          severity="danger"
          outlined
          @click="confirmCancel"
        />
      </div>

      <!-- 실사 라인 목록 -->
      <div class="card">
        <div class="flex justify-between items-center mb-4">
          <h3 class="text-lg font-semibold">실사 내역</h3>
          <div class="flex gap-2">
            <Button
              label="차이만 보기"
              :severity="showDifferenceOnly ? 'primary' : 'secondary'"
              size="small"
              outlined
              @click="showDifferenceOnly = !showDifferenceOnly"
            />
          </div>
        </div>

        <div class="overflow-auto">
          <table class="w-full text-sm">
            <thead class="bg-gray-50">
              <tr>
                <th class="px-4 py-2 text-left">품목</th>
                <th class="px-4 py-2 text-left">로케이션</th>
                <th class="px-4 py-2 text-left">LOT</th>
                <th class="px-4 py-2 text-right">예상 수량</th>
                <th class="px-4 py-2 text-right">실사 수량</th>
                <th class="px-4 py-2 text-right">차이</th>
                <th class="px-4 py-2 text-center">상태</th>
              </tr>
            </thead>
            <tbody>
              <tr
                v-for="line in filteredLines"
                :key="line.id"
                class="border-t hover:bg-gray-50"
              >
                <td class="px-4 py-2">
                  <div class="font-medium">{{ line.inventory?.item?.code }}</div>
                  <div class="text-gray-600 text-xs">{{ line.inventory?.item?.name }}</div>
                </td>
                <td class="px-4 py-2">{{ line.inventory?.location?.location_code }}</td>
                <td class="px-4 py-2">{{ line.inventory?.lot_number || '-' }}</td>
                <td class="px-4 py-2 text-right">{{ line.expected_quantity }}</td>
                <td class="px-4 py-2 text-right font-semibold">
                  {{ line.counted_quantity !== null ? line.counted_quantity : '-' }}
                </td>
                <td class="px-4 py-2 text-right">
                  <span v-if="line.counted_quantity !== null" :class="getDifferenceColor(line.difference)">
                    {{ line.difference > 0 ? '+' : '' }}{{ line.difference }}
                  </span>
                  <span v-else>-</span>
                </td>
                <td class="px-4 py-2 text-center">
                  <Tag :severity="getLineStatusSeverity(line.status)">
                    {{ getLineStatusLabel(line.status) }}
                  </Tag>
                </td>
              </tr>
            </tbody>
          </table>

          <div v-if="filteredLines.length === 0" class="text-center py-8 text-gray-500">
            표시할 데이터가 없습니다.
          </div>
        </div>
      </div>
    </template>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useConfirm } from 'primevue/useconfirm'
import { useToast } from 'primevue/usetoast'
import api from '@/services/api'
import Button from 'primevue/button'
import Tag from 'primevue/tag'

const route = useRoute()
const router = useRouter()
const confirm = useConfirm()
const toast = useToast()

const cycleCount = ref(null)
const showDifferenceOnly = ref(false)

const lines = computed(() => cycleCount.value?.cycle_count_lines || [])
const totalLines = computed(() => lines.value.length)
const countedLines = computed(() => lines.value.filter(l => l.status === 'counted' || l.status === 'adjusted').length)
const pendingLines = computed(() => lines.value.filter(l => l.status === 'pending').length)
const matchedLines = computed(() => lines.value.filter(l => l.counted_quantity !== null && l.difference === 0).length)
const differenceLines = computed(() => lines.value.filter(l => l.counted_quantity !== null && l.difference !== 0).length)

const filteredLines = computed(() => {
  if (showDifferenceOnly.value) {
    return lines.value.filter(l => l.counted_quantity !== null && l.difference !== 0)
  }
  return lines.value
})

function getStatusLabel(status) {
  const labels = {
    scheduled: '예정',
    in_progress: '진행중',
    completed: '완료',
    cancelled: '취소'
  }
  return labels[status] || status
}

function getStatusSeverity(status) {
  const severities = {
    scheduled: 'warn',
    in_progress: 'info',
    completed: 'success',
    cancelled: 'danger'
  }
  return severities[status] || 'secondary'
}

function getLineStatusLabel(status) {
  const labels = {
    pending: '대기',
    counted: '완료',
    adjusted: '조정완료'
  }
  return labels[status] || status
}

function getLineStatusSeverity(status) {
  const severities = {
    pending: 'warn',
    counted: 'success',
    adjusted: 'info'
  }
  return severities[status] || 'secondary'
}

function getDifferenceColor(diff) {
  if (diff === 0) return 'text-gray-600'
  if (diff > 0) return 'text-blue-600 font-semibold'
  return 'text-red-600 font-semibold'
}

function formatDate(date) {
  if (!date) return '-'
  return new Date(date).toLocaleDateString('ko-KR')
}

function formatDateTime(datetime) {
  if (!datetime) return '-'
  return new Date(datetime).toLocaleString('ko-KR')
}

async function fetchCycleCount() {
  try {
    const response = await api.get(`/api/v1/cycle_counts/${route.params.id}`)
    cycleCount.value = response.data.data
  } catch (error) {
    console.error('Failed to fetch cycle count:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '실사 정보를 불러올 수 없습니다.',
      life: 3000
    })
    goBack()
  }
}

async function startCount() {
  try {
    await api.post(`/api/v1/cycle_counts/${cycleCount.value.id}/start`)

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '실사가 시작되었습니다.',
      life: 3000
    })

    fetchCycleCount()
  } catch (error) {
    console.error('Failed to start cycle count:', error)

    const errorMessage = error.response?.data?.error || '실사 시작에 실패했습니다.'
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: errorMessage,
      life: 5000
    })
  }
}

function goToExecute() {
  router.push({ name: 'cycle-count-execute', params: { id: cycleCount.value.id } })
}

function confirmCancel() {
  confirm.require({
    message: `${cycleCount.value.count_number} 실사를 취소하시겠습니까?`,
    header: '취소 확인',
    icon: 'pi pi-exclamation-triangle',
    acceptLabel: '취소',
    rejectLabel: '아니오',
    accept: () => cancelCount()
  })
}

async function cancelCount() {
  try {
    await api.post(`/api/v1/cycle_counts/${cycleCount.value.id}/cancel`)

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '실사가 취소되었습니다.',
      life: 3000
    })

    fetchCycleCount()
  } catch (error) {
    console.error('Failed to cancel cycle count:', error)

    const errorMessage = error.response?.data?.error || '실사 취소에 실패했습니다.'
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: errorMessage,
      life: 5000
    })
  }
}

function goBack() {
  router.push({ name: 'cycle-counts' })
}

onMounted(() => {
  fetchCycleCount()
})
</script>
