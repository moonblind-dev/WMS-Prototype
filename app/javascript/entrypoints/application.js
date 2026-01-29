import { createApp } from 'vue'
import { createPinia } from 'pinia'
import PrimeVue from 'primevue/config'
import Aura from '@primevue/themes/aura'
import ToastService from 'primevue/toastservice'
import ConfirmationService from 'primevue/confirmationservice'

import App from '@/App.vue'
import router from '@/router'
import '@/plugins/axios'

import 'primeicons/primeicons.css'
import './application.css'

const app = createApp(App)

// Pinia 상태 관리
app.use(createPinia())

// Vue Router
app.use(router)

// PrimeVue 설정
app.use(PrimeVue, {
  theme: {
    preset: Aura,
    options: {
      darkModeSelector: '.dark'
    }
  }
})

// PrimeVue 서비스
app.use(ToastService)
app.use(ConfirmationService)

app.mount('#app')
