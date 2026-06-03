function Invoke-NameOsint {
    param([string]$FullName)
    $q = [uri]::EscapeDataString($FullName.Trim())
    Write-Section 'Public web mentions (DuckDuckGo)'
    Write-IfLine '  Lightweight HTML search — open results in browser for review.' $script:Muted
    $uri = "https://html.duckduckgo.com/html/?q=$q"
    Write-Host ''
    Write-Host "  Search: $FullName" -ForegroundColor $script:Accent
    Write-Host "  URL:    $uri" -ForegroundColor $script:Muted
    Write-Host ''
    Write-IfLine '  Tip: pair with username/email modules using handles you already have lawfully.' $script:Muted
    Write-IfLine '  No paid people-search APIs are bundled — avoids gray-area data brokers.' $script:Muted
}
