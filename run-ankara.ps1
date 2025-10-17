$ErrorActionPreference = "Stop"

Write-Host "Checking Node.js and package managers..." -ForegroundColor Cyan

function Test-Command {
    param([string]$Name)
    $null -ne (Get-Command $Name -ErrorAction SilentlyContinue)
}

if (-not (Test-Command node)) {
    Write-Error "Node.js tidak ditemukan. Silakan install Node.js dari https://nodejs.org/ terlebih dahulu."
    exit 1
}

$installer = $null
# Prefer npm on Windows to avoid pnpm global bin setup issues
if (Test-Command npm) { $installer = 'npm' }
elseif (Test-Command pnpm) { $installer = 'pnpm' }
else {
    Write-Error "Tidak menemukan pnpm ataupun npm. Install salah satu terlebih dahulu."
    exit 1
}

Write-Host "Menggunakan $installer untuk memasang @anthropic-ai/claude-code (global) jika belum ada..." -ForegroundColor Cyan

try {
    if ($installer -eq 'pnpm') {
        pnpm add -g @anthropic-ai/claude-code
    } else {
        npm install -g @anthropic-ai/claude-code
    }
} catch {
    Write-Warning ("Gagal memasang package secara global dengan {0}: {1}" -f $installer, $_.Exception.Message)
    # Fallback: coba npm jika pnpm gagal
    if ($installer -eq 'pnpm' -and (Test-Command npm)) {
        Write-Host "Mencoba fallback menggunakan npm..." -ForegroundColor Yellow
        try { npm install -g @anthropic-ai/claude-code } catch { Write-Warning $_ }
    }
}

if (-not $env:ANTHROPIC_BASE_URL) { $env:ANTHROPIC_BASE_URL = "https://agentrouter.org/" }

if (-not $env:ANTHROPIC_API_KEY) {
    Write-Host "ANTHROPIC_API_KEY tidak ditemukan di environment. Coba membaca .env..." -ForegroundColor Yellow
    $dotenvPath = Join-Path -Path (Get-Location) -ChildPath ".env"
    if (Test-Path $dotenvPath) {
        try {
            $dotenvLines = Get-Content -Path $dotenvPath -ErrorAction Stop
            foreach ($line in $dotenvLines) {
                if ($line -match '^(\s*#|\s*$)') { continue }
                $parts = $line -split '=', 2
                if ($parts.Count -eq 2) {
                    $name = $parts[0].Trim()
                    $value = $parts[1].Trim().Trim('"')
                    if ($name -eq 'ANTHROPIC_API_KEY' -and -not $env:ANTHROPIC_API_KEY) { $env:ANTHROPIC_API_KEY = $value }
                }
            }
        } catch {
            Write-Warning "Tidak dapat membaca .env: $($_.Exception.Message)"
        }
    }
}

# Fallback: baca env dari registry User/Machine jika masih kosong (tanpa restart terminal)
if (-not $env:ANTHROPIC_API_KEY) {
    $userKey = [Environment]::GetEnvironmentVariable('ANTHROPIC_API_KEY','User')
    $machKey = [Environment]::GetEnvironmentVariable('ANTHROPIC_API_KEY','Machine')
    if ($userKey) { $env:ANTHROPIC_API_KEY = $userKey } elseif ($machKey) { $env:ANTHROPIC_API_KEY = $machKey }
}

if (-not $env:ANTHROPIC_API_KEY) {
    Write-Error "ANTHROPIC_API_KEY tidak ditemukan. Jalankan .\\setup-agentrouter.ps1 -ApiKey <key> atau isi file .env dengan ANTHROPIC_API_KEY Anda."
    exit 1
}

Write-Host "Menjalankan 'claude' di direktori saat ini: $(Get-Location)" -ForegroundColor Green
claude


