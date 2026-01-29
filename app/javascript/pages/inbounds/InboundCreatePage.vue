<template>
  <div class="inbound-create">
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-2xl font-bold text-gray-800">입고 등록</h1>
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
            <label for="partner_id" class="form-label required">공급업체</label>
            <Dropdown
              id="partner_id"
              v-model="form.partner_id"
              :options="suppliers"
              optionLabel="name"
              optionValue="id"
              :class="{ 'p-invalid': errors.partner_id }"
              placeholder="공급업체 선택"
              class="w-full"
              filter
              required
            />
            <small v-if="errors.partner_id" class="p-error">{{ errors.partner_id }}</small>
          </div>

          <div class="form-field">
            <label for="expected_date" class="form-label required">입고 예정일</label>
            <Calendar
              id="expected_date"
              v-model="form.expected_date"
              :class="{ 'p-invalid': errors.expected_date }"
              dateFormat="yy-mm-dd"
              class="w-full"
              required
            />
            <small v-if="errors.expected_date" class="p-error">{{ errors.expected_date }}</small>
          </div>
        </div>

        <div class="grid grid-cols-2 gap-4 mb-6">
          <div class="form-field">
            <label for="po_number" class="form-label">PO 번호</label>
            <InputText
              id="po_number"
              v-model="form.po_number"
              class="w-full"
              placeholder="발주 번호"
            />
          </div>

          <div class="form-field">
            <label for="container_number" class="form-label">컨테이너 번호</label>
            <InputText
              id="container_number"
              v-model="form.container_number"
              class="w-full"
              placeholder="컨테이너 번호"
            />
          </div>
        </div>

        <!-- 입고 라인 -->
        <h3 class="text-lg font-semibold mb-4 mt-6">입고 품목</h3>
        <div class="border rounded p-4 mb-4">
          <div v-for="(line, index) in form.lines" :key="index" class="grid grid-cols-12 gap-2 mb-4 pb-4 border-b last:border-b-0">
            <div class="col-span-12">
              <label class="text-sm font-semibold text-gray-700 mb-2 block">품목</label>
            </div>
            <div class="col-span-5">
              <Dropdown
                v-model="line.item_id"
                :options="items"
                optionLabel="name"
                optionValue="id"
                placeholder="품목 선택"
                class="w-full"
                filter
                required
              >
                <template #option="{ option }">
                  <div>
                    <div>{{ option.name }}</div>
                    <small class="text-gray-500">{{ option.item_code }}</small>
                  </div>
                </template>
              </Dropdown>
            </div>
            <div class="col-span-2">
              <InputNumber
                v-model="line.expected_quantity"
                :min="1"
                placeholder="예정수량"
                class="w-full"
                required
              />
            </div>
            <div class="col-span-2">
              <InputText
                v-model="line.lot_number"
                placeholder="LOT 번호"
                class="w-full"
              />
            </div>
            <div class="col-span-2">
              <Calendar
                v-model="line.expiry_date"
                dateFormat="yy-mm-dd"
                placeholder="유효기한"
                class="w-full"
                :showIcon="true"
              />
            </div>
            <div class="col-span-1 flex items-center">
              <Button
                icon="pi pi-trash"
                severity="danger"
                text
                @click="removeLine(index)"
                type="button"
                :disabled="form.lines.length === 1"
              />
            </div>
          </div>

          <Button
            label="품목 추가"
            icon="pi pi-plus"
            severity="secondary"
            size="small"
            @click="addLine"
            type="button"
            class="mt-2"
          />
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

        <!-- 버튼 -->
        <div class="flex justify-end gap-2 pt-4 border-t">
          <Button
            label="취소"
            severity="secondary"
            @click="goToList"
            type="button"
          />
          <Button
            label="등록"
            type="submit"
            :loading="submitting"
          />
        </div>
      </form>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useToast } from 'primevue/usetoast'
import api from '@/services/api'
import InputText from 'primevue/inputtext'
import Textarea from 'primevue/textarea'
import InputNumber from 'primevue/inputnumber'
import Dropdown from 'primevue/dropdown'
import Calendar from 'primevue/calendar'
import Button from 'primevue/button'

const router = useRouter()
const toast = useToast()

const form = ref({
  partner_id: null,
  expected_date: new Date(),
  po_number: '',
  container_number: '',
  notes: '',
  lines: [
    {
      item_id: null,
      expected_quantity: 1,
      lot_number: '',
      expiry_date: null
    }
  ]
})

const errors = ref({})
const submitting = ref(false)
const suppliers = ref([])
const items = ref([])

function addLine() {
  form.value.lines.push({
    item_id: null,
    expected_quantity: 1,
    lot_number: '',
    expiry_date: null
  })
}

function removeLine(index) {
  if (form.value.lines.length > 1) {
    form.value.lines.splice(index, 1)
  }
}

async function fetchSuppliers() {
  try {
    const response = await api.get('/api/v1/partners', {
      params: { q: { partner_type_eq: 'supplier' }, per_page: 100 }
    })
    suppliers.value = response.data.data || []
  } catch (error) {
    console.error('Failed to fetch suppliers:', error)
  }
}

async function fetchItems() {
  try {
    const response = await api.get('/api/v1/items', {
      params: { q: { active_eq: true }, per_page: 100 }
    })
    items.value = response.data.data || []
  } catch (error) {
    console.error('Failed to fetch items:', error)
  }
}

async function handleSubmit() {
  errors.value = {}
  submitting.value = true

  try {
    // 날짜를 YYYY-MM-DD 형식으로 변환
    const expectedDate = form.value.expected_date instanceof Date
      ? form.value.expected_date.toISOString().split('T')[0]
      : form.value.expected_date

    // 라인 데이터 변환
    const lines = form.value.lines.map(line => ({
      item_id: line.item_id,
      expected_quantity: line.expected_quantity,
      lot_number: line.lot_number || null,
      expiry_date: line.expiry_date instanceof Date
        ? line.expiry_date.toISOString().split('T')[0]
        : line.expiry_date || null
    }))

    const payload = {
      partner_id: form.value.partner_id,
      expected_date: expectedDate,
      po_number: form.value.po_number || null,
      container_number: form.value.container_number || null,
      notes: form.value.notes || null,
      lines: lines
    }

    console.log('[InboundCreatePage] Payload:', payload)
    const response = await api.post('/api/v1/inbounds', payload)
    console.log('[InboundCreatePage] Response:', response.data)

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '입고가 등록되었습니다.',
      life: 3000
    })

    goToList()
  } catch (error) {
    console.error('Failed to create inbound:', error)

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
        detail: '입고 등록에 실패했습니다.',
        life: 3000
      })
    }
  } finally {
    submitting.value = false
  }
}

function goToList() {
  router.push({ name: 'inbounds' })
}

onMounted(async () => {
  await Promise.all([
    fetchSuppliers(),
    fetchItems()
  ])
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
