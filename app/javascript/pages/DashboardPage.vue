<template>
  <div class="dashboard">
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-2xl font-bold text-gray-800">대시보드</h1>
      <div class="text-sm text-gray-600">
        <i class="pi pi-calendar"></i>
        {{ currentDate }}
      </div>
    </div>

    <!-- KPI Cards -->
    <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
      <div class="stat-card">
        <div class="stat-icon bg-blue-100 text-blue-600">
          <i class="pi pi-box text-2xl"></i>
        </div>
        <div class="stat-content">
          <span class="stat-value">{{ summary.inventory?.total_quantity?.toLocaleString() || 0 }}</span>
          <span class="stat-label">총 재고 수량</span>
          <span class="stat-sublabel">{{ summary.inventory?.total_items || 0 }}개 품목</span>
        </div>
      </div>

      <div class="stat-card">
        <div class="stat-icon bg-green-100 text-green-600">
          <i class="pi pi-download text-2xl"></i>
        </div>
        <div class="stat-content">
          <span class="stat-value">{{ summary.inbound?.pending_count || 0 }}</span>
          <span class="stat-label">입고 대기</span>
          <span class="stat-sublabel">오늘 {{ summary.inbound?.today_count || 0 }}건</span>
        </div>
      </div>

      <div class="stat-card">
        <div class="stat-icon bg-orange-100 text-orange-600">
          <i class="pi pi-upload text-2xl"></i>
        </div>
        <div class="stat-content">
          <span class="stat-value">{{ summary.outbound?.pending_count || 0 }}</span>
          <span class="stat-label">출고 대기</span>
          <span class="stat-sublabel">오늘 {{ summary.outbound?.today_count || 0 }}건</span>
        </div>
      </div>

      <div class="stat-card">
        <div class="stat-icon bg-red-100 text-red-600">
          <i class="pi pi-exclamation-triangle text-2xl"></i>
        </div>
        <div class="stat-content">
          <span class="stat-value">{{ summary.inventory?.low_stock_items || 0 }}</span>
          <span class="stat-label">안전재고 미달</span>
          <span class="stat-sublabel">{{ summary.inventory?.total_locations || 0 }}개 로케이션</span>
        </div>
      </div>
    </div>

    <!-- Secondary Stats -->
    <div class="grid grid-cols-1 md:grid-cols-3 gap-4 mb-6">
      <div class="card">
        <div class="flex items-center justify-between mb-2">
          <span class="text-sm text-gray-600">입고 진행중</span>
          <i class="pi pi-arrow-down text-green-600"></i>
        </div>
        <div class="text-2xl font-bold text-gray-800">{{ summary.inbound?.in_progress_count || 0 }}</div>
      </div>

      <div class="card">
        <div class="flex items-center justify-between mb-2">
          <span class="text-sm text-gray-600">출고 진행중</span>
          <i class="pi pi-arrow-up text-orange-600"></i>
        </div>
        <div class="text-2xl font-bold text-gray-800">
          {{ (summary.outbound?.allocated_count || 0) + (summary.outbound?.picked_count || 0) }}
        </div>
      </div>

      <div class="card">
        <div class="flex items-center justify-between mb-2">
          <span class="text-sm text-gray-600">승인 대기 조정</span>
          <i class="pi pi-sliders-h text-blue-600"></i>
        </div>
        <div class="text-2xl font-bold text-gray-800">{{ summary.adjustments?.pending_approval || 0 }}</div>
      </div>
    </div>

    <!-- Charts -->
    <div class="grid grid-cols-1 lg:grid-cols-2 gap-6 mb-6">
      <!-- Inbound Trend Chart -->
      <div class="card">
        <div class="flex justify-between items-center mb-4">
          <h2 class="text-lg font-semibold text-gray-700">입고 추이 (최근 7일)</h2>
          <Button
            icon="pi pi-refresh"
            text
            rounded
            size="small"
            @click="fetchInboundSummary"
          />
        </div>
        <Chart v-if="inboundChartData" type="bar" :data="inboundChartData" :options="chartOptions" class="h-64" />
        <div v-else class="h-64 flex items-center justify-center text-gray-400">
          <i class="pi pi-spin pi-spinner text-2xl"></i>
        </div>
      </div>

      <!-- Outbound Trend Chart -->
      <div class="card">
        <div class="flex justify-between items-center mb-4">
          <h2 class="text-lg font-semibold text-gray-700">출고 추이 (최근 7일)</h2>
          <Button
            icon="pi pi-refresh"
            text
            rounded
            size="small"
            @click="fetchOutboundSummary"
          />
        </div>
        <Chart v-if="outboundChartData" type="bar" :data="outboundChartData" :options="chartOptions" class="h-64" />
        <div v-else class="h-64 flex items-center justify-center text-gray-400">
          <i class="pi pi-spin pi-spinner text-2xl"></i>
        </div>
      </div>
    </div>

    <!-- Status Summary -->
    <div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
      <!-- Inbound Status -->
      <div class="card">
        <h2 class="text-lg font-semibold text-gray-700 mb-4">입고 현황</h2>
        <div v-if="inboundSummary?.by_status" class="space-y-3">
          <div v-for="(count, status) in inboundSummary.by_status" :key="status" class="flex items-center justify-between">
            <div class="flex items-center gap-2">
              <Tag :severity="getInboundStatusSeverity(status)">{{ getInboundStatusLabel(status) }}</Tag>
            </div>
            <div class="text-lg font-semibold">{{ count }}건</div>
          </div>
        </div>
        <div v-else class="text-center py-8 text-gray-400">
          데이터를 불러오는 중...
        </div>
      </div>

      <!-- Outbound Status -->
      <div class="card">
        <h2 class="text-lg font-semibold text-gray-700 mb-4">출고 현황</h2>
        <div v-if="outboundSummary?.by_status" class="space-y-3">
          <div v-for="(count, status) in outboundSummary.by_status" :key="status" class="flex items-center justify-between">
            <div class="flex items-center gap-2">
              <Tag :severity="getOutboundStatusSeverity(status)">{{ getOutboundStatusLabel(status) }}</Tag>
            </div>
            <div class="text-lg font-semibold">{{ count }}건</div>
          </div>
        </div>
        <div v-else class="text-center py-8 text-gray-400">
          데이터를 불러오는 중...
        </div>
      </div>
    </div>

    <!-- Quick Actions -->
    <div class="card mt-6">
      <h2 class="text-lg font-semibold text-gray-700 mb-4">빠른 작업</h2>
      <div class="grid grid-cols-2 md:grid-cols-4 gap-4">
        <Button
          label="입고 등록"
          icon="pi pi-plus"
          class="p-button-outlined"
          @click="$router.push('/inbounds/create')"
        />
        <Button
          label="출고 등록"
          icon="pi pi-plus"
          class="p-button-outlined"
          @click="$router.push('/outbounds/create')"
        />
        <Button
          label="재고 이동"
          icon="pi pi-arrows-h"
          class="p-button-outlined"
          @click="$router.push('/transfers/create')"
        />
        <Button
          label="재고 조정"
          icon="pi pi-sliders-h"
          class="p-button-outlined"
          @click="$router.push('/inventories/adjustment')"
        />
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useToast } from 'primevue/usetoast'
import api from '@/services/api'
import Chart from 'primevue/chart'
import Button from 'primevue/button'
import Tag from 'primevue/tag'

const toast = useToast()

const summary = ref({})
const inboundSummary = ref({})
const outboundSummary = ref({})
const inboundChartData = ref(null)
const outboundChartData = ref(null)

const currentDate = computed(() => {
  return new Date().toLocaleDateString('ko-KR', {
    year: 'numeric',
    month: 'long',
    day: 'numeric',
    weekday: 'long'
  })
})

const chartOptions = {
  responsive: true,
  maintainAspectRatio: false,
  plugins: {
    legend: {
      display: false
    }
  },
  scales: {
    y: {
      beginAtZero: true,
      ticks: {
        precision: 0
      }
    }
  }
}

async function fetchSummary() {
  try {
    const response = await api.get('/api/v1/dashboard')
    summary.value = response.data.data
  } catch (error) {
    console.error('Failed to fetch dashboard summary:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '대시보드 데이터를 불러올 수 없습니다.',
      life: 3000
    })
  }
}

async function fetchInboundSummary() {
  try {
    const endDate = new Date()
    const startDate = new Date()
    startDate.setDate(startDate.getDate() - 6) // Last 7 days

    const response = await api.get('/api/v1/dashboard/inbound_summary', {
      params: {
        start_date: startDate.toISOString().split('T')[0],
        end_date: endDate.toISOString().split('T')[0]
      }
    })

    inboundSummary.value = response.data.data

    // Prepare chart data
    if (inboundSummary.value.daily_trend) {
      const labels = Object.keys(inboundSummary.value.daily_trend).sort()
      const data = labels.map(date => inboundSummary.value.daily_trend[date])

      inboundChartData.value = {
        labels: labels.map(date => new Date(date).toLocaleDateString('ko-KR', { month: 'short', day: 'numeric' })),
        datasets: [
          {
            label: '입고 건수',
            backgroundColor: '#10b981',
            borderColor: '#059669',
            data: data
          }
        ]
      }
    }
  } catch (error) {
    console.error('Failed to fetch inbound summary:', error)
  }
}

async function fetchOutboundSummary() {
  try {
    const endDate = new Date()
    const startDate = new Date()
    startDate.setDate(startDate.getDate() - 6) // Last 7 days

    const response = await api.get('/api/v1/dashboard/outbound_summary', {
      params: {
        start_date: startDate.toISOString().split('T')[0],
        end_date: endDate.toISOString().split('T')[0]
      }
    })

    outboundSummary.value = response.data.data

    // Prepare chart data
    if (outboundSummary.value.daily_trend) {
      const labels = Object.keys(outboundSummary.value.daily_trend).sort()
      const data = labels.map(date => outboundSummary.value.daily_trend[date])

      outboundChartData.value = {
        labels: labels.map(date => new Date(date).toLocaleDateString('ko-KR', { month: 'short', day: 'numeric' })),
        datasets: [
          {
            label: '출고 건수',
            backgroundColor: '#f97316',
            borderColor: '#ea580c',
            data: data
          }
        ]
      }
    }
  } catch (error) {
    console.error('Failed to fetch outbound summary:', error)
  }
}

function getInboundStatusLabel(status) {
  const labels = {
    pending: '대기',
    in_progress: '진행중',
    received: '검수완료',
    putaway: '적치완료',
    completed: '완료',
    cancelled: '취소'
  }
  return labels[status] || status
}

function getInboundStatusSeverity(status) {
  const severities = {
    pending: 'warn',
    in_progress: 'info',
    received: 'success',
    putaway: 'success',
    completed: 'success',
    cancelled: 'danger'
  }
  return severities[status] || 'secondary'
}

function getOutboundStatusLabel(status) {
  const labels = {
    pending: '대기',
    allocated: '할당완료',
    picked: '피킹완료',
    packed: '포장완료',
    shipped: '출하완료',
    cancelled: '취소'
  }
  return labels[status] || status
}

function getOutboundStatusSeverity(status) {
  const severities = {
    pending: 'warn',
    allocated: 'info',
    picked: 'info',
    packed: 'success',
    shipped: 'success',
    cancelled: 'danger'
  }
  return severities[status] || 'secondary'
}

onMounted(() => {
  fetchSummary()
  fetchInboundSummary()
  fetchOutboundSummary()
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
  transition: transform 0.2s, box-shadow 0.2s;
}

.stat-card:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
}

.stat-icon {
  width: 3.5rem;
  height: 3.5rem;
  border-radius: 0.5rem;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.stat-content {
  display: flex;
  flex-direction: column;
  gap: 0.125rem;
}

.stat-value {
  font-size: 1.5rem;
  font-weight: 700;
  color: #1f2937;
  line-height: 1.2;
}

.stat-label {
  font-size: 0.875rem;
  color: #6b7280;
  font-weight: 500;
}

.stat-sublabel {
  font-size: 0.75rem;
  color: #9ca3af;
}
</style>
