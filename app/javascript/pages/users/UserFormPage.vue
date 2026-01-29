<template>
  <div class="user-form">
    <div class="flex items-center gap-4 mb-6">
      <Button icon="pi pi-arrow-left" severity="secondary" text @click="goBack" />
      <h1 class="text-2xl font-bold text-gray-800">
        {{ isEditMode ? '사용자 수정' : '사용자 추가' }}
      </h1>
    </div>

    <div class="card">
      <form @submit.prevent="handleSubmit">
        <div class="grid grid-cols-1 md:grid-cols-2 gap-6 mb-6">
          <!-- 이름 -->
          <div class="form-field">
            <label for="name" class="form-label required">이름</label>
            <InputText
              id="name"
              v-model="form.name"
              :class="{ 'p-invalid': errors.name }"
              class="w-full"
              placeholder="사용자 이름"
              required
            />
            <small v-if="errors.name" class="p-error">{{ errors.name }}</small>
          </div>

          <!-- 이메일 -->
          <div class="form-field">
            <label for="email" class="form-label required">이메일</label>
            <InputText
              id="email"
              v-model="form.email"
              :class="{ 'p-invalid': errors.email }"
              type="email"
              class="w-full"
              placeholder="이메일 주소"
              required
            />
            <small v-if="errors.email" class="p-error">{{ errors.email }}</small>
          </div>

          <!-- 역할 -->
          <div class="form-field">
            <label for="role" class="form-label required">역할</label>
            <Dropdown
              id="role"
              v-model="form.role"
              :options="roleOptions"
              optionLabel="label"
              optionValue="value"
              :class="{ 'p-invalid': errors.role }"
              placeholder="역할 선택"
              class="w-full"
              required
            />
            <small v-if="errors.role" class="p-error">{{ errors.role }}</small>
            <small class="text-gray-500 block mt-1">
              {{ getRoleDescription(form.role) }}
            </small>
          </div>

          <!-- 상태 -->
          <div class="form-field">
            <label for="active" class="form-label">상태</label>
            <div class="flex items-center gap-2">
              <InputSwitch id="active" v-model="form.active" />
              <label for="active" class="cursor-pointer">
                {{ form.active ? '활성' : '비활성' }}
              </label>
            </div>
          </div>

          <!-- 비밀번호 (생성 시 필수, 수정 시 선택) -->
          <div class="form-field">
            <label for="password" :class="['form-label', { required: !isEditMode }]">
              비밀번호
            </label>
            <Password
              id="password"
              v-model="form.password"
              :class="{ 'p-invalid': errors.password }"
              class="w-full"
              :placeholder="isEditMode ? '변경하지 않으려면 비워두세요' : '비밀번호'"
              toggleMask
              :feedback="false"
              :required="!isEditMode"
            >
              <template #input>
                <InputText
                  v-model="form.password"
                  type="password"
                  :placeholder="isEditMode ? '변경하지 않으려면 비워두세요' : '비밀번호'"
                  class="w-full"
                />
              </template>
            </Password>
            <small v-if="errors.password" class="p-error">{{ errors.password }}</small>
            <small v-if="!isEditMode" class="text-gray-500 block mt-1">
              최소 6자 이상 입력해주세요
            </small>
          </div>

          <!-- 비밀번호 확인 -->
          <div class="form-field">
            <label for="password_confirmation" :class="['form-label', { required: !isEditMode || form.password }]">
              비밀번호 확인
            </label>
            <Password
              id="password_confirmation"
              v-model="form.password_confirmation"
              :class="{ 'p-invalid': errors.password_confirmation }"
              class="w-full"
              placeholder="비밀번호 확인"
              toggleMask
              :feedback="false"
              :required="!isEditMode || !!form.password"
            >
              <template #input>
                <InputText
                  v-model="form.password_confirmation"
                  type="password"
                  placeholder="비밀번호 확인"
                  class="w-full"
                />
              </template>
            </Password>
            <small v-if="errors.password_confirmation" class="p-error">
              {{ errors.password_confirmation }}
            </small>
          </div>
        </div>

        <!-- 버튼 -->
        <div class="flex justify-end gap-2 pt-4 border-t">
          <Button
            label="취소"
            severity="secondary"
            @click="goBack"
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
import { useRoute, useRouter } from 'vue-router'
import { useToast } from 'primevue/usetoast'
import api from '@/services/api'
import InputText from 'primevue/inputtext'
import Dropdown from 'primevue/dropdown'
import Password from 'primevue/password'
import InputSwitch from 'primevue/inputswitch'
import Button from 'primevue/button'

const route = useRoute()
const router = useRouter()
const toast = useToast()

const isEditMode = computed(() => !!route.params.id)

const form = ref({
  name: '',
  email: '',
  role: 'picker',
  active: true,
  password: '',
  password_confirmation: ''
})

const errors = ref({})
const submitting = ref(false)

const roleOptions = [
  { label: '관리자', value: 'admin' },
  { label: '매니저', value: 'manager' },
  { label: '입고담당', value: 'receiver' },
  { label: '피커', value: 'picker' },
  { label: '패커', value: 'packer' }
]

function getRoleDescription(role) {
  const descriptions = {
    admin: '모든 기능에 접근 가능합니다',
    manager: '대부분의 기능에 접근 가능하며 보고서를 확인할 수 있습니다',
    receiver: '입고 관련 기능을 수행할 수 있습니다',
    picker: '출고 피킹 작업을 수행할 수 있습니다',
    packer: '출고 포장 작업을 수행할 수 있습니다'
  }
  return descriptions[role] || ''
}

async function fetchUser() {
  if (!isEditMode.value) return

  try {
    const response = await api.get(`/api/v1/users/${route.params.id}`)
    const user = response.data.data

    form.value = {
      name: user.name,
      email: user.email,
      role: user.role,
      active: user.active,
      password: '',
      password_confirmation: ''
    }
  } catch (error) {
    console.error('Failed to fetch user:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '사용자 정보를 불러올 수 없습니다.',
      life: 3000
    })
    goBack()
  }
}

async function handleSubmit() {
  errors.value = {}
  submitting.value = true

  try {
    // 비밀번호 확인 검증
    if (form.value.password && form.value.password !== form.value.password_confirmation) {
      errors.value.password_confirmation = '비밀번호가 일치하지 않습니다'
      submitting.value = false
      return
    }

    const payload = {
      user: {
        name: form.value.name,
        email: form.value.email,
        role: form.value.role,
        active: form.value.active
      }
    }

    // 비밀번호가 입력된 경우에만 포함
    if (form.value.password) {
      payload.user.password = form.value.password
      payload.user.password_confirmation = form.value.password_confirmation
    }

    if (isEditMode.value) {
      await api.put(`/api/v1/users/${route.params.id}`, payload)
      toast.add({
        severity: 'success',
        summary: '성공',
        detail: '사용자가 수정되었습니다.',
        life: 3000
      })
    } else {
      await api.post('/api/v1/users', payload)
      toast.add({
        severity: 'success',
        summary: '성공',
        detail: '사용자가 등록되었습니다.',
        life: 3000
      })
    }

    goBack()
  } catch (error) {
    console.error('Failed to save user:', error)

    if (error.response?.data?.errors) {
      const serverErrors = error.response.data.errors
      if (Array.isArray(serverErrors)) {
        serverErrors.forEach(err => {
          const field = err.toLowerCase().includes('email') ? 'email' :
                       err.toLowerCase().includes('password') ? 'password' :
                       err.toLowerCase().includes('name') ? 'name' : 'general'
          errors.value[field] = err
        })
      }

      toast.add({
        severity: 'error',
        summary: '오류',
        detail: serverErrors[0] || '입력값을 확인해주세요.',
        life: 5000
      })
    } else {
      toast.add({
        severity: 'error',
        summary: '오류',
        detail: isEditMode.value ? '사용자 수정에 실패했습니다.' : '사용자 등록에 실패했습니다.',
        life: 3000
      })
    }
  } finally {
    submitting.value = false
  }
}

function goBack() {
  router.push({ name: 'users' })
}

onMounted(() => {
  fetchUser()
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
