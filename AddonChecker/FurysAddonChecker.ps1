<#
Fury's QoL Addon Toolset from the command line.

  FurysAddonChecker.ps1 -Path <addon folder>[,<another>...] [-FixList <file>] [-Json <file>]
                        [-Rules <your rules file>] [-Only <check group>[,<another>...]] [-NoGame] [-Quiet]

-Path     one or more addon folders (the folder that holds the addon's .txt manifest), with commas between
-FixList  writes the fix list (tabs between columns) for an AI assistant or for you
-Json     writes every finding as JSON
-Rules    your own rules file; without it: ADDON_CHECKER_RULES, then my-rules.json in the helper's data folder
-Only     only these check groups, for example -Only "Manifest","Stray files"
-NoGame   does not write the results file for the game
-Quiet    prints only the count line of each addon

Exit code: 0 nothing to fix first, 1 at least one "Must fix", 2 the check could not run.
#>
param(
    [Parameter(Mandatory = $true)][string[]]$Path,
    [string]$FixList,
    [string]$Json,
    [string]$Rules,
    [string[]]$Only,
    [switch]$NoGame,
    [switch]$Quiet
)

$ErrorActionPreference = 'Stop'
# Started with -File, PowerShell hands over "a,b" as one text, so the lists are split at the commas here.
$Path = @($Path | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
if ($Only) { $Only = @($Only | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
try {
    . (Join-Path $PSScriptRoot 'FurysAddonCheckerEngine.ps1')
    $result = Invoke-AddonCheck -Path $Path -Rules $Rules -Only $Only
} catch {
    [Console]::Error.WriteLine("Fury's QoL Addon Toolset could not run: " + $_.Exception.Message)
    exit 2
}

$names = @{ must = 'MUST'; should = 'SHOULD'; tidy = 'TIDY' }
if (-not $Quiet) {
    Write-Output ("Fury's QoL Addon Toolset {0}. {1}" -f $CheckerVersion, (Get-CheckerRulesLine $result))
    foreach ($p in $result.Catalog.Problems) { Write-Output ('Your rules file: ' + $p) }
}
$mustTotal = 0
foreach ($r in $result.Reports) {
    $c = Get-CheckerCounts $r
    $mustTotal += $c['must']
    $title = ($r.Name + ' ' + $r.Version).Trim()
    if (-not $Quiet) { Write-Output '' }
    Write-Output ('{0}: {1} must fix, {2} should fix, {3} tidy ({4} files, {5} lines)' -f $title, $c['must'], $c['should'], $c['tidy'], $r.Files, $r.Lines)
    if ($Quiet) { continue }
    foreach ($f in $r.Findings) {
        $where = $f.File
        if ($f.Line -gt 0) { $where = $f.File + ':' + $f.Line }
        $info = $result.Catalog.Get($f.Rule)
        $found = ''
        if ($info) { $found = [FurysAddonChecker.Output]::Fill($info.Found, $f.Args) }
        $level = $f.Level
        if ($names.ContainsKey($level)) { $level = $names[$level] }
        Write-Output ('  {0,-6}  {1,-28}  {2,-24}  {3}' -f $level, $where, $f.Rule, $found)
    }
    foreach ($n in $r.Notes) { Write-Output ('  Note: ' + $n) }
}

try {
    if ($FixList) {
        Write-CheckerFile $FixList (Get-CheckerFixList $result)
        if (-not $Quiet) { Write-Output ''; Write-Output ('Fix list written to ' + $FixList) }
    }
    if ($Json) {
        Write-CheckerFile $Json (Get-CheckerJson $result)
        if (-not $Quiet) { Write-Output ('Findings written to ' + $Json) }
    }
    if (-not $NoGame) {
        $line = Write-CheckerGameResults -Result $result
        if (-not $Quiet) { Write-Output $line }
    }
} catch {
    [Console]::Error.WriteLine("Fury's QoL Addon Toolset could not write a file: " + $_.Exception.Message)
    exit 2
}

if ($mustTotal -gt 0) { exit 1 }
exit 0
