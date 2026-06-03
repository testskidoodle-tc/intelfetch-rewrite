$Public = Join-Path $PSScriptRoot 'Public'
$Private = Join-Path $PSScriptRoot 'Private'

Get-ChildItem -Path $Private -Filter '*.ps1' -ErrorAction SilentlyContinue | ForEach-Object { . $_.FullName }
Get-ChildItem -Path $Public -Filter '*.ps1' -ErrorAction SilentlyContinue | ForEach-Object { . $_.FullName }

Export-ModuleMember -Function @(
    'Invoke-IntelFetch',
    'Search-Dns',
    'Search-Ip',
    'Search-CrtSh',
    'Search-Email',
    'Search-Http',
    'Search-Wayback',
    'Search-Username'
)
