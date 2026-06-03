function Show-MainMenu {
    Write-Banner -Title 'IntelFetch Rewrite' -Subtitle 'Legal OSINT · PowerShell · public APIs only'
    Write-MenuItem -Key '1' -Label 'Email' -Hint 'Gravatar, EmailRep, MX, HIBP'
    Write-MenuItem -Key '2' -Label 'Username' -Hint 'GitHub, Reddit, 15+ profile probes'
    Write-MenuItem -Key '3' -Label 'Full name' -Hint 'DuckDuckGo mention search'
    Write-MenuItem -Key '4' -Label 'Gaming IDs' -Hint 'Steam, Minecraft, Roblox'
    Write-MenuItem -Key '5' -Label 'Discord ID' -Hint 'Snowflake metadata'
    Write-MenuItem -Key '6' -Label 'Settings' -Hint 'API keys'
    Write-MenuItem -Key 'Q' -Label 'Quit'
    Write-Disclaimer
    Write-Host '  Choice: ' -NoNewline -ForegroundColor DarkGray
    (Read-Host).Trim().ToUpper()
}

function Show-GamingMenu {
    Write-Banner -Title 'Gaming IDs' -Subtitle 'Steam · Minecraft · Roblox'
    Write-MenuItem -Key '1' -Label 'Steam' -Hint 'vanity name or 17-digit SteamID'
    Write-MenuItem -Key '2' -Label 'Minecraft' -Hint 'Java username'
    Write-MenuItem -Key '3' -Label 'Roblox' -Hint 'username'
    Write-MenuItem -Key 'B' -Label 'Back'
    Write-Host ''
    Write-Host '  Choice: ' -NoNewline -ForegroundColor DarkGray
    $c = (Read-Host).Trim().ToUpper()
    switch ($c) {
        '1' { $q = Read-Prompt 'Steam vanity URL name or SteamID64'; if ($q) { Invoke-GamingOsint -Platform 'steam' -Query $q }; Wait-Continue }
        '2' { $q = Read-Prompt 'Minecraft username'; if ($q) { Invoke-GamingOsint -Platform 'minecraft' -Query $q }; Wait-Continue }
        '3' { $q = Read-Prompt 'Roblox username'; if ($q) { Invoke-GamingOsint -Platform 'roblox' -Query $q }; Wait-Continue }
    }
}

function Show-Settings {
    Write-Banner -Title 'Settings' -Subtitle 'Optional API keys (config.json)'
    $cfgPath = Join-Path $script:RepoRoot 'config.json'
    $example = Join-Path $script:RepoRoot 'config.example.json'
    if (-not (Test-Path $cfgPath)) {
        if (Test-Path $example) { Copy-Item $example $cfgPath }
    }
    Write-IfLine "  Config file: $cfgPath"
    Write-Host ''
    Write-ResultBlock @{
        'steamApiKey' = 'Steam Web API — steamcommunity.com/dev/apikey'
        'hibpApiKey'  = 'Have I Been Pwned — haveibeenpwned.com/API/Key'
        'emailRepKey' = 'EmailRep (optional) — emailrep.io'
    }
    Wait-Continue
}

function Start-IntelFetchApp {
    . (Join-Path $PSScriptRoot 'Render.ps1')
    $root = Join-Path $PSScriptRoot '..'
    . (Join-Path $root 'Providers\Common.ps1')
    . (Join-Path $root 'Providers\Email.ps1')
    . (Join-Path $root 'Providers\Username.ps1')
    . (Join-Path $root 'Providers\Gaming.ps1')
    . (Join-Path $root 'Providers\Discord.ps1')
    . (Join-Path $root 'Providers\Name.ps1')

    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path

    do {
        $choice = Show-MainMenu
        switch ($choice) {
            '1' {
                $e = Read-Prompt 'Email address'
                if ($e) {
                    Write-Banner -Title 'Email OSINT' -Subtitle $e
                    Invoke-EmailOsint -Email $e
                    Wait-Continue
                }
            }
            '2' {
                $u = Read-Prompt 'Username'
                if ($u) {
                    Write-Banner -Title 'Username OSINT' -Subtitle $u
                    Invoke-UsernameOsint -Username $u
                    Wait-Continue
                }
            }
            '3' {
                $n = Read-Prompt 'Full name'
                if ($n) {
                    Write-Banner -Title 'Name search' -Subtitle $n
                    Invoke-NameOsint -FullName $n
                    Wait-Continue
                }
            }
            '4' { Show-GamingMenu }
            '5' {
                $d = Read-Prompt 'Discord user ID (snowflake)'
                if ($d) {
                    Write-Banner -Title 'Discord' -Subtitle $d
                    Invoke-DiscordOsint -Input $d
                    Wait-Continue
                }
            }
            '6' { Show-Settings }
            'Q' { break }
            default {
                Write-IfLine '  Unknown option.' $script:Warn
                Start-Sleep -Seconds 1
            }
        }
    } while ($choice -ne 'Q')
    Clear-Host
    Write-Host '  Goodbye.' -ForegroundColor DarkGray
}
