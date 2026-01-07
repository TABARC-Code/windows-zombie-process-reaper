# windows-zombie-process-reaper
windows-zombie-process-reaper

# windows-zombie-process-reaper

A blunt PowerShell utility that identifies non-responding GUI processes and terminates them after a grace period.

Author: TABARC-Code  
Plugin URI: https://github.com/TABARC-Code/

## What this is

This script looks for **GUI processes that have stopped responding**, waits a configurable amount of time, and then kills them if they are still frozen.

It exists to deal with the classic Windows state where:
- the window is visible
- the process is technically alive
- nothing responds
- closing it normally does nothing

These are “zombie” processes in the practical sense, not the kernel sense.

## What it does

- enumerates running processes
- filters to those with a visible window (`MainWindowHandle`)
- checks `.Responding`
- logs non-responding processes
- waits a grace period
- rechecks and terminates if still unresponsive

Optionally runs in **WhatIf** mode.

## Script

`Zombie-Process-Reaper.ps1`

## Usage

Basic run:

```powershell
.\Zombie-Process-Reaper.ps1


Custom grace period (seconds):

.\Zombie-Process-Reaper.ps1 -GraceSeconds 20


Dry run only:

.\Zombie-Process-Reaper.ps1 -WhatIf

Parameters

-GraceSeconds (default 10)
How long to wait after detecting a non-responding process before taking action.

-WhatIf
Logs what would be terminated without actually killing anything.

Output

Example log messages:

WARN  Non-responding: chrome PID=14288
WARN  Stopped 14288


With -WhatIf:

WARN  Non-responding: chrome PID=14288
WARN  WhatIf: would stop 14288

How it works

The script relies on:

Get-Process

the .Responding property

Stop-Process -Force for termination

Only processes with a main window are considered.
Background services are ignored.

### Safety notes

This script will kill processes.

Do not run it:

on servers without understanding what has a GUI

on systems where unsaved work matters

as a scheduled task without testing

Always try -WhatIf first.

### Limitations

Some hung processes briefly report as responding

Some apps recover on their own just after the grace period

There is no whitelist or blacklist

This is intentional. The script stays simple and predictable.

### Typical uses

cleaning up frozen desktop sessions

kiosk or lab machines

long-running workstations that accumulate junk state
