<template>
  <div class="location-form">
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-2xl font-bold text-gray-800">
        {{ isEditMode ? '로케이션 수정' : '로케이션 등록' }}
      </h1>
      <Button
        label="목록으로"
        icon="pi pi-list"
        severity="secondary"
        @click="goToList"
      />
    </div>

    <div class="card">
      <form @submit.prevent="handleSubmit">
        <!-- 로케이션 코드 -->
        <div class="form-field mb-6">
          <label for="location_code" class="form-label required">로케이션 코드</label>
          <InputText
            id="location_code"
            v-model="form.location_code"
            :class="{ 'p-invalid': errors.location_code }"
            :disabled="isEditMode"
            placeholder="예: A-01-01-01-01"
            class="w-full"
            required
          />
          <small v-if="errors.location_code" class="p-error">{{ errors.location_code }}</small>
          <small class="text-gray-500">형식: Zone-Aisle-Rack-Level-Bin</small>
        </div>

        <!-- 계층 구조 -->
        <div class="grid grid-cols-5 gap-4 mb-6">
          <div class="form-field">
            <label for="zone" class="form-label required">Zone</label>
            <InputText
              id="zone"
              v-model="form.zone"
              :class="{ 'p-invalid': errors.zone }"
              placeholder="A"
              class="w-full"
              maxlength="2"
              @input="updateLocationCode"
              required
            />
            <small v-if="errors.zone" class="p-error">{{ errors.zone }}</small>
          </div>

          <div class="form-field">
            <label for="aisle" class="form-label required">Aisle</label>
            <InputText
              id="aisle"
              v-model="form.aisle"
              :class="{ 'p-invalid': errors.aisle }"
              placeholder="01"
              class="w-full"
              maxlength="2"
              @input="updateLocationCode"
              required
            />
          </div>

          <div class="form-field">
            <label for="rack" class="form-label required">Rack</label>
            <InputText
              id="rack"
              v-model="form.rack"
              :class="{ 'p-invalid': errors.rack }"
              placeholder="01"
              class="w-full"
              maxlength="2"
              @input="updateLocationCode"
              required
            />
          </div>

          <div class="form-field">
            <label for="level" class="form-label required">Level</label>
            <InputText
              id="level"
              v-model="form.level"
              :class="{ 'p-invalid': errors.level }"
              placeholder="01"
              class="w-full"
              maxlength="2"
              @input="updateLocationCode"
              required
            />
          </div>

          <div class="form-field">
            <label for="bin" class="form-label required">Bin</label>
            <InputText
              id="bin"
              v-model="form.bin"
              :class="{ 'p-invalid': errors.bin }"
              placeholder="01"
              class="w-full"
              maxlength="2"
              @input="updateLocationCode"
              required
            />
          </div>
        </div>

        <!-- 바코드 및 타입 -->
        <div class="grid grid-cols-2 gap-4 mb-6">
          <div class="form-field">
            <label for="barcode" class="form-label">바코드</label>
            <div class="flex gap-2">
              <BarcodeInput
                v-model="form.barcode"
                :class="{ 'p-invalid': errors.barcode }"
                placeholder="바코드 입력"
                class="flex-1"
              />
              <Button
                label="자동생성"
                size="small"
                @click="generateBarcode"
                type="button"
              />
            </div>
            <small v-if="errors.barcode" class="p-error">{{ errors.barcode }}</small>
          </div>

          <div class="form-field">
            <label for="location_type" class="form-label required">타입</label>
            <Dropdown
              id="location_type"
              v-model="form.location_type"
              :options="locationTypes"
              optionLabel="label"
              optionValue="value"
              :class="{ 'p-invalid': errors.location_type }"
              placeholder="선택"
              class="w-full"
              required
            />
            <small v-if="errors.location_type" class="p-error">{{ errors.location_type }}</small>
          </div>
        </div>

        <!-- 상태 -->
        <div class="form-field flex items-center mb-6">
          <Checkbox
            id="active"
            v-model="form.active"
            :binary="true"
          />
          <label for="active" class="ml-2">활성</label>
        </div>

        <!-- 버튼 -->
        <div class="flex justify-end gap-2 pt-4 border-t">
          <Button
            label="취소"
            severity="secondary"
            @click="goToList"
            type="button"
          />
          <Button
            :label="isEditMode ? '수정' : '등록'"
            type="submit"
            :loading="submitting"
          />
        </div>
      </form>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, watch, onMounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useToast } from 'primevue/usetoast'
import api from '@/services/api'
import BarcodeInput from '@/components/common/BarcodeInput.vue'
import InputText from 'primevue/inputtext'
import Dropdown from 'primevue/dropdown'
import Checkbox from 'primevue/checkbox'
import Button from 'primevue/button'

const router = useRouter()
const route = useRoute()
const toast = useToast()

const locationId = computed(() => route.params.id)
const isEditMode = computed(() => !!locationId.value)

const form = ref({
  location_code: '',
  barcode: '',
  zone: '',
  aisle: '',
  rack: '',
  level: '',
  bin: '',
  location_type: 'general',
  active: true
})

const errors = ref({})
const submitting = ref(false)

const locationTypes = [
  { label: '일반 보관', value: 'general' },
  { label: '피킹 구역', value: 'fast_mover' },
  { label: '벌크 구역', value: 'bulk' },
  { label: '검수 구역', value: 'inspection' },
  { label: '불량 구역', value: 'defect' }
]

function updateLocationCode() {
  const { zone, aisle, rack, level, bin } = form.value
  if (zone && aisle && rack && level && bin) {
    form.value.location_code = `${zone}-${aisle}-${rack}-${level}-${bin}`
  }
}

function generateBarcode() {
  const { zone, aisle, rack, level, bin } = form.value
  if (zone && aisle && rack && level && bin) {
    form.value.barcode = `LOC${zone}${aisle}${rack}${level}${bin}`
  } else {
    toast.add({
      severity: 'warn',
      summary: '경고',
      detail: '모든 계층 정보를 입력해주세요.',
      life: 3000
    })
  }
}

async function fetchLocation() {
  if (!isEditMode.value) return

  try {
    const response = await api.get(`/api/v1/locations/${locationId.value}`)
    Object.assign(form.value, response.data.data)
  } catch (error) {
    console.error('Failed to fetch location:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '로케이션 정보를 불러올 수 없습니다.',
      life: 3000
    })
  }
}

async function handleSubmit() {
  errors.value = {}
  submitting.value = true

  try {
    if (isEditMode.value) {
      await api.put(`/api/v1/locations/${locationId.value}`, { location: form.value })
      toast.add({
        severity: 'success',
        summary: '성공',
        detail: '로케이션이 수정되었습니다.',
        life: 3000
      })
    } else {
      await api.post('/api/v1/locations', { location: form.value })
      toast.add({
        severity: 'success',
        summary: '성공',
        detail: '로케이션이 등록되었습니다.',
        life: 3000
      })
    }
    goToList()
  } catch (error) {
    console.error('Failed to save location:', error)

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
        detail: '로케이션 저장에 실패했습니다.',
        life: 3000
      })
    }
  } finally {
    submitting.value = false
  }
}

function goToList() {
  router.push({ name: 'locations' })
}

onMounted(() => {
  fetchLocation()
})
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
