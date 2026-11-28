# PolyMath Tutor — 로컬 서버 지킴이 (Windows PowerShell)
#
# 하는 일:
#   1. 프로덕션 빌드가 없으면 자동으로 npm run build
#   2. npm run start 로 서버 가동
#   3. 서버가 죽으면 5초 대기 후 자동 재시작 (무한 루프)
#   4. 로그는 scripts/logs/serve-YYYYMMDD.log 에 기록
#
# 사용법:
#   우클릭 → PowerShell 에서 실행    (수동)
#   또는 install-autostart.ps1 등록   (부팅 시 자동)
#
# 중지: 이 창에서 Ctrl+C

$ErrorActionPreference = "Continue"
$projectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $projectRoot

# ─── 환경 변수 (필요시 본인 값으로 수정) ──────────────────
$env:NODE_ENV = "production"
$env:PORT = "3000"
$env:HOSTNAME = "0.0.0.0"
# 로컬 PC 의 .polymath-data 폴더에 영구 저장 (재시작·재빌드에도 유지)
# $env:POLYMATH_DATA_DIR = "F:\tca\.polymath-data"
# $env:ANTHROPIC_API_KEY = "sk-ant-..."
# $env:POLYMATH_SEED_EMAIL = "you@example.com"
# $env:POLYMATH_SEED_PASSWORD = "..."

# ─── 로그 파일 ────────────────────────────────────────
$logDir = Join-Path $projectRoot "scripts\logs"
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir -Force | Out-Null }
$logFile = Join-Path $logDir ("serve-" + (Get-Date -Format "yyyyMMdd") + ".log")

function Write-Log($msg) {
    $line = "[" + (Get-Date -Format "yyyy-MM-dd HH:mm:ss") + "] $msg"
    Write-Host $line
    Add-Content -Path $logFile -Value $line -Encoding UTF8
}

# ─── 프로덕션 빌드 확인 ────────────────────────────────
if (-not (Test-Path (Join-Path $projectRoot ".next\BUILD_ID"))) {
    Write-Log "BUILD_ID 가 없음 — 처음 빌드 실행 (수 분 소요)…"
    $buildExit = (Start-Process -NoNewWindow -Wait -PassThru `
        -FilePath "npm" -ArgumentList "run","build").ExitCode
    if ($buildExit -ne 0) {
        Write-Log "빌드 실패 (exit $buildExit) — 종료"
        exit $buildExit
    }
    Write-Log "빌드 성공"
}

# ─── 무한 재시작 루프 ─────────────────────────────────
$restartCount = 0
while ($true) {
    $restartCount++
    Write-Log "서버 가동 (재시작 #$restartCount) — http://localhost:$($env:PORT)"
    $start = Get-Date
    try {
        # npm run start 를 직접 실행 (현재 창에서 I/O 전부 보임)
        $proc = Start-Process -NoNewWindow -Wait -PassThru `
            -FilePath "npm" -ArgumentList "run","start"
        $exit = $proc.ExitCode
    } catch {
        Write-Log "서버 실행 예외: $($_.Exception.Message)"
        $exit = -1
    }
    $uptime = (New-TimeSpan -Start $start -End (Get-Date)).TotalSeconds
    Write-Log "서버 종료 (exit=$exit, uptime=${uptime}s) — 5초 뒤 재시작"
    Start-Sleep -Seconds 5
}
