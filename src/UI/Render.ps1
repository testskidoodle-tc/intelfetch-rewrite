# Terminal UI helpers — borders, colors, layout

$script:Accent  = 'Cyan'
$script:Muted   = 'DarkGray'
$script:Good    = 'Green'
$script:Warn    = 'Yellow'
$script:Bad     = 'Red'
$script:Text    = 'White'

function Write-IfLine {
    param([string]$Text, [string]$Color = $script:Text)
    if ($Text) { Write-Host $Text -ForegroundColor $Color }
}

function Get-TerminalWidth {
    $w = $Host.UI.RawUI.WindowSize.Width
    if ($w -lt 60) { 80 } else { [Math]::Min($w, 100) }
}

function Write-Banner {
    param([string]$Title, [string]$Subtitle = '')
    Clear-Host
    $w = Get-TerminalWidth
    $line = ('─' * ($w - 4))
    Write-Host ''
    Write-Host "  ╭$line╮" -ForegroundColor $script:Accent
    $pad = [Math]::Max(0, $w - 6 - $Title.Length)
    $left = [Math]::Floor($pad / 2)
    $t = (' ' * $left) + $Title
    Write-Host ('  │' + $t.PadRight($w - 4) + '│') -ForegroundColor $script:Accent
    if ($Subtitle) {
        $s = $Subtitle
        if ($s.Length -gt ($w - 6)) { $s = $s.Substring(0, $w - 9) + '...' }
        Write-Host ('  │' + (' ' + $s).PadRight($w - 4) + '│') -ForegroundColor $script:Muted
    }
    Write-Host "  ╰$line╯" -ForegroundColor $script:Accent
    Write-Host ''
}

function Write-MenuItem {
    param([string]$Key, [string]$Label, [string]$Hint = '')
    $hintStr = if ($Hint) { "  $Hint" } else { '' }
    Write-Host "  [$Key] " -NoNewline -ForegroundColor $script:Accent
    Write-Host $Label -NoNewline
    if ($hintStr) { Write-Host $hintStr -ForegroundColor $script:Muted }
}

function Write-Section {
    param([string]$Title)
    Write-Host ''
    Write-Host "  $Title" -ForegroundColor $script:Accent
    Write-Host ('  ' + ('·' * 40)) -ForegroundColor $script:Muted
}

function Write-ResultBlock {
    param([hashtable]$Rows)
    foreach ($kv in $Rows.GetEnumerator() | Sort-Object Name) {
        Write-Host ('  {0,-14}' -f ($kv.Key + ':')) -NoNewline -ForegroundColor $script:Muted
        $v = [string]$kv.Value
        if ($v -eq 'true' -or $v -eq 'found' -or $v -match '^yes') {
            Write-Host $v -ForegroundColor $script:Good
        } elseif ($v -eq 'false' -or $v -eq 'not found' -or $v -eq 'none') {
            Write-Host $v -ForegroundColor $script:Muted
        } else {
            Write-Host $v
        }
    }
}

function Write-Disclaimer {
    Write-Host ''
    Write-Host '  Legal OSINT only — public data, your authorization, applicable laws.' -ForegroundColor $script:Muted
    Write-Host ''
}

function Wait-Continue {
    Write-Host ''
    Write-Host '  Press Enter to continue...' -ForegroundColor $script:Muted
    [void][Console]::ReadLine()
}

function Read-Prompt {
    param([string]$Label)
    Write-Host ''
    Write-Host "  $Label" -ForegroundColor $script:Accent
    Write-Host '  > ' -NoNewline -ForegroundColor $script:Muted
    Read-Host
}
