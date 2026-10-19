# Windows Zombie Process Reaper

Check whether GUI applications remain unresponsive after a grace period. The script does not affect background services and never terminates anything unless you explicitly pass `-Apply`.

PowerShell 5.1 or PowerShell 7+ on Windows.


```powershell
.\Zombie-Process-Reaper.ps1
.\Zombie-Process-Reaper.ps1 -GraceSeconds 30
.\Zombie-Process-Reaper.ps1 -GraceSeconds 30 -Apply -WhatIf
.\Zombie-Process-Reaper.ps1 -GraceSeconds 30 -Apply -ExcludeProcess 'Photoshop','Code'
```

With `-Apply`, a GUI process still reported as unresponsive after the grace period is force-stopped. Any unsaved work in that application can be lost. Windows' GUI responsiveness detection is not a proof that a process is permanently hung.

A small set of desktop and administration processes is excluded by default. Additional process names may be excluded using `-ExcludeProcess`. This is a single inspection pass, not an always-on service.

The recheck uses both process ID and start time to reduce the chance of terminating a newly started process that reused an ID. The decision to terminate remains yours.
