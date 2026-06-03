# Shared HTTP, config, rate limiting

$script:IntelConfig = $null

function Get-IntelConfig {
    if ($null -ne $script:IntelConfig) { return $script:IntelConfig }
    $paths = @(
        (Join-Path $PSScriptRoot '..\..\config.json'),
        (Join-Path (Get-Location) 'config.json')
    )
    $cfg = @{ steamApiKey = ''; hibpApiKey = ''; emailRepKey = '' }
    foreach ($p in $paths) {
        if (Test-Path $p) {
            try {
                $loaded = Get-Content $p -Raw | ConvertFrom-Json
                if ($loaded.steamApiKey)  { $cfg.steamApiKey  = $loaded.steamApiKey }
                if ($loaded.hibpApiKey)   { $cfg.hibpApiKey   = $loaded.hibpApiKey }
                if ($loaded.emailRepKey)  { $cfg.emailRepKey  = $loaded.emailRepKey }
            } catch { }
            break
        }
    }
    $script:IntelConfig = $cfg
    return $cfg
}

function Invoke-IntelRequest {
    param(
        [string]$Uri,
        [string]$Method = 'GET',
        [hashtable]$Headers = @{},
        [object]$Body = $null,
        [int]$TimeoutSec = 15
    )
    $params = @{
        Uri             = $Uri
        Method          = $Method
        TimeoutSec      = $TimeoutSec
        UseBasicParsing = $true
        ErrorAction     = 'Stop'
    }
    if ($Headers.Count) { $params.Headers = $Headers }
    if ($Body) { $params.Body = $Body }
    try {
        $r = Invoke-WebRequest @params
        return @{ Ok = $true; Status = $r.StatusCode; Content = $r.Content; Raw = $r }
    } catch {
        $status = $null
        $content = $_.Exception.Message
        if ($_.Exception.Response) {
            $status = [int]$_.Exception.Response.StatusCode
            try {
                $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
                $content = $reader.ReadToEnd()
                $reader.Close()
            } catch { }
        }
        return @{ Ok = $false; Status = $status; Content = $content; Error = $_.Exception.Message }
    }
}

function Invoke-IntelJson {
    param([string]$Uri, [hashtable]$Headers = @{}, [int]$TimeoutSec = 15)
    $r = Invoke-IntelRequest -Uri $Uri -Headers $Headers -TimeoutSec $TimeoutSec
    if (-not $r.Ok) { return @{ Ok = $false; Error = $r.Error; Status = $r.Status } }
    try {
        return @{ Ok = $true; Data = ($r.Content | ConvertFrom-Json) }
    } catch {
        return @{ Ok = $false; Error = 'Invalid JSON response' }
    }
}

function Test-ProfileUrl {
    param([string]$Url, [int]$TimeoutSec = 10)
    $r = Invoke-IntelRequest -Uri $Url -Method 'GET' -TimeoutSec $TimeoutSec
    if (-not $r.Ok) {
        if ($r.Status -eq 404) { return 'not found' }
        if ($r.Status -eq 403) { return 'blocked' }
        return 'error'
    }
    $c = $r.Content
    if ($c -match 'not found|doesn''t exist|page not found|404|unavailable|no user|suspended') {
        return 'not found'
    }
    return 'found'
}

function Start-SlowPulse {
    param([string]$Message = 'Working')
    Write-Host "  $Message" -NoNewline -ForegroundColor DarkGray
}

function Stop-SlowPulse {
    Write-Host ''
}
