<template>
  <div class="item-form">
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-2xl font-bold text-gray-800">
        {{ isEditMode ? '품목 수정' : '품목 등록' }}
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
        <!-- 기본 정보 -->
        <div class="grid grid-cols-2 gap-4 mb-6">
          <div class="form-field">
            <label for="item_code" class="form-label required">품목코드</label>
            <InputText
              id="item_code"
              v-model="form.item_code"
              :class="{ 'p-invalid': errors.item_code }"
              :disabled="isEditMode"
              class="w-full"
              required
            />
            <small v-if="errors.item_code" class="p-error">{{ errors.item_code }}</small>
          </div>

          <div class="form-field">
            <label for="barcode" class="form-label">바코드</label>
            <BarcodeInput
              v-model="form.barcode"
              :class="{ 'p-invalid': errors.barcode }"
              placeholder="바코드 입력"
              class="w-full"
            />
            <small v-if="errors.barcode" class="p-error">{{ errors.barcode }}</small>
          </div>
        </div>

        <div class="form-field mb-6">
          <label for="name" class="form-label required">품목명</label>
          <InputText
            id="name"
            v-model="form.name"
            :class="{ 'p-invalid': errors.name }"
            class="w-full"
            required
          />
          <small v-if="errors.name" class="p-error">{{ errors.name }}</small>
        </div>

        <div class="form-field mb-6">
          <label for="description" class="form-label">설명</label>
          <Textarea
            id="description"
            v-model="form.description"
            rows="3"
            class="w-full"
          />
        </div>

        <!-- 분류 정보 -->
        <div class="grid grid-cols-3 gap-4 mb-6">
          <div class="form-field">
            <label for="unit" class="form-label required">단위</label>
            <Dropdown
              id="unit"
              v-model="form.unit"
              :options="unitOptions"
              :class="{ 'p-invalid': errors.unit }"
              placeholder="선택"
              class="w-full"
              editable
              required
            />
            <small v-if="errors.unit" class="p-error">{{ errors.unit }}</small>
          </div>

          <div class="form-field">
            <label for="category" class="form-label">카테고리</label>
            <InputText
              id="category"
              v-model="form.category"
              class="w-full"
            />
          </div>

          <div class="form-field">
            <label for="brand" class="form-label">브랜드</label>
            <InputText
              id="brand"
              v-model="form.brand"
              class="w-full"
            />
          </div>
        </div>

        <!-- 치수/무게 -->
        <div class="grid grid-cols-4 gap-4 mb-6">
          <div class="form-field">
            <label for="width" class="form-label">가로 (cm)</label>
            <InputNumber
              id="width"
              v-model="form.width"
              :min="0"
              :maxFractionDigits="2"
              class="w-full"
            />
          </div>

          <div class="form-field">
            <label for="height" class="form-label">세로 (cm)</label>
            <InputNumber
              id="height"
              v-model="form.height"
              :min="0"
              :maxFractionDigits="2"
              class="w-full"
            />
          </div>

          <div class="form-field">
            <label for="depth" class="form-label">높이 (cm)</label>
            <InputNumber
              id="depth"
              v-model="form.depth"
              :min="0"
              :maxFractionDigits="2"
              class="w-full"
            />
          </div>

          <div class="form-field">
            <label for="weight" class="form-label">무게 (kg)</label>
            <InputNumber
              id="weight"
              v-model="form.weight"
              :min="0"
              :maxFractionDigits="3"
              class="w-full"
            />
          </div>
        </div>

        <!-- 재고 설정 -->
        <div class="grid grid-cols-2 gap-4 mb-6">
          <div class="form-field">
            <label for="safety_stock" class="form-label">안전재고</label>
            <InputNumber
              id="safety_stock"
              v-model="form.safety_stock"
              :min="0"
              class="w-full"
            />
          </div>

          <div class="form-field flex items-center pt-6">
            <Checkbox
              id="active"
              v-model="form.active"
              :binary="true"
            />
            <label for="active" class="ml-2">활성</label>
          </div>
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
import { ref, computed, onMounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useToast } from 'primevue/usetoast'
import api from '@/services/api'
import BarcodeInput from '@/components/common/BarcodeInput.vue'
import InputText from 'primevue/inputtext'
import Textarea from 'primevue/textarea'
import InputNumber from 'primevue/inputnumber'
import Dropdown from 'primevue/dropdown'
import Checkbox from 'primevue/checkbox'
import Button from 'primevue/button'

const router = useRouter()
const route = useRoute()
const toast = useToast()

const itemId = computed(() => route.params.id)
const isEditMode = computed(() => !!itemId.value)

const form = ref({
  item_code: '',
  barcode: '',
  name: '',
  description: '',
  unit: 'EA',
  category: '',
  brand: '',
  width: null,
  height: null,
  depth: null,
  weight: null,
  safety_stock: 0,
  active: true
})

const errors = ref({})
const submitting = ref(false)

const unitOptions = [
  'EA', 'BOX', 'PALLET', 'KG', 'G', 'L', 'ML', 'M', 'CM'
]

async function fetchItem() {
  if (!isEditMode.value) return

  try {
    const response = await api.get(`/api/v1/items/${itemId.value}`)
    Object.assign(form.value, response.data.data)
  } catch (error) {
    console.error('Failed to fetch item:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '품목 정보를 불러올 수 없습니다.',
      life: 3000
    })
  }
}

async function handleSubmit() {
  errors.value = {}
  submitting.value = true

  try {
    if (isEditMode.value) {
      await api.put(`/api/v1/items/${itemId.value}`, { item: form.value })
      toast.add({
        severity: 'success',
        summary: '성공',
        detail: '품목이 수정되었습니다.',
        life: 3000
      })
    } else {
      await api.post('/api/v1/items', { item: form.value })
      toast.add({
        severity: 'success',
        summary: '성공',
        detail: '품목이 등록되었습니다.',
        life: 3000
      })
    }
    goToList()
  } catch (error) {
    console.error('Failed to save item:', error)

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
        detail: '품목 저장에 실패했습니다.',
        life: 3000
      })
    }
  } finally {
    submitting.value = false
  }
}

function goToList() {
  router.push({ name: 'items' })
}

onMounted(() => {
  fetchItem()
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
