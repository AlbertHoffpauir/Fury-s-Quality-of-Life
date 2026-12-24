# Tests for Fury's Addon Checker. Runs in PowerShell 7 (Linux too) and Windows PowerShell 5.1.
#   pwsh tests/run.ps1
# A. Every test addon in tests/AddOns gives exactly the findings listed in expected.json (rule, file, line, level).
# B. The fix list of MyFirstAddon matches MyFirstAddon-fixlist.txt; the JSON output reads back.
# C. The results file for the game loads in Lua 5.1 with odd strings intact (when lua5.1 is installed).
# D. The helper's own files name no person, no private addon and no user's own folder.
# E. The parts the window uses work without a window. F. The download zip matches the folder.
# G. The README lists every rule.
# Exit code 0 when all pass, 1 when anything differs.

param([string]$Hash)

$ErrorActionPreference = 'Stop'
$tests = $PSScriptRoot
$helper = Split-Path -Parent $tests
. (Join-Path $helper 'FurysAddonCheckerEngine.ps1')

if ($Hash) {
    $h = [Security.Cryptography.SHA256]::Create()
    Write-Output (-join ($h.ComputeHash([Text.Encoding]::UTF8.GetBytes($Hash.ToLowerInvariant())) | ForEach-Object { $_.ToString('x2') }))
    exit 0
}

$failed = 0
function Fail([string]$What) {
    $script:failed++
    Write-Output ('  FAIL ' + $What)
}

function Get-Key($Rule, $File, $Line) { return ('{0} | {1} | {2}' -f $Rule, $File, $Line) }

# ---- A. expected findings
$expected = [IO.File]::ReadAllText((Join-Path $tests 'expected.json'), $CheckerUtf8) | ConvertFrom-Json
$addons = Join-Path $tests 'AddOns'
$myFirst = $null
foreach ($run in $expected.runs) {
    $rules = $null
    if ($run.rules) { $rules = Join-Path $tests $run.rules }
    foreach ($pass in @(1)) {
        $label = $run.addon
        if ($rules) { $label += ' with ' + $run.rules }
        $result = Invoke-AddonCheck -Path (Join-Path $addons $run.addon) -Rules $rules -NoUserRules
        $report = $result.Reports[0]
        if ($run.addon -eq 'MyFirstAddon') { $myFirst = $result }
        $want = @{}
        foreach ($h in $run.hits) { $want[(Get-Key $h[0] $h[1] $h[2])] = $h }
        $got = @{}
        foreach ($f in $report.Findings) { $got[(Get-Key $f.Rule $f.File $f.Line)] = $f }
        $before = $failed
        foreach ($k in $want.Keys) {
            if (-not $got.ContainsKey($k)) { Fail ("{0}: missing  {1}" -f $label, $k); continue }
            $h = $want[$k]
            if ($h.Count -gt 3 -and $got[$k].Level -ne $h[3]) { Fail ("{0}: level {1} instead of {2}  {3}" -f $label, $got[$k].Level, $h[3], $k) }
        }
        foreach ($k in $got.Keys) {
            if (-not $want.ContainsKey($k)) { Fail ("{0}: extra    {1}    {2}" -f $label, $k, $got[$k].Code) }
        }
        if ($got.Count -ne $report.Findings.Count) { Fail ("{0}: the same finding twice" -f $label) }
        if ($run.levels) {
            $c = Get-CheckerCounts $report
            foreach ($lv in @('must', 'should', 'tidy')) {
                if ($c[$lv] -ne $run.levels.$lv) { Fail ("{0}: {1} {2} instead of {3}" -f $label, $c[$lv], $lv, $run.levels.$lv) }
            }
        }
        foreach ($n in $run.notes) {
            if (-not (@($report.Notes) | Where-Object { $_.Contains($n) })) { Fail ("{0}: no note with: {1}" -f $label, $n) }
        }
        foreach ($p in $result.Catalog.Problems) { Fail ("{0}: rules file problem: {1}" -f $label, $p) }
        if ($failed -eq $before) { Write-Output ('  ok   {0}: {1} findings' -f $label, $report.Findings.Count) }
    }
}

# ---- B. fix list and JSON
$fixFile = Join-Path $tests 'MyFirstAddon-fixlist.txt'
if ($myFirst) {
    $fix = (Get-CheckerFixList $myFirst) -replace '(?m)^Checked \d{4}-\d\d-\d\d \d\d:\d\d ', 'Checked <date> '
    if (-not (Test-Path -LiteralPath $fixFile)) {
        Write-CheckerFile $fixFile $fix
        Write-Output '  new  MyFirstAddon-fixlist.txt written: read it, then run the tests again'
    } elseif ([IO.File]::ReadAllText($fixFile, $CheckerUtf8) -ne $fix) {
        Write-CheckerFile (Join-Path ([IO.Path]::GetTempPath()) 'MyFirstAddon-fixlist.new.txt') $fix
        Fail 'fix list differs from MyFirstAddon-fixlist.txt (new one in the temp folder: MyFirstAddon-fixlist.new.txt)'
    } else { Write-Output '  ok   fix list' }
    $json = (Get-CheckerJson $myFirst) | ConvertFrom-Json
    if (@($json.addons[0].findings).Count -ne 14 -or $json.addons[0].counts.'wide-line' -ne 1 -or $json.api -ne $myFirst.Game.Api) {
        Fail 'JSON output does not read back with 14 findings'
    } else { Write-Output '  ok   JSON output' }
}

# ---- C. results file for the game
$lua = Get-Command 'lua5.1' -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $lua) {
    Write-Output '  skip results file in Lua: lua5.1 is not installed'
} else {
    $odd = @('end ]] of a long string', ('quote " and backslash \ and tab' + "`t" + 'here'), "line`nbreak", 'Ünïcödé €', '[==[ level 2 ]==]', ([string][char]7 + 'bell'))
    $r = New-Object FurysAddonChecker.AddonReport
    $r.Name = 'Odd]]Addon'
    $r.Version = '1.0 "beta"'
    for ($i = 0; $i -lt $odd.Count; $i++) {
        $f = New-Object FurysAddonChecker.Finding
        $f.Rule = 'wide-line'
        $f.Level = 'tidy'
        $f.File = 'Odd.lua'
        $f.Line = $i + 1
        $f.Code = $odd[$i]
        $f.Args = [string[]]@($odd[$i], '140')
        $r.Findings.Add($f)
    }
    $list = New-Object 'System.Collections.Generic.List[FurysAddonChecker.AddonReport]'
    $list.Add($r)
    $cat = [FurysAddonChecker.Catalog]::Load((Join-Path $helper 'rules.json'), $null)
    $text = [FurysAddonChecker.Output]::GameLua($list, $CheckerVersion, $cat, (Get-Date), $CheckerGameResults.Table, 4, 1500)
    $tmp = Join-Path ([IO.Path]::GetTempPath()) ('checker-results-' + [guid]::NewGuid().ToString('n') + '.lua')
    Write-CheckerFile $tmp $text
    $probe = 'dofile(arg[1]) local t = ' + $CheckerGameResults.Table + ' local a = t.addons[1] ' +
        'io.write(a.name, "\0", a.version, "\0", tostring(a.more), "\0", t.texts["wide-line"].name, "\0") ' +
        'for _, f in ipairs(a.findings) do io.write(f[5], "\0") end'
    $raw = & $lua.Path -e "arg = { '$($tmp.Replace('\', '/'))' }" -e $probe 2>&1 | Out-String
    Remove-Item -LiteralPath $tmp -Force
    $parts = $raw.Split([char]0)
    $wantParts = @('Odd]]Addon', '1.0 "beta"', '2', $cat.Get('wide-line').Name) + $odd[0..3]
    $ok = $parts.Count -ge $wantParts.Count
    for ($i = 0; $ok -and $i -lt $wantParts.Count; $i++) { if ($parts[$i] -ne $wantParts[$i]) { $ok = $false } }
    if ($ok) { Write-Output '  ok   results file loads in Lua 5.1 with odd strings intact' } else { Fail ('results file in Lua: ' + $raw) }
}

# ---- E. what the window uses, run without a window (in a data folder of its own)
$data = Join-Path ([IO.Path]::GetTempPath()) ('checker-data-' + [guid]::NewGuid().ToString('n'))
$oldData = $env:ADDON_CHECKER_DATA
$env:ADDON_CHECKER_DATA = $data
$before = $failed
try {
    if ($myFirst) {
        $rows = Get-CheckerRows $myFirst
        if ($rows.Count -ne 14) { Fail ('window rows: {0} instead of 14' -f $rows.Count) }
        elseif ($rows[0].LevelText -ne 'Must fix' -or $rows[13].LevelText -ne 'Tidy') { Fail 'window rows: level names' }
        foreach ($row in $rows) {
            if ($row.Fix -match '\{\d\}' -or $row.Found -match '\{\d\}' -or -not $row.Fix -or -not $row.Why -or -not $row.Found) { Fail ('window rows: texts not filled in for ' + $row.Rule) }
            if (-not (Test-Path -LiteralPath $row.Path)) { Fail ('window rows: no such file or folder: ' + $row.Path) }
        }
    }
    $two = Invoke-AddonCheck -Path (Join-Path $addons 'MyFirstAddon'), (Join-Path $addons 'StrayFiles') -NoUserRules
    # Stop: a step that answers $false after the first addon ends the check there.
    $cut = Invoke-AddonCheck -Path (Join-Path $addons 'MyFirstAddon'), (Join-Path $addons 'StrayFiles') -NoUserRules -AfterEach { param($done, $all) $false }
    if ($cut.Reports.Count -ne 1 -or -not $cut.Stopped -or $cut.Asked -ne 2) { Fail ('Stop: {0} reports, stopped {1}' -f $cut.Reports.Count, $cut.Stopped) }
    else { Write-Output '  ok   Stop after the first addon keeps that one report' }
    if (-not (@(Get-CheckerRows $two) | Where-Object { $_.File -like 'StrayFiles/*' })) { Fail 'window rows: with several addons the file does not name its addon' }
    if ((Get-CheckerShortPath (Join-Path (Join-Path $tests 'AddOns') 'MyFirstAddon')) -ne ('...' + [IO.Path]::DirectorySeparatorChar + 'AddOns' + [IO.Path]::DirectorySeparatorChar + 'MyFirstAddon')) { Fail 'short path for the log' }

    $s = Read-CheckerSettings
    if ($s['folder'] -ne '' -or @($s['ticked']).Count -ne 0 -or $s['watch'] -or $s['width'] -ne 0) { Fail 'settings: wrong defaults' }
    $s['folder'] = 'C:\Users\you\Documents\Elder Scrolls Online\live\AddOns'
    $s['ticked'] = [string[]]@('MyFirstAddon')
    $s['checksOff'] = [string[]]@('Stray files', 'Clean code')
    $s['width'] = 1200
    $s['maximized'] = $true
    Save-CheckerSettings $s
    $back = Read-CheckerSettings
    if ($back['folder'] -ne $s['folder'] -or @($back['ticked']).Count -ne 1 -or $back['ticked'][0] -ne 'MyFirstAddon' -or
        @($back['checksOff']).Count -ne 2 -or $back['width'] -ne 1200 -or -not $back['maximized']) { Fail 'settings: do not read back' }
    [IO.File]::WriteAllText((Join-Path $data 'settings.json'), '{ broken')
    if ((Read-CheckerSettings)['folder'] -ne '') { Fail 'settings: a broken file is not ignored' }

    # A broken own rules file is named with its line.
    $mine = Join-Path $data 'my-rules.json'
    [IO.File]::WriteAllText($mine, "{`n  `"off`": [`"wide-line`"`n  `"on`": []`n}")
    $said = ''
    try { [void](Get-CheckerSetup) } catch { $said = $_.Exception.Message }
    if ($said -notlike '*my-rules.json, line 3:*') { Fail ('broken own rules file: ' + $said) }
    if (-not (Get-CheckerSetup -NoUserRules)) { Fail 'broken own rules file: no setup without it' }

    foreach ($p in @('C:\Lua\5.1\lua.exe', 'C:\Lua\wlua5.1.exe', 'luajit.exe', '')) {
        if (-not (Test-CheckerRunsCode $p)) { Fail ('should count as running code: ' + $p) }
    }
    foreach ($p in @('C:\Program Files\Microsoft VS Code\Code.exe', 'C:\Program Files\Notepad++\notepad++.exe', 'C:\Windows\notepad.exe')) {
        if (Test-CheckerRunsCode $p) { Fail ('should count as an editor: ' + $p) }
    }
} finally {
    $env:ADDON_CHECKER_DATA = $oldData
    Remove-Item -LiteralPath $data -Recurse -Force -ErrorAction SilentlyContinue
}
if ($failed -eq $before) { Write-Output '  ok   window parts: rows, settings, own rules mistakes, safe opening' }

# ---- F. the download zip holds exactly the helper's files without tests/, as they are now
$before = $failed
$zip = Join-Path (Join-Path (Split-Path -Parent $helper) 'downloads') 'FurysAddonChecker.zip'
if (-not (Test-Path -LiteralPath $zip)) {
    Fail 'downloads/FurysAddonChecker.zip is missing: run python3 tools/build_zip.py'
} else {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $want = @{}
    foreach ($f in (Get-ChildItem -LiteralPath $helper -Recurse -File)) {
        $rel = $f.FullName.Substring($helper.Length + 1).Replace('\', '/')
        if ($rel -like 'tests/*' -or $f.Name.StartsWith('.')) { continue }
        $want['FurysAddonChecker/' + $rel] = $f.FullName
    }
    $hasher = [Security.Cryptography.SHA256]::Create()
    $archive = [IO.Compression.ZipFile]::OpenRead($zip)
    try {
        $seen = @{}
        foreach ($entry in $archive.Entries) {
            if ($entry.FullName.EndsWith('/')) { continue }
            $seen[$entry.FullName] = $true
            if (-not $want.ContainsKey($entry.FullName)) { Fail ('the zip holds a file the folder does not: ' + $entry.FullName); continue }
            $stream = $entry.Open()
            try { $inZip = [BitConverter]::ToString($hasher.ComputeHash($stream)) } finally { $stream.Close() }
            $onDisk = [BitConverter]::ToString($hasher.ComputeHash([IO.File]::ReadAllBytes($want[$entry.FullName])))
            if ($inZip -ne $onDisk) { Fail ('the zip is older than ' + $entry.FullName + ': run python3 tools/build_zip.py') }
        }
        foreach ($k in $want.Keys) { if (-not $seen.ContainsKey($k)) { Fail ('the zip lacks ' + $k + ': run python3 tools/build_zip.py') } }
    } finally {
        $archive.Dispose()
    }
}
if ($failed -eq $before) { Write-Output '  ok   download zip matches the folder' }

# ---- G. the README lists every rule
$readme = [IO.File]::ReadAllText((Join-Path $helper 'README.md'), $CheckerUtf8)
$cat = [FurysAddonChecker.Catalog]::Load((Join-Path $helper 'rules.json'), $null)
$missingRules = @($cat.Rules | Where-Object { $readme -notmatch ('`' + [regex]::Escape($_.Id) + '`') } | ForEach-Object { $_.Id })
if ($missingRules.Count -gt 0) { Fail ('README.md does not list: ' + ($missingRules -join ', ')) } else { Write-Output ('  ok   README lists all {0} rules' -f $cat.Rules.Count) }

# ---- D. names that must never be in the helper's files
# banned-words.txt holds SHA-256 hashes of lower-case words (or two words with one space), so that this
# folder does not name them either. Add one: pwsh tests/run.ps1 -Hash "two words"
$bannedFile = Join-Path $tests 'banned-words.txt'
$banned = @()
if (Test-Path -LiteralPath $bannedFile) {
    $banned = @([IO.File]::ReadAllLines($bannedFile) | Where-Object { $_ -match '^[0-9a-f]{64}$' })
}
if ($banned.Count -eq 0) { Fail 'banned-words.txt is missing or empty' }
$sha = [Security.Cryptography.SHA256]::Create()
$hashes = @{}
function Test-Banned([string]$Word) {
    if (-not $hashes.ContainsKey($Word)) {
        $hashes[$Word] = [BitConverter]::ToString($sha.ComputeHash($CheckerUtf8.GetBytes($Word))).Replace('-', '').ToLowerInvariant()
    }
    return $bannedSet.ContainsKey($hashes[$Word])
}
$bannedSet = @{}
foreach ($b in $banned) { $bannedSet[$b] = $true }
$scan = @(Get-ChildItem -LiteralPath $helper -Recurse -File | Where-Object { $_.Extension -match '^\.(ps1|cs|json|md|txt|cmd|lua)$' -and $_.Name -ne 'banned-words.txt' })
$toolFolder = Join-Path (Split-Path -Parent $helper) 'tools'
foreach ($t in @('build_names.py', 'build_zip.py', 'extra-names.txt')) {
    $p = Join-Path $toolFolder $t
    if (Test-Path -LiteralPath $p) { $scan += Get-Item -LiteralPath $p }
}
$hits = 0
foreach ($file in $scan) {
    if ($file.Name -like 'game-*.txt') { continue }
    $text = [IO.File]::ReadAllText($file.FullName, $CheckerUtf8)
    if ($file.Extension -eq '.cs' -or $file.Extension -eq '.ps1') { $text = $text -replace '\bv[o]id(?=\s+[A-Za-z_]\w*\s*\()|\[v[o]id\]', ' ' }
    if ($text -match '[A-Za-z]:\\Users\\(?!you\\)[^\\\s"]+') { Fail ('{0}: a real user folder: {1}' -f $file.Name, $Matches[0]); $hits++ }
    $prev = $null
    foreach ($m in [regex]::Matches($text.ToLowerInvariant(), '[a-z0-9_@]+')) {
        $w = $m.Value
        if (Test-Banned $w) { Fail ('{0}: a banned word near "{1}"' -f $file.Name, $text.Substring([Math]::Max(0, $m.Index - 20), 20)); $hits++ }
        if ($prev -and (Test-Banned ($prev + ' ' + $w))) { Fail ('{0}: a banned pair of words' -f $file.Name); $hits++ }
        $prev = $w
    }
}
if ($hits -eq 0) { Write-Output ('  ok   no banned names in {0} files' -f $scan.Count) }

# ---- H. the helper never goes online, never starts a program out of sight and never fakes key presses or
# pulls its window to the front by force: antivirus programs take a script that does such things for a threat,
# and block the zip.
$before = $failed
$risky = '(?i)Net\.WebClient|WebRequest|HttpClient|Net\.Sockets|ServicePointManager|Invoke-WebRequest|Invoke-RestMethod|Download(String|File|Data)|BitsTransfer|ProcessStartInfo|Process\.Start|WindowStyle\s+Hidden|keybd_event|SendInput|SendKeys|AttachThreadInput|SetForegroundWindow|BringWindowToTop|user32|kernel32'
foreach ($file in (Get-ChildItem -LiteralPath $helper -File | Where-Object { $_.Extension -match '^\.(ps1|cs|cmd)$' })) {
    $text = [IO.File]::ReadAllText($file.FullName, $CheckerUtf8)
    # The .cmd file may start the window without a console window (1.0.3), in this one line only.
    if ($file.Extension -eq '.cmd') { $text = $text.Replace('start "" /min powershell -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File', '') }
    $m = [regex]::Match($text, $risky)
    if ($m.Success) { Fail ('{0}: goes online or starts a program: {1}' -f $file.Name, $m.Value) }
}
if ($failed -eq $before) { Write-Output '  ok   never goes online, starts no program out of sight' }

# ---- I. the in-game part names this helper as the newest one, so results from an older helper get a line
# that a newer one is out.
$before = $failed
$gameCode = Join-Path (Join-Path (Split-Path -Parent $helper) 'FurysQualityOfLifeChecker') 'Checker.lua'
if (Test-Path -LiteralPath $gameCode) {
    $m = [regex]::Match([IO.File]::ReadAllText($gameCode, $CheckerUtf8), 'C\.NEWEST_HELPER\s*=\s*"([^"]*)"')
    if (-not $m.Success) { Fail 'Checker.lua: C.NEWEST_HELPER not found' }
    elseif ($m.Groups[1].Value -ne $CheckerVersion) { Fail ('Checker.lua says the newest helper is {0}, this is {1}' -f $m.Groups[1].Value, $CheckerVersion) }
    if ($failed -eq $before) { Write-Output ('  ok   the in-game part knows helper {0}' -f $CheckerVersion) }
}

Write-Output ''
if ($failed -gt 0) {
    Write-Output ('FAILED: {0} differences' -f $failed)
    exit 1
}
Write-Output 'All tests passed.'
exit 0
