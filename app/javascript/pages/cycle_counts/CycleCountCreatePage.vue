<template>
  <div class="cycle-count-create">
    <div class="flex items-center gap-4 mb-6">
      <Button icon="pi pi-arrow-left" severity="secondary" text @click="goBack" />
      <h1 class="text-2xl font-bold text-gray-800">실사 계획 생성</h1>
    </div>

    <div class="card">
      <form @submit.prevent="handleSubmit">
        <!-- Step Indicator -->
        <div class="mb-6 p-4 bg-blue-50 rounded-lg">
          <div class="flex items-center gap-2 text-sm">
            <i class="pi pi-info-circle text-blue-600"></i>
            <span class="text-blue-800">
              {{ currentStep === 1 ? '기본 정보 입력' : '실사 대상 선택' }}
            </span>
          </div>
        </div>

        <!-- Step 1: 기본 정보 -->
        <div v-if="currentStep === 1" class="space-y-4">
          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div class="form-field">
              <label class="form-label required">실사 일자</label>
              <Calendar
                v-model="form.countDate"
                dateFormat="yy-mm-dd"
                :class="{ 'p-invalid': errors.countDate }"
                class="w-full"
              />
              <small v-if="errors.countDate" class="p-error">{{ errors.countDate }}</small>
            </div>

            <div class="form-field">
              <label class="form-label">로케이션 (선택사항)</label>
              <BarcodeInput
                v-model="locationCode"
                placeholder="로케이션 스캔 (전체 실사는 비워두세요)"
                @scan="handleLocationScan"
                :clearAfterScan="false"
              />
              <div v-if="selectedLocation" class="mt-2 p-2 bg-green-50 border border-green-200 rounded text-sm">
                <div class="font-semibold text-green-800">{{ selectedLocation.location_code }}</div>
              </div>
            </div>
          </div>

          <div class="form-field">
            <label class="form-label">메모</label>
            <Textarea
              v-model="form.notes"
              rows="3"
              class="w-full"
              placeholder="실사 관련 메모 (선택사항)"
            />
          </div>

          <div class="flex justify-end gap-2 pt-4 border-t">
            <Button
              label="취소"
              severity="secondary"
              @click="goBack"
              type="button"
            />
            <Button
              label="다음"
              icon="pi pi-arrow-right"
              iconPos="right"
              @click="goToStep2"
              type="button"
            />
          </div>
        </div>

        <!-- Step 2: 실사 대상 재고 조회 -->
        <div v-if="currentStep === 2" class="space-y-4">
          <div class="mb-4 p-4 bg-yellow-50 border border-yellow-200 rounded">
            <div class="flex items-center gap-2 text-sm text-yellow-800">
              <i class="pi pi-exclamation-triangle"></i>
              <span v-if="selectedLocation">
                로케이션 {{ selectedLocation.location_code }}의 재고를 실사합니다.
              </span>
              <span v-else>
                전체 재고를 실사합니다. (재고가 많을 경우 시간이 오래 걸릴 수 있습니다)
              </span>
            </div>
          </div>

          <div v-if="loadingInventories" class="text-center py-8">
            <i class="pi pi-spin pi-spinner text-4xl text-gray-400"></i>
            <p class="text-gray-600 mt-4">재고 정보를 불러오는 중...</p>
          </div>

          <div v-else-if="targetInventories.length === 0" class="text-center py-8">
            <i class="pi pi-inbox text-4xl text-gray-400"></i>
            <p class="text-gray-600 mt-4">실사 대상 재고가 없습니다.</p>
          </div>

          <div v-else>
            <div class="mb-4">
              <strong>실사 대상: {{ targetInventories.length }}개 재고</strong>
            </div>

            <div class="overflow-auto max-h-96 border rounded">
              <table class="w-full text-sm">
                <thead class="bg-gray-50 sticky top-0">
                  <tr>
                    <th class="px-4 py-2 text-left">품목</th>
                    <th class="px-4 py-2 text-left">로케이션</th>
                    <th class="px-4 py-2 text-left">LOT</th>
                    <th class="px-4 py-2 text-right">예상 수량</th>
                  </tr>
                </thead>
                <tbody>
                  <tr v-for="inv in targetInventories" :key="inv.id" class="border-t hover:bg-gray-50">
                    <td class="px-4 py-2">
                      <div class="font-medium">{{ inv.item?.code }}</div>
                      <div class="text-gray-600 text-xs">{{ inv.item?.name }}</div>
                    </td>
                    <td class="px-4 py-2">{{ inv.location?.location_code }}</td>
                    <td class="px-4 py-2">{{ inv.lot_number || '-' }}</td>
                    <td class="px-4 py-2 text-right font-semibold">{{ inv.quantity }}</td>
                  </tr>
                </tbody>
              </table>
            </div>
          </div>

          <div class="flex justify-between gap-2 pt-4 border-t">
            <Button
              label="이전"
              icon="pi pi-arrow-left"
              severity="secondary"
              @click="currentStep = 1"
              type="button"
            />
            <Button
              label="실사 계획 생성"
              icon="pi pi-check"
              type="submit"
              :loading="submitting"
              :disabled="targetInventories.length === 0"
            />
          </div>
        </div>
      </form>
    </div>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import { useRouter } from 'vue-router'
import { useToast } from 'primevue/usetoast'
import api from '@/services/api'
import BarcodeInput from '@/components/common/BarcodeInput.vue'
import Calendar from 'primevue/calendar'
import Textarea from 'primevue/textarea'
import Button from 'primevue/button'

const router = useRouter()
const toast = useToast()

const currentStep = ref(1)
const locationCode = ref('')
const selectedLocation = ref(null)
const targetInventories = ref([])
const loadingInventories = ref(false)

const form = ref({
  countDate: new Date(),
  notes: ''
})

const errors = ref({})
const submitting = ref(false)

async function handleLocationScan() {
  if (!locationCode.value) return

  try {
    const response = await api.get('/api/v1/locations', {
      params: {
        q: {
          barcode_or_location_code_eq: locationCode.value
        }
      }
    })

    const locations = response.data.data
    if (locations.length === 0) {
      toast.add({
        severity: 'error',
        summary: '오류',
        detail: '로케이션을 찾을 수 없습니다.',
        life: 3000
      })
      return
    }

    selectedLocation.value = locations[0]

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: `로케이션: ${selectedLocation.value.location_code}`,
      life: 2000
    })
  } catch (error) {
    console.error('Failed to fetch location:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '로케이션 조회에 실패했습니다.',
      life: 3000
    })
  }
}

async function goToStep2() {
  errors.value = {}

  if (!form.value.countDate) {
    errors.value.countDate = '실사 일자를 선택하세요.'
    return
  }

  currentStep.value = 2
  await loadTargetInventories()
}

async function loadTargetInventories() {
  loadingInventories.value = true
  try {
    const params = {
      per_page: 1000,
      q: {}
    }

    if (selectedLocation.value) {
      params.q['location_id_eq'] = selectedLocation.value.id
    }

    const response = await api.get('/api/v1/inventories', { params })
    targetInventories.value = response.data.data || []

    if (targetInventories.value.length === 0) {
      toast.add({
        severity: 'warn',
        summary: '알림',
        detail: '실사 대상 재고가 없습니다.',
        life: 3000
      })
    }
  } catch (error) {
    console.error('Failed to fetch inventories:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '재고 조회에 실패했습니다.',
      life: 3000
    })
  } finally {
    loadingInventories.value = false
  }
}

async function handleSubmit() {
  if (targetInventories.value.length === 0) {
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '실사 대상 재고가 없습니다.',
      life: 3000
    })
    return
  }

  submitting.value = true

  try {
    const dateStr = form.value.countDate.toISOString().split('T')[0]
    const payload = {
      cycle_count: {
        count_date: dateStr,
        location_id: selectedLocation.value?.id || null,
        notes: form.value.notes || null
      },
      inventory_ids: targetInventories.value.map(inv => inv.id)
    }

    const response = await api.post('/api/v1/cycle_counts', payload)
    const cycleCount = response.data.data

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '실사 계획이 생성되었습니다.',
      life: 3000
    })

    router.push({ name: 'cycle-count-detail', params: { id: cycleCount.id } })
  } catch (error) {
    console.error('Failed to create cycle count:', error)

    const errorMessage = error.response?.data?.error || error.response?.data?.errors?.[0] || '실사 계획 생성에 실패했습니다.'
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: errorMessage,
      life: 5000
    })
  } finally {
    submitting.value = false
  }
}

function goBack() {
  router.push({ name: 'cycle-counts' })
}
</script>

<style scoped>
.form-label.required::after {
  content: ' *';
  color: #ef4444;
}

.form-field {
  display: flex;
  flex-direction: column;
}

.form-label {
  font-weight: 600;
  margin-bottom: 0.5rem;
  color: #374151;
}
</style>
