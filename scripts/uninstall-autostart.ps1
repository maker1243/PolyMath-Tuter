# PolyMath Tutor — 부팅 자동 가동 해제
$taskName = "PolyMath-KeepAlive"
$existing = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
if (-not $existing) {
    Write-Host "작업 '$taskName' 가 등록되어 있지 않습니다." -ForegroundColor Yellow
    exit 0
}

# 실행 중이면 먼저 중지
if ($existing.State -eq "Running") {
    Write-Host "실행 중 — 중지합니다…"
    Stop-ScheduledTask -TaskName $taskName
}

Unregister-ScheduledTask -TaskName $taskName -Confirm:$false
Write-Host "작업 '$taskName' 등록 해제 완료" -ForegroundColor Green
Write-Host "참고: 이미 켜져 있던 서버 프로세스는 개별로 종료해야 할 수 있습니다 (작업 관리자에서 node.exe 찾기)."
