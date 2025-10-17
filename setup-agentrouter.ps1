param(
    [Parameter(Mandatory = $false)]
    [string]$ApiKey,

    [Parameter(Mandatory = $false)]
    [switch]$Persist
)

$ErrorActionPreference = "Stop"

function Set-Env-ForSession {
    param(
        [string]$Key
    )
    $env:ANTHROPIC_BASE_URL = "https://agentrouter.org/"
    if ([string]::IsNullOrWhiteSpace($Key) -eq $false) {
        $env:ANTHROPIC_AUTH_TOKEN = $Key
        $env:ANTHROPIC_API_KEY   = $Key
    }
}

function Set-Env-Persistently {
    param(
        [string]$Key
    )
    setx ANTHROPIC_BASE_URL "https://agentrouter.org/" | Out-Null
    if ([string]::IsNullOrWhiteSpace($Key) -eq $false) {
        setx ANTHROPIC_AUTH_TOKEN $Key | Out-Null
        setx ANTHROPIC_API_KEY   $Key | Out-Null
    }
}

Write-Host "Configuring AgentRouter environment variables..." -ForegroundColor Cyan

# Load from .env if present and no ApiKey provided
$dotenvPath = Join-Path -Path (Get-Location) -ChildPath ".env"
if ([string]::IsNullOrWhiteSpace($ApiKey) -and (Test-Path $dotenvPath)) {
    try {
        $dotenvLines = Get-Content -Path $dotenvPath -ErrorAction Stop
        foreach ($line in $dotenvLines) {
            if ($line -match '^(\s*#|\s*$)') { continue }
            $parts = $line -split '=', 2
            if ($parts.Count -eq 2) {
                $name = $parts[0].Trim()
                $value = $parts[1].Trim().Trim('"')
                if ($name -eq 'ANTHROPIC_API_KEY' -or $name -eq 'ANTHROPIC_AUTH_TOKEN') {
                    if (-not $ApiKey) { $ApiKey = $value }
                }
            }
        }
    } catch {
        Write-Warning "Tidak dapat membaca .env: $($_.Exception.Message)"
    }
}

Set-Env-ForSession -Key $ApiKey

if ($Persist.IsPresent) {
    Set-Env-Persistently -Key $ApiKey
    Write-Host "Persisted environment variables. Please restart your terminal for changes to take effect." -ForegroundColor Yellow
} else {
    Write-Host "Session environment variables set (non-persistent)." -ForegroundColor Green
}

Write-Host "ANTHROPIC_BASE_URL=$env:ANTHROPIC_BASE_URL" -ForegroundColor DarkGray
if ($env:ANTHROPIC_API_KEY) { Write-Host "ANTHROPIC_API_KEY set (hidden)" -ForegroundColor DarkGray }
if ($env:ANTHROPIC_AUTH_TOKEN) { Write-Host "ANTHROPIC_AUTH_TOKEN set (hidden)" -ForegroundColor DarkGray }

Write-Host "Done." -ForegroundColor Green


