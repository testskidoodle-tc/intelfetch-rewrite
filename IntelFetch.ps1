#Requires -Version 5.1
<#
.SYNOPSIS
    IntelFetch Rewrite — menu-driven legal OSINT in PowerShell.
.EXAMPLE
    .\IntelFetch.ps1
#>

$ErrorActionPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$menuPath = Join-Path $PSScriptRoot 'src\UI\Menu.ps1'
if (-not (Test-Path $menuPath)) {
    Write-Error "Missing $menuPath — run from repo root."
    exit 1
}

. $menuPath
Start-IntelFetchApp
