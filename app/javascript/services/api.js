import axios from 'axios'

const api = axios.create({
  baseURL: '/',
  headers: {
    'Content-Type': 'application/json',
    'Accept': 'application/json'
  },
  withCredentials: true
})

// CSRF 토큰 설정
const csrfToken = document.querySelector('meta[name="csrf-token"]')?.getAttribute('content')
if (csrfToken) {
  api.defaults.headers.common['X-CSRF-Token'] = csrfToken
}

// 요청 인터셉터
api.interceptors.request.use(
  (config) => {
    return config
  },
  (error) => {
    return Promise.reject(error)
  }
)

// 응답 인터셉터
api.interceptors.response.use(
  (response) => {
    return response
  },
  (error) => {
    // 에러 메시지 표준화
    let errorMessage = '알 수 없는 오류가 발생했습니다.'

    if (error.response) {
      const { status, data } = error.response

      switch (status) {
        case 401:
          errorMessage = '인증이 필요합니다. 다시 로그인해주세요.'
          // 인증 실패 - 로그인 페이지로 리다이렉트
          localStorage.removeItem('user')
          if (window.location.pathname !== '/login') {
            setTimeout(() => {
              window.location.href = '/login'
            }, 1000)
          }
          break
        case 403:
          errorMessage = '이 작업을 수행할 권한이 없습니다.'
          break
        case 404:
          errorMessage = '요청한 리소스를 찾을 수 없습니다.'
          break
        case 422:
          // 유효성 검사 오류의 경우 서버에서 제공하는 메시지 사용
          if (data.error) {
            errorMessage = data.error
          } else if (data.errors && Array.isArray(data.errors)) {
            errorMessage = data.errors.join(', ')
          } else if (data.errors && typeof data.errors === 'object') {
            errorMessage = Object.values(data.errors).flat().join(', ')
          } else {
            errorMessage = '입력값을 확인해주세요.'
          }
          break
        case 500:
          errorMessage = '서버 오류가 발생했습니다. 잠시 후 다시 시도해주세요.'
          break
        case 502:
        case 503:
        case 504:
          errorMessage = '서버에 일시적으로 접근할 수 없습니다. 잠시 후 다시 시도해주세요.'
          break
        default:
          errorMessage = data.error || data.message || errorMessage
      }
    } else if (error.request) {
      errorMessage = '네트워크 연결을 확인해주세요.'
    } else if (error.message) {
      errorMessage = error.message
    }

    // 에러 객체에 사용자 친화적 메시지 추가
    error.userMessage = errorMessage

    console.error('[API Error]', {
      url: error.config?.url,
      method: error.config?.method,
      status: error.response?.status,
      message: errorMessage
    })

    return Promise.reject(error)
  }
)

export default api
