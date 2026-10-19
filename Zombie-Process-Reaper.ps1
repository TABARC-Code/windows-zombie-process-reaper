# TABARC-Code
# Inspect stalled GUI applications; stopping a process requires -Apply.
[CmdletBinding(SupportsShouldProcess=$true)]
param(
  [ValidateRange(1,600)][int]$GraceSeconds = 20,
  [switch]$Apply,
  [string[]]$ExcludeProcess = @('explorer','dwm','powershell','pwsh','taskmgr','sihost')
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-HungGuiProcesses {
  foreach ($proc in Get-Process -ErrorAction SilentlyContinue) {
    try {
      if ($proc.MainWindowHandle -eq 0 -or $proc.Responding) { continue }
      if ($ExcludeProcess -contains $proc.ProcessName) { continue }
      [pscustomobject]@{
        Id = $proc.Id
        Name = $proc.ProcessName
        StartTime = $proc.StartTime
      }
    } catch {
      # Protected or exited processes cannot be inspected reliably.
    }
  }
}

$suspects = @(Get-HungGuiProcesses)
if ($suspects.Count -eq 0) {
  Write-Host 'No non-responding GUI processes found.'
  return
}

Write-Host "Found $($suspects.Count) unresponsive GUI process(es); checking again in $GraceSeconds seconds."
Start-Sleep -Seconds $GraceSeconds

foreach ($suspect in $suspects) {
  $proc = Get-Process -Id $suspect.Id -ErrorAction SilentlyContinue
  if (-not $proc) { continue }
  try {
    if ($proc.ProcessName -ne $suspect.Name -or $proc.StartTime -ne $suspect.StartTime) { continue }
    if ($proc.MainWindowHandle -eq 0 -or $proc.Responding) { continue }
    $description = "$($proc.ProcessName) (PID $($proc.Id))"
    if (-not $Apply) {
      Write-Host "Would stop: $description. Use -Apply to terminate."
      continue
    }
    if ($PSCmdlet.ShouldProcess($description, 'Force-stop non-responding process')) {
      Stop-Process -Id $proc.Id -Force -ErrorAction Stop
      Write-Host "Stopped: $description"
    }
  } catch {
    Write-Warning "Could not inspect or stop PID $($suspect.Id): $($_.Exception.Message)"
  }
}
