# 로컬 서버 지킴이 — 사용법

Fly.io 크레딧이 떨어졌을 때 본인 PC 에서 상시 서버로 돌리는 방법.

## 구성 요소 (3개 스크립트)

| 파일 | 역할 |
|------|------|
| `serve-keepalive.ps1` | 서버 실행 + 죽으면 자동 재시작 (무한 루프) |
| `install-autostart.ps1` | Windows 로그온 시 위 스크립트 자동 가동 등록 |
| `uninstall-autostart.ps1` | 자동 가동 해제 |

## 빠른 시작 (3단계)

### ① 환경변수 편집 (권장)

`scripts/serve-keepalive.ps1` 상단의 주석 해제:

```powershell
$env:POLYMATH_DATA_DIR = "F:\tca\.polymath-data"
$env:ANTHROPIC_API_KEY = "sk-ant-..."
$env:POLYMATH_SEED_EMAIL = "you@example.com"
$env:POLYMATH_SEED_PASSWORD = "..."
```

### ② 수동으로 돌려보기 (처음 1번)

PowerShell 창을 열고:

```powershell
cd F:\tca
.\scripts\serve-keepalive.ps1
```

- 처음이면 `npm run build` 가 돌아감 (수 분)
- `http://localhost:3000` 접속 성공하면 OK
- Ctrl+C 로 중지

### ③ 부팅 자동 가동 등록

PowerShell 을 **관리자 권한**으로 열고:

```powershell
cd F:\tca
.\scripts\install-autostart.ps1
```

이후 PC 를 켜면 자동으로 서버가 떠있음. 로그는 `scripts/logs/serve-*.log` 에.

## 외부 접속 (선택)

본인 PC 바깥에서도 접속하려면 **Cloudflare Tunnel** (무료, 영구 도메인) 추천:

```powershell
# 1회만 설치
winget install --id Cloudflare.cloudflared

# 빠른 터널 (URL 랜덤 자동 발급)
cloudflared tunnel --url http://localhost:3000
```

출력된 `https://xxxx.trycloudflare.com` 가 공개 주소.

**고정 도메인** 원하면 Cloudflare 대시보드에서 Tunnel 생성 → 도메인 바인딩 (5분 소요).

## 운영 체크

```powershell
# 등록 상태
Get-ScheduledTask -TaskName "PolyMath-KeepAlive"

# 지금 돌려보기 (부팅 기다리지 않고)
Start-ScheduledTask -TaskName "PolyMath-KeepAlive"

# 실행 이력 보기
Get-ScheduledTaskInfo -TaskName "PolyMath-KeepAlive"

# 로그 꼬리 보기
Get-Content scripts\logs\serve-*.log -Tail 20 -Wait
```

## 왜 이렇게 설계했나

- **PM2·forever 미사용**: 추가 패키지 설치 없이 기본 Windows 기능만으로 완결 (관리자 권한 1회만 필요)
- **작업 스케줄러 사용**: Windows 가 PC 재부팅·슬립 복귀 시 자동 재가동 보장
- **PowerShell 루프 재시작**: Node 가 크래시해도 5초 후 자동 재시작 (`restartCount` 로그 축적)
- **npm run start 사용**: Next 프로덕션 모드 (`next start`) → 빠르고 HMR 오버헤드 없음

## 해제

```powershell
.\scripts\uninstall-autostart.ps1
```
