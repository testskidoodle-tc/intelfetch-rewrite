#Requires -Version 5.1
<#
.SYNOPSIS
    Launch IntelFetch Rewrite (imports module and opens interactive menu).
#>
param(
    [switch]$NoMenu,
    [string]$Domain,
    [string]$Ip,
    [string]$Email
)

$moduleRoot = $PSScriptRoot
Import-Module (Join-Path $moduleRoot 'IntelFetch.psd1') -Force

if ($Domain) {
    Search-Dns -Domain $Domain | Format-Table -AutoSize
    Search-CrtSh -Domain $Domain | Select-Object -First 30 | Format-Table -AutoSize
    Search-Http -Target $Domain | Format-List
    return
}

if ($Ip) {
    Search-Ip -Address $Ip | Format-List
    return
}

if ($Email) {
    Search-Email -Email $Email | Format-List
    return
}

if (-not $NoMenu) {
    Invoke-IntelFetch
}
