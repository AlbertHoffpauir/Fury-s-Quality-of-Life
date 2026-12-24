# Fury's Addon Checker: the part the window and the command line share.
# It finds the rule files, builds the checks in FurysAddonCheckerEngine.cs, runs them, and writes
# what they found. It only reads addon files. The one file it writes outside its own data folder is
# the results file that the in-game part of Quality of Life reads (see $CheckerGameResults).
# Works in Windows PowerShell 5.1 and in PowerShell 7 (Windows, Linux, Mac).

$CheckerHome = $PSScriptRoot
$CheckerVersion = '1.0.0'
$CheckerVersionUrl = 'https://raw.githubusercontent.com/AlbertHoffpauir/fury-s-quality-of-life/main/AddonChecker/version.json'
$CheckerDownloadUrl = 'https://github.com/AlbertHoffpauir/fury-s-quality-of-life/tree/main/downloads'

# Where the game reads the results: an addon folder inside AddOns, a file in it, and the Lua name of the table.
# Nothing is written when that folder is not installed.
$CheckerGameResults = @{
    Folder = 'FurysQualityOfLifeChecker'
    File = 'Data/Results.lua'
    Table = 'FurysQualityOfLifeChecker_Results'
    PerAddon = 300
    InFile = 1500
}

$CheckerUtf8 = New-Object System.Text.UTF8Encoding $false

# The helper's own folder for settings, newer rules and the built checks: %LOCALAPPDATA%\Fury's Addon Checker,
# or the folder in the ADDON_CHECKER_DATA variable (the tests use that).
function Get-CheckerDataFolder {
    if ($env:ADDON_CHECKER_DATA) { return $env:ADDON_CHECKER_DATA }
    $base = [Environment]::GetFolderPath('LocalApplicationData')
    if (-not $base) { $base = [IO.Path]::GetTempPath() }
    return (Join-Path $base "Fury's Addon Checker")
}

function Write-CheckerFile([string]$Path, [string]$Text) {
    $folder = Split-Path -Parent $Path
    if ($folder -and -not (Test-Path -LiteralPath $folder)) { [void][IO.Directory]::CreateDirectory($folder) }
    [IO.File]::WriteAllText($Path, $Text, $CheckerUtf8)
}

# The checks are C# so that big addons take seconds, not minutes. Windows builds C# code each time it is
# loaded, which takes a moment, so the result is kept in the data folder under a name made from the code
# itself: a new helper version builds its own copy once and removes the old one.
function Import-CheckerEngine {
    if ('FurysAddonChecker.Checker' -as [type]) { return }
    $source = [IO.File]::ReadAllText((Join-Path $CheckerHome 'FurysAddonCheckerEngine.cs'), $CheckerUtf8)
    $sha = [Security.Cryptography.SHA256]::Create()
    $hash = -join ($sha.ComputeHash($CheckerUtf8.GetBytes($source)) | Select-Object -First 8 | ForEach-Object { $_.ToString('x2') })
    $edition = 'Desktop'
    if ($PSVersionTable.PSEdition) { $edition = $PSVersionTable.PSEdition }
    $folder = Get-CheckerDataFolder
    $dll = Join-Path $folder ('Checks-' + $edition + '-' + $hash + '.dll')
    try {
        if (-not (Test-Path -LiteralPath $dll)) {
            [void][IO.Directory]::CreateDirectory($folder)
            Get-ChildItem -LiteralPath $folder -Filter ('Checks-' + $edition + '-*.dll') -File -ErrorAction SilentlyContinue | ForEach-Object {
                try { Remove-Item -LiteralPath $_.FullName -Force } catch { }
            }
            Add-Type -TypeDefinition $source -Language CSharp -OutputAssembly $dll -OutputType Library -IgnoreWarnings
        }
        if (-not ('FurysAddonChecker.Checker' -as [type])) { Add-Type -LiteralPath $dll }
    } catch {
        try { if (-not ('FurysAddonChecker.Checker' -as [type])) { Remove-Item -LiteralPath $dll -Force -ErrorAction SilentlyContinue } } catch { }
    }
    if (-not ('FurysAddonChecker.Checker' -as [type])) { Add-Type -TypeDefinition $source -Language CSharp -IgnoreWarnings }
}

function Read-CheckerVersionFile([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { return $null }
    try { return ([IO.File]::ReadAllText($Path, $CheckerUtf8) | ConvertFrom-Json) } catch { return $null }
}

# "1.2.10" is newer than "1.2.9".
function Compare-CheckerVersion([string]$A, [string]$B) {
    $va = $null; $vb = $null
    if (-not [version]::TryParse($A, [ref]$va)) { return 0 }
    if (-not [version]::TryParse($B, [ref]$vb)) { return 0 }
    return $va.CompareTo($vb)
}

# Rules and game names come with the helper; newer ones fetched by the window wait in the data folder.
function Get-CheckerRulesFolder {
    $fresh = Join-Path (Get-CheckerDataFolder) 'rules'
    $mine = Read-CheckerVersionFile (Join-Path $CheckerHome 'version.json')
    $theirs = Read-CheckerVersionFile (Join-Path $fresh 'version.json')
    if ($mine -and $theirs -and (Test-Path -LiteralPath (Join-Path $fresh 'rules.json'))) {
        if ((Compare-CheckerVersion $theirs.rules $mine.rules) -gt 0) { return $fresh }
    }
    return $CheckerHome
}

# A user's own rules file: -Rules, else the ADDON_CHECKER_RULES variable, else my-rules.json in the data folder.
function Find-CheckerUserRules([string]$Rules) {
    if ($Rules) {
        if (-not (Test-Path -LiteralPath $Rules)) { throw "Rules file not found: $Rules" }
        return (Resolve-Path -LiteralPath $Rules).ProviderPath
    }
    if ($env:ADDON_CHECKER_RULES -and (Test-Path -LiteralPath $env:ADDON_CHECKER_RULES)) {
        return (Resolve-Path -LiteralPath $env:ADDON_CHECKER_RULES).ProviderPath
    }
    $mine = Join-Path (Get-CheckerDataFolder) 'my-rules.json'
    if (Test-Path -LiteralPath $mine) { return $mine }
    return $null
}

# A Lua 5.1 compiler gives the exact syntax message when there is one next to the helper or on the PATH.
function Find-CheckerLuac {
    $names = @('luac5.1', 'luac51', 'luac')
    $found = New-Object System.Collections.Generic.List[string]
    foreach ($n in $names) {
        foreach ($ext in @('.exe', '')) {
            $here = Join-Path $CheckerHome ($n + $ext)
            if (Test-Path -LiteralPath $here -PathType Leaf) { $found.Add($here) }
        }
    }
    foreach ($n in $names) {
        $cmd = Get-Command $n -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($cmd) { $found.Add($cmd.Path) }
    }
    foreach ($exe in $found) {
        try {
            $said = (& $exe -v 2>&1 | Out-String)
            if ($said -match 'Lua 5\.1') { return $exe }
        } catch { }
    }
    return $null
}

# The game name lists are big, so they are read once and kept while the window is open.
$CheckerCache = @{}
function Get-CheckerGame([string]$Folder) {
    $file = Join-Path $Folder 'game-names.txt'
    $stamp = 0
    if (Test-Path -LiteralPath $file) { $stamp = (Get-Item -LiteralPath $file).LastWriteTimeUtc.Ticks }
    $key = $Folder + '|' + $stamp
    if ($CheckerCache['gameKey'] -ne $key) {
        $CheckerCache['game'] = [FurysAddonChecker.GameData]::Load($Folder)
        $CheckerCache['gameKey'] = $key
    }
    return $CheckerCache['game']
}

# The rules, the game names and the user's own rules file, ready for a check.
function Get-CheckerSetup {
    param([string]$Rules, [switch]$NoUserRules)
    Import-CheckerEngine
    $folder = Get-CheckerRulesFolder
    $user = $null
    if ($Rules -or -not $NoUserRules) { $user = Find-CheckerUserRules $Rules }
    $catalog = [FurysAddonChecker.Catalog]::Load((Join-Path $folder 'rules.json'), $user)
    return [pscustomobject]@{ Catalog = $catalog; Game = (Get-CheckerGame $folder); RulesFolder = $folder; UserRules = $user }
}

# Runs the checks on addon folders. Returns the reports and what was used to make them.
function Invoke-AddonCheck {
    param(
        [Parameter(Mandatory = $true)][string[]]$Path,
        [string]$Rules,
        [switch]$NoUserRules,
        [string[]]$Only,
        [switch]$NoLuac
    )
    $setup = Get-CheckerSetup -Rules $Rules -NoUserRules:$NoUserRules
    if ($Only) { $setup.Catalog.OnlyGroups([string[]]$Only) }
    $checker = New-Object FurysAddonChecker.Checker -ArgumentList $setup.Catalog, $setup.Game
    if (-not $NoLuac) { $checker.Luac = Find-CheckerLuac }
    $reports = New-Object 'System.Collections.Generic.List[FurysAddonChecker.AddonReport]'
    foreach ($p in $Path) {
        if (-not (Test-Path -LiteralPath $p -PathType Container)) { throw "Not a folder: $p" }
        $reports.Add($checker.Check((Resolve-Path -LiteralPath $p).ProviderPath))
    }
    return [pscustomobject]@{
        Reports = $reports
        Catalog = $setup.Catalog
        Game = $setup.Game
        RulesFolder = $setup.RulesFolder
        UserRules = $setup.UserRules
        Luac = $checker.Luac
        Checked = Get-Date
    }
}

function Get-CheckerCounts($Report) {
    $c = [ordered]@{ must = 0; should = 0; tidy = 0 }
    foreach ($f in $Report.Findings) {
        if ($c.Contains($f.Level)) { $c[$f.Level] = $c[$f.Level] + 1 } else { $c['tidy'] = $c['tidy'] + 1 }
    }
    return $c
}

function Get-CheckerFixList($Result) {
    return [FurysAddonChecker.Output]::FixList($Result.Reports, $CheckerVersion, $Result.Catalog, $Result.Checked, $null)
}

function Get-CheckerJson($Result) {
    return [FurysAddonChecker.Output]::Json($Result.Reports, $CheckerVersion, $Result.Catalog, $Result.Game, $Result.Checked)
}

# "Rules 1.0.0 for game version 101051. Your own rules file: none found."
function Get-CheckerRulesLine($Result) {
    $own = 'none found'
    if ($Result.UserRules) { $own = Split-Path -Leaf $Result.UserRules }
    return ('Rules {0} for game version {1}. Your own rules file: {2}.' -f $Result.Catalog.Version, $Result.Game.Api, $own)
}

# Writes the results file for the game into the AddOns folder. Returns a line for the log.
function Write-CheckerGameResults {
    param($Result, [string]$AddOns)
    if (-not $AddOns) {
        if ($Result.Reports.Count -eq 0) { return 'Nothing was checked, so no results for the game.' }
        $AddOns = Split-Path -Parent $Result.Reports[0].Folder
    }
    $target = Join-Path $AddOns $CheckerGameResults.Folder
    if (-not (Test-Path -LiteralPath $target -PathType Container)) {
        return 'Not saved for the game: the addon checker part of Quality of Life is not installed in this AddOns folder.'
    }
    $file = Get-CheckerGameResultsFile $AddOns
    $text = [FurysAddonChecker.Output]::GameLua($Result.Reports, $CheckerVersion, $Result.Catalog, $Result.Checked,
        $CheckerGameResults.Table, $CheckerGameResults.PerAddon, $CheckerGameResults.InFile)
    Write-CheckerFile $file $text
    return 'Saved for the game. In game, press "Read new results" in Quality of Life.'
}

function Get-CheckerGameResultsFile([string]$AddOns) {
    return (Join-Path (Join-Path $AddOns $CheckerGameResults.Folder) $CheckerGameResults.File)
}

# The AddOns folder of the live game (or the test server), also when Documents sits in OneDrive.
function Find-CheckerAddOnsFolders {
    $docs = New-Object System.Collections.Generic.List[string]
    $mine = [Environment]::GetFolderPath('MyDocuments')
    if ($mine) { $docs.Add($mine) }
    if ($env:USERPROFILE) {
        $docs.Add((Join-Path $env:USERPROFILE 'Documents'))
        Get-ChildItem -LiteralPath $env:USERPROFILE -Directory -Filter 'OneDrive*' -ErrorAction SilentlyContinue | ForEach-Object {
            $docs.Add((Join-Path $_.FullName 'Documents'))
        }
    }
    $seen = @{}
    $out = New-Object System.Collections.Generic.List[string]
    foreach ($d in $docs) {
        foreach ($server in @('live', 'liveeu', 'pts')) {
            $p = Join-Path (Join-Path (Join-Path $d 'Elder Scrolls Online') $server) 'AddOns'
            $key = $p.ToLowerInvariant()
            if ($seen.ContainsKey($key)) { continue }
            $seen[$key] = $true
            if (Test-Path -LiteralPath $p -PathType Container) { $out.Add($p) }
        }
    }
    return , $out
}

# Every addon folder in AddOns (a folder with a manifest named like it), A to Z.
function Get-CheckerAddons([string]$AddOns) {
    $list = New-Object System.Collections.Generic.List[object]
    if (-not (Test-Path -LiteralPath $AddOns -PathType Container)) { return , $list }
    Import-CheckerEngine
    foreach ($d in (Get-ChildItem -LiteralPath $AddOns -Directory | Sort-Object Name)) {
        $manifest = [FurysAddonChecker.Manifest]::Find($d.FullName)
        if (-not $manifest) { continue }
        $m = [FurysAddonChecker.Manifest]::Read($manifest)
        $isLibrary = $false
        $lib = $m.Tag('IsLibrary')
        if ($lib -and $lib.Trim().ToLowerInvariant() -eq 'true') { $isLibrary = $true }
        $title = $m.Tag('Title')
        if (-not $title) { $title = $d.Name }
        $list.Add([pscustomobject]@{ Name = $d.Name; Folder = $d.FullName; Title = $title; Library = $isLibrary })
    }
    return , $list
}

# ---- For the window. Kept here, away from the window code, so the tests can run them on any system. ----

# "...\AddOns\MyFirstAddon" for the log.
function Get-CheckerShortPath([string]$Folder) {
    $parent = Split-Path -Parent $Folder
    if (-not $parent) { return $Folder }
    $sep = [IO.Path]::DirectorySeparatorChar
    return ('...' + $sep + (Split-Path -Leaf $parent) + $sep + (Split-Path -Leaf $Folder))
}

# One row per finding for the window's list, in the engine's order (level, file, line).
function Get-CheckerRows($Result) {
    $rows = New-Object System.Collections.Generic.List[object]
    $several = $Result.Reports.Count -gt 1
    foreach ($r in $Result.Reports) {
        foreach ($f in $r.Findings) {
            $info = $Result.Catalog.Get($f.Rule)
            $found = ''; $fix = ''; $why = ''
            if ($info) {
                $found = [FurysAddonChecker.Output]::Fill($info.Found, $f.Args)
                $fix = [FurysAddonChecker.Output]::Fill($info.Fix, $f.Args)
                $why = [FurysAddonChecker.Output]::Fill($info.Why, $f.Args)
            }
            $path = $r.Folder
            if ($f.File -and $f.File -ne '(folder)') {
                $path = Join-Path $r.Folder ($f.File.Replace('/', [string][IO.Path]::DirectorySeparatorChar))
            }
            $levelText = $f.Level
            if ($Result.Catalog.LevelNames.ContainsKey($f.Level)) { $levelText = $Result.Catalog.LevelNames[$f.Level] }
            $rows.Add([pscustomobject]@{
                Level = $f.Level; LevelText = $levelText; Rank = [FurysAddonChecker.Checker]::LevelRank($f.Level)
                File = [FurysAddonChecker.Output]::FileName($r, $f, $several); Line = $f.Line; Rule = $f.Rule
                Found = $found; Fix = $fix; Why = $why; Addon = $r.Name; AddonFolder = $r.Folder; Path = $path
            })
        }
    }
    return , $rows
}

# The window's remembered choices, in settings.json in the data folder. Missing or broken = the defaults.
function Read-CheckerSettings {
    $s = [ordered]@{ folder = ''; ticked = @(); checksOff = @(); watch = $false; width = 0; height = 0; maximized = $false }
    $file = Join-Path (Get-CheckerDataFolder) 'settings.json'
    if (Test-Path -LiteralPath $file) {
        try {
            $saved = [IO.File]::ReadAllText($file, $CheckerUtf8) | ConvertFrom-Json
            foreach ($key in @($s.Keys)) {
                if ($saved.PSObject.Properties[$key] -and $null -ne $saved.$key) { $s[$key] = $saved.$key }
            }
        } catch { }
    }
    $s['ticked'] = [string[]]@($s['ticked'] | Where-Object { $_ } | ForEach-Object { [string]$_ })
    $s['checksOff'] = [string[]]@($s['checksOff'] | Where-Object { $_ } | ForEach-Object { [string]$_ })
    $s['folder'] = [string]$s['folder']
    $s['watch'] = [bool]$s['watch']
    $s['maximized'] = [bool]$s['maximized']
    $s['width'] = [int]$s['width']
    $s['height'] = [int]$s['height']
    return $s
}

function Save-CheckerSettings($Settings) {
    $file = Join-Path (Get-CheckerDataFolder) 'settings.json'
    Write-CheckerFile $file (([pscustomobject]$Settings) | ConvertTo-Json -Depth 3)
}

# What the top right of the window says after reading version.json from GitHub.
#   helper  = a newer helper is out (the click opens the download page)
#   rules   = newer rules are out (the click downloads them)
#   current = both are up to date
#   none    = no answer that can be read
function Get-CheckerUpdate([string]$Answer, [string]$RulesNow) {
    $v = $null
    try { $v = $Answer | ConvertFrom-Json } catch { }
    if (-not $v -or -not $v.PSObject.Properties['helper']) { return [pscustomobject]@{ Kind = 'none'; Text = ''; Answer = $null } }
    if ((Compare-CheckerVersion ([string]$v.helper) $CheckerVersion) -gt 0) {
        return [pscustomobject]@{ Kind = 'helper'; Text = ('Helper {0} is out' -f $v.helper); Answer = $v }
    }
    if ($v.PSObject.Properties['rules'] -and (Compare-CheckerVersion ([string]$v.rules) $RulesNow) -gt 0) {
        return [pscustomobject]@{ Kind = 'rules'; Text = 'New rules are out'; Answer = $v }
    }
    return [pscustomobject]@{ Kind = 'current'; Text = 'Helper and rules are up to date'; Answer = $v }
}

function Enable-CheckerTls {
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }
}

# One download, given up after 20 seconds without an answer.
function Get-CheckerWebBytes([string]$Url) {
    Enable-CheckerTls
    $request = [Net.WebRequest]::Create($Url)
    $request.Timeout = 20000
    if ($request -is [Net.HttpWebRequest]) { $request.ReadWriteTimeout = 20000 }
    $response = $request.GetResponse()
    try {
        $memory = New-Object IO.MemoryStream
        $response.GetResponseStream().CopyTo($memory)
        return , $memory.ToArray()
    } finally { $response.Close() }
}

# The files a rules update brings. Data only: the helper never downloads code.
$CheckerRuleFiles = @('rules.json', 'game-names.txt', 'game-methods.txt', 'game-returns.txt', 'version.json')

# Downloads newer rules into the data folder: into a folder of their own first, read back, and only then put
# in place of the old ones. Returns what the new version.json says.
function Save-CheckerNewRules([string]$BaseUrl) {
    Import-CheckerEngine
    if (-not $BaseUrl) { $BaseUrl = $CheckerVersionUrl.Substring(0, $CheckerVersionUrl.LastIndexOf('/') + 1) }
    $data = Get-CheckerDataFolder
    $fresh = Join-Path $data 'rules-new'
    $target = Join-Path $data 'rules'
    if (Test-Path -LiteralPath $fresh) { Remove-Item -LiteralPath $fresh -Recurse -Force }
    [void][IO.Directory]::CreateDirectory($fresh)
    foreach ($name in $CheckerRuleFiles) {
        [IO.File]::WriteAllBytes((Join-Path $fresh $name), (Get-CheckerWebBytes ($BaseUrl + $name)))
    }
    $catalog = $null; $game = $null
    try {
        $catalog = [FurysAddonChecker.Catalog]::Load((Join-Path $fresh 'rules.json'), $null)
        $game = [FurysAddonChecker.GameData]::Load($fresh)
    } catch { }
    $v = Read-CheckerVersionFile (Join-Path $fresh 'version.json')
    if (-not $v -or -not $catalog -or -not $game -or $game.Api -le 0 -or $catalog.Rules.Count -eq 0) {
        Remove-Item -LiteralPath $fresh -Recurse -Force -ErrorAction SilentlyContinue
        throw 'The downloaded rules did not read cleanly, so nothing was changed.'
    }
    if (Test-Path -LiteralPath $target) { Remove-Item -LiteralPath $target -Recurse -Force }
    Move-Item -LiteralPath $fresh -Destination $target
    return $v
}

# True when a program would run a file instead of showing it (a Lua interpreter, a command shell).
# The window then opens the file in Notepad: the helper never runs an addon's code.
function Test-CheckerRunsCode([string]$Program) {
    if (-not $Program) { return $true }
    $name = (($Program -split '[\\/]')[-1] -replace '\.[^.]*$', '').ToLowerInvariant()
    return ($name -match '^(w?lua[0-9.]*|luajit.*|cmd|command|powershell.*|pwsh.*|[wc]script|pythonw?[0-9.]*|pyw?|node|mshta|rundll32|bash|wsl|sh)$')
}
