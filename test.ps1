# Автотест для задания по Docker (Windows PowerShell)
# Проверяются критерии K1–K3: сборка, запуск, переменные окружения, multi-stage
# Порты: 5000 (базовый), 5001 (multi-stage), 6000 (env vars)

param(
  [switch]$CleanImages = $false  # Удалять ли тестовые образы в конце
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Say($msg) { Write-Host "`n=== $msg ===" -ForegroundColor Cyan }

function TryInvoke($url) {
  try {
    (Invoke-RestMethod -UseBasicParsing $url) | ConvertTo-Json -Compress
  } catch {
    Write-Host "Ошибка запроса: $($_.Exception.Message)" -ForegroundColor Red
    throw
  }
}

# Имена образов и контейнеров
$imgBasic = 'final-test-basic'
$imgMulti = 'final-test-multistage'
$cBasic   = 'test-basic'
$cMulti   = 'test-multistage'
$cEnv     = 'test-env'

Say 'Prep: stop/remove old containers'
foreach ($n in @($cBasic,$cMulti,$cEnv)) {
  try { docker stop $n 2>$null | Out-Null } catch {}
  try { docker rm   $n 2>$null | Out-Null } catch {}
}

# K1/K2 — базовый Dockerfile
Say 'K1/K2: build basic image'
docker build -t $imgBasic . | Out-Host

Say 'K2: run basic container 5000 -> 3000'
docker run -d -p 5000:3000 --name $cBasic $imgBasic | Out-Host
Start-Sleep -Seconds 2
Write-Host 'Health:'
TryInvoke 'http://localhost:5000/health'

# K3 - environment variables
# ASCII-only message to avoid encoding issues in Windows PowerShell 5.1
Say 'K3: env check - PORT=8080; NODE_ENV=development; mapping 6000->8080'
docker run -d -p 6000:8080 -e PORT=8080 -e NODE_ENV=development --name $cEnv $imgBasic | Out-Host
Start-Sleep -Seconds 2
Write-Host 'Health:'
TryInvoke 'http://localhost:6000/health'

# K3 — multi-stage Dockerfile
Say 'K3: build multi-stage image'
docker build -f Dockerfile.multistage -t $imgMulti . | Out-Host

Say 'K3: run multi-stage container 5001 -> 3000'
docker run -d -p 5001:3000 --name $cMulti $imgMulti | Out-Host
Start-Sleep -Seconds 2
Write-Host 'Health:'
TryInvoke 'http://localhost:5001/health'

Say 'Result: all checks passed'

Say 'Cleanup containers'
foreach ($n in @($cBasic,$cMulti,$cEnv)) {
  try { docker stop $n 2>$null | Out-Null } catch {}
  try { docker rm   $n 2>$null | Out-Null } catch {}
}

if ($CleanImages) {
  Say 'Remove images'
  docker rmi $imgBasic 2>$null | Out-Null
  docker rmi $imgMulti 2>$null | Out-Null
}
