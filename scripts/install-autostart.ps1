# PolyMath Tutor — 부팅 시 자동 가동 등록
#
# Windows 작업 스케줄러에 작업을 등록해 PC 켜지면 자동으로 서버 지킴이가 뜨게 함.
# 관리자 권한 PowerShell 에서 실행.
#
# 하는 일:
#   - 작업 이름: PolyMath-KeepAlive
#   - 트리거: 사용자 로그온 시 (모든 사용자 아님)
#   - 동작: serve-keepalive.ps1 을 숨김 창에서 실행
#   - 실패 시: 작업 자체는 유지 (스크립트 내부 루프가 재시작 담당)
#
# 등록 해제: uninstall-autostart.ps1 실행

$taskName = "PolyMath-KeepAlive"
$projectRoot = Split-Path -Parent $PSScriptRoot
$scriptPath = Join-Path $projectRoot "scripts\serve-keepalive.ps1"

if (-not (Test-Path $scriptPath)) {
    Write-Host "오류: $scriptPath 가 없습니다" -ForegroundColor Red
    exit 1
}

# 기존 작업 있으면 제거
$existing = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
if ($existing) {
    Write-Host "기존 작업 제거 중…"
    Unregister-ScheduledTask -TaskName $taskName -Confirm:$false
}

$action = New-ScheduledTaskAction `
    -Execute "powershell.exe" `
    -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$scriptPath`"" `
    -WorkingDirectory $projectRoot

$trigger = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME

$settings = New-ScheduledTaskSettingsSet `
    -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries `
    -StartWhenAvailable `
    -RestartCount 999 `
    -RestartInterval (New-TimeSpan -Minutes 1) `
    -ExecutionTimeLimit ([TimeSpan]::Zero)

$principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType Interactive -RunLevel Limited

try {
    Register-ScheduledTask `
        -TaskName $taskName `
        -Action $action `
        -Trigger $trigger `
        -Settings $settings `
        -Principal $principal `
        -Description "PolyMath Tutor local server keep-alive" | Out-Null

    Write-Host "작업 등록 완료: $taskName" -ForegroundColor Green
    Write-Host "  - 트리거: $env:USERNAME 로그온 시 자동 실행"
    Write-Host "  - 스크립트: $scriptPath"
    Write-Host ""
    Write-Host "지금 바로 시작하려면:" -ForegroundColor Yellow
    Write-Host "  Start-ScheduledTask -TaskName `"$taskName`""
    Write-Host ""
    Write-Host "상태 확인:"
    Write-Host "  Get-ScheduledTask -TaskName `"$taskName`""
    Write-Host ""
    Write-Host "해제:"
    Write-Host "  .\scripts\uninstall-autostart.ps1"
} catch {
    Write-Host "작업 등록 실패: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "관리자 권한 PowerShell 에서 다시 실행해 보세요" -ForegroundColor Yellow
    exit 1
}
