# lubeckstack installer (Windows / PowerShell). Usage: .\install.ps1 [-Target <dir>]
param([string]$Target = (Join-Path $HOME '.claude'))
$ErrorActionPreference = 'Stop'
$src = Join-Path $PSScriptRoot 'claude'
New-Item -ItemType Directory -Force -Path $Target, (Join-Path $Target 'agents') | Out-Null

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
function Backup-File($path) {
  if (Test-Path $path) { Copy-Item $path "$path.bak-$stamp" }
}

Backup-File (Join-Path $Target 'CLAUDE.md')
Copy-Item (Join-Path $src 'CLAUDE.md') (Join-Path $Target 'CLAUDE.md') -Force
foreach ($f in Get-ChildItem (Join-Path $src 'agents') -Filter *.md) {
  Backup-File (Join-Path $Target "agents\$($f.Name)")
  Copy-Item $f.FullName (Join-Path $Target "agents\$($f.Name)") -Force
}

# settings.json: merge managed keys over the existing file, keep machine-specific ones (hooks, statusLine, ...)
$dst = Join-Path $Target 'settings.json'
$managed = Get-Content (Join-Path $src 'settings.json') -Raw | ConvertFrom-Json
$current = if (Test-Path $dst) { Backup-File $dst; Get-Content $dst -Raw | ConvertFrom-Json } else { [pscustomobject]@{} }
foreach ($p in $managed.PSObject.Properties) {
  $existing = $current.PSObject.Properties[$p.Name]
  if ($existing -and $p.Value -is [pscustomobject] -and $existing.Value -is [pscustomobject]) {
    foreach ($q in $p.Value.PSObject.Properties) { $existing.Value | Add-Member -NotePropertyName $q.Name -NotePropertyValue $q.Value -Force }
  } else {
    $current | Add-Member -NotePropertyName $p.Name -NotePropertyValue $p.Value -Force
  }
}
$current | ConvertTo-Json -Depth 20 | Set-Content $dst -Encoding utf8
Write-Host "lubeckstack installed into $Target (backups: *.bak-$stamp)"
Write-Host "Next: start Claude Code and run '/advisor opus' once."
