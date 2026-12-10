<#
.SYNOPSIS
  Link the central mxclaude skills, rules and lint rules into a project.

.EXAMPLE
  .\link.ps1 -Project C:\dev\MyMendixApp          # link into a project
  .\link.ps1 -Project C:\dev\MyMendixApp -Remove  # remove links that point into mxclaude
  .\link.ps1 -Global                              # link skills + rules into ~\.claude
  .\link.ps1 -Global -Remove

  Folder links are junctions (no special rights needed). File links (lint
  rules) are symbolic links, which need Developer Mode or an admin shell;
  without them the script falls back to hard links and warns you.
#>
[CmdletBinding(DefaultParameterSetName = 'Project')]
param(
  [Parameter(ParameterSetName = 'Project', Mandatory = $true, Position = 0)]
  [string]$Project,
  [Parameter(ParameterSetName = 'Global', Mandatory = $true)]
  [switch]$Global,
  [switch]$Remove,
  [switch]$NoExclude
)
$ErrorActionPreference = 'Stop'

$Src = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path.TrimEnd('\')
if ($Global) { $Root = $HOME } else { $Root = (Resolve-Path $Project).Path.TrimEnd('\') }
if ($Root -ieq $Src) { throw 'Refusing to link mxclaude into itself.' }
$ClaudeDir = Join-Path $Root '.claude'

$script:made = @()
$script:hardLinked = $false

function Get-Rel([string]$p) { $p.Substring($Root.Length).TrimStart('\') }

function Test-PointsHere([string]$path, [string]$target) {
  $item = Get-Item -LiteralPath $path -Force -ErrorAction SilentlyContinue
  if (-not $item) { return $false }
  if ($item.LinkType -in @('Junction', 'SymbolicLink')) {
    $t = @($item.Target)[0] -replace '^\\\\\?\\', ''
    return $t.StartsWith($Src, [System.StringComparison]::OrdinalIgnoreCase)
  }
  # A hard-linked (or stale, after git replaced the source) lint rule from
  # mxclaude: a plain file named like one of ours that carries our marker.
  if (-not $item.PSIsContainer -and $target -and (Test-Path -LiteralPath $target -PathType Leaf)) {
    $head = Get-Content -LiteralPath $path -TotalCount 3 -ErrorAction SilentlyContinue
    return [bool]($head -match 'mxclaude')
  }
  return $false
}

function Remove-Link([string]$path) {
  $item = Get-Item -LiteralPath $path -Force
  # .NET deletes only the link itself; never recurse into a junction's target.
  if ($item.PSIsContainer) { [System.IO.Directory]::Delete($path, $false) }
  else { [System.IO.File]::Delete($path) }
}

function Set-Link([string]$target, [string]$path, [bool]$isDir) {
  $rel = Get-Rel $path
  if (Test-PointsHere $path $target) {
    $item = Get-Item -LiteralPath $path -Force
    if ($Remove) { Remove-Link $path; Write-Host "removed  $rel"; return }
    if ($item.LinkType -in @('Junction', 'SymbolicLink')) { $script:made += $rel; return }
    Remove-Link $path   # stale hard link / copy: replace it below
  }
  elseif (Test-Path -LiteralPath $path) {
    if (-not $Remove) { Write-Warning "skipped  $rel (exists and is not a link to mxclaude)" }
    return
  }
  if ($Remove) { return }

  $parent = Split-Path $path -Parent
  if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }

  if ($isDir) {
    New-Item -ItemType Junction -Path $path -Target $target | Out-Null
  }
  else {
    try { New-Item -ItemType SymbolicLink -Path $path -Target $target -ErrorAction Stop | Out-Null }
    catch {
      New-Item -ItemType HardLink -Path $path -Target $target | Out-Null
      $script:hardLinked = $true
    }
  }
  Write-Host "linked   $rel"
  $script:made += $rel
}

Set-Link (Join-Path $Src 'rules') (Join-Path $ClaudeDir 'rules\mxclaude') $true

Get-ChildItem -LiteralPath (Join-Path $Src 'skills') -Directory | Where-Object {
  Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md')
} | ForEach-Object {
  Set-Link $_.FullName (Join-Path $ClaudeDir "skills\$($_.Name)") $true
}

if (-not $Global) {
  Get-ChildItem -LiteralPath (Join-Path $Src 'lint-rules') -Filter '*.star' -File | ForEach-Object {
    Set-Link $_.FullName (Join-Path $ClaudeDir "lint-rules\$($_.Name)") $false
  }
}

# Keep the links out of the project's git status (local only, never committed).
$gitDir = Join-Path $Root '.git'
if (-not $Global -and -not $Remove -and -not $NoExclude -and (Test-Path -LiteralPath $gitDir -PathType Container)) {
  $exclude = Join-Path $gitDir 'info\exclude'
  if (-not (Test-Path -LiteralPath $exclude)) { New-Item -ItemType File -Path $exclude -Force | Out-Null }
  $existing = @(Get-Content -LiteralPath $exclude)
  foreach ($rel in $script:made) {
    $line = '/' + ($rel -replace '\\', '/')
    if ($existing -notcontains $line) { Add-Content -LiteralPath $exclude -Value $line }
  }
}

if ($script:hardLinked) {
  Write-Warning ('Lint rules were hard-linked because symbolic links are not allowed. ' +
    'Turn on Developer Mode (Settings > System > For developers), or re-run this script after every git pull in mxclaude.')
}
if ($Remove) { Write-Host 'done' } else { Write-Host "done: $($script:made.Count) link(s) in place" }
