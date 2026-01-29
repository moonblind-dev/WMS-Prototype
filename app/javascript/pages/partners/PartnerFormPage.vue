<template>
  <div class="partner-form">
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-2xl font-bold text-gray-800">
        {{ isEditMode ? '거래처 수정' : '거래처 등록' }}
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
            <label for="partner_code" class="form-label required">거래처코드</label>
            <InputText
              id="partner_code"
              v-model="form.partner_code"
              :class="{ 'p-invalid': errors.partner_code }"
              :disabled="isEditMode"
              class="w-full"
              required
            />
            <small v-if="errors.partner_code" class="p-error">{{ errors.partner_code }}</small>
          </div>

          <div class="form-field">
            <label for="partner_type" class="form-label required">거래처 구분</label>
            <Dropdown
              id="partner_type"
              v-model="form.partner_type"
              :options="partnerTypes"
              optionLabel="label"
              optionValue="value"
              :class="{ 'p-invalid': errors.partner_type }"
              placeholder="선택"
              class="w-full"
              required
            />
            <small v-if="errors.partner_type" class="p-error">{{ errors.partner_type }}</small>
          </div>
        </div>

        <div class="form-field mb-6">
          <label for="name" class="form-label required">거래처명</label>
          <InputText
            id="name"
            v-model="form.name"
            :class="{ 'p-invalid': errors.name }"
            class="w-full"
            required
          />
          <small v-if="errors.name" class="p-error">{{ errors.name }}</small>
        </div>

        <!-- 담당자 정보 -->
        <h3 class="text-lg font-semibold mb-4 mt-6">담당자 정보</h3>
        <div class="grid grid-cols-3 gap-4 mb-6">
          <div class="form-field">
            <label for="contact_name" class="form-label">담당자명</label>
            <InputText
              id="contact_name"
              v-model="form.contact_name"
              class="w-full"
            />
          </div>

          <div class="form-field">
            <label for="contact_phone" class="form-label">연락처</label>
            <InputText
              id="contact_phone"
              v-model="form.contact_phone"
              class="w-full"
              placeholder="010-1234-5678"
            />
          </div>

          <div class="form-field">
            <label for="contact_email" class="form-label">이메일</label>
            <InputText
              id="contact_email"
              v-model="form.contact_email"
              type="email"
              class="w-full"
              placeholder="email@example.com"
            />
          </div>
        </div>

        <!-- 주소 정보 -->
        <h3 class="text-lg font-semibold mb-4 mt-6">주소 정보</h3>
        <div class="form-field mb-4">
          <label for="address" class="form-label">주소</label>
          <InputText
            id="address"
            v-model="form.address"
            class="w-full"
          />
        </div>

        <div class="grid grid-cols-2 gap-4 mb-6">
          <div class="form-field">
            <label for="city" class="form-label">도시</label>
            <InputText
              id="city"
              v-model="form.city"
              class="w-full"
            />
          </div>

          <div class="form-field">
            <label for="postal_code" class="form-label">우편번호</label>
            <InputText
              id="postal_code"
              v-model="form.postal_code"
              class="w-full"
            />
          </div>
        </div>

        <!-- 비고 -->
        <div class="form-field mb-6">
          <label for="notes" class="form-label">비고</label>
          <Textarea
            id="notes"
            v-model="form.notes"
            rows="3"
            class="w-full"
          />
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
import { ref, computed, onMounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useToast } from 'primevue/usetoast'
import api from '@/services/api'
import InputText from 'primevue/inputtext'
import Textarea from 'primevue/textarea'
import Dropdown from 'primevue/dropdown'
import Checkbox from 'primevue/checkbox'
import Button from 'primevue/button'

const router = useRouter()
const route = useRoute()
const toast = useToast()

const partnerId = computed(() => route.params.id)
const isEditMode = computed(() => !!partnerId.value)

const form = ref({
  partner_code: '',
  name: '',
  partner_type: 'supplier',
  contact_name: '',
  contact_phone: '',
  contact_email: '',
  address: '',
  city: '',
  postal_code: '',
  notes: '',
  active: true
})

const errors = ref({})
const submitting = ref(false)

const partnerTypes = [
  { label: '공급업체', value: 'supplier' },
  { label: '고객', value: 'customer' },
  { label: '물류업체', value: 'carrier' }
]

async function fetchPartner() {
  if (!isEditMode.value) return

  try {
    const response = await api.get(`/api/v1/partners/${partnerId.value}`)
    Object.assign(form.value, response.data.data)
  } catch (error) {
    console.error('Failed to fetch partner:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '거래처 정보를 불러올 수 없습니다.',
      life: 3000
    })
  }
}

async function handleSubmit() {
  errors.value = {}
  submitting.value = true

  try {
    if (isEditMode.value) {
      await api.put(`/api/v1/partners/${partnerId.value}`, { partner: form.value })
      toast.add({
        severity: 'success',
        summary: '성공',
        detail: '거래처가 수정되었습니다.',
        life: 3000
      })
    } else {
      await api.post('/api/v1/partners', { partner: form.value })
      toast.add({
        severity: 'success',
        summary: '성공',
        detail: '거래처가 등록되었습니다.',
        life: 3000
      })
    }
    goToList()
  } catch (error) {
    console.error('Failed to save partner:', error)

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
        detail: '거래처 저장에 실패했습니다.',
        life: 3000
      })
    }
  } finally {
    submitting.value = false
  }
}

function goToList() {
  router.push({ name: 'partners' })
}

onMounted(() => {
  fetchPartner()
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
