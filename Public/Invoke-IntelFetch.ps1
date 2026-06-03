function Invoke-IntelFetch {
    <#
    .SYNOPSIS
        Interactive IntelFetch OSINT menu for PowerShell.
    .EXAMPLE
        Invoke-IntelFetch
    #>
    [CmdletBinding()]
    param()

    $banner = @'
 ___       _       _ _____         _
|_ _|_ __ | |_ ___| |  ___|__  ___| |__ _ __ __ _ _ __ ___   __ _
 | || '_ \| __/ _ \ | |_ / _ \/ __| '_ \ '__/ _` | '_ ` _ \ / _` |
 | || | | | ||  __/ |  _|  __/ (__| | | | | (_| | | | | | | (_| |
|___|_| |_|\__\___|_|_|  \___|\___|_| |_|_|  \__,_|_| |_| |_|\__,_|

IntelFetch Rewrite — OSINT toolkit for PowerShell
'@

    Write-Host $banner -ForegroundColor Cyan
    Write-Host "Use only on targets you are authorized to investigate.`n" -ForegroundColor DarkYellow

    $actions = @{
        '1' = @{ Name = 'DNS lookup';        Fn = { Search-Dns -Domain (Read-Host 'Domain') | Format-Table -AutoSize } }
        '2' = @{ Name = 'IP geolocation';    Fn = { Search-Ip -Address (Read-Host 'IP address') | Format-List } }
        '3' = @{ Name = 'crt.sh subdomains'; Fn = { Search-CrtSh -Domain (Read-Host 'Domain') | Format-Table -AutoSize } }
        '4' = @{ Name = 'Email analysis';    Fn = { Search-Email -Email (Read-Host 'Email') | Format-List } }
        '5' = @{ Name = 'HTTP headers';      Fn = { Search-Http -Target (Read-Host 'URL or host') | Format-List } }
        '6' = @{ Name = 'Wayback snapshot';  Fn = { Search-Wayback -Url (Read-Host 'URL') | Format-List } }
        '7' = @{ Name = 'Username probe';    Fn = { Search-Username -Username (Read-Host 'Username') | Format-Table -AutoSize } }
        '8' = @{ Name = 'Run all on domain'; Fn = {
                $d = (Read-Host 'Domain (e.g. example.com)').Trim()
                Write-Host "`n=== DNS ===" -ForegroundColor Green
                Search-Dns -Domain $d | Format-Table -AutoSize
                Write-Host "`n=== crt.sh ===" -ForegroundColor Green
                Search-CrtSh -Domain $d | Select-Object -First 25 | Format-Table -AutoSize
                Write-Host "`n=== HTTP ===" -ForegroundColor Green
                Search-Http -Target $d | Format-List
            }
        }
        'Q' = @{ Name = 'Quit'; Fn = { return } }
    }

    do {
        Write-Host "`n--- Modules ---" -ForegroundColor DarkGray
        foreach ($key in ($actions.Keys | Sort-Object { if ($_ -eq 'Q') { 'Z' } else { $_ } })) {
            Write-Host "  $key  $($actions[$key].Name)"
        }
        $choice = (Read-Host 'Choice').Trim().ToUpper()
        if ($actions.ContainsKey($choice)) {
            if ($choice -eq 'Q') { break }
            & $actions[$choice].Fn
        }
        else {
            Write-Host 'Invalid choice.' -ForegroundColor Red
        }
    } while ($true)
}
