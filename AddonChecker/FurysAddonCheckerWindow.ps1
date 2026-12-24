# Fury's Addon Checker - Windows helper (the window)
# Checks addon files against the rules and lists what to fix, with a fix list to paste into an AI
# assistant. It only reads addon files: it never changes them and never runs them. Start it with
# "Fury's Addon Checker.cmd".
#
# Files it writes: its own folder %LOCALAPPDATA%\Fury's Addon Checker (settings, log, newer rules, the
# checks built once for this PC), a fix list where you save one, and the results file for the game in
# AddOns\FurysQualityOfLifeChecker\Data\Results.lua when that addon is installed.
# It goes online only to read version.json from GitHub at start, and to download newer rules when you
# click "New rules are out".
#
#   -AddOns <folder>    open on this AddOns folder (or one addon's own folder)
#   -SelfTest <folder>  for troubleshooting: opens the window, checks the ticked addons (or the first one),
#                       saves a log, the fix list and a picture of the window into <folder>, and closes.
#                       It writes nothing for the game and changes no setting.
#   -Launch, -Detached  used by the .cmd file: start again without a console window, then leave

param([string]$AddOns, [string]$SelfTest, [switch]$Launch, [switch]$Detached)

$ErrorActionPreference = 'Stop'

# Started by the .cmd file: start this script again in a process of its own with no console window,
# then leave, so the black window closes at once.
if ($Launch) {
    $relaunch = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-STA', '-File', ('"' + $PSCommandPath + '"'), '-Detached')
    if ($AddOns) { $relaunch += @('-AddOns', ('"' + $AddOns.TrimEnd('\') + '"')) }
    Start-Process -FilePath (Get-Process -Id $PID).Path -ArgumentList $relaunch -WindowStyle Hidden
    exit 0
}

# Anything that goes wrong while the window is being built is shown instead of the window just closing.
trap {
    $problem = "Fury's Addon Checker couldn't start.`n`n$($_.Exception.Message)`n(line $($_.InvocationInfo.ScriptLineNumber))"
    Write-Host $problem
    Add-Type -AssemblyName System.Windows.Forms
    [System.Windows.Forms.MessageBox]::Show($problem, "Fury's Addon Checker") | Out-Null
    exit 1
}
. (Join-Path $PSScriptRoot 'FurysAddonCheckerEngine.ps1')

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$script:testing = ($SelfTest -ne '')
# .NET calls below do not know PowerShell's current folder, so a folder given as "here\there" is made whole first.
if ($SelfTest) { $SelfTest = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($SelfTest) }
$script:problems = 0
$script:logLines = New-Object System.Collections.Generic.List[string]
$script:settings = Read-CheckerSettings
$script:setup = $null
$script:result = $null
$script:rows = New-Object System.Collections.Generic.List[object]
$script:addons = New-Object System.Collections.Generic.List[object]
$script:sortColumn = -1
$script:sortBack = $false
$script:busy = $false
$script:filling = $false
$script:watchers = New-Object System.Collections.Generic.List[object]
$script:changed = ''
$script:gameNoteShown = $false
$script:update = $null
$script:statusAction = ''
$script:versionTask = $null
$script:versionClient = $null
$script:versionStarted = $null
$maxRows = 2000

# The AddOns folder: -AddOns, else the one used last time, else the game's own (live first).
$script:folder = ''
$script:startFolder = ''
if ($AddOns) {
    $script:startFolder = $AddOns
} elseif ($script:settings['folder'] -and (Test-Path -LiteralPath $script:settings['folder'] -PathType Container)) {
    $script:startFolder = $script:settings['folder']
} else {
    $foundFolders = Find-CheckerAddOnsFolders
    if ($foundFolders.Count -gt 0) { $script:startFolder = $foundFolders[0] }
}

# ---- colors and fonts: the same as Fury's Account Sync tool ----
function C([string]$hex) { [System.Drawing.ColorTranslator]::FromHtml('#' + $hex) }
$col = @{
    Deep = C '07060E'; Panel = C '0F0E1F'; Stripe = C '16142C'; Hover = C '211D46'; Select = C '2D2566'; Edge = C '4A3D99'
    Violet = C 'A08CFF'; Blue = C '5CC2FF'; Text = C 'ECEAF8'; Sub = C 'B4B0D8'; Muted = C '8A86B0'
    Good = C '5EE6A0'; Warn = C 'FFC857'; Bad = C 'FF6B86'; Tidy = C '9FB6D9'
}
$fontBody  = New-Object System.Drawing.Font('Segoe UI', 10)
$fontBold  = New-Object System.Drawing.Font('Segoe UI Semibold', 10)
$fontTitle = New-Object System.Drawing.Font('Palatino Linotype', 20)

# Players of Fury's addons can pick the game's own look (Theme box in game). The window follows that choice
# when it is saved on this PC, the same way as the Account Sync tool.
$theme = 'fury'
if ($script:startFolder) {
    $libSaved = Join-Path (Join-Path (Split-Path -Parent $script:startFolder) 'SavedVariables') 'LibFury.lua'
    if (Test-Path -LiteralPath $libSaved) {
        try {
            $lib  = [IO.File]::ReadAllText($libSaved)
            $look = [regex]::Match($lib, '\["look"\]\s*=\s*\{(?<body>(?:[^{}]|\{[^{}]*\})*)\}')
            if ($look.Success) {
                if ($look.Groups['body'].Value -match '\["all"\]\s*=\s*"eso"') { $theme = 'eso' }
                $own = [regex]::Match($look.Groups['body'].Value, '\["Fury''s Quality of Life"\]\s*=\s*"(?<t>fury|eso)"')
                if ($own.Success) { $theme = $own.Groups['t'].Value }
            }
        } catch { }
    }
}
if ($theme -eq 'eso') {
    $col = @{
        Deep = C '000000'; Panel = C '0A0A08'; Stripe = C '17160F'; Hover = C '2A2820'; Select = C '3B372A'; Edge = C '5B5545'
        Violet = C 'FFFFFF'; Blue = C 'FFFFFF'; Text = C 'C5C29E'; Sub = C 'A9A68A'; Muted = C '7D7A68'
        Good = C '2DC50E'; Warn = C 'E6C35C'; Bad = C 'D74343'; Tidy = C 'A9A68A'
    }
    $fontTitle = New-Object System.Drawing.Font('Segoe UI Semibold', 18)
}
$levelColor = @{ must = $col.Bad; should = $col.Warn; tidy = $col.Tidy }
$cursorWait   = [System.Windows.Forms.Cursors]::WaitCursor
$cursorNormal = [System.Windows.Forms.Cursors]::Default
$cursorHand   = [System.Windows.Forms.Cursors]::Hand

# Hover tips in the same colors: near-black with an indigo edge.
$tip = New-Object System.Windows.Forms.ToolTip
$tip.AutoPopDelay = 15000
$tip.BackColor = $col.Deep; $tip.ForeColor = $col.Text
$tip.OwnerDraw = $true
$tipEdge = New-Object System.Drawing.Pen($col.Edge)
$tip.Add_Draw({
    param($sender, $e)
    try {
        $e.DrawBackground()
        $e.DrawText()
        $e.Graphics.DrawRectangle($tipEdge, 0, 0, ($e.Bounds.Width - 1), ($e.Bounds.Height - 1))
    } catch { }
})

function New-Label($text, $x, $y, $w, $h, $color = $col.Text, $font = $fontBody) {
    $l = New-Object System.Windows.Forms.Label
    $l.Text = $text; $l.Left = $x; $l.Top = $y; $l.Width = $w; $l.Height = $h
    $l.ForeColor = $color; $l.Font = $font; $l.BackColor = [System.Drawing.Color]::Transparent
    return $l
}

# A normal button is dark with an indigo edge and lights up under the mouse. The main button (Check) is violet.
$buttonLook = @{
    normal = @{ Fill = $col.Stripe; FillOn = $col.Hover; Edge = $col.Edge; EdgeOn = $col.Violet; Text = $col.Sub; TextOn = $col.Text }
    main   = @{ Fill = $col.Violet; FillOn = (C 'B9A9FF'); Edge = $col.Violet; EdgeOn = (C 'CFC3FF'); Text = $col.Panel; TextOn = $col.Deep }
}
if ($theme -eq 'eso') {
    $buttonLook.main = @{ Fill = $col.Select; FillOn = (C '4A4536'); Edge = $col.Text; EdgeOn = $col.Violet; Text = $col.Violet; TextOn = $col.Violet }
}
function Set-ButtonLook($b, [bool]$on) {
    $look = $buttonLook[[string]$b.Tag]
    if ($on) {
        $b.BackColor = $look.FillOn; $b.ForeColor = $look.TextOn; $b.FlatAppearance.BorderColor = $look.EdgeOn
    } else {
        $b.BackColor = $look.Fill; $b.ForeColor = $look.Text; $b.FlatAppearance.BorderColor = $look.Edge
    }
}
function New-Button($text, $x, $y, $w, $tipText, $kind = 'normal') {
    $b = New-Object System.Windows.Forms.Button
    $b.Text = $text; $b.Left = $x; $b.Top = $y; $b.Width = $w; $b.Height = 34
    $b.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat; $b.Font = $fontBold
    $b.Tag = $kind
    $b.FlatAppearance.MouseOverBackColor = $buttonLook[$kind].FillOn
    $b.FlatAppearance.MouseDownBackColor = $buttonLook[$kind].FillOn
    Set-ButtonLook $b $false
    $b.Add_MouseEnter({ Set-ButtonLook $this $true })
    $b.Add_MouseLeave({ Set-ButtonLook $this $false })
    $tip.SetToolTip($b, $tipText)
    return $b
}

$anchorTopWide     = [System.Windows.Forms.AnchorStyles]'Top, Left, Right'
$anchorTopRight    = [System.Windows.Forms.AnchorStyles]'Top, Right'
$anchorTall        = [System.Windows.Forms.AnchorStyles]'Top, Bottom, Left'
$anchorAll         = [System.Windows.Forms.AnchorStyles]'Top, Bottom, Left, Right'
$anchorBottomLeft  = [System.Windows.Forms.AnchorStyles]'Bottom, Left'
$anchorBottomRight = [System.Windows.Forms.AnchorStyles]'Bottom, Right'
$anchorBottomWide  = [System.Windows.Forms.AnchorStyles]'Bottom, Left, Right'

# ---- window: laid out at 1120 x 760; every part keeps its place or grows when the window is resized ----
$form = New-Object System.Windows.Forms.Form
$form.Text = "Fury's Addon Checker - Windows helper $CheckerVersion"
$form.ClientSize = New-Object System.Drawing.Size(1120, 760)
$form.MinimumSize = New-Object System.Drawing.Size(900, 620)
$form.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
$form.BackColor = $col.Panel; $form.ForeColor = $col.Text; $form.Font = $fontBody
$form.KeyPreview = $true

$form.Controls.Add((New-Label "Fury's Addon Checker" 20 10 480 40 $col.Text $fontTitle))
$statusLabel = New-Label '' 520 20 580 24 $col.Good $fontBold
$statusLabel.TextAlign = [System.Drawing.ContentAlignment]::MiddleRight
$statusLabel.Anchor = $anchorTopRight
$form.Controls.Add($statusLabel)
$line = New-Object System.Windows.Forms.Panel
$line.Left = 20; $line.Top = 54; $line.Width = 1080; $line.Height = 2; $line.BackColor = $col.Violet
$line.Anchor = $anchorTopWide
$form.Controls.Add($line)

# AddOns folder
$form.Controls.Add((New-Label 'AddOns folder:' 20 73 110 24 $col.Sub))
$folderBox = New-Object System.Windows.Forms.TextBox
$folderBox.Left = 132; $folderBox.Top = 70; $folderBox.Width = 848
$folderBox.BackColor = $col.Deep; $folderBox.ForeColor = $col.Text
$folderBox.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
$folderBox.Anchor = $anchorTopWide
$tip.SetToolTip($folderBox, 'The folder the addon list comes from. Type or paste another folder and press Enter, or press Browse...')
$form.Controls.Add($folderBox)
$btnBrowse = New-Button 'Browse...' 990 65 110 "Pick your AddOns folder, or one addon's own folder."
$btnBrowse.Anchor = $anchorTopRight
$form.Controls.Add($btnBrowse)

# left: addons and checks
$form.Controls.Add((New-Label 'Addons to check:' 20 112 270 24 $col.Blue $fontBold))
$addonList = New-Object System.Windows.Forms.CheckedListBox
$addonList.Left = 20; $addonList.Top = 138; $addonList.Width = 270; $addonList.Height = 170
$addonList.CheckOnClick = $true; $addonList.IntegralHeight = $false
$addonList.BackColor = $col.Deep; $addonList.ForeColor = $col.Text
$addonList.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
$addonList.Anchor = $anchorTall
$tip.SetToolTip($addonList, 'Every addon in the folder, A to Z. Tick the ones to check. Your ticks are kept for next time.')
$form.Controls.Add($addonList)

$checksLabel = New-Label 'Checks:' 20 316 270 24 $col.Blue $fontBold
$checksLabel.Anchor = $anchorBottomLeft
$form.Controls.Add($checksLabel)
$checksList = New-Object System.Windows.Forms.CheckedListBox
$checksList.Left = 20; $checksList.Top = 342; $checksList.Width = 270; $checksList.Height = 186
$checksList.CheckOnClick = $true; $checksList.IntegralHeight = $false
$checksList.BackColor = $col.Deep; $checksList.ForeColor = $col.Text
$checksList.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
$checksList.Anchor = $anchorBottomLeft
$tip.SetToolTip($checksList, 'The groups of rules to check. All are ticked at first. Your ticks are kept for next time.')
$form.Controls.Add($checksList)
$rulesLine = New-Label '' 20 534 270 58 $col.Muted
$rulesLine.Anchor = $anchorBottomLeft
$form.Controls.Add($rulesLine)

# right: results
$resultsHead = New-Object System.Windows.Forms.FlowLayoutPanel
$resultsHead.Left = 310; $resultsHead.Top = 112; $resultsHead.Width = 790; $resultsHead.Height = 24
$resultsHead.WrapContents = $false; $resultsHead.BackColor = $col.Panel
$resultsHead.Anchor = $anchorTopWide
$form.Controls.Add($resultsHead)
function New-HeadLabel($text, $color, $left) {
    $l = New-Object System.Windows.Forms.Label
    $l.Text = $text; $l.AutoSize = $true; $l.Font = $fontBold; $l.ForeColor = $color
    $l.Margin = New-Object System.Windows.Forms.Padding($left, 0, 0, 0)
    $l.BackColor = [System.Drawing.Color]::Transparent
    $resultsHead.Controls.Add($l)
    return $l
}
[void](New-HeadLabel 'Results:' $col.Blue 0)
$countMust   = New-HeadLabel 'press Check to see them' $col.Muted 4
$countDot1   = New-HeadLabel ([string][char]0x00B7) $col.Muted 4
$countShould = New-HeadLabel '' $col.Warn 4
$countDot2   = New-HeadLabel ([string][char]0x00B7) $col.Muted 4
$countTidy   = New-HeadLabel '' $col.Tidy 4
$countDot1.Visible = $false; $countDot2.Visible = $false

$results = New-Object System.Windows.Forms.ListView
$results.Left = 310; $results.Top = 138; $results.Width = 790; $results.Height = 454
$results.View = [System.Windows.Forms.View]::Details
$results.FullRowSelect = $true; $results.MultiSelect = $false; $results.HideSelection = $false
$results.ShowItemToolTips = $true
$results.BackColor = $col.Deep; $results.ForeColor = $col.Text
$results.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
$results.Anchor = $anchorAll
[void]$results.Columns.Add('Level', 82)
[void]$results.Columns.Add('File', 160)
[void]$results.Columns.Add('Line', 50, [System.Windows.Forms.HorizontalAlignment]::Right)
[void]$results.Columns.Add('Rule', 190)
[void]$results.Columns.Add('What to do', 280)
$form.Controls.Add($results)

# buttons
$btnCheck  = New-Button 'Check' 20 606 120 'Checks the ticked addons with the ticked checks (F5). It only reads the files.' 'main'
$btnCopy   = New-Button 'Copy fix list' 148 606 140 'Copies the fix list: every finding with what to do, tabs between the columns. Paste it into your AI assistant or a text file.'
$btnSave   = New-Button 'Save fix list...' 296 606 150 'Saves the fix list as a text file.'
$btnFolder = New-Button 'Open addon folder' 454 606 170 'Opens the folder of the addon in the selected row, or of the first ticked addon.'
foreach ($b in @($btnCheck, $btnCopy, $btnSave, $btnFolder)) { $b.Anchor = $anchorBottomLeft; $form.Controls.Add($b) }

$watchTick = New-Object System.Windows.Forms.CheckBox
$watchTick.Text = 'Check again when a file changes'
$watchTick.AutoSize = $true; $watchTick.ForeColor = $col.Sub; $watchTick.Font = $fontBody
$watchTick.Top = 613
$watchTick.Left = 1100 - $watchTick.PreferredSize.Width
$watchTick.Anchor = $anchorBottomRight
$tip.SetToolTip($watchTick, 'While ticked, the ticked addons are checked again 2 seconds after one of their files is saved. Handy while you work on the code.')
$form.Controls.Add($watchTick)

# log
$logBox = New-Object System.Windows.Forms.TextBox
$logBox.Left = 20; $logBox.Top = 650; $logBox.Width = 1080; $logBox.Height = 96
$logBox.Multiline = $true; $logBox.ScrollBars = [System.Windows.Forms.ScrollBars]::Vertical; $logBox.ReadOnly = $true
$logBox.BackColor = $col.Deep; $logBox.ForeColor = $col.Sub
$logBox.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
$logBox.Anchor = $anchorBottomWide
$form.Controls.Add($logBox)

# The last column takes what the others leave.
function Set-LastColumn {
    $used = 0
    for ($i = 0; $i -lt $results.Columns.Count - 1; $i++) { $used += $results.Columns[$i].Width }
    $left = $results.ClientSize.Width - $used - 4
    if ($left -lt 120) { $left = 120 }
    $results.Columns[$results.Columns.Count - 1].Width = $left
}
$results.Add_Resize({ try { Set-LastColumn } catch { } })

# ---- log, messages, guard ----

# Every line also goes into log.txt in the helper's own folder, so nothing is lost when the window closes.
# The file keeps its newest 500 lines once it passes 200 KB.
$script:logFile = Join-Path (Get-CheckerDataFolder) 'log.txt'
$script:logFileOk = -not $script:testing
if ($script:logFileOk) {
    try {
        [void][IO.Directory]::CreateDirectory((Get-CheckerDataFolder))
        if ((Test-Path -LiteralPath $script:logFile) -and ((Get-Item -LiteralPath $script:logFile).Length -gt 204800)) {
            $oldLines = [IO.File]::ReadAllLines($script:logFile)
            [IO.File]::WriteAllLines($script:logFile, [string[]]@($oldLines | Select-Object -Last 500))
        }
    } catch {
        $script:logFileOk = $false
    }
}
function Log([string]$text) {
    $stamped = (Get-Date -Format 'HH:mm:ss') + '  ' + $text
    $script:logLines.Add($stamped)
    $logBox.AppendText($stamped + "`r`n")
    if ($script:logFileOk) {
        try {
            [IO.File]::AppendAllText($script:logFile, ((Get-Date -Format 'yyyy-MM-dd ') + $stamped + "`r`n"), $CheckerUtf8)
        } catch {
            $script:logFileOk = $false
        }
    }
}

# A problem or a hint is shown in a message as well: a line in the box at the bottom is easy to miss.
function Show-Problem([string]$text) {
    Log $text
    if (-not $script:testing) {
        [System.Windows.Forms.MessageBox]::Show($text, "Fury's Addon Checker", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Warning) | Out-Null
    }
}
function Show-Info([string]$text) {
    Log $text
    if (-not $script:testing) {
        [System.Windows.Forms.MessageBox]::Show($text, "Fury's Addon Checker", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information) | Out-Null
    }
}

# Runs one button's work. If anything goes wrong the reason goes in the log instead of being lost.
function Guard([scriptblock]$work) {
    try {
        & $work
    } catch {
        $script:problems++
        $script:busy = $false
        $form.Cursor = $cursorNormal
        $btnCheck.Enabled = $true
        Show-Problem ("Something went wrong: {0} (line {1})" -f $_.Exception.Message, $_.InvocationInfo.ScriptLineNumber)
    }
}

# ---- the lists on the left ----

function Fill-Addons([string]$alsoTick) {
    $ticked = @{}
    if ($addonList.Items.Count -gt 0) {
        foreach ($name in $addonList.CheckedItems) { $ticked[[string]$name] = $true }
    } else {
        foreach ($name in $script:settings['ticked']) { $ticked[$name] = $true }
    }
    if ($alsoTick) { $ticked[$alsoTick] = $true }
    $script:addons = Get-CheckerAddons $script:folder
    $script:filling = $true
    $addonList.BeginUpdate()
    try {
        $addonList.Items.Clear()
        foreach ($a in $script:addons) { [void]$addonList.Items.Add($a.Name, [bool]$ticked[$a.Name]) }
    } finally {
        $addonList.EndUpdate()
        $script:filling = $false
    }
    if ($script:addons.Count -eq 0) { Log ('No addons in ' + $script:folder + '. Press Browse... and pick your AddOns folder.') }
}

# The check groups, A to Z. A group is ticked unless it was unticked before.
function Fill-Checks($catalog) {
    $groups = [string[]]@($catalog.Groups | Sort-Object)
    $now = [string[]]@($checksList.Items | ForEach-Object { [string]$_ })
    if (($now -join '|') -eq ($groups -join '|')) { return }
    $off = @{}
    if ($checksList.Items.Count -gt 0) {
        for ($i = 0; $i -lt $checksList.Items.Count; $i++) {
            if (-not $checksList.GetItemChecked($i)) { $off[[string]$checksList.Items[$i]] = $true }
        }
    } else {
        foreach ($g in $script:settings['checksOff']) { $off[$g] = $true }
    }
    $script:filling = $true
    try {
        $checksList.Items.Clear()
        foreach ($g in $groups) { [void]$checksList.Items.Add($g, (-not $off.ContainsKey($g))) }
    } finally {
        $script:filling = $false
    }
}

function Get-TickedAddonPaths {
    $out = New-Object System.Collections.Generic.List[string]
    foreach ($name in $addonList.CheckedItems) { $out.Add((Join-Path $script:folder ([string]$name))) }
    return , $out
}

function Get-TickedGroups {
    $out = New-Object System.Collections.Generic.List[string]
    foreach ($g in $checksList.CheckedItems) { $out.Add([string]$g) }
    return , $out
}

# Keeps the choices for next time (never in a self test).
function Save-Choices {
    if ($script:testing) { return }
    $s = $script:settings
    $s['folder'] = $script:folder
    if ($addonList.Items.Count -gt 0) { $s['ticked'] = [string[]]@($addonList.CheckedItems | ForEach-Object { [string]$_ }) }
    if ($checksList.Items.Count -gt 0) {
        $off = New-Object System.Collections.Generic.List[string]
        for ($i = 0; $i -lt $checksList.Items.Count; $i++) {
            if (-not $checksList.GetItemChecked($i)) { $off.Add([string]$checksList.Items[$i]) }
        }
        $s['checksOff'] = [string[]]$off.ToArray()
    }
    $bounds = $form.Bounds
    if ($form.WindowState -ne [System.Windows.Forms.FormWindowState]::Normal) { $bounds = $form.RestoreBounds }
    $s['maximized'] = ($form.WindowState -eq [System.Windows.Forms.FormWindowState]::Maximized)
    $s['width'] = $bounds.Width
    $s['height'] = $bounds.Height
    try { Save-CheckerSettings $s } catch { }
}

# A folder typed in, picked with Browse, or given with -AddOns. One addon's own folder works too: the list
# then comes from the folder around it, with that addon ticked.
function Set-AddOnsFolder([string]$path) {
    $path = $path.Trim().Trim('"').Trim()
    if (-not $path) { return }
    if (-not (Test-Path -LiteralPath $path -PathType Container)) {
        Show-Info ('This folder is not there: ' + $path)
        $folderBox.Text = $script:folder
        return
    }
    $path = [IO.Path]::GetFullPath((Resolve-Path -LiteralPath $path).ProviderPath)
    if ($path.Length -gt 3) { $path = $path.TrimEnd('\') }
    $tickThis = $null
    if ([FurysAddonChecker.Manifest]::Find($path)) {
        $parent = Split-Path -Parent $path
        if ($parent) {
            $tickThis = Split-Path -Leaf $path
            $path = $parent
        }
    }
    $script:folder = $path
    $folderBox.Text = $path
    Fill-Addons $tickThis
    Set-Watchers
    Save-Choices
}

# The rules, ready for a check. A mistake in the user's own rules file is shown once (again when it changes),
# and the checks run without that file until it is fixed.
$script:rulesProblem = ''
function Get-WindowSetup {
    $first = ''
    try {
        $s = Get-CheckerSetup
        $script:rulesProblem = ''
        return $s
    } catch {
        $first = $_.Exception.Message
    }
    $plain = Get-CheckerSetup -NoUserRules
    if ($first -ne $script:rulesProblem) {
        $script:rulesProblem = $first
        Show-Problem ("Your own rules file has a mistake, so the checks run without it until it is fixed: " + $first)
    }
    return $plain
}

function Set-RulesLine($source) {
    $rulesLine.Text = Get-CheckerRulesLine $source
    $own = 'Your own rules file is looked for here: ' + (Join-Path (Get-CheckerDataFolder) 'my-rules.json') + '. The README says what it can hold.'
    if ($source.UserRules) { $own = 'Your own rules file: ' + $source.UserRules }
    $tip.SetToolTip($rulesLine, $own)
}

# ---- the results list ----

function Set-Counts($must, $should, $tidy) {
    if ($null -eq $must) {
        $countMust.Text = 'press Check to see them'; $countMust.ForeColor = $col.Muted
        $countDot1.Visible = $false; $countDot2.Visible = $false; $countShould.Text = ''; $countTidy.Text = ''
        return
    }
    $countMust.Text = ('{0} must fix' -f $must); $countMust.ForeColor = $col.Bad
    $countShould.Text = ('{0} should fix' -f $should)
    $countTidy.Text = ('{0} tidy' -f $tidy)
    $countDot1.Visible = $true; $countDot2.Visible = $true
}

# Long tip lines are broken at about 90 characters.
function Format-Wrapped([string]$text, [int]$width) {
    $out = New-Object System.Text.StringBuilder
    $line = ''
    foreach ($word in ($text -split ' ')) {
        if ($line.Length -gt 0 -and ($line.Length + 1 + $word.Length) -gt $width) {
            [void]$out.Append($line).Append("`r`n")
            $line = $word
        } elseif ($line.Length -gt 0) {
            $line = $line + ' ' + $word
        } else {
            $line = $word
        }
    }
    [void]$out.Append($line)
    return $out.ToString()
}

function Show-Rows {
    $results.BeginUpdate()
    try {
        $results.Items.Clear()
        $items = New-Object System.Collections.Generic.List[System.Windows.Forms.ListViewItem]
        $n = 0
        foreach ($row in $script:rows) {
            if ($n -ge $maxRows) { break }
            $back = $col.Deep
            if ($n % 2 -eq 1) { $back = $col.Panel }
            $item = New-Object System.Windows.Forms.ListViewItem([string]$row.LevelText)
            $item.UseItemStyleForSubItems = $false
            $item.BackColor = $back
            $item.Font = $fontBold
            $fore = $levelColor[[string]$row.Level]
            if (-not $fore) { $fore = $col.Sub }
            $item.ForeColor = $fore
            $lineText = ''
            if ($row.Line -gt 0) { $lineText = [string]$row.Line }
            foreach ($text in @($row.File, $lineText, $row.Rule, $row.Fix)) {
                $sub = $item.SubItems.Add([string]$text)
                $sub.BackColor = $back
                $sub.ForeColor = $col.Text
            }
            $item.ToolTipText = (Format-Wrapped $row.Found 90) + "`r`n`r`nWhy: " + (Format-Wrapped $row.Why 85) + "`r`n`r`nDouble-click to open the file."
            $item.Tag = $row
            $items.Add($item)
            $n++
        }
        $results.Items.AddRange($items.ToArray())
    } finally {
        $results.EndUpdate()
    }
}

# Click a header to sort by it; click it again to turn the order around.
function Sort-Rows([int]$column, [bool]$turn) {
    if ($turn) {
        if ($column -eq $script:sortColumn) { $script:sortBack = -not $script:sortBack } else { $script:sortBack = $false }
        $script:sortColumn = $column
    }
    if ($script:sortColumn -lt 0) { return }
    $keys = @('Rank', 'File', 'Line')
    if ($script:sortColumn -eq 1) { $keys = @('File', 'Line', 'Rank') }
    if ($script:sortColumn -eq 2) { $keys = @('Line', 'File', 'Rank') }
    if ($script:sortColumn -eq 3) { $keys = @('Rule', 'File', 'Line') }
    if ($script:sortColumn -eq 4) { $keys = @('Fix', 'File', 'Line') }
    $sorted = @($script:rows | Sort-Object -Property $keys -Descending:$script:sortBack)
    $script:rows = New-Object System.Collections.Generic.List[object]
    foreach ($r in $sorted) { $script:rows.Add($r) }
}

function Get-SelectedRow {
    if ($results.SelectedItems.Count -eq 0) { return $null }
    return $results.SelectedItems[0].Tag
}

# Opens a file from the list: in the program Windows uses for it, unless that program would run the file
# (a Lua interpreter, say). Then, and when nothing is set, in Notepad. The helper never runs addon code.
function Open-Row($row) {
    if (-not $row) { return }
    if (Test-Path -LiteralPath $row.Path -PathType Container) {
        Start-Process explorer.exe -ArgumentList ('"' + $row.Path + '"')
        return
    }
    if (-not (Test-Path -LiteralPath $row.Path -PathType Leaf)) {
        Show-Info ('This file is not there any more: ' + $row.Path)
        return
    }
    $ending = [IO.Path]::GetExtension($row.Path)
    $program = ''
    if ($ending) { $program = [FurysAddonChecker.Win]::OpenWith($ending) }
    if ($program -and -not (Test-CheckerRunsCode $program)) {
        try {
            Start-Process -FilePath $row.Path
            return
        } catch { }
    }
    Start-Process notepad.exe -ArgumentList ('"' + $row.Path + '"')
}

# ---- Check ----

function Invoke-Check([switch]$Quiet, [string]$Reason) {
    if ($script:busy) { return }
    if (-not $script:folder) {
        if (-not $Quiet) { Show-Info 'Pick your AddOns folder first: press Browse...' }
        return
    }
    $paths = Get-TickedAddonPaths
    if ($paths.Count -eq 0) {
        if (-not $Quiet) { Show-Info 'Tick at least one addon under "Addons to check", then press Check.' }
        return
    }
    $groups = Get-TickedGroups
    if ($groups.Count -eq 0) {
        if (-not $Quiet) { Show-Info 'Tick at least one group under "Checks", then press Check.' }
        return
    }
    $only = $null
    if ($groups.Count -lt $checksList.Items.Count) { $only = [string[]]$groups.ToArray() }
    $script:busy = $true
    $form.Cursor = $cursorWait
    $btnCheck.Enabled = $false
    try {
        if ($Reason) { Log $Reason }
        $form.Refresh()
        [void](Get-WindowSetup)
        $result = Invoke-AddonCheck -Path $paths.ToArray() -Only $only -NoUserRules:($script:rulesProblem -ne '')
        $script:result = $result
        foreach ($r in $result.Reports) {
            Log ('Reading {0}: {1:N0} files, {2:N0} lines.' -f (Get-CheckerShortPath $r.Folder), $r.Files, $r.Lines)
        }
        $own = 'none found'
        if ($result.UserRules) { $own = Split-Path -Leaf $result.UserRules }
        Log ('Rules {0}. Your own rules file: {1}.' -f $result.Catalog.Version, $own)
        foreach ($p in $result.Catalog.Problems) { Log ('Your rules file: ' + $p) }
        $must = 0; $should = 0; $tidy = 0
        foreach ($r in $result.Reports) {
            $c = Get-CheckerCounts $r
            $must += $c['must']; $should += $c['should']; $tidy += $c['tidy']
        }
        Log ('Found {0} must fix, {1} should fix, {2} tidy.' -f $must, $should, $tidy)
        foreach ($r in $result.Reports) {
            foreach ($n in $r.Notes) { Log ($r.Name + ': ' + $n) }
        }
        Set-Counts $must $should $tidy
        Fill-Checks $result.Catalog
        Set-RulesLine $result
        $script:rows = Get-CheckerRows $result
        Sort-Rows $script:sortColumn $false
        Show-Rows
        if ($script:rows.Count -gt $maxRows) {
            Log ('The list shows the first {0:N0} of {1:N0} rows. The fix list has all of them.' -f $maxRows, $script:rows.Count)
        }
        if (-not $script:testing) {
            $said = Write-CheckerGameResults -Result $result -AddOns $script:folder
            if ($said -like 'Saved*') {
                Log $said
            } elseif (-not $script:gameNoteShown) {
                Log $said
                $script:gameNoteShown = $true
            }
        }
        Save-Choices
    } finally {
        $script:busy = $false
        $form.Cursor = $cursorNormal
        $btnCheck.Enabled = $true
    }
}

function Copy-FixList {
    if (-not $script:result) { Show-Info 'Press Check first. The fix list is made from the last check.'; return }
    [System.Windows.Forms.Clipboard]::SetText((Get-CheckerFixList $script:result))
    Log ('Fix list copied: {0:N0} rows. Paste it into your AI assistant or a text file.' -f $script:rows.Count)
}

function Save-FixList {
    if (-not $script:result) { Show-Info 'Press Check first. The fix list is made from the last check.'; return }
    $name = 'Fix list.txt'
    if ($script:result.Reports.Count -eq 1) { $name = $script:result.Reports[0].Name + ' fix list.txt' }
    $dlg = New-Object System.Windows.Forms.SaveFileDialog
    $dlg.Title = 'Save the fix list'
    $dlg.Filter = 'Text file (*.txt)|*.txt|All files (*.*)|*.*'
    $dlg.FileName = $name
    $dlg.InitialDirectory = [Environment]::GetFolderPath('MyDocuments')
    $dlg.OverwritePrompt = $true
    if ($dlg.ShowDialog($form) -ne [System.Windows.Forms.DialogResult]::OK) { return }
    Write-CheckerFile $dlg.FileName (Get-CheckerFixList $script:result)
    Log ('Fix list saved to ' + $dlg.FileName + '.')
}

function Open-AddonFolder {
    $target = $null
    $row = Get-SelectedRow
    if ($row) { $target = $row.AddonFolder }
    if (-not $target) {
        $paths = Get-TickedAddonPaths
        if ($paths.Count -gt 0) { $target = $paths[0] }
    }
    if (-not $target) { $target = $script:folder }
    if (-not $target -or -not (Test-Path -LiteralPath $target -PathType Container)) { Show-Info 'Tick an addon first.'; return }
    Start-Process explorer.exe -ArgumentList ('"' + $target + '"')
}

# ---- "Check again when a file changes" ----

# Changes are collected for 2 seconds after the last one, so saving several files gives one check.
$settle = New-Object System.Windows.Forms.Timer
$settle.Interval = 2000
$settle.Add_Tick({
    Guard {
        $settle.Stop()
        if ($script:busy) { $settle.Start(); return }
        Invoke-Check -Quiet -Reason ('A file changed: ' + (Get-CheckerShortPath $script:changed) + '. Checking again.')
    }
})

function Register-Change([string]$path) {
    if (-not $path) { return }
    try {
        $mine = [IO.Path]::GetFullPath((Get-CheckerGameResultsFile $script:folder))
        if ([IO.Path]::GetFullPath($path) -ieq $mine) { return }
    } catch { }
    $inside = $path
    foreach ($w in $script:watchers) {
        if ($path.StartsWith($w.Path, [StringComparison]::OrdinalIgnoreCase)) { $inside = $path.Substring($w.Path.Length) }
    }
    # Hidden files and folders (.git and the like) are not part of the addon.
    if ($inside -match '(^|[\\/])\.') { return }
    $script:changed = $path
    $settle.Stop()
    $settle.Start()
}

# One watcher per ticked addon. Its events come to this window's own thread (SynchronizingObject).
function Set-Watchers {
    foreach ($w in $script:watchers) {
        try { $w.EnableRaisingEvents = $false; $w.Dispose() } catch { }
    }
    $script:watchers.Clear()
    $settle.Stop()
    if (-not $watchTick.Checked) { return }
    foreach ($p in (Get-TickedAddonPaths)) {
        if (-not (Test-Path -LiteralPath $p -PathType Container)) { continue }
        $w = New-Object System.IO.FileSystemWatcher($p)
        $w.IncludeSubdirectories = $true
        $w.NotifyFilter = [System.IO.NotifyFilters]'FileName, DirectoryName, LastWrite, Size'
        $w.SynchronizingObject = $form
        $w.Add_Changed({ param($sender, $e) Guard { Register-Change $e.FullPath } })
        $w.Add_Created({ param($sender, $e) Guard { Register-Change $e.FullPath } })
        $w.Add_Deleted({ param($sender, $e) Guard { Register-Change $e.FullPath } })
        $w.Add_Renamed({ param($sender, $e) Guard { Register-Change $e.FullPath } })
        $w.EnableRaisingEvents = $true
        $script:watchers.Add($w)
    }
}

# ---- newer helper or rules on GitHub (top right) ----

function Set-Status($update) {
    $script:update = $update
    $script:statusAction = ''
    $statusLabel.Text = $update.Text
    $statusLabel.Cursor = $cursorNormal
    $tip.SetToolTip($statusLabel, '')
    if ($update.Kind -eq 'current') {
        $statusLabel.ForeColor = $col.Good
    } elseif ($update.Kind -eq 'helper') {
        $statusLabel.ForeColor = $col.Blue
        $statusLabel.Cursor = $cursorHand
        $script:statusAction = 'helper'
        $tip.SetToolTip($statusLabel, 'Opens the download page on GitHub in your browser. The helper never updates itself.')
    } elseif ($update.Kind -eq 'rules') {
        $statusLabel.ForeColor = $col.Blue
        $statusLabel.Cursor = $cursorHand
        $script:statusAction = 'rules'
        $tip.SetToolTip($statusLabel, "Downloads the new rules into the helper's own folder, after a yes or no.")
    }
}

# version.json is read in the background; a timer looks for the answer, and gives up after 3 seconds.
$versionTimer = New-Object System.Windows.Forms.Timer
$versionTimer.Interval = 150
$versionTimer.Add_Tick({
    Guard {
        $task = $script:versionTask
        if (-not $task) { $versionTimer.Stop(); return }
        if (-not $task.IsCompleted) {
            if (((Get-Date) - $script:versionStarted).TotalSeconds -lt 3) { return }
            try { $script:versionClient.CancelAsync() } catch { }
        }
        $versionTimer.Stop()
        $script:versionTask = $null
        if ($task.IsCompleted -and -not $task.IsFaulted -and -not $task.IsCanceled) {
            $rulesNow = '0'
            if ($script:setup) { $rulesNow = $script:setup.Catalog.Version }
            $update = Get-CheckerUpdate $task.Result $rulesNow
            if ($update.Kind -ne 'none') { Set-Status $update; return }
        }
        Log 'GitHub could not be reached, so the helper could not look for a newer version. It works the same without.'
    }
})

function Start-VersionCheck {
    try {
        Enable-CheckerTls
        $script:versionClient = New-Object System.Net.WebClient
        $script:versionClient.Encoding = [System.Text.Encoding]::UTF8
        $script:versionStarted = Get-Date
        $script:versionTask = $script:versionClient.DownloadStringTaskAsync((New-Object System.Uri($CheckerVersionUrl)))
        $versionTimer.Start()
    } catch {
        Log 'GitHub could not be reached, so the helper could not look for a newer version. It works the same without.'
    }
}

function Get-NewRules {
    $v = $script:update.Answer
    $ask = ("Rules {0} for game version {1} are out. Download them now?`n`n" +
        "They are data files: the rule texts and the game's function names. They are saved in the helper's own folder. " +
        "The helper itself does not change.") -f $v.rules, $v.api
    $answer = [System.Windows.Forms.MessageBox]::Show($ask, "Fury's Addon Checker", [System.Windows.Forms.MessageBoxButtons]::YesNo, [System.Windows.Forms.MessageBoxIcon]::Question)
    if ($answer -ne [System.Windows.Forms.DialogResult]::Yes) { return }
    $form.Cursor = $cursorWait
    try {
        $new = Save-CheckerNewRules
    } finally {
        $form.Cursor = $cursorNormal
    }
    $script:setup = Get-WindowSetup
    Fill-Checks $script:setup.Catalog
    Set-RulesLine $script:setup
    Set-Status ([pscustomobject]@{ Kind = 'current'; Text = 'Helper and rules are up to date'; Answer = $new })
    Log ('New rules saved: rules {0} for game version {1}. Press Check to use them.' -f $new.rules, $new.api)
}

# ---- buttons and lists ----

$btnBrowse.Add_Click({
    Guard {
        $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
        $dlg.Description = "Pick your AddOns folder (Documents\Elder Scrolls Online\live\AddOns), or one addon's own folder."
        $dlg.ShowNewFolderButton = $false
        if ($script:folder -and (Test-Path -LiteralPath $script:folder)) { $dlg.SelectedPath = $script:folder }
        if ($dlg.ShowDialog($form) -eq [System.Windows.Forms.DialogResult]::OK) { Set-AddOnsFolder $dlg.SelectedPath }
    }
})
$folderBox.Add_KeyDown({
    param($sender, $e)
    if ($e.KeyCode -eq [System.Windows.Forms.Keys]::Enter) {
        $e.SuppressKeyPress = $true
        Guard { Set-AddOnsFolder $folderBox.Text }
    }
})
$folderBox.Add_Leave({
    Guard { if ($folderBox.Text.Trim() -and $folderBox.Text.Trim() -ne $script:folder) { Set-AddOnsFolder $folderBox.Text } }
})

# A tick changes after this event, so the work waits for the next turn of the window.
$addonList.Add_ItemCheck({
    if ($script:filling) { return }
    [void]$form.BeginInvoke([System.Windows.Forms.MethodInvoker]{ Guard { Set-Watchers; Save-Choices } })
})
$checksList.Add_ItemCheck({
    if ($script:filling) { return }
    [void]$form.BeginInvoke([System.Windows.Forms.MethodInvoker]{ Guard { Save-Choices } })
})
$results.Add_ColumnClick({
    param($sender, $e)
    Guard { Sort-Rows $e.Column $true; Show-Rows }
})
$results.Add_DoubleClick({ Guard { Open-Row (Get-SelectedRow) } })
$results.Add_KeyDown({
    param($sender, $e)
    if ($e.KeyCode -eq [System.Windows.Forms.Keys]::Enter) { $e.Handled = $true; Guard { Open-Row (Get-SelectedRow) } }
})
$btnCheck.Add_Click({ Guard { Invoke-Check } })
$btnCopy.Add_Click({ Guard { Copy-FixList } })
$btnSave.Add_Click({ Guard { Save-FixList } })
$btnFolder.Add_Click({ Guard { Open-AddonFolder } })
$watchTick.Add_CheckedChanged({
    Guard {
        Set-Watchers
        if ($watchTick.Checked) {
            Log 'Watching the ticked addons: they are checked again 2 seconds after a file changes.'
        } else {
            Log 'Stopped watching for changes.'
        }
    }
})
$statusLabel.Add_Click({
    Guard {
        if ($script:statusAction -eq 'helper') { Start-Process $CheckerDownloadUrl }
        elseif ($script:statusAction -eq 'rules') { Get-NewRules }
    }
})
$form.Add_KeyDown({
    param($sender, $e)
    if ($e.KeyCode -eq [System.Windows.Forms.Keys]::F5) { $e.Handled = $true; Guard { Invoke-Check } }
})

# ---- opening and closing ----

# Brings the window to the front when it opens, the same way as the Account Sync tool: Windows refuses a
# plain request from a program that started in the background. Every step is tried on its own.
function Show-InFront {
    $handle = $form.Handle
    try {
        if ($form.WindowState -eq [System.Windows.Forms.FormWindowState]::Minimized) {
            $form.WindowState = [System.Windows.Forms.FormWindowState]::Normal
            [void][FurysAddonChecker.Win]::ShowWindow($handle, 9)      # 9 = restore
        } else {
            [void][FurysAddonChecker.Win]::ShowWindow($handle, 5)      # 5 = show as it is
        }
    } catch { }
    try { $form.TopMost = $true; $form.BringToFront() } catch { }
    try {
        $front = [FurysAddonChecker.Win]::GetForegroundWindow()
        if ($front -ne $handle) {
            $mine = [FurysAddonChecker.Win]::GetCurrentThreadId()
            $theirs = [FurysAddonChecker.Win]::GetWindowThreadProcessId($front, [IntPtr]::Zero)
            $joined = $false
            if ($theirs -ne 0 -and $theirs -ne $mine) { $joined = [FurysAddonChecker.Win]::AttachThreadInput($mine, $theirs, $true) }
            [void][FurysAddonChecker.Win]::BringWindowToTop($handle)
            [void][FurysAddonChecker.Win]::SetForegroundWindow($handle)
            if ($joined) { [void][FurysAddonChecker.Win]::AttachThreadInput($mine, $theirs, $false) }
        }
    } catch { }
    try {
        if ([FurysAddonChecker.Win]::GetForegroundWindow() -ne $handle) {
            [FurysAddonChecker.Win]::keybd_event(0x12, 0, 0, [UIntPtr]::Zero)    # Alt down
            [FurysAddonChecker.Win]::keybd_event(0x12, 0, 2, [UIntPtr]::Zero)    # Alt up
            [void][FurysAddonChecker.Win]::SetForegroundWindow($handle)
        }
    } catch { }
    try { $form.Activate() } catch { }
}

$form.Add_Shown({
    # First the window is made visible (a short fade, as in the addons' windows), then the work starts.
    if (-not $script:testing) {
        try {
            for ($step = 1; $step -le 8; $step++) {
                $form.Opacity = $step / 8
                $form.Refresh()
                Start-Sleep -Milliseconds 15
            }
        } catch { }
        $form.Opacity = 1
    }
    Guard {
        Set-LastColumn
        if (-not (Test-Path -Path (Join-Path (Get-CheckerDataFolder) 'Checks-*.dll'))) {
            Log 'Getting the checks ready. The first start takes a few seconds.'
            $form.Refresh()
        }
        $form.Cursor = $cursorWait
        try { Import-CheckerEngine } finally { $form.Cursor = $cursorNormal }
        if (-not $script:testing) {
            Show-InFront
            $script:frontTimer = New-Object System.Windows.Forms.Timer
            $script:frontTimer.Interval = 500
            $script:frontTimer.Add_Tick({
                try {
                    $script:frontTimer.Stop()
                    if ([FurysAddonChecker.Win]::GetForegroundWindow() -ne $form.Handle) { Show-InFront }
                    $form.TopMost = $false
                } catch { try { $form.TopMost = $false } catch { } }
            })
            $script:frontTimer.Start()
        }
        $script:setup = Get-WindowSetup
        Fill-Checks $script:setup.Catalog
        Set-RulesLine $script:setup
        foreach ($p in $script:setup.Catalog.Problems) { Log ('Your rules file: ' + $p) }
        if ($script:startFolder) {
            Set-AddOnsFolder $script:startFolder
        } else {
            Log "Your AddOns folder wasn't found. Press Browse... and pick it (Documents\Elder Scrolls Online\live\AddOns)."
        }
        if ($addonList.CheckedItems.Count -eq 0) {
            Log 'Tick the addons to check, then press Check.'
        } else {
            Log 'Press Check to check the ticked addons.'
        }
        $form.ActiveControl = $btnCheck
        Start-VersionCheck
        if ($script:testing) { $tester.Start() }
    }
})

$form.Add_FormClosing({
    try { Save-Choices } catch { }
    try { $settle.Stop(); $versionTimer.Stop() } catch { }
    foreach ($w in $script:watchers) { try { $w.EnableRaisingEvents = $false; $w.Dispose() } catch { } }
})

# The window starts see-through and "always on top" so it is in front from the first moment; the Shown step
# fades it in and takes "always on top" off again.
if (-not $script:testing) {
    $form.Opacity = 0
    $form.TopMost = $true
}

# The size from last time, if it still fits on the screen.
$area = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
$wantWidth = $script:settings['width']
$wantHeight = $script:settings['height']
if ($wantWidth -lt $form.MinimumSize.Width -or $wantHeight -lt $form.MinimumSize.Height) { $wantWidth = $form.Width; $wantHeight = $form.Height }
if ($wantWidth -gt $area.Width) { $wantWidth = $area.Width }
if ($wantHeight -gt $area.Height) { $wantHeight = $area.Height }
$form.Size = New-Object System.Drawing.Size($wantWidth, $wantHeight)
if ($script:settings['maximized'] -and -not $script:testing) { $form.WindowState = [System.Windows.Forms.FormWindowState]::Maximized }

# ---- self test: check, save a log, the fix list and a picture, close ----
if ($script:testing) {
    $stopper = New-Object System.Windows.Forms.Timer
    $stopper.Interval = 120000
    $stopper.Add_Tick({ $script:problems++; $script:logLines.Add('SELF TEST: took too long, closing'); $form.Close() })
    $stopper.Start()
    # Starts after the window has opened and GitHub has had its 3 seconds.
    $tester = New-Object System.Windows.Forms.Timer
    $tester.Interval = 3500
    $tester.Add_Tick({
        $tester.Stop()
        try {
            Guard {
                Log ('SELF TEST: helper {0}, PowerShell {1}, {2} addons listed, {3} ticked, {4} check groups, top right: "{5}"' -f `
                    $CheckerVersion, $PSVersionTable.PSVersion, $addonList.Items.Count, $addonList.CheckedItems.Count, $checksList.Items.Count, $statusLabel.Text)
                if ($addonList.CheckedItems.Count -eq 0 -and $addonList.Items.Count -gt 0) { $addonList.SetItemChecked(0, $true) }
                Invoke-Check -Quiet
                Log ('SELF TEST: {0} rows in the list, luac: {1}' -f $results.Items.Count, [bool]($script:result -and $script:result.Luac))
                if (-not (Test-Path -LiteralPath $SelfTest)) { [void][IO.Directory]::CreateDirectory($SelfTest) }
                if ($script:result) { Write-CheckerFile (Join-Path $SelfTest 'selftest-fixlist.txt') (Get-CheckerFixList $script:result) }
                [System.Windows.Forms.Application]::DoEvents()
                $bmp = New-Object System.Drawing.Bitmap($form.Width, $form.Height)
                $form.DrawToBitmap($bmp, (New-Object System.Drawing.Rectangle(0, 0, $form.Width, $form.Height)))
                $bmp.Save((Join-Path $SelfTest 'selftest-window.png'), [System.Drawing.Imaging.ImageFormat]::Png)
                $bmp.Dispose()
            }
        } finally {
            try {
                if (-not (Test-Path -LiteralPath $SelfTest)) { [void][IO.Directory]::CreateDirectory($SelfTest) }
                [IO.File]::WriteAllLines((Join-Path $SelfTest 'selftest-log.txt'), $script:logLines.ToArray())
            } catch { }
            $form.Close()
        }
    })
}

# Started without a console (-Detached), Windows is told to hide this program's first window. A throwaway
# window takes that, and the Shown step above then shows the real one for certain.
if ($Detached) {
    $first = New-Object System.Windows.Forms.Form
    $first.ShowInTaskbar = $false
    $first.Opacity = 0
    $first.Show()
    $first.Close()
    $first.Dispose()
}
[void]$form.ShowDialog()

if ($script:testing) {
    $script:logLines | ForEach-Object { Write-Output $_ }
    if ($script:problems -gt 0) { exit 1 }
    exit 0
}
