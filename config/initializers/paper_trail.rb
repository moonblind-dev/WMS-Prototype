# PaperTrail 설정
PaperTrail.config.enabled = true

# 현재 사용자 추적을 위한 설정
# Controller에서 current_user를 whodunnit으로 사용
PaperTrail.request.whodunnit = -> {
  # ApplicationController에서 current_user의 ID를 반환하도록 설정
  # 이 설정은 controller에서 덮어쓸 수 있음
  nil
}
