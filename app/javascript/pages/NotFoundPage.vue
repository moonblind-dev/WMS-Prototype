<template>
  <div class="not-found">
    <div class="not-found-content">
      <i class="pi pi-exclamation-circle" style="font-size: 5rem; color: #ef4444;"></i>
      <h1 class="title">404</h1>
      <h2 class="subtitle">페이지를 찾을 수 없습니다</h2>
      <p class="description">
        요청하신 페이지가 존재하지 않거나 이동되었을 수 있습니다.
      </p>
      <div class="actions">
        <Button
          label="홈으로 돌아가기"
          icon="pi pi-home"
          @click="$router.push('/')"
        />
        <Button
          label="이전 페이지"
          icon="pi pi-arrow-left"
          severity="secondary"
          outlined
          @click="$router.go(-1)"
        />
      </div>
    </div>
  </div>
</template>

<script setup>
import Button from 'primevue/button'
</script>

<style scoped>
.not-found {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 2rem;
}

.not-found-content {
  background: white;
  border-radius: 1rem;
  padding: 3rem;
  max-width: 500px;
  text-align: center;
  box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
}

.title {
  font-size: 6rem;
  font-weight: 800;
  margin: 1rem 0 0.5rem;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
}

.subtitle {
  font-size: 1.5rem;
  font-weight: 600;
  color: #1f2937;
  margin-bottom: 1rem;
}

.description {
  color: #6b7280;
  margin-bottom: 2rem;
  line-height: 1.6;
}

.actions {
  display: flex;
  gap: 1rem;
  justify-content: center;
  flex-wrap: wrap;
}
</style>
