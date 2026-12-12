<# : CyberPatriot Windows hardening script (batch launcher - PowerShell skips this block)
@echo off
rem --- paste repair: if this copy has curly quotes, odd spaces or wrong line endings, run a fixed copy ---
@echo off
set CP_SELF=%~f0
powershell.exe -NoProfile -ExecutionPolicy Bypass -EncodedCommand aQBmACAAKAAkAGUAbgB2ADoAQwBQAF8ARgBJAFgARQBEACkAIAB7ACAAZQB4AGkAdAAgADAAIAB9AAoAJABmACAAPQAgACQAZQBuAHYAOgBDAFAAXwBTAEUATABGAAoAdAByAHkAIAB7ACAAJABiACAAPQAgAFsASQBPAC4ARgBpAGwAZQBdADoAOgBSAGUAYQBkAEEAbABsAEIAeQB0AGUAcwAoACQAZgApACAAfQAgAGMAYQB0AGMAaAAgAHsAIABlAHgAaQB0ACAAMAAgAH0ACgAkAHQAIAA9ACAAWwBUAGUAeAB0AC4ARQBuAGMAbwBkAGkAbgBnAF0AOgA6AFUAVABGADgALgBHAGUAdABTAHQAcgBpAG4AZwAoACQAYgApAAoAJABwAGEAaQByAHMAIAA9ACAAQAAoAEAAKAAwAHgAMgAwADEAQwAsACcAIgAnACkALABAACgAMAB4ADIAMAAxAEQALAAnACIAJwApACwAQAAoADAAeAAyADAAMQBFACwAJwAiACcAKQAsAEAAKAAwAHgAMgAwADEARgAsACcAIgAnACkALABAACgAMAB4ADIAMAAzADMALAAnACIAJwApACwAQAAoADAAeAAwADAAQQBCACwAJwAiACcAKQAsAEAAKAAwAHgAMAAwAEIAQgAsACcAIgAnACkALABAACgAMAB4ADIAMAAxADgALAAiACcAIgApACwAQAAoADAAeAAyADAAMQA5ACwAIgAnACIAKQAsAEAAKAAwAHgAMgAwADEAQQAsACIAJwAiACkALABAACgAMAB4ADIAMAAxAEIALAAiACcAIgApACwAQAAoADAAeAAyADAAMwAyACwAIgAnACIAKQAsAEAAKAAwAHgAMgAwADEAMAAsACcALQAnACkALABAACgAMAB4ADIAMAAxADEALAAnAC0AJwApACwAQAAoADAAeAAyADAAMQAyACwAJwAtACcAKQAsAEAAKAAwAHgAMgAwADEAMwAsACcALQAnACkALABAACgAMAB4ADIAMAAxADQALAAnAC0AJwApACwAQAAoADAAeAAyADAAMQA1ACwAJwAtACcAKQAsAEAAKAAwAHgAMgAyADEAMgAsACcALQAnACkALABAACgAMAB4ADAAMABBADAALAAnACAAJwApACwAQAAoADAAeAAyADAAMAAyACwAJwAgACcAKQAsAEAAKAAwAHgAMgAwADAAMwAsACcAIAAnACkALABAACgAMAB4ADIAMAAwADkALAAnACAAJwApACwAQAAoADAAeAAyADAAMgBGACwAJwAgACcAKQAsAEAAKAAwAHgAMgAwADIANgAsACcALgAuAC4AJwApACwAQAAoADAAeABGAEUARgBGACwAJwAnACkALABAACgAMAB4ADIAMAAwAEIALAAnACcAKQAsAEAAKAAwAHgAMgAwADAAQwAsACcAJwApACwAQAAoADAAeAAyADAAMABEACwAJwAnACkALABAACgAMAB4ADIAMAA2ADAALAAnACcAKQAsAEAAKAAwAHgAMAAwAEEARAAsACcAJwApACkACgBmAG8AcgBlAGEAYwBoACAAKAAkAHAAIABpAG4AIAAkAHAAYQBpAHIAcwApACAAewAgACQAdAAgAD0AIAAkAHQALgBSAGUAcABsAGEAYwBlACgAWwBzAHQAcgBpAG4AZwBdAFsAYwBoAGEAcgBdACQAcABbADAAXQAsACAAJABwAFsAMQBdACkAIAB9AAoAJAB0ACAAPQAgACQAdAAuAFQAcgBpAG0AUwB0AGEAcgB0ACgAKQAgAC0AcgBlAHAAbABhAGMAZQAgACIAYAByACoAYABuACIALAAgACIAYAByAGAAbgAiAAoAJABuACAAPQAgAFsAVABlAHgAdAAuAEUAbgBjAG8AZABpAG4AZwBdADoAOgBBAFMAQwBJAEkALgBHAGUAdABCAHkAdABlAHMAKAAkAHQAKQAKAGkAZgAgACgAWwBDAG8AbgB2AGUAcgB0AF0AOgA6AFQAbwBCAGEAcwBlADYANABTAHQAcgBpAG4AZwAoACQAbgApACAALQBlAHEAIABbAEMAbwBuAHYAZQByAHQAXQA6ADoAVABvAEIAYQBzAGUANgA0AFMAdAByAGkAbgBnACgAJABiACkAKQAgAHsAIABlAHgAaQB0ACAAMAAgAH0ACgAkAG8AIAA9ACAASgBvAGkAbgAtAFAAYQB0AGgAIAAkAGUAbgB2ADoAVABFAE0AUAAgACgAJwBjAHAAZgBpAHgAZQBkAF8AJwAgACsAIABbAEkATwAuAFAAYQB0AGgAXQA6ADoARwBlAHQARgBpAGwAZQBOAGEAbQBlACgAJABmACkAKQAKAHQAcgB5ACAAewAgAFsASQBPAC4ARgBpAGwAZQBdADoAOgBXAHIAaQB0AGUAQQBsAGwAQgB5AHQAZQBzACgAJABvACwAIAAkAG4AKQAgAH0AIABjAGEAdABjAGgAIAB7ACAAVwByAGkAdABlAC0ASABvAHMAdAAgACIAQwBvAHUAbABkACAAbgBvAHQAIAB3AHIAaQB0AGUAIAAkAG8AIAA6ACAAJAAoACQAXwAuAEUAeABjAGUAcAB0AGkAbwBuAC4ATQBlAHMAcwBhAGcAZQApACIAIAAtAEYAbwByAGUAZwByAG8AdQBuAGQAQwBvAGwAbwByACAAUgBlAGQAOwAgAGUAeABpAHQAIAAwACAAfQAKAFcAcgBpAHQAZQAtAEgAbwBzAHQAIAAnAE4AbwB0AGUAOgAgAHQAaABpAHMAIABwAGEAcwB0AGUAZAAgAGMAbwBwAHkAIABoAGEAZAAgAGMAaABhAHIAYQBjAHQAZQByAHMAIABvAHIAIABsAGkAbgBlACAAZQBuAGQAaQBuAGcAcwAgAHQAaABhAHQAIABiAHIAZQBhAGsAIABiAGEAdABjAGgAIABmAGkAbABlAHMALgAnACAALQBGAG8AcgBlAGcAcgBvAHUAbgBkAEMAbwBsAG8AcgAgAFkAZQBsAGwAbwB3AAoAVwByAGkAdABlAC0ASABvAHMAdAAgACIAUgB1AG4AbgBpAG4AZwAgAGEAIAByAGUAcABhAGkAcgBlAGQAIABjAG8AcAB5ADoAIAAkAG8AIgAgAC0ARgBvAHIAZQBnAHIAbwB1AG4AZABDAG8AbABvAHIAIABZAGUAbABsAG8AdwAKACQAZQBuAHYAOgBDAFAAXwBGAEkAWABFAEQAIAA9ACAAJwAxACcACgBTAHQAYQByAHQALQBQAHIAbwBjAGUAcwBzACAALQBGAGkAbABlAFAAYQB0AGgAIAAkAGUAbgB2ADoAQwBvAG0AUwBwAGUAYwAgAC0AQQByAGcAdQBtAGUAbgB0AEwAaQBzAHQAIAAoACcALwBjACAAIgAnACAAKwAgACQAbwAgACsAIAAnACIAJwApACAALQBOAG8ATgBlAHcAVwBpAG4AZABvAHcAIAAtAFcAYQBpAHQACgBlAHgAaQB0ACAANwA3AAoA
if %errorlevel%==77 exit /b
setlocal
title CyberPatriot Windows hardening script
rem ===========================================================================
rem  This one file is BOTH a batch file and a PowerShell script.
rem  The batch lines here get administrator rights, then run the PowerShell
rem  part further down with -NoProfile and -ExecutionPolicy Bypass.
rem  Run it: right-click the file and choose "Run as administrator"
rem  (double-clicking also works - say Yes to the UAC prompt).
rem ===========================================================================
set "CP_SELF=%~f0"
fltmc >nul 2>&1
if errorlevel 1 (
  echo Asking for administrator rights...
  powershell.exe -NoProfile -Command "Start-Process -FilePath $env:CP_SELF -Verb RunAs"
  exit /b
)
set "CP_LAUNCHER=%~f0"
set "CP_PS1=%TEMP%\cyberpatriot_windows_%RANDOM%%RANDOM%.ps1"
copy /y "%~f0" "%CP_PS1%" >nul
if errorlevel 1 (
  echo Could not write a temporary copy to %TEMP%.
  pause
  exit /b 1
)
set "PSEXE=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if exist "%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe" set "PSEXE=%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe"
"%PSEXE%" -NoProfile -ExecutionPolicy Bypass -File "%CP_PS1%"
set "RC=%ERRORLEVEL%"
del /f /q "%CP_PS1%" >nul 2>&1
echo.
pause
exit /b %RC%
#>
<#
==============================================================================
  CyberPatriot Windows Hardening Script
  Windows 10 / 11 and Windows Server 2016 / 2019 / 2022 (Domain Controllers too)

  HOW TO RUN
    Right-click cyberpatriot_windows.bat > Run as administrator.
    (If Windows says it's from the internet: right-click > Properties > Unblock.)
    The window stays open at the end so you can read the summary.

  BEFORE YOU RUN IT
    1. Answer the FORENSICS QUESTIONS first. This script deletes users, uninstalls
       software and quarantines media files those questions often ask about.
    2. Read the README. Have ready: authorized admins, authorized standard users,
       and every service the README calls "critical"/"required".
    3. Know your own password: afterwards, 5 wrong tries lock an account for 30 min.

  SAFETY DESIGN
   * Nothing destructive happens without showing you what and asking first.
   * Before any change: a System Restore point (desktop Windows), plus backups of
     the security policy, audit policy, firewall, services, IIS config and every
     registry area it edits -> C:\CP-Backups\<time>  (RESTORE.txt explains how).
   * Files are QUARANTINED (moved to C:\CP-Quarantine), never deleted.
   * Services the README needs are hardened, never removed. IIS / Apache / PHP /
     MySQL / SSH changes are tested and rolled back if the service stops working.
   * Your own account is never deleted, demoted or disabled.
   * Anything that looks like the CyberPatriot scoring engine / VM tools is skipped.
   * No automatic reboot.
==============================================================================
#>

$ErrorActionPreference = 'Continue'
$ProgressPreference    = 'SilentlyContinue'

# 32-bit PowerShell sees a redirected registry and System32 - always run 64-bit
if ([Environment]::Is64BitOperatingSystem -and -not [Environment]::Is64BitProcess) {
  $ps64 = Join-Path $env:WINDIR 'sysnative\WindowsPowerShell\v1.0\powershell.exe'
  Write-Host 'Restarting in 64-bit PowerShell...'
  & $ps64 -NoProfile -ExecutionPolicy Bypass -File $PSCommandPath
  exit $LASTEXITCODE
}
$principal = New-Object Security.Principal.WindowsPrincipal ([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
  Write-Host 'Run this from an ADMINISTRATOR PowerShell (right-click PowerShell > Run as administrator).' -ForegroundColor Red
  exit 1
}
if ($PSVersionTable.PSVersion.Major -lt 5) { Write-Host 'PowerShell 5.1 or newer is required.' -ForegroundColor Red; exit 1 }
$SELF = $PSCommandPath
if (-not $SELF) { Write-Host 'Run cyberpatriot_windows.bat (right-click > Run as administrator).' -ForegroundColor Red; exit 1 }
# The .bat you launched (it copies itself to a temp .ps1) - never quarantine either copy
$SELF_ALL = @($SELF, $env:CP_LAUNCHER) | Where-Object { $_ }

#------------------------------- OS / role ------------------------------------
$OS = Get-CimInstance Win32_OperatingSystem
$CS = Get-CimInstance Win32_ComputerSystem
$IsDC        = ($OS.ProductType -eq 2)
$IsServer    = ($OS.ProductType -ne 1)
$InDomain    = [bool]$CS.PartOfDomain
$OS_NAME     = "$($OS.Caption) (build $($OS.BuildNumber))"
$RDP_SESSION = ($env:SESSIONNAME -like 'RDP-*')
$SERVER_CORE = -not (Test-Path (Join-Path $env:WINDIR 'explorer.exe'))
if ($IsDC) {
  try { Import-Module ActiveDirectory -ErrorAction Stop }
  catch { Write-Host 'This is a Domain Controller but the ActiveDirectory module is missing (Install-WindowsFeature RSAT-AD-PowerShell).' -ForegroundColor Red; exit 1 }
  $DOMAIN = Get-ADDomain
  $DOMSID = $DOMAIN.DomainSID.Value
}

#---------------------------- basic user helpers ------------------------------
function Get-Rid { param($Sid) return [int](("$Sid" -split '-')[-1]) }
function Test-UserExists { param([string]$u)
  if (-not $u) { return $false }
  if ($IsDC) { return [bool](Get-ADUser -Filter "SamAccountName -eq '$u'" -ErrorAction SilentlyContinue) }
  return [bool](Get-LocalUser -Name $u -ErrorAction SilentlyContinue)
}

$guess = $env:USERNAME
Write-Host '[?] ' -ForegroundColor Yellow -NoNewline
$MAIN_USER = "$(Read-Host "Enter YOUR username (the account you log in with) [$guess]")".Trim()
if (-not $MAIN_USER) { $MAIN_USER = $guess }
if (-not (Test-UserExists $MAIN_USER)) { Write-Host "User '$MAIN_USER' does not exist on this machine/domain." -ForegroundColor Red; exit 1 }

#--------------------------------- paths --------------------------------------
if ($env:USERNAME -eq $MAIN_USER) { $DESKTOP = [Environment]::GetFolderPath('Desktop') }
else { $DESKTOP = Join-Path $env:SystemDrive "Users\$MAIN_USER\Desktop" }
if (-not $DESKTOP -or -not (Test-Path -LiteralPath $DESKTOP)) { $DESKTOP = Join-Path $env:PUBLIC 'Desktop' }

$STAMP    = Get-Date -Format 'yyyyMMdd-HHmmss'
$OUT      = Join-Path $DESKTOP 'CP-Script'
$LOGDIR   = Join-Path $OUT 'logs'
$LOG      = Join-Path $OUT 'script.log'
$REPORT   = Join-Path $OUT 'REVIEW-ME.txt'
$FOR      = Join-Path $OUT 'FORENSICS.txt'
$BACKROOT = Join-Path $env:SystemDrive 'CP-Backups'
$BACKUP   = Join-Path $BACKROOT $STAMP
$QUAR     = Join-Path $env:SystemDrive 'CP-Quarantine'
foreach ($d in @($LOGDIR, "$BACKUP\files", "$BACKUP\reg", "$QUAR\files", "$QUAR\tasks")) { New-Item -ItemType Directory -Path $d -Force | Out-Null }
foreach ($d in @($BACKROOT, $QUAR)) { & icacls.exe $d /inheritance:r /grant:r '*S-1-5-32-544:(OI)(CI)F' '*S-1-5-18:(OI)(CI)F' 2>&1 | Out-Null }
$START = Get-Date
Set-Content -LiteralPath $REPORT -Encoding UTF8 -Value @(
  "CyberPatriot script review list (Windows) - $(Get-Date)"
  'Items marked [!] need YOUR attention. Everything else is info for forensics/manual checks.'
  "Backups: $BACKUP     Quarantined files: $QUAR"
  ''
)

# processes this script must never kill (itself and its parents, e.g. the terminal)
$SAFE_PID = @{}
$ppidOf = @{}
Get-CimInstance Win32_Process | ForEach-Object { $ppidOf[[int]$_.ProcessId] = [int]$_.ParentProcessId }
$p = $PID
while ($p -and $p -gt 4 -and -not $SAFE_PID.ContainsKey($p)) { $SAFE_PID[$p] = 1; $p = $ppidOf[$p] }

#--------------------------------- logging ------------------------------------
function TS { $t = [int]((Get-Date) - $START).TotalSeconds; '{0:00}:{1:00}' -f [math]::Floor($t / 60), ($t % 60) }
function Write-LogLine { param([string]$s) try { Add-Content -LiteralPath $LOG -Value $s -Encoding UTF8 -ErrorAction Stop } catch {} }
function Log     { param([string]$m) Write-LogLine "[$(TS)] $m"; Write-Host "[+] $m" -ForegroundColor Green }
function Info    { param([string]$m) Write-LogLine "[$(TS)]     $m"; Write-Host "    $m" }
function Warn    { param([string]$m) Write-LogLine "[$(TS)] WARNING: $m"; Write-Host "[!] $m" -ForegroundColor Yellow; Add-Content -LiteralPath $REPORT -Value "[!] $m" -Encoding UTF8 }
function Review  { param([string]$m) Add-Content -LiteralPath $REPORT -Value $m -Encoding UTF8 }
function Review-Block { param([string]$Title, [object[]]$Lines)
  $o = @("--- $Title ---")
  if ($Lines -and $Lines.Count) { $o += @($Lines | ForEach-Object { "   $_" }) } else { $o += '   (none)' }
  $o += ''
  Add-Content -LiteralPath $REPORT -Value $o -Encoding UTF8
}
function Section { param([string]$m) Write-Host ''; Write-Host "==== $m ====" -ForegroundColor Cyan; Write-LogLine ''; Write-LogLine "==== $m ====" }
function Run { param([string]$Exe, [string[]]$ArgList)
  $o = & $Exe @ArgList 2>&1
  foreach ($l in $o) { Write-LogLine "    $l" }
  return $LASTEXITCODE
}

#-------------------------------- prompting -----------------------------------
function Ask-YN { param([string]$q)
  while ($true) {
    Write-Host '[?] ' -ForegroundColor Yellow -NoNewline
    $a = Read-Host "$q [y/n]"
    if ($null -eq $a) { return $false }
    switch -Regex ($a.Trim().ToLower()) { '^(y|yes)$' { return $true } '^(n|no)$' { return $false } }
    Write-Host '    Please type y or n.'
  }
}
function Ask { param([string]$q) Write-Host '[?] ' -ForegroundColor Yellow -NoNewline; $a = Read-Host $q; if ($null -eq $a) { return '' }; return $a.Trim() }
function Ask-AEN { param([string]$q)
  while ($true) {
    Write-Host '[?] ' -ForegroundColor Yellow -NoNewline
    $a = "$(Read-Host "$q [a]ll / [e]ach (ask per item) / [n]one")".Trim().ToLower()
    if ($a -in 'a', 'e', 'n') { return $a }
  }
}
function Split-Names { param([string]$s) return @($s -split '[,;\s]+' | Where-Object { $_ }) }
function SecureToPlain { param([Security.SecureString]$s)
  if (-not $s) { return '' }
  $b = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($s)
  try { return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($b) } finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($b) }
}

#------------------------------- utilities ------------------------------------
# Anything that looks like the CyberPatriot scoring engine / VM tools / README is never touched.
$CP_PROTECT_RE = '(?i)cyberpatriot|ccsclient|\bccs\b|css|scor(e|ing)|aeacus|readme|forensic|vmware|vbox|virtualbox|vmtools|qemu|spice|parallels|cp-backups|cp-quarantine|cp-script'
function Is-Protected { param([string]$s) if (-not $s) { return $false }; return ($s -match $CP_PROTECT_RE) }

function Get-Lev { param([string]$a, [string]$b)
  $la = $a.Length; $lb = $b.Length
  $d = New-Object 'int[,]' ($la + 1), ($lb + 1)
  for ($i = 0; $i -le $la; $i++) { $d[$i, 0] = $i }
  for ($j = 0; $j -le $lb; $j++) { $d[0, $j] = $j }
  for ($i = 1; $i -le $la; $i++) {
    for ($j = 1; $j -le $lb; $j++) {
      $c = 1; if ($a[$i - 1] -eq $b[$j - 1]) { $c = 0 }
      $d[$i, $j] = [math]::Min([math]::Min($d[($i - 1), $j] + 1, $d[$i, ($j - 1)] + 1), $d[($i - 1), ($j - 1)] + $c)
    }
  }
  return $d[$la, $lb]
}
function Test-UnderAny { param([string]$p, [string[]]$Prefixes)
  foreach ($x in $Prefixes) { if ($x -and $p.StartsWith($x, [StringComparison]::OrdinalIgnoreCase)) { return $true } }
  return $false
}

#------------------------------ registry helpers ------------------------------
function Get-RegValue { param([string]$Path, [string]$Name)
  try { return (Get-ItemProperty -LiteralPath $Path -Name $Name -ErrorAction Stop).$Name } catch { return $null }
}
$script:REG_CHANGES = 0
function Set-Reg { param([string]$Path, $Name, $Value, [string]$Type = 'DWord')
  $old = Get-RegValue $Path $Name
  if ($null -ne $old -and "$old" -eq "$Value") { return }
  try {
    if (-not (Test-Path -LiteralPath $Path)) { New-Item -Path $Path -Force -ErrorAction Stop | Out-Null }
    New-ItemProperty -LiteralPath $Path -Name $Name -Value $Value -PropertyType $Type -Force -ErrorAction Stop | Out-Null
    $script:REG_CHANGES++
    $was = '<not set>'; if ($null -ne $old) { $was = "$old" }
    Write-LogLine "    reg: $Path\$Name = $Value (was: $was)"
  } catch { Write-LogLine "    reg FAILED: $Path\$Name -> $($_.Exception.Message)" }
}
function Remove-RegValue { param([string]$Path, [string]$Name)
  if ($null -ne (Get-RegValue $Path $Name)) {
    Remove-ItemProperty -LiteralPath $Path -Name $Name -Force -ErrorAction SilentlyContinue
    Write-LogLine "    reg: removed $Path\$Name"; return $true
  }
  return $false
}
# .NET writer: works for HKEY_USERS hives we mount, and for empty multi-strings
function Set-RegNet { param([string]$Key, [string]$Name, $Value, [string]$Kind = 'DWord')
  try { [Microsoft.Win32.Registry]::SetValue($Key, $Name, $Value, [Microsoft.Win32.RegistryValueKind]$Kind); return $true } catch { return $false }
}
function ConvertTo-RegExe { param([string]$PsPath)   # 'HKLM:\X' / 'Registry::HKEY_USERS\X' -> 'HKLM\X' / 'HKU\X'
  $p = $PsPath -replace '^Microsoft\.PowerShell\.Core\\Registry::', '' -replace '^Registry::', ''
  $p = $p -replace '^HKEY_LOCAL_MACHINE', 'HKLM' -replace '^HKEY_USERS', 'HKU' -replace '^HKEY_CURRENT_USER', 'HKCU'
  return ($p -replace '^(HKLM|HKCU|HKU):', '$1')
}
$script:REG_BACKED = @{}
function Backup-Reg { param([string]$Key)   # Key like 'HKLM\SOFTWARE\...'
  if ($script:REG_BACKED.ContainsKey($Key)) { return }
  $script:REG_BACKED[$Key] = 1
  $f = Join-Path "$BACKUP\reg" (($Key -replace '[\\/:*?"<>| ]', '_') + '.reg')
  & reg.exe export $Key $f /y 2>&1 | Out-Null
}

#-------------------------------- file helpers --------------------------------
function Get-RelPath { param([string]$Path) return (($Path -replace '^\\\\', 'UNC\') -replace ':', '') }
function Backup-File { param([string]$Path)
  if (-not $Path -or -not (Test-Path -LiteralPath $Path)) { return }
  $dest = Join-Path "$BACKUP\files" (Get-RelPath $Path)
  if (Test-Path -LiteralPath $dest) { return }   # first call wins: always the PRE-script original
  New-Item -ItemType Directory -Path (Split-Path $dest) -Force | Out-Null
  Copy-Item -LiteralPath $Path -Destination $dest -Recurse -Force -ErrorAction SilentlyContinue
}
function Restore-File { param([string]$Path)
  $src = Join-Path "$BACKUP\files" (Get-RelPath $Path)
  if (Test-Path -LiteralPath $src) { Copy-Item -LiteralPath $src -Destination $Path -Force -ErrorAction SilentlyContinue }
}
function Write-TextNoBom { param([string]$Path, [string[]]$Lines)
  [IO.File]::WriteAllLines($Path, [string[]]$Lines, (New-Object Text.UTF8Encoding($false)))
}

# Signature checks are slow, so cache them
$SIGCACHE = @{}
function Get-SigStatus { param([string]$Path)
  if (-not $SIGCACHE.ContainsKey($Path)) {
    try {
      $s = Get-AuthenticodeSignature -LiteralPath $Path -ErrorAction Stop
      $signer = ''; if ($s.SignerCertificate) { $signer = $s.SignerCertificate.Subject }
      $SIGCACHE[$Path] = @{ Status = "$($s.Status)"; Signer = $signer }
    } catch { $SIGCACHE[$Path] = @{ Status = 'Error'; Signer = '' } }
  }
  return $SIGCACHE[$Path]
}

# "Quarantine" = move (not delete) into C:\CP-Quarantine\files\<original path>.
function Quarantine-Item { param([string]$Path)
  if (-not $Path -or -not (Test-Path -LiteralPath $Path)) { return $false }
  if (Is-Protected $Path) { Info "Not touching $Path (looks like the scoring engine / VM tools)"; return $false }
  if ($SELF_ALL -contains $Path) { return $false }
  $dest = Join-Path "$QUAR\files" (Get-RelPath $Path)
  New-Item -ItemType Directory -Path (Split-Path $dest) -Force | Out-Null
  if (Test-Path -LiteralPath $dest) { $dest = "$dest.$STAMP" }
  try { Move-Item -LiteralPath $Path -Destination $dest -Force -ErrorAction Stop; return $true }
  catch {
    & takeown.exe /f $Path 2>&1 | Out-Null
    & icacls.exe $Path /grant '*S-1-5-32-544:F' 2>&1 | Out-Null
    try { Move-Item -LiteralPath $Path -Destination $dest -Force -ErrorAction Stop; return $true }
    catch { Warn "Could not quarantine $Path ($($_.Exception.Message))"; return $false }
  }
}
# Kill processes whose program IS this file, or that were started with it as an argument
function Stop-ProcessesUsing { param([string]$Path)
  $n = 0
  foreach ($pr in @(Get-CimInstance Win32_Process -ErrorAction SilentlyContinue)) {
    $id = [int]$pr.ProcessId
    if ($id -eq $PID -or $SAFE_PID.ContainsKey($id) -or $id -le 4) { continue }
    $hit = ($pr.ExecutablePath -and $pr.ExecutablePath -eq $Path) -or
           ($pr.CommandLine -and $pr.CommandLine.IndexOf($Path, [StringComparison]::OrdinalIgnoreCase) -ge 0)
    if ($hit) { try { Stop-Process -Id $id -Force -ErrorAction Stop; $n++ } catch {} }
  }
  if ($n) { Info "Stopped $n running process(es) using $Path" }
}
function Show-Peek { param([string]$Path)   # show what's inside an archive / what a program is
  try {
    $ext = [IO.Path]::GetExtension($Path).ToLower()
    if ($ext -eq '.zip') {
      Add-Type -AssemblyName System.IO.Compression.FileSystem -ErrorAction SilentlyContinue
      $z = [IO.Compression.ZipFile]::OpenRead($Path)
      $z.Entries | Select-Object -First 5 | ForEach-Object { Write-Host "        $($_.FullName)" }
      $z.Dispose()
    } elseif ($ext -in '.exe', '.dll', '.msi', '.scr', '.sys') {
      $vi = (Get-Item -LiteralPath $Path -Force).VersionInfo; $s = Get-SigStatus $Path
      Write-Host "        $($vi.FileDescription) / $($vi.ProductName) | signature: $($s.Status) $($s.Signer)"
    }
  } catch {}
}
# Quarantine-Files "description" FILES -- lists them, then asks: all / each / none
function Quarantine-Files { param([string]$Desc, [string[]]$Files)
  $Files = @($Files | Where-Object { $_ -and -not (Is-Protected $_) -and $SELF_ALL -notcontains $_ } | Sort-Object -Unique)
  if ($Files.Count -eq 0) { Info "No $Desc found."; return }
  Write-Host "Found $($Files.Count) ${Desc}:" -ForegroundColor White
  $Files | Select-Object -First 40 | ForEach-Object { Write-Host "   $_" }
  if ($Files.Count -gt 40) { Write-Host "   ... and $($Files.Count - 40) more (full list in REVIEW-ME.txt)" }
  Review-Block $Desc $Files
  $ans = Ask-AEN 'Quarantine them?'
  if ($ans -eq 'n') { Info 'Left in place - listed in REVIEW-ME.txt'; return }
  $n = 0
  foreach ($f in $Files) {
    if (-not (Test-Path -LiteralPath $f)) { continue }
    if ($ans -eq 'e') {
      $size = '?'
      try { $it = Get-Item -LiteralPath $f -Force; if (-not $it.PSIsContainer) { $size = '{0:N0} KB' -f ($it.Length / 1KB) } else { $size = 'folder' } } catch {}
      Write-Host "   $f  ($size)"; Show-Peek $f
      if (-not (Ask-YN '   Quarantine it?')) { continue }
    }
    Stop-ProcessesUsing $f
    if (Quarantine-Item $f) { $n++ }
  }
  Log "Quarantined $n $Desc (originals kept under $QUAR\files)"
}

#------------------------- file enumeration (fast, safe) ----------------------
# Own walker: skips junctions/symlinks (no loops), survives access-denied folders.
function Get-FilesSafe { param([string[]]$Roots, [string[]]$SkipNames = @(), [string[]]$SkipPaths = @(), [int]$MaxDepth = 25)
  $stack = New-Object System.Collections.Stack
  foreach ($r in $Roots) {
    if ($r -and (Test-Path -LiteralPath $r -PathType Container)) { $stack.Push(@((Get-Item -LiteralPath $r -Force), 0)) }
  }
  while ($stack.Count) {
    $item = $stack.Pop(); $dir = $item[0]; $depth = $item[1]
    try { $entries = $dir.GetFileSystemInfos() } catch { continue }
    foreach ($e in $entries) {
      if ($e -is [IO.DirectoryInfo]) {
        if ($e.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
        if ($SkipNames -contains $e.Name) { continue }
        if (Test-UnderAny $e.FullName $SkipPaths) { continue }
        if ($depth -lt $MaxDepth) { $stack.Push(@($e, ($depth + 1))) }
      } else { $e }
    }
  }
}
# Standard top-level folders of C:\ (anything else at the root was added by someone)
$ROOT_STD = @('Windows', 'Program Files', 'Program Files (x86)', 'ProgramData', 'Users', '$Recycle.Bin', '$WinREAgent',
  '$SysReset', '$Windows.~BT', '$Windows.~WS', 'System Volume Information', 'Recovery', 'Boot', 'Documents and Settings',
  'Config.Msi', 'MSOCache', 'OneDriveTemp', 'inetpub', 'CP-Backups', 'CP-Quarantine', 'AMD', 'NVIDIA', 'ESD', 'swsetup', 'Drivers', 'Windows10Upgrade')
function Get-ExtraRootDirs {
  Get-ChildItem -LiteralPath "$env:SystemDrive\" -Directory -Force -ErrorAction SilentlyContinue |
    Where-Object { $ROOT_STD -notcontains $_.Name -and -not (Is-Protected $_.FullName) -and -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) } |
    ForEach-Object { $_.FullName }
}
function Get-ProfileDirs {
  Get-ChildItem -LiteralPath "$env:SystemDrive\Users" -Directory -Force -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -notin @('All Users', 'Default User') -and -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) } |
    ForEach-Object { $_.FullName }
}
$USER_SKIP_NAMES = @('AppData', 'Application Data', 'Local Settings', 'NetHood', 'PrintHood', 'Recent', 'SendTo', 'Start Menu',
                     'Templates', 'Cookies', 'My Documents', 'My Music', 'My Pictures', 'My Videos', 'node_modules', '.git')
$script:UF_CACHE = $null
# User data: every profile except AppData, plus non-standard folders at the root of C:\
function Get-UserDataFiles { param([switch]$Refresh)
  if ($null -eq $script:UF_CACHE -or $Refresh) {
    $roots = @(Get-ProfileDirs) + @(Get-ExtraRootDirs)
    $script:UF_CACHE = @(Get-FilesSafe -Roots $roots -SkipNames $USER_SKIP_NAMES -SkipPaths @($OUT, $BACKROOT, $QUAR))
  }
  return $script:UF_CACHE
}

#------------------------ suspicious command analysis -------------------------
# Folders any user can write to: a program running from here is a red flag unless it is signed
$WRITABLE_RE = '(?i)^[a-z]:\\(users\\|windows\\temp\\|temp\\|tmp\\|perflogs\\|programdata\\(?!microsoft\\)|\$recycle\.bin\\|intel\\|recovery\\)'
$TOOL_RE   = '(?i)^(nc|nc64|ncat|netcat|socat|cryptcat|mimikatz|mimilib|mimidrv|pwdump\d*|fgdump|wce|gsecdump|lazagne|procdump(64)?|psexec(64)?|paexec|nmap|zenmap|masscan|hydra|john|hashcat(64)?|cain|abel|ophcrack|wireshark|tshark|dumpcap|rawcap|aircrack-ng|airodump-ng|cowpatty|ardamax|rubeus|sharphound|bloodhound|seatbelt|winpeas\w*|powerup|powercat|plink|chisel|ngrok|frpc|frps|meterpreter|revshell|reverse_?shell|backdoor|njrat|darkcomet|quasar|keylogger|klogger)\.(exe|ps1|bat|cmd|dll|py|vbs|jar)$'
$SUSP_CMD  = '(?i)(\s-e(nc|ncodedcommand)?\s+[A-Za-z0-9+/=]{16,}|frombase64string|\biex\b|invoke-expression|downloadstring|downloadfile|invoke-webrequest|\biwr\s|net\.webclient|start-bitstransfer|-w(indowstyle)?\s+h(idden)?\b|mshta(\.exe)?\s+["'']?(http|javascript|vbscript)|rundll32(\.exe)?\s+[^,]*javascript|regsvr32(\.exe)?\s.*/i:\s*http|scrobj\.dll|certutil(\.exe)?\s.*-urlcache|bitsadmin(\.exe)?\s.*/transfer|\bnc(64)?(\.exe)?\s.*\s-e\s|\bncat\b|\bsocat\b|\\appdata\\local\\temp\\|\\windows\\temp\\|\\users\\public\\|\\perflogs\\)'
$INTERP_RE = '(?i)^(powershell|pwsh|cmd|wscript|cscript|mshta|rundll32|regsvr32|python\d*|pythonw|perl|java|javaw|node|ruby|php|bash|wsl)\.exe$'
$NETCAT_RE = '(?i)^(nc|nc64|ncat|netcat|socat|cryptcat|powercat)\.exe$'

function Split-CommandLine { param([string]$Cmd)
  $c = [Environment]::ExpandEnvironmentVariables("$Cmd").Trim()
  $exe = ''; $rest = ''
  if ($c -match '^"([^"]+)"\s*(.*)$') { $exe = $Matches[1]; $rest = $Matches[2] }
  elseif ($c -match '^(.+?\.(exe|com|bat|cmd|ps1|vbs|vbe|js|jse|wsf|hta|scr|dll|msc|py|jar))(\s+(.*))?$') { $exe = $Matches[1]; $rest = $Matches[4] }
  else { $parts = $c -split '\s+', 2; $exe = $parts[0]; if ($parts.Count -gt 1) { $rest = $parts[1] } }
  if ($exe -and $exe -notmatch '[\\/]') {
    $gc = Get-Command $exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $gc -and $exe -notmatch '\.') { $gc = Get-Command "$exe.exe" -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1 }
    if ($gc) { $exe = $gc.Source }
  }
  return [pscustomobject]@{ Exe = $exe; Args = "$rest" }
}
# The program plus any script/program files named in its arguments
function Get-CommandFiles { param([string]$Cmd)
  $sc = Split-CommandLine $Cmd
  $files = @()
  if ($sc.Exe) { $files += $sc.Exe }
  $exp = [Environment]::ExpandEnvironmentVariables($sc.Args)
  foreach ($m in [regex]::Matches($exp, '(?i)([a-z]:\\[^"<>|*?\r\n]+?\.(exe|dll|ps1|psm1|bat|cmd|vbs|vbe|js|jse|wsf|hta|py|pyw|pl|scr|jar))')) { $files += $m.Groups[1].Value }
  return $files
}
function Test-SuspiciousFile { param([string]$Path)
  if (-not $Path -or (Is-Protected $Path)) { return $null }
  if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return [pscustomobject]@{ Level = 'low'; Why = 'file not found' } }
  $leaf = Split-Path $Path -Leaf
  if ($leaf -match $TOOL_RE) { return [pscustomobject]@{ Level = 'high'; Why = 'known hacking/backdoor tool name' } }
  $signed = ((Get-SigStatus $Path).Status -eq 'Valid')
  if ($signed) { return $null }
  if ($Path -match $WRITABLE_RE) { return [pscustomobject]@{ Level = 'high'; Why = 'unsigned program/script in a user-writable folder' } }
  if ($Path -match '(?i)^[a-z]:\\windows\\' -and $leaf -match '(?i)\.(exe|dll|scr|com)$') { return [pscustomobject]@{ Level = 'high'; Why = 'unsigned program inside C:\Windows (real system files are signed)' } }
  return [pscustomobject]@{ Level = 'low'; Why = 'not digitally signed' }
}
# Why a command line looks malicious. $null = looks fine. .Files = things to stop/quarantine.
function Get-CommandProblem { param([string]$Cmd, [string]$Extra = '')
  $why = @(); $files = @(); $high = $false
  if ($Extra) { $why += $Extra }
  if ($Cmd -match $SUSP_CMD) { $why += 'reverse-shell / downloader / hidden-PowerShell pattern'; $high = $true }
  foreach ($f in @(Get-CommandFiles $Cmd)) {
    if (-not $f -or (Is-Protected $f)) { continue }
    $r = Test-SuspiciousFile $f
    if ($r) { $why += "$($r.Why): $f"; if ($r.Level -eq 'high') { $high = $true; $files += $f } }
  }
  if ($why.Count -eq 0) { return $null }
  $lvl = 'low'; if ($high) { $lvl = 'high' }
  return [pscustomobject]@{ Level = $lvl; Why = ($why -join '; '); Files = @($files | Sort-Object -Unique) }
}

#---------------------- per-user registry hives (HKCU) ------------------------
# Runs $Action once per user profile with: PSPath-root, reg.exe-root, user name, profile path.
# Hives of users who are not logged in are loaded and ALWAYS unloaded again (finally).
function Invoke-ForEachUserHive { param([scriptblock]$Action, [switch]$IncludeDefault)
  $list = @()
  foreach ($pr in @(Get-CimInstance Win32_UserProfile -ErrorAction SilentlyContinue | Where-Object { -not $_.Special -and $_.LocalPath })) {
    $list += [pscustomobject]@{ Sid = $pr.SID; Path = $pr.LocalPath; Name = (Split-Path $pr.LocalPath -Leaf) }
  }
  if ($IncludeDefault) { $list += [pscustomobject]@{ Sid = ''; Path = (Join-Path $env:SystemDrive 'Users\Default'); Name = '(Default user)' } }
  $i = 0
  foreach ($e in $list) {
    $i++; $mounted = $false
    $dat = Join-Path $e.Path 'NTUSER.DAT'
    if ($e.Sid -and (Test-Path -LiteralPath "Registry::HKEY_USERS\$($e.Sid)")) { $reg = "HKU\$($e.Sid)" }
    else {
      if (-not (Test-Path -LiteralPath $dat)) { continue }
      $reg = "HKU\CP_HIVE_$i"
      & reg.exe load $reg $dat 2>&1 | Out-Null
      if ($LASTEXITCODE -ne 0) { Write-LogLine "    could not load hive $dat"; continue }
      $mounted = $true
    }
    $psRoot = 'Registry::HKEY_USERS\' + $reg.Substring(4)
    try { & $Action $psRoot $reg $e.Name $e.Path }
    catch { Write-LogLine "    hive action failed for $($e.Name): $($_.Exception.Message)" }
    finally {
      if ($mounted) {
        [GC]::Collect(); [GC]::WaitForPendingFinalizers(); Start-Sleep -Milliseconds 300
        & reg.exe unload $reg 2>&1 | Out-Null
        if ($LASTEXITCODE -ne 0) { Start-Sleep -Seconds 2; [GC]::Collect(); & reg.exe unload $reg 2>&1 | Out-Null }
      }
    }
  }
}

#----------------------- users & groups (local or AD) -------------------------
function Get-UName { param($o) if (-not $o) { return $null }; if ($IsDC) { return $o.SamAccountName }; return $o.Name }
function Get-HumanUsers {
  if ($IsDC) { return @(Get-ADUser -Filter * | Where-Object { (Get-Rid $_.SID) -ge 1000 } | ForEach-Object { $_.SamAccountName }) }
  return @(Get-LocalUser | Where-Object { (Get-Rid $_.SID) -ge 1000 } | ForEach-Object { $_.Name })
}
function Get-BuiltinUser { param([int]$Rid)   # 500 Administrator, 501 Guest, 503 DefaultAccount, 504 WDAGUtilityAccount
  if ($IsDC) { return (Get-ADUser -Filter * | Where-Object { (Get-Rid $_.SID) -eq $Rid } | Select-Object -First 1) }
  return (Get-LocalUser | Where-Object { (Get-Rid $_.SID) -eq $Rid } | Select-Object -First 1)
}
function Get-UserObj { param([string]$u)
  try {
    if ($IsDC) { return (Get-ADUser -Identity $u -Properties PasswordLastSet, PasswordNeverExpires, PasswordNotRequired, Enabled -ErrorAction Stop) }
    return (Get-LocalUser -Name $u -ErrorAction Stop)
  } catch { return $null }
}
function Get-PwFlags { param([string]$u)
  if ($IsDC) {
    $o = Get-UserObj $u; if (-not $o) { return $null }
    return [pscustomobject]@{ NeverExpires = [bool]$o.PasswordNeverExpires; LastSet = $o.PasswordLastSet; NotRequired = [bool]$o.PasswordNotRequired }
  }
  try {
    $a = [ADSI]"WinNT://$env:COMPUTERNAME/$u,user"
    $f = [int]$a.UserFlags.Value; $age = [int]$a.PasswordAge.Value
    return [pscustomobject]@{ NeverExpires = [bool]($f -band 0x10000); LastSet = (Get-Date).AddSeconds(-$age); NotRequired = [bool]($f -band 0x20) }
  } catch { return $null }
}
function Get-SidName { param([string]$Sid)
  try { return (New-Object Security.Principal.SecurityIdentifier $Sid).Translate([Security.Principal.NTAccount]).Value.Split('\')[-1] } catch { return $null }
}
function Resolve-ToSid { param([string]$Name)
  if ($Name -match '^\*?(S-1-[0-9-]+)$') { return $Matches[1] }
  try { return (New-Object Security.Principal.NTAccount $Name).Translate([Security.Principal.SecurityIdentifier]).Value } catch { return $null }
}
function Resolve-Display { param([string]$Entry)
  if ($Entry -match '^\*?(S-1-[0-9-]+)$') {
    try { return (New-Object Security.Principal.SecurityIdentifier $Matches[1]).Translate([Security.Principal.NTAccount]).Value } catch { return "$Entry (deleted account)" }
  }
  return $Entry
}
# Local group members via ADSI (Get-LocalGroupMember crashes on orphaned SIDs)
function Get-LocalGroupMembersSafe { param([string]$Group)
  $res = @()
  if (-not $Group) { return $res }
  try {
    $g = [ADSI]"WinNT://$env:COMPUTERNAME/$Group,group"
    foreach ($m in @($g.psbase.Invoke('Members'))) {
      $t = $m.GetType()
      $name = $t.InvokeMember('Name', 'GetProperty', $null, $m, $null)
      $path = $t.InvokeMember('ADsPath', 'GetProperty', $null, $m, $null)
      $cls  = $t.InvokeMember('Class', 'GetProperty', $null, $m, $null)
      $res += [pscustomobject]@{
        Name = $name; Class = $cls; Path = $path
        IsLocal = ($path -match ('(?i)/' + [regex]::Escape($env:COMPUTERNAME) + '/[^/]+$'))
        Orphan  = ($name -match '^S-1-')
      }
    }
  } catch {}
  return $res
}
function Get-GroupUserMembers { param([string]$GroupSid)
  if ($IsDC) { return @(Get-ADGroupMember -Identity $GroupSid -ErrorAction SilentlyContinue | Where-Object { $_.objectClass -eq 'user' } | ForEach-Object { $_.SamAccountName }) }
  return @(Get-LocalGroupMembersSafe (Get-SidName $GroupSid) | Where-Object { $_.IsLocal -and $_.Class -eq 'User' } | ForEach-Object { $_.Name })
}
function Add-ToGroup { param([string]$GroupSid, [string]$User)
  if ($IsDC) { try { Add-ADGroupMember -Identity $GroupSid -Members $User -ErrorAction Stop; return $true } catch { return $false } }
  $g = Get-SidName $GroupSid; if (-not $g) { return $false }
  & net.exe localgroup "$g" "$User" /add 2>&1 | Out-Null
  return ($LASTEXITCODE -eq 0)
}
function Remove-FromGroup { param([string]$GroupSid, [string]$User)
  if ($IsDC) { try { Remove-ADGroupMember -Identity $GroupSid -Members $User -Confirm:$false -ErrorAction Stop; return $true } catch { return $false } }
  $g = Get-SidName $GroupSid; if (-not $g) { return $false }
  & net.exe localgroup "$g" "$User" /delete 2>&1 | Out-Null
  return ($LASTEXITCODE -eq 0)
}
function ConvertTo-Sec { param([string]$p) return (ConvertTo-SecureString $p -AsPlainText -Force) }
function New-CPUser { param([string]$u)
  try {
    if ($IsDC) { New-ADUser -Name $u -SamAccountName $u -AccountPassword (ConvertTo-Sec $PW) -Enabled $true -ErrorAction Stop }
    else { New-LocalUser -Name $u -Password (ConvertTo-Sec $PW) -ErrorAction Stop | Out-Null; Add-ToGroup 'S-1-5-32-545' $u | Out-Null }
    return $true
  } catch { Write-LogLine "    create $u failed: $($_.Exception.Message)"; return $false }
}
function Remove-CPUser { param([string]$u)
  try { if ($IsDC) { Remove-ADUser -Identity $u -Confirm:$false -ErrorAction Stop } else { Remove-LocalUser -Name $u -ErrorAction Stop }; return $true }
  catch { Write-LogLine "    delete $u failed: $($_.Exception.Message)"; return $false }
}
function Set-CPPassword { param([string]$u)
  try {
    if ($IsDC) {
      Set-ADAccountPassword -Identity $u -Reset -NewPassword (ConvertTo-Sec $PW) -ErrorAction Stop
      Set-ADUser -Identity $u -PasswordNeverExpires $false -PasswordNotRequired $false -CannotChangePassword $false -ErrorAction SilentlyContinue
    } else {
      Set-LocalUser -Name $u -Password (ConvertTo-Sec $PW) -PasswordNeverExpires $false -UserMayChangePassword $true -ErrorAction Stop
      & net.exe user $u /passwordreq:yes 2>&1 | Out-Null
    }
    return $true
  } catch { Write-LogLine "    password $u failed: $($_.Exception.Message)"; return $false }
}
function Set-UserEnabled { param([string]$u, [bool]$On)
  try {
    if ($IsDC) { if ($On) { Enable-ADAccount -Identity $u -ErrorAction Stop } else { Disable-ADAccount -Identity $u -ErrorAction Stop } }
    else { if ($On) { Enable-LocalUser -Name $u -ErrorAction Stop } else { Disable-LocalUser -Name $u -ErrorAction Stop } }
    return $true
  } catch { return $false }
}
$ADMIN_SID = 'S-1-5-32-544'
if ($IsDC) { $ADMIN_GROUPS = @($ADMIN_SID, "$DOMSID-512", "$DOMSID-519", "$DOMSID-518"); $ADD_ADMIN_GROUP = "$DOMSID-512" }
else       { $ADMIN_GROUPS = @($ADMIN_SID); $ADD_ADMIN_GROUP = $ADMIN_SID }

#------------------------------ service helpers -------------------------------
function Svc-Exists { param([string[]]$Names) foreach ($n in $Names) { if (Get-Service -Name $n -ErrorAction SilentlyContinue) { return $true } }; return $false }
function Set-SvcStart { param([string]$Name, [string]$Type)   # Automatic | Manual | Disabled
  $map = @{ Automatic = 2; Manual = 3; Disabled = 4 }
  try { Set-Service -Name $Name -StartupType $Type -ErrorAction Stop; return $true }
  catch {
    $k = "HKLM:\SYSTEM\CurrentControlSet\Services\$Name"
    if (Test-Path -LiteralPath $k) { try { Set-ItemProperty -LiteralPath $k -Name Start -Value $map[$Type] -ErrorAction Stop; return $true } catch {} }
    return $false
  }
}
$PROTECTED_SVCS = @()   # filled in after the questions (README-critical + DC core services)
function Disable-Svc { param([string[]]$Names)
  foreach ($pat in $Names) {
    foreach ($s in @(Get-Service -Name $pat -ErrorAction SilentlyContinue)) {
      if (Is-Protected "$($s.Name) $($s.DisplayName)") { continue }
      if ($PROTECTED_SVCS -contains $s.Name) { Info "Keeping $($s.Name) (README-critical / needed by this server role)"; continue }
      if ($s.StartType -eq 'Disabled' -and $s.Status -ne 'Running') { continue }
      Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue
      if (Set-SvcStart $s.Name 'Disabled') { Log "Stopped & disabled service $($s.Name) ($($s.DisplayName))" }
      else { Warn "Could not disable service $($s.Name)" }
    }
  }
}

#------------------------------ secedit helpers -------------------------------
function Get-SecPol { param([string]$Area = 'SECURITYPOLICY')
  $f = Join-Path $env:TEMP "cp-secexport-$(Get-Random).inf"
  & secedit.exe /export /cfg $f /areas $Area /quiet 2>&1 | Out-Null
  $h = @{}; $sec = ''
  foreach ($l in @(Get-Content -LiteralPath $f -Encoding Unicode -ErrorAction SilentlyContinue)) {
    if ($l -match '^\[(.+)\]$') { $sec = $Matches[1]; continue }
    if ($l -match '^\s*([^=]+?)\s*=\s*(.*)$') { $h["$sec|$($Matches[1])"] = $Matches[2].Trim() }
  }
  Remove-Item -LiteralPath $f -Force -ErrorAction SilentlyContinue
  return $h
}
function Invoke-SecEdit { param([string]$Area, [string[]]$Body)
  $n = Get-Random
  $inf = Join-Path $BACKUP "cp-$Area-$n.inf"
  $content = @('[Unicode]', 'Unicode=yes') + $Body + @('[Version]', 'signature="$CHICAGO$"', 'Revision=1')
  Set-Content -LiteralPath $inf -Value $content -Encoding Unicode
  $db = Join-Path $BACKUP "cp-$n.sdb"
  $o = & secedit.exe /configure /db $db /cfg $inf /areas $Area /quiet 2>&1
  $rc = $LASTEXITCODE
  foreach ($l in $o) { Write-LogLine "    secedit: $l" }
  return $rc
}
# Section-aware INI setter: returns new lines with KEY<sep>VALUE set inside [Section]
function Set-IniLines { param([string[]]$Lines, [string]$Section, $Values, [string]$Sep = ' = ')
  $out = New-Object System.Collections.Generic.List[string]
  $done = @{}; $inSec = $false; $seen = $false
  $flush = { foreach ($k in @($Values.Keys)) { if (-not $done.ContainsKey($k)) { $out.Add("$k$Sep$($Values[$k])"); $done[$k] = 1 } } }
  foreach ($l in $Lines) {
    $t = $l.Trim()
    if ($t -match '^\[(.+)\]$') {
      if ($inSec) { & $flush }
      $inSec = ($Matches[1] -eq $Section); if ($inSec) { $seen = $true }
      $out.Add($l); continue
    }
    if ($inSec -and $t -match '^([^=;#]+?)\s*=') {
      $k = $Matches[1].Trim()
      $hit = @($Values.Keys) | Where-Object { $_ -eq $k } | Select-Object -First 1
      if ($hit) { if (-not $done.ContainsKey($hit)) { $out.Add("$hit$Sep$($Values[$hit])"); $done[$hit] = 1 }; continue }
    }
    $out.Add($l)
  }
  if ($inSec) { & $flush }
  if (-not $seen) { $out.Add("[$Section]"); & $flush }
  return , $out.ToArray()
}
# Set KEY<sep>VALUE on the first active line for KEY (any section), else append (php.ini, httpd.conf)
function Set-ConfLine { param([string]$File, [string]$Key, [string]$Value, [string]$Sep = ' = ')
  $lines = @(); if (Test-Path -LiteralPath $File) { $lines = @(Get-Content -LiteralPath $File) }
  $out = New-Object System.Collections.Generic.List[string]; $done = $false
  $re = '^\s*' + [regex]::Escape($Key) + '(\s*[=:]|\s|$)'
  foreach ($l in $lines) { if ($l -match $re) { if (-not $done) { $out.Add("$Key$Sep$Value"); $done = $true }; continue }; $out.Add($l) }
  if (-not $done) { $out.Add("$Key$Sep$Value") }
  Write-TextNoBom $File $out.ToArray()
}
# Domain Controllers: password policy / user rights live in GPOs - edit the GPO template too
function Update-GpoTemplate { param([string]$Guid, [string]$Section, $Values)
  try {
    $base = Join-Path $env:SystemRoot "SYSVOL\domain\Policies\$Guid"
    if (-not (Test-Path -LiteralPath $base)) { $base = "\\$($DOMAIN.DNSRoot)\SYSVOL\$($DOMAIN.DNSRoot)\Policies\$Guid" }
    $inf = Join-Path $base 'MACHINE\Microsoft\Windows NT\SecEdit\GptTmpl.inf'
    if (-not (Test-Path -LiteralPath $inf)) { Warn "GPO template not found: $inf"; return $false }
    Backup-File $inf
    $new = Set-IniLines @(Get-Content -LiteralPath $inf -Encoding Unicode) $Section $Values
    Set-Content -LiteralPath $inf -Value $new -Encoding Unicode
    $gptIni = Join-Path $base 'GPT.INI'; Backup-File $gptIni
    $txt = @(Get-Content -LiteralPath $gptIni)
    $ver = 0; foreach ($l in $txt) { if ($l -match '^Version=(\d+)') { $ver = [int]$Matches[1] } }
    $newVer = $ver + 1
    ($txt -replace '^Version=\d+', "Version=$newVer") | Set-Content -LiteralPath $gptIni -Encoding ASCII
    Set-ADObject -Identity "CN=$Guid,CN=Policies,CN=System,$($DOMAIN.DistinguishedName)" -Replace @{ versionNumber = $newVer } -ErrorAction Stop
    & gpupdate.exe /target:computer /force 2>&1 | Out-Null
    return $true
  } catch { Warn "Could not update GPO $Guid ($($_.Exception.Message))"; return $false }
}

#------------------------------ program helpers -------------------------------
function Get-InstalledPrograms {
  foreach ($k in 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall') {
    foreach ($sub in @(Get-ChildItem -LiteralPath $k -ErrorAction SilentlyContinue)) {
      $p = Get-ItemProperty -LiteralPath $sub.PSPath -ErrorAction SilentlyContinue
      if ($p.DisplayName -and $p.SystemComponent -ne 1 -and -not $p.ParentKeyName) {
        [pscustomobject]@{ DisplayName = $p.DisplayName; Version = $p.DisplayVersion; Publisher = $p.Publisher; InstallDate = $p.InstallDate
          InstallLocation = $p.InstallLocation; UninstallString = $p.UninstallString; QuietUninstallString = $p.QuietUninstallString
          DisplayIcon = $p.DisplayIcon; KeyName = $sub.PSChildName; PSPath = $sub.PSPath }
      }
    }
  }
}
function Uninstall-Program { param($P)
  $guid = ''
  if ($P.KeyName -match '^\{[0-9A-Fa-f-]{36}\}$') { $guid = $P.KeyName }
  elseif ("$($P.UninstallString)" -match '(?i)msiexec.*?(\{[0-9A-Fa-f-]{36}\})') { $guid = $Matches[1] }
  if ($guid) {
    $pr = Start-Process msiexec.exe -ArgumentList "/x $guid /qn /norestart" -Wait -PassThru
    Write-LogLine "    msiexec /x $guid -> exit $($pr.ExitCode)"
  } else {
    $cmd = $P.QuietUninstallString; if (-not $cmd) { $cmd = $P.UninstallString }
    if (-not $cmd) { return $false }
    $sc = Split-CommandLine $cmd
    if (-not $sc.Exe -or -not (Test-Path -LiteralPath $sc.Exe)) { return $false }
    $argList = "$($sc.Args)"
    if (-not $P.QuietUninstallString) {
      $leaf = Split-Path $sc.Exe -Leaf
      if ($leaf -match '(?i)^unins\d+\.exe$') { $argList = "$argList /VERYSILENT /SUPPRESSMSGBOXES /NORESTART" }   # Inno Setup
      elseif ($leaf -match '(?i)^(uninst(all)?|uninstaller|uninst\w*)\.exe$') { $argList = "$argList /S" }          # NSIS
      else { Write-Host '      (this uninstaller may open a window - click through it)' -ForegroundColor Yellow }
    }
    try {
      if ($argList.Trim()) { Start-Process -FilePath $sc.Exe -ArgumentList $argList.Trim() -Wait -ErrorAction Stop }
      else { Start-Process -FilePath $sc.Exe -Wait -ErrorAction Stop }
    } catch { Write-LogLine "    uninstaller failed: $($_.Exception.Message)"; return $false }
  }
  # NSIS-style uninstallers hand off to a copy of themselves and exit early - wait for the entry to go
  for ($i = 0; $i -lt 30; $i++) { if (-not (Test-Path -LiteralPath $P.PSPath)) { return $true }; Start-Sleep -Seconds 2 }
  return $false
}
function Get-HttpStatus { param([string]$Url = 'http://localhost/')
  try { $r = Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 10 -MaximumRedirection 0 -ErrorAction Stop; return [int]$r.StatusCode }
  catch { if ($_.Exception.Response) { try { return [int]$_.Exception.Response.StatusCode } catch {} }; return 0 }
}

###############################################################################
#  PHASE 1 - QUESTIONS (asked up front so the rest runs mostly unattended)
###############################################################################
Clear-Host
$role = 'Workstation'; if ($IsDC) { $role = 'DOMAIN CONTROLLER' } elseif ($IsServer) { $role = 'Server' }
if ($InDomain -and -not $IsDC) { $role += ' (domain member)' }
Write-Host '=========================================================================' -ForegroundColor Cyan
Write-Host '   CyberPatriot Windows hardening script' -ForegroundColor Cyan
Write-Host '=========================================================================' -ForegroundColor Cyan
Write-Host " Detected OS : $OS_NAME"
Write-Host " Role        : $role"
Write-Host " Your account: $MAIN_USER"
Write-Host " Logs/report : $OUT"
Write-Host " Backups     : $BACKUP"
if ($RDP_SESSION) { Write-Host ' You are connected over REMOTE DESKTOP - RDP will be left on.' -ForegroundColor Yellow }
if ($InDomain -and -not $IsDC) { Write-Host ' Domain member: domain Group Policy can override some local settings.' -ForegroundColor Yellow }
Write-Host ''
Write-Host 'STOP: answer the FORENSICS QUESTIONS before running this.' -ForegroundColor Red
Write-Host 'This script deletes users, uninstalls software and quarantines media files they may ask about.' -ForegroundColor Red
if (-not (Ask-YN 'Forensics questions answered (or answers saved) and README read?')) { Write-Host "Run it again when you're ready."; exit 0 }

#--------------------------------- users --------------------------------------
Section 'Authorized users (copy them from the README)'
$BUILTIN_ADMIN = Get-UName (Get-BuiltinUser 500)
$HUMAN_USERS = @(Get-HumanUsers)
Write-Host 'User accounts currently on this machine:'
$HUMAN_USERS | ForEach-Object { Write-Host "   $_" }
if ($BUILTIN_ADMIN) { Write-Host "   (built-in accounts: $BUILTIN_ADMIN, Guest - handled separately)" }

# Accounts hidden from the login screen with a registry trick
$SPECIAL_KEY = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon\SpecialAccounts\UserList'
$HIDDEN_LOGIN = @()
if (Test-Path -LiteralPath $SPECIAL_KEY) {
  $HIDDEN_LOGIN = @((Get-ItemProperty -LiteralPath $SPECIAL_KEY).PSObject.Properties |
    Where-Object { $_.Name -notmatch '^PS(Path|ParentPath|ChildName|Drive|Provider)$' -and $_.Value -eq 0 -and -not (Is-Protected $_.Name) } |
    ForEach-Object { $_.Name })
}

function Test-IgnoredAccount { param([string]$u)   # built-in / system accounts typed by mistake
  return ((Test-UserExists $u) -and $HUMAN_USERS -notcontains $u -and $u -ne $BUILTIN_ADMIN)
}
while ($true) {
  $tmpAdm = @(Split-Names (Ask 'AUTHORIZED ADMINISTRATORS (space/comma separated, include yourself):'))
  $tmpStd = @(Split-Names (Ask 'AUTHORIZED STANDARD USERS (space/comma separated, Enter if none):'))
  if ($tmpAdm -notcontains $MAIN_USER) { $tmpAdm += $MAIN_USER }
  $AUTH_ADMINS = @(); $AUTH_STD = @()
  foreach ($u in $tmpAdm) {
    if (Test-IgnoredAccount $u) { Write-Host "   '$u' is a built-in/system account - ignoring it." -ForegroundColor Yellow; continue }
    if ($AUTH_ADMINS -notcontains $u) { $AUTH_ADMINS += $u }
  }
  foreach ($u in $tmpStd) {
    if (Test-IgnoredAccount $u) { Write-Host "   '$u' is a built-in/system account - ignoring it." -ForegroundColor Yellow; continue }
    if ($AUTH_ADMINS -notcontains $u -and $AUTH_STD -notcontains $u) { $AUTH_STD += $u }
  }
  $AUTH_ALL = @($AUTH_ADMINS) + @($AUTH_STD)

  $TO_DELETE = @($HUMAN_USERS | Where-Object { $_ -ne $MAIN_USER -and $AUTH_ALL -notcontains $_ })
  $TO_CREATE = @($AUTH_ALL | Where-Object { -not (Test-UserExists $_) })
  $curAdmins = @()
  foreach ($g in $ADMIN_GROUPS) { foreach ($m in @(Get-GroupUserMembers $g)) { if ($curAdmins -notcontains $m) { $curAdmins += $m } } }
  $TO_DEMOTE  = @($curAdmins | Where-Object { $AUTH_ADMINS -notcontains $_ -and $TO_DELETE -notcontains $_ -and $_ -ne $BUILTIN_ADMIN })
  $TO_PROMOTE = @($AUTH_ADMINS | Where-Object { $curAdmins -notcontains $_ })
  $TO_ENABLE  = @($AUTH_ALL | Where-Object { $o = Get-UserObj $_; $o -and -not $o.Enabled })

  Write-Host ''
  Write-Host '----------------------------- USER PLAN -----------------------------' -ForegroundColor White
  Write-Host " Administrators       : $($AUTH_ADMINS -join ' ')"
  $s = '(none)'; if ($AUTH_STD.Count) { $s = $AUTH_STD -join ' ' }; Write-Host " Standard users       : $s"
  $s = '(none)'; if ($TO_DELETE.Count) { $s = $TO_DELETE -join ' ' }; Write-Host " DELETE (not in README): $s" -ForegroundColor Red
  $s = '(none)'; if ($TO_DEMOTE.Count) { $s = $TO_DEMOTE -join ' ' }; Write-Host " Remove admin rights  : $s"
  $s = '(none)'; if ($TO_PROMOTE.Count) { $s = $TO_PROMOTE -join ' ' }; Write-Host " Give admin rights    : $s"
  $s = '(none)'; if ($TO_CREATE.Count) { $s = $TO_CREATE -join ' ' }; Write-Host " CREATE (missing)     : $s"
  if ($TO_ENABLE.Count) { Write-Host " Re-enable (authorized but disabled): $($TO_ENABLE -join ' ')" }
  if ($HIDDEN_LOGIN.Count) { Write-Host " Hidden from login screen (registry trick, will be un-hidden): $($HIDDEN_LOGIN -join ' ')" -ForegroundColor Red }
  foreach ($c in $TO_CREATE) { foreach ($d in $TO_DELETE) {
    if ((Get-Lev $c.ToLower() $d.ToLower()) -le 2) { Write-Host " !! You typed '$c' (doesn't exist) but '$d' exists and would be DELETED. Typo?" -ForegroundColor Red }
  } }
  Write-Host '----------------------------------------------------------------------' -ForegroundColor White
  if (Ask-YN 'Is this plan EXACTLY right?') { break }
  Write-Host 'OK, enter the lists again.'
}
$GROUP_SPECS = @((Ask 'Groups the README wants created? Format group:user1,user2 (space between groups), Enter for none:') -split '\s+' | Where-Object { $_ })

#-------------------------------- password ------------------------------------
$DEFAULT_PW = 'Cyb3rP@triot!2026'
while ($true) {
  Write-Host '[?] ' -ForegroundColor Yellow -NoNewline
  $PW = SecureToPlain (Read-Host "New password for all OTHER authorized users (Enter = $DEFAULT_PW)" -AsSecureString)
  if (-not $PW) { $PW = $DEFAULT_PW; break }
  if ($PW.Length -lt 12 -or $PW -cnotmatch '[A-Z]' -or $PW -cnotmatch '[a-z]' -or $PW -notmatch '[0-9]' -or $PW -notmatch '[^A-Za-z0-9]') {
    Write-Host '    Needs 12+ characters with upper, lower, digit and symbol.'; continue
  }
  $PW2 = SecureToPlain (Read-Host '    Confirm' -AsSecureString)
  if ($PW -ceq $PW2) { break }
  Write-Host "    Passwords didn't match."
}
$CHANGE_MAIN_PW = Ask-YN "Also change YOUR password ($MAIN_USER)? Only if the README calls it weak - you MUST remember it."

#-------------------------------- services ------------------------------------
Section 'Critical services (answer from the README)'
function Svc-Q { param([string]$Q, [string[]]$Svcs)
  $tag = ''
  if ($Svcs) { if (Svc-Exists $Svcs) { $tag = '(installed)' } else { $tag = '(not installed)' } }
  return (Ask-YN "$Q $tag")
}
$NEED_RDP = $false; $NEED_SMB = $false; $NEED_WEB = $false; $NEED_FTP = $false; $NEED_DNS = $false; $NEED_DHCP = $false
$NEED_PRINT = $false; $NEED_SSH = $false; $NEED_SQL = $false; $NEED_MAIL = $false; $NEED_WINRM = $false; $NEED_TELNET = $false
$SMB_ENCRYPT = $false; $DB_REMOTE = $false; $SSH_ALLOWUSERS = $false

$rdpNow = '(currently OFF)'; if ((Get-RegValue 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server' 'fDenyTSConnections') -eq 0) { $rdpNow = '(currently ON)' }
$NEED_RDP = Ask-YN "Remote Desktop (RDP) required? $rdpNow"
if ($RDP_SESSION) { $NEED_RDP = $true }
$shareCount = @(Get-SmbShare -ErrorAction SilentlyContinue | Where-Object { -not $_.Special -and $_.Name -notmatch '^(NETLOGON|SYSVOL|print\$)$' }).Count
$NEED_SMB = Ask-YN "File sharing (SMB shares other computers use) required? ($shareCount non-default share(s) now)"
if ($NEED_SMB) { $SMB_ENCRYPT = Ask-YN '   ...REQUIRE SMB encryption? (more secure; very old clients cannot connect)' }
$NEED_WEB    = Svc-Q 'Web server (IIS / Apache / XAMPP / nginx) required?' @('W3SVC', 'Apache*', 'nginx')
$NEED_FTP    = Svc-Q 'FTP server (IIS FTP / FileZilla Server) required?' @('FTPSVC', 'FileZilla Server', 'filezilla-server')
if ($IsDC) { $NEED_DNS = $true; Info 'DNS Server kept: Active Directory needs it.' }
elseif ($IsServer) { $NEED_DNS = Svc-Q 'DNS Server role required?' @('DNS') }
if ($IsServer) { $NEED_DHCP = Svc-Q 'DHCP Server role required?' @('DHCPServer') }
$NEED_PRINT  = Svc-Q 'Printing / Print Spooler required? (usually NO)' @('Spooler')
$NEED_SSH    = Svc-Q 'OpenSSH Server required?' @('sshd')
if ($NEED_SSH) { $SSH_ALLOWUSERS = Ask-YN '   ...allow SSH logins ONLY for the authorized users you entered (AllowUsers)? (usually yes)' }
$NEED_SQL    = Svc-Q 'Database server (SQL Server / MySQL / MariaDB / PostgreSQL) required?' @('MSSQLSERVER', 'MSSQL$*', 'MySQL*', 'MariaDB*', 'postgresql*')
if ($NEED_SQL) { $DB_REMOTE = Ask-YN '   ...must OTHER computers connect to the database? (usually NO)' }
$NEED_MAIL   = Svc-Q 'Mail server (IIS SMTP / hMailServer) required?' @('SMTPSVC', 'hMailServer')
$NEED_WINRM  = Svc-Q 'PowerShell Remoting / WinRM required? (usually NO)' @('WinRM')
$NEED_TELNET = Svc-Q 'Telnet server required? (almost never)' @('TlntSvr')

# Other servers / remote-control services - only asked about if present and switched on
Write-Host ''
Write-Host 'Other servers / remote-control services found on this machine:' -ForegroundColor White
$EXTRA_SERVERS = @(
  @('TeamViewer*', 'TeamViewer remote control'), @('AnyDesk*', 'AnyDesk remote control'), @('tvnserver', 'TightVNC server'),
  @('uvnc_service', 'UltraVNC server'), @('vncserver', 'RealVNC server'), @('WinVNC*', 'VNC server'), @('RustDesk', 'RustDesk remote control'),
  @('ScreenConnect*', 'ScreenConnect remote control'), @('Splashtop*', 'Splashtop remote control'), @('LogMeIn', 'LogMeIn remote control'),
  @('RManService', 'Radmin server'), @('SNMP', 'SNMP agent'), @('Tomcat*', 'Apache Tomcat Java web server'), @('Jenkins', 'Jenkins server'),
  @('mosquitto', 'Mosquitto MQTT broker'), @('Redis', 'Redis server'), @('MongoDB', 'MongoDB server'), @('docker', 'Docker engine'),
  @('iprip', 'RIP Listener (routing)'), @('RemoteAccess', 'Routing and Remote Access (RRAS / VPN server)'), @('FileZilla Server', 'FileZilla FTP server'),
  @('hMailServer', 'hMailServer mail server'), @('Plex Media Server', 'Plex media server'), @('ftpd', 'FTP daemon')
)
$SERVER_KEEP = @(); $SERVER_REMOVE = @(); $foundExtra = $false
foreach ($e in $EXTRA_SERVERS) {
  foreach ($s in @(Get-Service -Name $e[0] -ErrorAction SilentlyContinue)) {
    if ($s.StartType -eq 'Disabled' -and $s.Status -ne 'Running') { continue }
    if (Is-Protected "$($s.Name) $($s.DisplayName)") { continue }
    $foundExtra = $true
    if (Ask-YN "$($e[1]) ($($s.Name)) is set up. Is it REQUIRED by the README?") { $SERVER_KEEP += [pscustomobject]@{ Name = $s.Name; Desc = $e[1] } }
    else { $SERVER_REMOVE += [pscustomobject]@{ Name = $s.Name; Desc = $e[1] } }
  }
}
if (-not $foundExtra) { Write-Host '   (none)' }

Write-Host ''
Write-Host 'Install Windows updates near the END of the script?'
Write-Host '   f = FULL (all updates + winget app upgrades; best for points; 20-60+ minutes)'
Write-Host '   c = critical / security updates only'
Write-Host '   s = skip'
do { $UPDATE_MODE = (Ask 'Choice [f/c/s]:').ToLower() } while ($UPDATE_MODE -notin 'f', 'c', 's')
$FULL_SCAN = Ask-YN 'Run a FULL Microsoft Defender scan at the end? (30-90 min; a quick scan always runs)'
$RUN_SFC   = Ask-YN 'Run System File Checker at the end (sfc /scannow, 10-20 min; repairs replaced system files)?'

#-------------------- what must never be disabled / removed -------------------
$CRIT = @()
if ($NEED_RDP)   { $CRIT += [pscustomobject]@{ Desc = 'Remote Desktop'; Pats = @('TermService') } }
if ($NEED_SMB)   { $CRIT += [pscustomobject]@{ Desc = 'File sharing (Server service)'; Pats = @('LanmanServer') } }
if ($NEED_WEB)   { $CRIT += [pscustomobject]@{ Desc = 'Web server'; Pats = @('W3SVC', 'Apache*', 'nginx') } }
if ($NEED_FTP)   { $CRIT += [pscustomobject]@{ Desc = 'FTP server'; Pats = @('FTPSVC', 'FileZilla Server', 'filezilla-server') } }
if ($NEED_DNS)   { $CRIT += [pscustomobject]@{ Desc = 'DNS Server'; Pats = @('DNS') } }
if ($NEED_DHCP)  { $CRIT += [pscustomobject]@{ Desc = 'DHCP Server'; Pats = @('DHCPServer') } }
if ($NEED_PRINT) { $CRIT += [pscustomobject]@{ Desc = 'Print Spooler'; Pats = @('Spooler') } }
if ($NEED_SSH)   { $CRIT += [pscustomobject]@{ Desc = 'OpenSSH Server'; Pats = @('sshd') } }
if ($NEED_SQL)   { $CRIT += [pscustomobject]@{ Desc = 'Database server'; Pats = @('MSSQLSERVER', 'MSSQL$*', 'MySQL*', 'MariaDB*', 'postgresql*') } }
if ($NEED_MAIL)  { $CRIT += [pscustomobject]@{ Desc = 'Mail server'; Pats = @('SMTPSVC', 'hMailServer') } }
if ($NEED_WINRM) { $CRIT += [pscustomobject]@{ Desc = 'WinRM'; Pats = @('WinRM') } }
if ($NEED_TELNET){ $CRIT += [pscustomobject]@{ Desc = 'Telnet server'; Pats = @('TlntSvr') } }
foreach ($k in $SERVER_KEEP) { $CRIT += [pscustomobject]@{ Desc = $k.Desc; Pats = @($k.Name) } }
foreach ($c in $CRIT) { foreach ($pt in $c.Pats) { foreach ($s in @(Get-Service -Name $pt -ErrorAction SilentlyContinue)) { $PROTECTED_SVCS += $s.Name } } }
if ($IsDC) { $PROTECTED_SVCS += @('NTDS', 'DNS', 'Netlogon', 'Kdc', 'DFSR', 'NtFrs', 'W32Time', 'LanmanServer', 'LanmanWorkstation', 'IsmServ', 'ADWS', 'RemoteRegistry') }

Write-Host ''
Write-Host 'Summary:' -ForegroundColor White
Write-Host "   RDP=$NEED_RDP SMB=$NEED_SMB Web=$NEED_WEB FTP=$NEED_FTP DNS=$NEED_DNS DHCP=$NEED_DHCP Print=$NEED_PRINT SSH=$NEED_SSH"
Write-Host "   SQL=$NEED_SQL Mail=$NEED_MAIL WinRM=$NEED_WINRM Telnet=$NEED_TELNET Updates=$UPDATE_MODE FullScan=$FULL_SCAN SFC=$RUN_SFC"
if ($SERVER_REMOVE.Count) { Write-Host "   Also disabling: $(($SERVER_REMOVE | ForEach-Object { $_.Name }) -join ', ')" }
if (-not (Ask-YN 'Start hardening now?')) { exit 0 }
Review "Answers: RDP=$NEED_RDP SMB=$NEED_SMB Web=$NEED_WEB FTP=$NEED_FTP DNS=$NEED_DNS DHCP=$NEED_DHCP Print=$NEED_PRINT SSH=$NEED_SSH SQL=$NEED_SQL Mail=$NEED_MAIL WinRM=$NEED_WINRM"
Review ''
$RESTART_NEEDED = $false

###############################################################################
#  PHASE 2 - HARDENING
###############################################################################
Section 'System Restore point'
if (-not $IsServer) {
  try {
    Set-Reg 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore' 'SystemRestorePointCreationFrequency' 0
    Enable-ComputerRestore -Drive "$env:SystemDrive\" -ErrorAction Stop
    Checkpoint-Computer -Description "Before CyberPatriot script $STAMP" -RestorePointType MODIFY_SETTINGS -ErrorAction Stop
    Log 'System Restore point created (run rstrui.exe to roll the whole system back)'
  } catch { Warn "Could not create a restore point: $($_.Exception.Message)" }
} else { Info 'Windows Server has no System Restore - relying on the file/registry backups below.' }

#------------------------------ FORENSICS SNAPSHOT ----------------------------
# Taken BEFORE anything changes, so the answers survive user deletion, quarantine and
# uninstalls. Everything in this block only READS.
Section 'Forensics snapshot (read-only, before any changes)'
Write-Host '   Collecting (1-3 minutes)...'
function FSec { param([string]$t) ''; "==================== $t ====================" }
function Write-ForensicsSnapshot {
  "FORENSICS SNAPSHOT - $(Get-Date)"
  "Host: $env:COMPUTERNAME   OS: $OS_NAME   Role: $role"
  'Taken before the hardening script changed anything. Use it to answer forensics questions.'

  FSec 'User accounts'
  try {
    if ($IsDC) { Get-ADUser -Filter * -Properties Enabled, PasswordLastSet, LastLogonDate, PasswordNeverExpires, Description, whenCreated |
        Format-Table SamAccountName, Enabled, PasswordLastSet, LastLogonDate, PasswordNeverExpires, whenCreated, Description -AutoSize }
    else { Get-LocalUser | Format-Table Name, Enabled, PasswordRequired, PasswordLastSet, LastLogon, Description, SID -AutoSize }
  } catch {}
  'Hidden from login screen (SpecialAccounts\UserList = 0): ' + ($HIDDEN_LOGIN -join ', ')

  FSec 'Group memberships (non-empty local groups)'
  if (-not $IsDC) {
    foreach ($g in @(Get-LocalGroup -ErrorAction SilentlyContinue)) {
      $m = @(Get-LocalGroupMembersSafe $g.Name)
      if ($m.Count) { "$($g.Name): " + (($m | ForEach-Object { if ($_.Orphan) { "$($_.Name) (ORPHANED SID)" } else { $_.Name } }) -join ', ') }
    }
  } else {
    foreach ($g in @(Get-ADGroup -Filter * | Sort-Object Name)) {
      $m = @(Get-ADGroupMember -Identity $g -ErrorAction SilentlyContinue)
      if ($m.Count) { "$($g.Name): " + (($m | ForEach-Object { $_.SamAccountName }) -join ', ') }
    }
  }

  FSec 'User profiles (folders) and last use'
  Get-CimInstance Win32_UserProfile | Where-Object { -not $_.Special } | Format-Table LocalPath, SID, LastUseTime -AutoSize
  FSec 'Logged in now'
  try { & quser.exe 2>$null } catch {}

  FSec 'Account / logon events from the Security log (newest first)'
  $ids = @{ 4720 = 'user created'; 4722 = 'user enabled'; 4724 = 'password reset'; 4725 = 'user disabled'; 4726 = 'user deleted'
            4728 = 'added to global group'; 4732 = 'added to local group'; 4738 = 'user changed'; 4740 = 'locked out'; 4625 = 'FAILED logon'; 1102 = 'AUDIT LOG CLEARED' }
  try {
    Get-WinEvent -FilterHashtable @{ LogName = 'Security'; Id = [int[]]@($ids.Keys) } -MaxEvents 300 -ErrorAction Stop | ForEach-Object {
      $x = [xml]$_.ToXml(); $d = @{}
      foreach ($n in $x.Event.EventData.Data) { $d[$n.Name] = $n.'#text' }
      '{0:yyyy-MM-dd HH:mm:ss}  {1,-5} {2,-22} target={3}  by={4}  {5}' -f $_.TimeCreated, $_.Id, $ids[$_.Id], $d['TargetUserName'], $d['SubjectUserName'], $d['MemberName']
    }
  } catch { '(no matching Security-log events, or the log is not readable)' }
  FSec 'Services installed / logs cleared (System log)'
  try {
    Get-WinEvent -FilterHashtable @{ LogName = 'System'; Id = 7045, 104 } -MaxEvents 100 -ErrorAction Stop | ForEach-Object {
      '{0:yyyy-MM-dd HH:mm:ss}  {1}  {2}' -f $_.TimeCreated, $_.Id, (($_.Message -split "`n")[0..3] -join ' | ')
    }
  } catch { '(none)' }

  FSec 'PowerShell command history (what users typed)'
  foreach ($pd in @(Get-ProfileDirs)) {
    $h = Join-Path $pd 'AppData\Roaming\Microsoft\Windows\PowerShell\PSReadLine\ConsoleHost_history.txt'
    if (Test-Path -LiteralPath $h) { "---------- $h  (modified $((Get-Item -LiteralPath $h -Force).LastWriteTime))"; Get-Content -LiteralPath $h -Tail 300 }
  }
  FSec 'Recently opened files (Recent folder shortcuts)'
  try {
    $wsh = New-Object -ComObject WScript.Shell
    foreach ($pd in @(Get-ProfileDirs)) {
      $r = Join-Path $pd 'AppData\Roaming\Microsoft\Windows\Recent'
      Get-ChildItem -LiteralPath $r -Filter *.lnk -Force -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 40 | ForEach-Object {
        '{0:yyyy-MM-dd HH:mm}  {1,-14} {2}' -f $_.LastWriteTime, (Split-Path $pd -Leaf), $wsh.CreateShortcut($_.FullName).TargetPath
      }
    }
  } catch {}
  FSec 'Recycle Bin contents (original path, deletion time)'
  foreach ($bin in @(Get-ChildItem -LiteralPath (Join-Path $env:SystemDrive '$Recycle.Bin') -Directory -Force -ErrorAction SilentlyContinue)) {
    foreach ($i in @(Get-ChildItem -LiteralPath $bin.FullName -Filter '$I*' -Force -ErrorAction SilentlyContinue)) {
      try {
        $b = [IO.File]::ReadAllBytes($i.FullName)
        $when = [DateTime]::FromFileTime([BitConverter]::ToInt64($b, 16))
        if ($b[0] -eq 2) { $len = [BitConverter]::ToInt32($b, 24); $orig = [Text.Encoding]::Unicode.GetString($b, 28, ($len * 2) - 2) }
        else { $orig = [Text.Encoding]::Unicode.GetString($b, 24, [Math]::Min(520, $b.Length - 24)).TrimEnd([char]0) }
        '{0:yyyy-MM-dd HH:mm}  sid={1}  {2}   (stored as {3})' -f $when, $bin.Name, $orig, ($i.FullName -replace '\\\$I', '\$R')
      } catch {}
    }
  }

  $uf = @(Get-UserDataFiles)
  FSec 'Files changed in the last 30 days - user folders and extra C:\ folders (newest first)'
  $uf | Where-Object { $_.LastWriteTime -gt (Get-Date).AddDays(-30) } | Sort-Object LastWriteTime -Descending | Select-Object -First 400 |
    ForEach-Object { '{0:yyyy-MM-dd HH:mm}  {1}' -f $_.LastWriteTime, $_.FullName }
  FSec 'Files in C:\Windows and System32 created/changed in the last 30 days (with signature status)'
  foreach ($d in @($env:WINDIR, "$env:WINDIR\System32", "$env:WINDIR\SysWOW64", "$env:WINDIR\Temp")) {
    Get-ChildItem -LiteralPath $d -File -Force -ErrorAction SilentlyContinue |
      Where-Object { $_.LastWriteTime -gt (Get-Date).AddDays(-30) -or $_.CreationTime -gt (Get-Date).AddDays(-30) } |
      Where-Object { $_.Extension -notmatch '(?i)^\.(log|etl|tmp|dat|evtx|blf|regtrans-ms|txt|xml|ini)$' } | Select-Object -First 100 |
      ForEach-Object { '{0:yyyy-MM-dd HH:mm}  {1,-12} {2}' -f $_.LastWriteTime, (Get-SigStatus $_.FullName).Status, $_.FullName }
  }
  FSec 'Hidden files in user folders'
  $uf | Where-Object { ($_.Attributes -band [IO.FileAttributes]::Hidden) -and $_.Name -notmatch '(?i)^(desktop\.ini|thumbs\.db|ntuser.*|.*\.regtrans-ms|.*\.blf|iconcache.*)$' } |
    Select-Object -First 200 | ForEach-Object { $_.FullName }
  FSec 'Alternate data streams (hidden content inside files)'
  foreach ($f in @($uf | Select-Object -First 4000)) {
    foreach ($st in @(Get-Item -LiteralPath $f.FullName -Stream * -ErrorAction SilentlyContinue | Where-Object { $_.Stream -notin ':$DATA', 'Zone.Identifier', 'SmartScreen' })) {
      $peek = ''; try { $peek = (Get-Content -LiteralPath $f.FullName -Stream $st.Stream -TotalCount 3 -ErrorAction Stop) -join ' | ' } catch {}
      if ($peek.Length -gt 200) { $peek = $peek.Substring(0, 200) }
      "$($f.FullName):$($st.Stream)  ($($st.Length) bytes)  $peek"
    }
  }
  FSec 'File hashes of user files (MD5 / SHA1 / SHA256)'
  foreach ($f in @($uf | Where-Object { $_.Length -lt 25MB } | Select-Object -First 300)) {
    "$($f.FullName)   ($($f.Length) bytes, modified $($f.LastWriteTime))"
    foreach ($alg in 'MD5', 'SHA1', 'SHA256') { try { '   {0,-6} {1}' -f $alg.ToLower(), (Get-FileHash -LiteralPath $f.FullName -Algorithm $alg -ErrorAction Stop).Hash.ToLower() } catch {} }
  }
  FSec 'Media & archives in user folders'
  $uf | Where-Object { $_.Extension -match '(?i)^\.(mp3|mp4|m4a|ogg|wav|flac|wma|aac|avi|mkv|mov|wmv|flv|zip|rar|7z|tar|gz|iso)$' } | Select-Object -First 200 | ForEach-Object { $_.FullName }

  FSec 'Installed programs'
  Get-InstalledPrograms | Sort-Object DisplayName | Format-Table DisplayName, Version, Publisher, InstallDate, InstallLocation -AutoSize
  FSec 'Store (Appx) apps'
  try { Get-AppxPackage -AllUsers -ErrorAction Stop | Where-Object { -not $_.IsFramework } | Sort-Object Name | ForEach-Object { $_.Name } } catch {}
  FSec 'Program run history (Prefetch, newest first)'
  Get-ChildItem -LiteralPath "$env:WINDIR\Prefetch" -Filter *.pf -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 150 |
    ForEach-Object { '{0:yyyy-MM-dd HH:mm}  {1}' -f $_.LastWriteTime, $_.Name }
  FSec 'USB storage devices ever connected'
  Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Enum\USBSTOR' -ErrorAction SilentlyContinue | ForEach-Object { $_.PSChildName }

  FSec 'Listening ports and the program behind each'
  $procs = @{}; Get-CimInstance Win32_Process | ForEach-Object { $procs[[int]$_.ProcessId] = $_ }
  Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue | Sort-Object LocalPort | ForEach-Object {
    $pp = $procs[[int]$_.OwningProcess]; 'TCP {0,-40} pid {1,-6} {2}' -f "$($_.LocalAddress):$($_.LocalPort)", $_.OwningProcess, $pp.ExecutablePath }
  Get-NetUDPEndpoint -ErrorAction SilentlyContinue | Sort-Object LocalPort | ForEach-Object {
    $pp = $procs[[int]$_.OwningProcess]; 'UDP {0,-40} pid {1,-6} {2}' -f "$($_.LocalAddress):$($_.LocalPort)", $_.OwningProcess, $pp.ExecutablePath }
  FSec 'Established network connections'
  Get-NetTCPConnection -State Established -ErrorAction SilentlyContinue | ForEach-Object {
    $pp = $procs[[int]$_.OwningProcess]; '{0,-28} -> {1,-28} pid {2,-6} {3}' -f "$($_.LocalAddress):$($_.LocalPort)", "$($_.RemoteAddress):$($_.RemotePort)", $_.OwningProcess, $pp.ExecutablePath }
  FSec 'Running processes (with command lines)'
  $procs.Values | Sort-Object ProcessId | ForEach-Object { '{0,-6} ppid {1,-6} {2}' -f $_.ProcessId, $_.ParentProcessId, $(if ($_.CommandLine) { $_.CommandLine } else { $_.Name }) }
  FSec 'Services (not disabled)'
  Get-CimInstance Win32_Service | Where-Object { $_.StartMode -ne 'Disabled' -or $_.State -eq 'Running' } | Sort-Object Name |
    Format-Table Name, State, StartMode, StartName, PathName -AutoSize
  FSec 'Scheduled tasks outside \Microsoft\'
  Get-ScheduledTask -ErrorAction SilentlyContinue | Where-Object { $_.TaskPath -notlike '\Microsoft\*' } | ForEach-Object {
    "$($_.TaskPath)$($_.TaskName)  [$($_.State)]  author=$($_.Author)  runs: " + (($_.Actions | ForEach-Object { "$($_.Execute) $($_.Arguments)" }) -join ' | ') }
  FSec 'Startup programs (Run keys + Startup folders)'
  Get-CimInstance Win32_StartupCommand -ErrorAction SilentlyContinue | Format-Table User, Location, Name, Command -AutoSize
  FSec 'Shares'
  Get-SmbShare -ErrorAction SilentlyContinue | Format-Table Name, Path, Description -AutoSize
  Get-SmbShare -ErrorAction SilentlyContinue | Where-Object { -not $_.Special } | ForEach-Object { Get-SmbShareAccess -Name $_.Name -ErrorAction SilentlyContinue } |
    Format-Table Name, AccountName, AccessControlType, AccessRight -AutoSize
  FSec 'Microsoft Defender settings & detections'
  try { Get-MpPreference | Select-Object Exclusion*, DisableRealtimeMonitoring, DisableBehaviorMonitoring, DisableIOAVProtection | Format-List } catch {}
  try { Get-MpThreatDetection | Format-Table InitialDetectionTime, ThreatID, Resources -AutoSize } catch {}
  FSec 'hosts file / DNS / proxy'
  Get-Content -LiteralPath "$env:WINDIR\System32\drivers\etc\hosts" -ErrorAction SilentlyContinue
  Get-DnsClientServerAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue | Format-Table InterfaceAlias, ServerAddresses -AutoSize
  & netsh.exe winhttp show proxy 2>$null
  FSec 'IP configuration'
  & ipconfig.exe /all 2>$null
  FSec 'Password policy (net accounts) / audit policy'
  & net.exe accounts 2>$null
  & auditpol.exe /get /category:* 2>$null
  FSec 'Installed Windows updates'
  try { Get-HotFix | Sort-Object InstalledOn -Descending | Format-Table HotFixID, Description, InstalledOn -AutoSize } catch {}
}
Write-ForensicsSnapshot 2>$null | Out-File -LiteralPath $FOR -Encoding UTF8 -Width 400
Log "Forensics snapshot saved: $FOR  (open it while you answer the forensics questions)"

#--------------------------------- BACKUPS ------------------------------------
Section 'Backups'
& secedit.exe /export /cfg "$BACKUP\secpol-before.inf" /quiet 2>&1 | Out-Null
& auditpol.exe /backup /file:"$BACKUP\auditpol-before.csv" 2>&1 | Out-Null
& netsh.exe advfirewall export "$BACKUP\firewall-before.wfw" 2>&1 | Out-Null
foreach ($k in @('HKLM\SOFTWARE\Policies', 'HKLM\SYSTEM\CurrentControlSet\Control\Lsa', 'HKLM\SYSTEM\CurrentControlSet\Services',
  'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon', 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options',
  'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Windows', 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run',
  'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce', 'HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run',
  'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies', 'HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server',
  'HKLM\SYSTEM\CurrentControlSet\Control\SecurityProviders', 'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager',
  'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer', 'HKLM\SOFTWARE\Microsoft\Command Processor')) { Backup-Reg $k }
Get-CimInstance Win32_Service | Select-Object Name, StartMode, State, PathName | Export-Csv -LiteralPath "$BACKUP\services-before.csv" -NoTypeInformation
if (Get-Command Get-MpPreference -ErrorAction SilentlyContinue) { try { Get-MpPreference | Export-Clixml -LiteralPath "$BACKUP\defender-before.xml" } catch {} }
Backup-File "$env:WINDIR\System32\drivers\etc\hosts"
$appcmd = Join-Path $env:WINDIR 'System32\inetsrv\appcmd.exe'
if (Test-Path -LiteralPath $appcmd) { & $appcmd add backup "CP-before-$STAMP" 2>&1 | Out-Null; Info "IIS configuration backed up (appcmd restore backup CP-before-$STAMP)" }
Set-Content -LiteralPath "$BACKUP\RESTORE.txt" -Encoding UTF8 -Value @"
How to undo parts of the CyberPatriot script (run in an ADMIN PowerShell):

  Security policy : secedit /configure /db C:\Windows\security\database\cp-restore.sdb /cfg "$BACKUP\secpol-before.inf"
  Audit policy    : auditpol /restore /file:"$BACKUP\auditpol-before.csv"
  Firewall        : netsh advfirewall import "$BACKUP\firewall-before.wfw"
  Registry area   : reg import "$BACKUP\reg\<file>.reg"
  A config file   : copy it back from $BACKUP\files\<drive>\<path>
  IIS             : C:\Windows\System32\inetsrv\appcmd.exe restore backup CP-before-$STAMP
  Quarantined file: move it back from $QUAR\files\<drive>\<path>
  Deleted task    : schtasks /create /xml "$QUAR\tasks\<name>.xml" /tn <name>
  Whole system    : rstrui.exe  (desktop Windows only - pick the 'Before CyberPatriot script' point)
"@
Log "Security policy, audit policy, firewall, services, registry and config files backed up to $BACKUP"

#--------------------------------- USERS --------------------------------------
Section 'Users & groups'
foreach ($u in $TO_CREATE) { if (New-CPUser $u) { Log "Created user $u (listed in README)" } else { Warn "Could not create user $u" } }
foreach ($u in $TO_DELETE) {
  if ($u -eq $MAIN_USER -or -not $u) { continue }
  if (Remove-CPUser $u) { Log "Deleted unauthorized user: $u (profile folder kept for forensics)" } else { Warn "Failed to delete user $u" }
}
foreach ($u in $TO_ENABLE) { if (Set-UserEnabled $u $true) { Log "Re-enabled authorized user $u" } }

# Built-in accounts
$guest = Get-BuiltinUser 501
if ($guest -and $guest.Enabled) { if (Set-UserEnabled (Get-UName $guest) $false) { Log 'Guest account disabled' } }
if (-not $IsDC) {
  foreach ($rid in 503, 504) { $b = Get-BuiltinUser $rid; if ($b -and $b.Enabled) { if (Set-UserEnabled $b.Name $false) { Log "Disabled built-in account $($b.Name)" } } }
}
$adm = Get-BuiltinUser 500
if ($adm -and $adm.Enabled -and $BUILTIN_ADMIN -ne $MAIN_USER) {
  if (Ask-YN "The built-in '$BUILTIN_ADMIN' account is ENABLED. Disable it? (yes unless the README says to use it)") {
    if (Set-UserEnabled $BUILTIN_ADMIN $false) { Log "Built-in $BUILTIN_ADMIN account disabled" }
  }
}
# Un-hide accounts hidden from the login screen
foreach ($h in $HIDDEN_LOGIN) { if (Remove-RegValue $SPECIAL_KEY $h) { Warn "Account '$h' was hidden from the login screen (SpecialAccounts\UserList) - un-hidden" } }

# Admin groups: only authorized admins (plus the built-in Administrator account)
foreach ($g in $ADMIN_GROUPS) {
  foreach ($m in @(Get-GroupUserMembers $g)) {
    if ($AUTH_ADMINS -contains $m -or $m -eq $BUILTIN_ADMIN) { continue }
    if (Remove-FromGroup $g $m) { Log "Removed $m from admin group '$(Get-SidName $g)'" }
  }
}
if (-not $IsDC) {
  $aname = Get-SidName $ADMIN_SID
  $gobj = [ADSI]"WinNT://$env:COMPUTERNAME/$aname,group"
  foreach ($m in @(Get-LocalGroupMembersSafe $aname)) {
    if ($m.Orphan) { try { $gobj.psbase.Invoke('Remove', $m.Path); Log "Removed orphaned SID $($m.Name) from Administrators" } catch {} }
    elseif (-not $m.IsLocal) { Review "Administrators group contains non-local principal $($m.Path) (domain account/group) - check the README" }
  }
} else {
  foreach ($g in $ADMIN_GROUPS) {
    foreach ($m in @(Get-ADGroupMember -Identity $g -ErrorAction SilentlyContinue | Where-Object { $_.objectClass -ne 'user' })) {
      Review "[!] Admin group '$(Get-SidName $g)' contains group '$($m.Name)' - its members are admins too; check them"
    }
  }
}
# Other privileged groups: standard users don't belong in them
$PRIV_GROUPS = @('S-1-5-32-551', 'S-1-5-32-547', 'S-1-5-32-556', 'S-1-5-32-580', 'S-1-5-32-578', 'S-1-5-32-569', 'S-1-5-32-562', 'S-1-5-32-579')
if ($IsDC) { $PRIV_GROUPS += @('S-1-5-32-548', 'S-1-5-32-549', 'S-1-5-32-550', "$DOMSID-520"); try { $PRIV_GROUPS += (Get-ADGroup 'DnsAdmins' -ErrorAction Stop).SID.Value } catch {} }
foreach ($g in $PRIV_GROUPS) {
  if (-not (Get-SidName $g)) { continue }
  foreach ($m in @(Get-GroupUserMembers $g)) {
    if ($AUTH_ADMINS -contains $m -or $m -eq $BUILTIN_ADMIN) { continue }
    if (Remove-FromGroup $g $m) { Log "Removed $m from privileged group '$(Get-SidName $g)'" }
  }
}
# Remote Desktop Users
foreach ($m in @(Get-GroupUserMembers 'S-1-5-32-555')) {
  if (-not $NEED_RDP -or $AUTH_ALL -notcontains $m) { if (Remove-FromGroup 'S-1-5-32-555' $m) { Log "Removed $m from Remote Desktop Users" } }
}
foreach ($u in $AUTH_ADMINS) {
  if (-not (Test-UserExists $u)) { continue }
  if ((@(foreach ($g in $ADMIN_GROUPS) { Get-GroupUserMembers $g }) -notcontains $u)) {
    if (Add-ToGroup $ADD_ADMIN_GROUP $u) { Log "Made $u an administrator ($(Get-SidName $ADD_ADMIN_GROUP))" } else { Warn "Could not add $u to $(Get-SidName $ADD_ADMIN_GROUP)" }
  }
}
if (-not $IsDC) { foreach ($u in $AUTH_ALL) { if (Test-UserExists $u) { Add-ToGroup 'S-1-5-32-545' $u | Out-Null } } }

# Groups the README asks for
foreach ($spec in $GROUP_SPECS) {
  $g = ($spec -split ':', 2)[0]; $members = @(); if ($spec -like '*:*') { $members = @((($spec -split ':', 2)[1]) -split ',' | Where-Object { $_ }) }
  if (-not $g) { continue }
  $isNew = $false
  try {
    if ($IsDC) { if (-not (Get-ADGroup -Filter "Name -eq '$g'")) { New-ADGroup -Name $g -GroupScope Global -ErrorAction Stop; $isNew = $true } }
    elseif (-not (Get-LocalGroup -Name $g -ErrorAction SilentlyContinue)) { New-LocalGroup -Name $g -ErrorAction Stop | Out-Null; $isNew = $true }
    if ($isNew) { Log "Created group $g" }
  } catch { Warn "Could not create group $g ($($_.Exception.Message))"; continue }
  $gsid = $null
  try { if ($IsDC) { $gsid = (Get-ADGroup -Identity $g).SID.Value } else { $gsid = (Get-LocalGroup -Name $g).SID.Value } } catch {}
  if (-not $gsid) { continue }
  foreach ($m in $members) {
    if (-not (Test-UserExists $m)) { Warn "Group ${g}: user '$m' doesn't exist - skipped"; continue }
    if (Add-ToGroup $gsid $m) { Log "Added $m to group $g" }
  }
  # custom (non-built-in) groups end up with EXACTLY the README's members
  if ($members.Count -and $gsid -notmatch '^S-1-5-32-') {
    foreach ($m in @(Get-GroupUserMembers $gsid)) { if ($members -notcontains $m) { if (Remove-FromGroup $gsid $m) { Log "Removed $m from group $g (not listed in README)" } } }
  }
}

# Passwords (set BEFORE the new policy so a history/age rule can't reject them)
$changed = @()
foreach ($u in $AUTH_ALL) {
  if (-not (Test-UserExists $u)) { continue }
  if ($u -eq $MAIN_USER -and -not $CHANGE_MAIN_PW) { continue }
  if (Set-CPPassword $u) { $changed += $u } else { Warn "Could not set password for $u (does the password contain the username?)" }
}
if ($changed.Count) { Log "Secure password set (never-expires OFF, can change) for: $($changed -join ', ')" }
# Your own account: clear "password never expires" only if that won't expire it on the spot
$mf = Get-PwFlags $MAIN_USER
if ($mf -and -not $CHANGE_MAIN_PW) {
  if ($mf.NotRequired) { if ($IsDC) { Set-ADUser $MAIN_USER -PasswordNotRequired $false } else { & net.exe user $MAIN_USER /passwordreq:yes 2>&1 | Out-Null }; Log "'Password not required' flag removed from $MAIN_USER" }
  if ($mf.NeverExpires) {
    $age = ((Get-Date) - $mf.LastSet).TotalDays
    if ($age -lt 80) {
      if ($IsDC) { Set-ADUser $MAIN_USER -PasswordNeverExpires $false } else { Set-LocalUser -Name $MAIN_USER -PasswordNeverExpires $false }
      Log "Cleared 'password never expires' on your account ($MAIN_USER)"
    } else { Warn "Your password is $([int]$age) days old: clearing 'password never expires' would expire it now. Change it (Ctrl+Alt+Del > Change a password), then untick it in lusrmgr.msc." }
  }
}
# Any other human account still flagged "password not required"
foreach ($u in @(Get-HumanUsers)) {
  $f = Get-PwFlags $u
  if ($f -and $f.NotRequired) {
    if ($IsDC) { Set-ADUser $u -PasswordNotRequired $false } else { & net.exe user $u /passwordreq:yes 2>&1 | Out-Null }
    Log "'Password not required' flag removed from $u"
  }
}
# Domain Controllers: Kerberos / AD account weaknesses
if ($IsDC) {
  foreach ($a in @(Get-ADUser -Filter * -Properties DoesNotRequirePreAuth, AllowReversiblePasswordEncryption, ServicePrincipalName, TrustedForDelegation)) {
    if ((Get-Rid $a.SID) -eq 502) { continue }   # krbtgt
    if ($a.DoesNotRequirePreAuth) { Set-ADAccountControl -Identity $a -DoesNotRequirePreAuth $false; Log "$($a.SamAccountName): Kerberos pre-authentication required again (AS-REP roasting fix)" }
    if ($a.AllowReversiblePasswordEncryption) { Set-ADUser -Identity $a -AllowReversiblePasswordEncryption $false; Log "$($a.SamAccountName): reversible password encryption off" }
    if ($a.ServicePrincipalName) { Review "SPN on user $($a.SamAccountName) (Kerberoastable - make sure its password is long): $($a.ServicePrincipalName -join ', ')" }
    if ($a.TrustedForDelegation) { Review "[!] User $($a.SamAccountName) is trusted for unconstrained delegation" }
  }
  foreach ($c in @(Get-ADComputer -Filter 'TrustedForDelegation -eq $true' -Properties PrimaryGroupID | Where-Object { $_.PrimaryGroupID -ne 516 })) {
    Review "[!] Computer $($c.Name) is trusted for unconstrained delegation (only DCs should be)"
  }
}
$acct = @(foreach ($u in @(Get-HumanUsers)) { $o = Get-UserObj $u; "$u  enabled=$($o.Enabled)" })
Review-Block 'Accounts after changes' ($acct + @("Admins: $(@(foreach ($g in $ADMIN_GROUPS) { Get-GroupUserMembers $g }) -join ', ')"))

#---------------------------- PASSWORD POLICY ---------------------------------
Section 'Password & lockout policy'
$PWPOL = [ordered]@{ MinimumPasswordAge = 1; MaximumPasswordAge = 90; MinimumPasswordLength = 12; PasswordComplexity = 1
                     PasswordHistorySize = 24; ClearTextPassword = 0; LockoutBadCount = 5; ResetLockoutCount = 30; LockoutDuration = 30 }
if ($IsDC) {
  try {
    Set-ADDefaultDomainPasswordPolicy -Identity $DOMAIN.DNSRoot -MinPasswordLength 12 -ComplexityEnabled $true -MaxPasswordAge (New-TimeSpan -Days 90) `
      -MinPasswordAge (New-TimeSpan -Days 1) -PasswordHistoryCount 24 -ReversibleEncryptionEnabled $false -LockoutThreshold 5 `
      -LockoutDuration (New-TimeSpan -Minutes 30) -LockoutObservationWindow (New-TimeSpan -Minutes 30) -ErrorAction Stop
    Log 'Domain password & lockout policy set'
  } catch { Warn "Could not set the domain password policy: $($_.Exception.Message)" }
  # The Default Domain Policy GPO re-applies its own values - make it agree
  if (Update-GpoTemplate '{31B2F340-016D-11D2-945F-00C04FB984F9}' 'System Access' $PWPOL) { Log 'Default Domain Policy GPO updated with the same values' }
} else {
  $body = @('[System Access]') + @($PWPOL.Keys | ForEach-Object { "$_ = $($PWPOL[$_])" }) + @('EnableGuestAccount = 0', 'LSAAnonymousNameLookup = 0', 'ForceLogoffWhenHourExpire = 1')
  Invoke-SecEdit 'SECURITYPOLICY' $body | Out-Null
}
$now = Get-SecPol
$bad = @($PWPOL.Keys | Where-Object { "$($now["System Access|$_"])" -ne "$($PWPOL[$_])" })
if ($bad.Count -and -not $IsDC) { Warn "Password policy values did not stick: $($bad -join ', ') (a domain Group Policy may override them)" }
else { Log 'Password policy: 12+ chars, complexity on, history 24, max age 90 / min age 1 day, no reversible encryption; lockout after 5 bad tries for 30 min' }
Info 'Unlock a locked account early with:  net user NAME /active:yes   (or lusrmgr.msc)'

#------------------------- USER RIGHTS ASSIGNMENT -----------------------------
Section 'User Rights Assignment (debug, take ownership, act as the OS, ...)'
$SVC_SID_RE = '^S-1-5-(80|82|83|90|96|99)-'
$RIGHTS = [ordered]@{
  SeTcbPrivilege                  = @{ N = 'Act as part of the operating system'; A = @() }
  SeCreateTokenPrivilege          = @{ N = 'Create a token object'; A = @() }
  SeTrustedCredManAccessPrivilege = @{ N = 'Access Credential Manager as a trusted caller'; A = @() }
  SeCreatePermanentPrivilege      = @{ N = 'Create permanent shared objects'; A = @() }
  SeLockMemoryPrivilege           = @{ N = 'Lock pages in memory'; A = @() }
  SeRelabelPrivilege              = @{ N = 'Modify an object label'; A = @() }
  SeSyncAgentPrivilege            = @{ N = 'Synchronize directory service data'; A = @() }
  SeDebugPrivilege                = @{ N = 'Debug programs'; A = @('S-1-5-32-544') }
  SeTakeOwnershipPrivilege        = @{ N = 'Take ownership of files or other objects'; A = @('S-1-5-32-544') }
  SeLoadDriverPrivilege           = @{ N = 'Load and unload device drivers'; A = @('S-1-5-32-544', 'S-1-5-32-550') }
  SeBackupPrivilege               = @{ N = 'Back up files and directories'; A = @('S-1-5-32-544', 'S-1-5-32-551', 'S-1-5-32-549') }
  SeRestorePrivilege              = @{ N = 'Restore files and directories'; A = @('S-1-5-32-544', 'S-1-5-32-551', 'S-1-5-32-549') }
  SeSecurityPrivilege             = @{ N = 'Manage auditing and security log'; A = @('S-1-5-32-544') }
  SeSystemEnvironmentPrivilege    = @{ N = 'Modify firmware environment values'; A = @('S-1-5-32-544') }
  SeManageVolumePrivilege         = @{ N = 'Perform volume maintenance tasks'; A = @('S-1-5-32-544') }
  SeRemoteShutdownPrivilege       = @{ N = 'Force shutdown from a remote system'; A = @('S-1-5-32-544', 'S-1-5-32-549') }
  SeEnableDelegationPrivilege     = @{ N = 'Enable accounts to be trusted for delegation'; A = @('S-1-5-32-544') }
  SeCreatePagefilePrivilege       = @{ N = 'Create a pagefile'; A = @('S-1-5-32-544') }
  SeSystemtimePrivilege           = @{ N = 'Change the system time'; A = @('S-1-5-32-544', 'S-1-5-19', 'S-1-5-32-549') }
  SeImpersonatePrivilege          = @{ N = 'Impersonate a client after authentication'; A = @('S-1-5-32-544', 'S-1-5-19', 'S-1-5-20', 'S-1-5-6', 'S-1-5-32-568') }
  SeAssignPrimaryTokenPrivilege   = @{ N = 'Replace a process level token'; A = @('S-1-5-19', 'S-1-5-20') }
  SeIncreaseQuotaPrivilege        = @{ N = 'Adjust memory quotas for a process'; A = @('S-1-5-32-544', 'S-1-5-19', 'S-1-5-20') }
  SeCreateGlobalPrivilege         = @{ N = 'Create global objects'; A = @('S-1-5-32-544', 'S-1-5-19', 'S-1-5-20', 'S-1-5-6') }
  SeRemoteInteractiveLogonRight   = @{ N = 'Allow log on through Remote Desktop Services'; A = @('S-1-5-32-544', 'S-1-5-32-555') }
}
$ur = Get-SecPol 'USER_RIGHTS'
function Get-RightEntries { param([string]$Priv) $raw = $ur["Privilege Rights|$Priv"]; if (-not $raw) { return @() }; return @($raw -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
$URCHANGES = [ordered]@{}
foreach ($priv in $RIGHTS.Keys) {
  $keep = @(); $badE = @()
  foreach ($e in @(Get-RightEntries $priv)) {
    $sid = Resolve-ToSid $e
    if ($sid -and ($RIGHTS[$priv].A -contains $sid -or $sid -match $SVC_SID_RE)) { $keep += $e } else { $badE += $e }
  }
  if (-not $badE.Count) { continue }
  $names = @($badE | ForEach-Object { Resolve-Display $_ })
  Write-Host "   $priv ($($RIGHTS[$priv].N)): granted to $($names -join ', ')" -ForegroundColor Yellow
  Review "[!] User right $priv ($($RIGHTS[$priv].N)) granted to: $($names -join ', ')"
  if (Ask-YN '   Take that right away from them?') { $URCHANGES[$priv] = ($keep -join ',') }
}
# Logon rights: Guests/anonymous must not log on; admins/users must not be DENIED (sabotage)
foreach ($priv in 'SeNetworkLogonRight', 'SeInteractiveLogonRight') {
  $e0 = @(Get-RightEntries $priv); $e1 = @($e0 | Where-Object { (Resolve-ToSid $_) -notin 'S-1-5-32-546', 'S-1-5-7' })
  if ($e1.Count -ne $e0.Count) { $URCHANGES[$priv] = ($e1 -join ','); Log "Removed Guests/Anonymous from $priv" }
}
$authSids = @($AUTH_ALL | ForEach-Object { Resolve-ToSid $_ } | Where-Object { $_ })
foreach ($priv in 'SeDenyNetworkLogonRight', 'SeDenyInteractiveLogonRight', 'SeDenyRemoteInteractiveLogonRight', 'SeDenyBatchLogonRight', 'SeDenyServiceLogonRight') {
  $e0 = @(Get-RightEntries $priv)
  $e1 = @($e0 | Where-Object { $s = Resolve-ToSid $_; -not ($s -in 'S-1-5-32-544', 'S-1-5-32-545', 'S-1-1-0', 'S-1-5-11', 'S-1-5-32-555' -or $authSids -contains $s) })
  if ($e1.Count -ne $e0.Count) { Warn "$priv was DENYING logon to admins/users/authorized accounts: $((@($e0 | Where-Object { $e1 -notcontains $_ }) | ForEach-Object { Resolve-Display $_ }) -join ', ') - removed" }
  if ($priv -in 'SeDenyNetworkLogonRight', 'SeDenyInteractiveLogonRight', 'SeDenyRemoteInteractiveLogonRight' -and -not (@($e1 | ForEach-Object { Resolve-ToSid $_ }) -contains 'S-1-5-32-546')) { $e1 += '*S-1-5-32-546' }
  if (($e1 -join ',') -ne ($e0 -join ',')) { $URCHANGES[$priv] = ($e1 -join ',') }
}
if ($URCHANGES.Count) {
  $body = @('[Privilege Rights]') + @($URCHANGES.Keys | ForEach-Object { "$_ = $($URCHANGES[$_])" })
  Invoke-SecEdit 'USER_RIGHTS' $body | Out-Null
  $ur = Get-SecPol 'USER_RIGHTS'
  $miss = @($URCHANGES.Keys | Where-Object { "$($ur["Privilege Rights|$_"])" -ne "$($URCHANGES[$_])" })
  if ($IsDC) {
    if (Update-GpoTemplate '{6AC1786C-016F-11D2-945F-00C04fB984F9}' 'Privilege Rights' $URCHANGES) { Log 'Default Domain Controllers Policy GPO updated with the same user rights' }
  } elseif ($miss.Count) { Warn "These user rights did not stick (domain GPO?): $($miss -join ', ')" }
  Log "User rights updated: $($URCHANGES.Keys -join ', ')"
} else { Info 'User rights look normal.' }

#---------------------------- SECURITY OPTIONS --------------------------------
Section 'Security options (UAC, NTLM, SMB signing, anonymous access, logon screen)'
$POL  = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'
$LSA  = 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa'
$SRV  = 'HKLM:\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters'
$WKS  = 'HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters'
$NETL = 'HKLM:\SYSTEM\CurrentControlSet\Services\Netlogon\Parameters'
$WL   = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon'
$WPOL = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows'
$SECOPTS = @(
  # UAC: on, prompt admins on the secure desktop, auto-deny standard users
  @($POL, 'EnableLUA', 1), @($POL, 'ConsentPromptBehaviorAdmin', 2), @($POL, 'ConsentPromptBehaviorUser', 0), @($POL, 'PromptOnSecureDesktop', 1),
  @($POL, 'FilterAdministratorToken', 1), @($POL, 'EnableInstallerDetection', 1), @($POL, 'EnableSecureUIAPaths', 1), @($POL, 'EnableVirtualization', 1),
  @($POL, 'LocalAccountTokenFilterPolicy', 0),
  # Logon screen: no last user name, Ctrl+Alt+Del required, 15-minute machine lock, legal notice
  @($POL, 'DontDisplayLastUserName', 1), @($POL, 'DisableCAD', 0), @($POL, 'InactivityTimeoutSecs', 900), @($POL, 'ShutdownWithoutLogon', 0),
  @($POL, 'LegalNoticeCaption', 'Authorized use only', 'String'),
  @($POL, 'LegalNoticeText', 'Authorized access only. All activity is logged and monitored. Disconnect now if you are not an authorized user.', 'String'),
  @($POL, 'DontDisplayNetworkSelectionUI', 1),
  @("$POL\Audit", 'ProcessCreationIncludeCmdLine_Enabled', 1),
  # Winlogon: no auto-logon, few cached logons, password-expiry warning
  @($WL, 'AutoAdminLogon', '0', 'String'), @($WL, 'CachedLogonsCount', '4', 'String'), @($WL, 'PasswordExpiryWarning', 14),
  @($WL, 'ScreenSaverGracePeriod', '5', 'String'), @($WL, 'AllocateDASD', '0', 'String'),
  # LSA: no blank-password network logons, no LM hashes, NTLMv2 only, no anonymous enumeration, LSA protection
  @($LSA, 'LimitBlankPasswordUse', 1), @($LSA, 'NoLMHash', 1), @($LSA, 'LmCompatibilityLevel', 5), @($LSA, 'RestrictAnonymous', 1),
  @($LSA, 'RestrictAnonymousSAM', 1), @($LSA, 'EveryoneIncludesAnonymous', 0), @($LSA, 'ForceGuest', 0), @($LSA, 'SCENoApplyLegacyAuditPolicy', 1),
  @($LSA, 'RunAsPPL', 1), @($LSA, 'restrictremotesam', 'O:BAG:BAD:(A;;RC;;;BA)', 'String'), @($LSA, 'UseMachineId', 1),
  @("$LSA\MSV1_0", 'NTLMMinClientSec', 537395200), @("$LSA\MSV1_0", 'NTLMMinServerSec', 537395200), @("$LSA\MSV1_0", 'allownullsessionfallback', 0),
  @('HKLM:\SYSTEM\CurrentControlSet\Control\SecurityProviders\WDigest', 'UseLogonCredential', 0),
  # SMB: signing required, no SMBv1, no null sessions, no plain-text passwords, no insecure guest logons
  @($SRV, 'RequireSecuritySignature', 1), @($SRV, 'EnableSecuritySignature', 1), @($SRV, 'RestrictNullSessAccess', 1), @($SRV, 'SMB1', 0),
  @($SRV, 'EnableForcedLogOff', 1), @($SRV, 'AutoDisconnect', 15), @($SRV, 'SmbServerNameHardeningLevel', 1),
  @($WKS, 'RequireSecuritySignature', 1), @($WKS, 'EnableSecuritySignature', 1), @($WKS, 'EnablePlainTextPassword', 0),
  @("$WPOL\LanmanWorkstation", 'AllowInsecureGuestAuth', 0),
  # Secure channel (domain)
  @($NETL, 'RequireSignOrSeal', 1), @($NETL, 'SealSecureChannel', 1), @($NETL, 'SignSecureChannel', 1), @($NETL, 'RequireStrongKey', 1),
  @($NETL, 'DisablePasswordChange', 0), @($NETL, 'MaximumPasswordAge', 30),
  # Kernel / session manager
  @('HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager', 'ProtectionMode', 1), @('HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager', 'SafeDllSearchMode', 1),
  @('HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel', 'DisableExceptionChainValidation', 0),
  # AutoPlay / AutoRun off
  @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer', 'NoDriveTypeAutoRun', 255),
  @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer', 'NoAutorun', 1), @("$WPOL\Explorer", 'NoAutoplayfornonVolume', 1),
  # Remote Assistance off
  @('HKLM:\SYSTEM\CurrentControlSet\Control\Remote Assistance', 'fAllowToGetHelp', 0), @('HKLM:\SYSTEM\CurrentControlSet\Control\Remote Assistance', 'fAllowFullControl', 0),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services', 'fAllowUnsolicited', 0), @('HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services', 'fAllowToGetHelp', 0),
  # Installer can't elevate; LLMNR off; ICS off; consumer junk off; telemetry minimal
  @("$WPOL\Installer", 'AlwaysInstallElevated', 0), @("$WPOL\Installer", 'EnableUserControl', 0),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\DNSClient', 'EnableMulticast', 0),
  @("$WPOL\Network Connections", 'NC_ShowSharedAccessUI', 0), @("$WPOL\CloudContent", 'DisableWindowsConsumerFeatures', 1),
  @("$WPOL\DataCollection", 'AllowTelemetry', 0),
  # PowerShell script-block logging; WinRM never basic/unencrypted
  @("$WPOL\PowerShell\ScriptBlockLogging", 'EnableScriptBlockLogging', 1),
  @("$WPOL\WinRM\Service", 'AllowBasic', 0), @("$WPOL\WinRM\Service", 'AllowUnencryptedTraffic', 0), @("$WPOL\WinRM\Service", 'DisableRunAs', 1),
  @("$WPOL\WinRM\Client", 'AllowBasic', 0), @("$WPOL\WinRM\Client", 'AllowUnencryptedTraffic', 0), @("$WPOL\WinRM\Client", 'AllowDigest', 0),
  # Printers: only admins install drivers (PrintNightmare)
  @('HKLM:\SYSTEM\CurrentControlSet\Control\Print\Providers\LanMan Print Services\Servers', 'AddPrinterDrivers', 1),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Printers\PointAndPrint', 'RestrictDriverInstallationToAdministrators', 1),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Printers\PointAndPrint', 'NoWarningNoElevationOnInstall', 0),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Printers\PointAndPrint', 'UpdatePromptSettings', 0),
  # Event log sizes (KB)
  @("$WPOL\EventLog\Application", 'MaxSize', 32768), @("$WPOL\EventLog\Security", 'MaxSize', 196608), @("$WPOL\EventLog\System", 'MaxSize', 32768),
  # SmartScreen for downloaded programs
  @("$WPOL\System", 'EnableSmartScreen', 1), @("$WPOL\System", 'ShellSmartScreenLevel', 'Block', 'String'),
  @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer', 'SmartScreenEnabled', 'RequireAdmin', 'String')
)
if ($IsDC) {
  $SECOPTS += @(@('HKLM:\SYSTEM\CurrentControlSet\Services\NTDS\Parameters', 'LDAPServerIntegrity', 2),
                @('HKLM:\SYSTEM\CurrentControlSet\Services\NTDS\Parameters', 'LdapEnforceChannelBinding', 1))
}
$before = $script:REG_CHANGES
foreach ($o in $SECOPTS) { $t = 'DWord'; if ($o.Count -gt 3) { $t = $o[3] }; Set-Reg $o[0] $o[1] $o[2] $t }
if (Remove-RegValue $WL 'DefaultPassword') { Warn 'A saved auto-logon password (Winlogon\DefaultPassword) was in the registry in plain text - removed' }
Set-RegNet 'HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters' 'NullSessionPipes' ([string[]]@()) 'MultiString' | Out-Null
Set-RegNet 'HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters' 'NullSessionShares' ([string[]]@()) 'MultiString' | Out-Null
try { Set-SmbServerConfiguration -EnableSMB1Protocol $false -RequireSecuritySignature $true -EnableSecuritySignature $true -Force -ErrorAction Stop } catch {}
try { Set-SmbClientConfiguration -RequireSecuritySignature $true -EnableSecuritySignature $true -Force -ErrorAction Stop } catch {}
Log "Security options applied ($($script:REG_CHANGES - $before) registry values changed): UAC on, NTLMv2 only, no LM hashes, SMB signing, no anonymous enumeration, LSA protection, AutoRun off, LLMNR off, 15-min lock, legal notice"
$RESTART_NEEDED = $true   # LSA protection / SMB / UAC changes apply after a reboot

# Per-user (HKCU) settings for every profile + the Default profile new users copy
Invoke-ForEachUserHive -IncludeDefault -Action {
  param($Root, $RegRoot, $User, $ProfilePath)
  $k = 'HKEY_USERS\' + $RegRoot.Substring(4)
  Set-RegNet "$k\Software\Policies\Microsoft\Windows\Control Panel\Desktop" 'ScreenSaveActive' '1' 'String' | Out-Null
  Set-RegNet "$k\Software\Policies\Microsoft\Windows\Control Panel\Desktop" 'ScreenSaverIsSecure' '1' 'String' | Out-Null
  Set-RegNet "$k\Software\Policies\Microsoft\Windows\Control Panel\Desktop" 'ScreenSaveTimeOut' '900' 'String' | Out-Null
  Set-RegNet "$k\Software\Policies\Microsoft\Windows\Installer" 'AlwaysInstallElevated' 0 'DWord' | Out-Null
  Set-RegNet "$k\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" 'NoDriveTypeAutoRun' 255 'DWord' | Out-Null
}
Log 'Per-user: password-protected screen saver after 15 min, AutoRun off, no elevated installs (all profiles + new users)'

#--------------------------------- AUDITING -----------------------------------
Section 'Audit policy (log successes AND failures)'
Run 'auditpol.exe' @('/set', '/category:*', '/success:enable', '/failure:enable') | Out-Null
# the two Filtering Platform subcategories flood the Security log - failures only
foreach ($g in '{0CCE9225-69AE-11D9-BED3-505054503030}', '{0CCE9226-69AE-11D9-BED3-505054503030}') { Run 'auditpol.exe' @('/set', "/subcategory:$g", '/success:disable', '/failure:enable') | Out-Null }
$noAudit = @(& auditpol.exe /get /category:* 2>$null | Select-String 'No Auditing').Count
foreach ($l in @(@('Security', 196608), @('Application', 32768), @('System', 32768), @('Windows PowerShell', 32768))) { & wevtutil.exe sl $l[0] "/ms:$($l[1] * 1024)" 2>&1 | Out-Null }
& wevtutil.exe sl 'Microsoft-Windows-PowerShell/Operational' /e:true 2>&1 | Out-Null
Log "Auditing on for all categories (success + failure); $noAudit subcategories left at 'No Auditing'; bigger event logs; PowerShell logging on"

#--------------------------------- FIREWALL -----------------------------------
Section 'Windows Defender Firewall'
foreach ($s in 'BFE', 'MpsSvc') { Set-SvcStart $s 'Automatic' | Out-Null; Start-Service -Name $s -ErrorAction SilentlyContinue }
foreach ($prof in 'DomainProfile', 'PrivateProfile', 'PublicProfile', 'StandardProfile') {
  $k = "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\$prof"
  if ((Get-RegValue $k 'EnableFirewall') -eq 0) { Set-Reg $k 'EnableFirewall' 1; Warn "The firewall was turned OFF through Group Policy ($prof) - turned back on" }
  if ((Get-RegValue $k 'DefaultInboundAction') -eq 0) { Set-Reg $k 'DefaultInboundAction' 1; Warn "Group Policy allowed all inbound traffic ($prof) - set to block" }
}
try {
  Set-NetFirewallProfile -Profile Domain, Private, Public -Enabled True -DefaultInboundAction Block -DefaultOutboundAction Allow -NotifyOnListen True `
    -AllowUnicastResponseToMulticast False -LogBlocked True -LogMaxSizeKilobytes 16384 -ErrorAction Stop
  Log 'Firewall ON for Domain/Private/Public: block inbound by default, allow outbound, log dropped packets'
} catch { Warn "Could not configure the firewall profiles: $($_.Exception.Message)" }
Review-Block 'Firewall rules BEFORE the script: see FORENSICS.txt / backup' @("netsh advfirewall import `"$BACKUP\firewall-before.wfw`" restores them")

function Set-FwGroup { param([string]$Group, [bool]$On)
  $r = @(Get-NetFirewallRule -DisplayGroup $Group -Direction Inbound -ErrorAction SilentlyContinue)
  if (-not $r.Count) { return }
  if ($On) { $r | Enable-NetFirewallRule -ErrorAction SilentlyContinue; Info "Firewall group '$Group' enabled" }
  else { $on1 = @($r | Where-Object { "$($_.Enabled)" -eq 'True' }); if ($on1.Count) { $on1 | Disable-NetFirewallRule -ErrorAction SilentlyContinue; Info "Firewall group '$Group' disabled ($($on1.Count) rule(s))" } }
}
function Add-CPRule { param([string]$Name, [string]$Proto, [string[]]$Ports)
  $dn = "CP-Allow $Name $Proto"
  Get-NetFirewallRule -DisplayName $dn -ErrorAction SilentlyContinue | Remove-NetFirewallRule -ErrorAction SilentlyContinue
  try { New-NetFirewallRule -DisplayName $dn -Direction Inbound -Action Allow -Protocol $Proto -LocalPort $Ports -Profile Any -ErrorAction Stop | Out-Null; Info "Firewall allows $Name ($Proto $($Ports -join ','))" }
  catch { Warn "Could not add firewall rule for $Name" }
}
Set-FwGroup 'Remote Desktop' $NEED_RDP; Set-FwGroup 'Remote Desktop (WebSocket)' $NEED_RDP
Set-FwGroup 'Remote Assistance' $false
if (-not $IsDC) { Set-FwGroup 'File and Printer Sharing' ($NEED_SMB -or $NEED_PRINT) }
Set-FwGroup 'Windows Remote Management' $NEED_WINRM
if (-not $IsServer) { foreach ($g in 'Remote Event Log Management', 'Remote Service Management', 'Remote Scheduled Tasks Management', 'Remote Volume Management', 'Windows Firewall Remote Management') { Set-FwGroup $g $false } }
if ($NEED_RDP) { $rp = Get-RegValue 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' 'PortNumber'; if (-not $rp) { $rp = 3389 }; Add-CPRule 'Remote Desktop' 'TCP' @("$rp"); Add-CPRule 'Remote Desktop' 'UDP' @("$rp") }
if ($NEED_SMB)  { Add-CPRule 'File sharing' 'TCP' @('445') }
if ($NEED_WEB)  { Add-CPRule 'Web server' 'TCP' @('80', '443') }
if ($NEED_FTP)  { Add-CPRule 'FTP server' 'TCP' @('21') }
if ($NEED_DNS)  { Add-CPRule 'DNS server' 'TCP' @('53'); Add-CPRule 'DNS server' 'UDP' @('53') }
if ($NEED_DHCP) { Add-CPRule 'DHCP server' 'UDP' @('67') }
if ($NEED_SSH)  { Add-CPRule 'OpenSSH' 'TCP' @('22') }
if ($NEED_MAIL) { Add-CPRule 'Mail server' 'TCP' @('25', '110', '143', '465', '587', '993', '995') }
if ($NEED_WINRM){ Add-CPRule 'WinRM' 'TCP' @('5985', '5986') }
if ($NEED_TELNET){ Add-CPRule 'Telnet' 'TCP' @('23') }
if ($NEED_SQL -and $DB_REMOTE) { Add-CPRule 'Database' 'TCP' @('1433', '3306', '5432') }
if (-not $NEED_SSH) { Get-NetFirewallRule -DisplayName 'OpenSSH*' -Direction Inbound -ErrorAction SilentlyContinue | Disable-NetFirewallRule -ErrorAction SilentlyContinue }

# Review the custom (non-Windows) inbound ALLOW rules
$okPorts = @()
if ($NEED_RDP) { $okPorts += '3389' }; if ($NEED_SMB -or $IsDC) { $okPorts += '445', '139' }; if ($NEED_WEB) { $okPorts += '80', '443', '8080' }
if ($NEED_FTP) { $okPorts += '20', '21' }; if ($NEED_SSH) { $okPorts += '22' }; if ($NEED_WINRM) { $okPorts += '5985', '5986' }; if ($NEED_TELNET) { $okPorts += '23' }
if ($NEED_SQL -and $DB_REMOTE) { $okPorts += '1433', '3306', '5432' }; if ($NEED_DNS) { $okPorts += '53' }
$BAD_PORTS = @('4444', '1337', '31337', '5555', '6666', '6667', '6969', '12345', '54321', '9999', '1234', '4433', '8888', '23', '21', '22', '3389', '5900', '5901', '5902', '5985', '5986', '445', '139', '1433', '3306', '5432', '80', '443', '8080') | Where-Object { $okPorts -notcontains $_ }
$pf = @{}; Get-NetFirewallPortFilter -All -PolicyStore PersistentStore -ErrorAction SilentlyContinue | ForEach-Object { $pf[$_.InstanceID] = $_ }
$af = @{}; Get-NetFirewallApplicationFilter -All -PolicyStore PersistentStore -ErrorAction SilentlyContinue | ForEach-Object { $af[$_.InstanceID] = $_ }
$custom = @(Get-NetFirewallRule -PolicyStore PersistentStore -Direction Inbound -Action Allow -Enabled True -ErrorAction SilentlyContinue |
  Where-Object { -not $_.DisplayGroup -and $_.DisplayName -notlike 'CP-Allow *' })
$fwList = @(); $fwHits = 0
foreach ($r in $custom) {
  $prog = "$($af[$r.InstanceID].Program)"; $ports = @($pf[$r.InstanceID].LocalPort | ForEach-Object { "$_" })
  $progX = [Environment]::ExpandEnvironmentVariables($prog)
  $fwList += "$($r.DisplayName)  program=$prog  ports=$($ports -join ',')"
  $why = @()
  if ($progX -and $progX -ne 'Any' -and $progX -ne 'System') {
    if (-not (Test-Path -LiteralPath $progX)) { $why += 'program no longer exists' }
    elseif ($progX -match $WRITABLE_RE) { $why += 'program in a user-writable folder' }
    if ((Split-Path $progX -Leaf) -match $TOOL_RE) { $why += 'hacking/backdoor tool' }
  }
  $hitPorts = @($ports | Where-Object { $BAD_PORTS -contains $_ })
  if ($hitPorts.Count) { $why += "opens backdoor-style / unneeded port(s) $($hitPorts -join ',')" }
  if (($progX -eq 'Any' -or -not $progX) -and ($ports -contains 'Any' -or -not $ports.Count)) { $why += 'allows ALL inbound traffic' }
  if (Is-Protected "$($r.DisplayName) $prog") { continue }
  if (-not $why.Count) { continue }
  $fwHits++
  Warn "Firewall rule '$($r.DisplayName)': $($why -join '; ')  (program=$prog ports=$($ports -join ','))"
  if (Ask-YN '   Disable this firewall rule?') { $r | Disable-NetFirewallRule -ErrorAction SilentlyContinue; Log "Disabled firewall rule '$($r.DisplayName)'" }
}
Review-Block 'Custom inbound ALLOW firewall rules (check each against the README)' $fwList
if (-not $fwHits) { Info 'No suspicious custom firewall rules.' }

#------------------------------ MICROSOFT DEFENDER ----------------------------
Section 'Microsoft Defender Antivirus & SmartScreen'
$avs = @()
if (-not $IsServer) { try { $avs = @(Get-CimInstance -Namespace root/SecurityCenter2 -ClassName AntiVirusProduct -ErrorAction Stop | ForEach-Object { $_.displayName }) } catch {} }
$thirdAV = @($avs | Where-Object { $_ -notmatch 'Windows Defender|Microsoft Defender' })
if ($thirdAV.Count) { Review "Third-party antivirus present: $($thirdAV -join ', ') (Defender may be in passive mode - that's normal)" }
# Policies an attacker sets to switch Defender off
$WDP = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender'
$offVals = @(@($WDP, 'DisableAntiSpyware'), @($WDP, 'DisableAntiVirus'), @($WDP, 'DisableRoutinelyTakingAction'), @($WDP, 'ServiceKeepAlive'),
  @("$WDP\Real-Time Protection", 'DisableRealtimeMonitoring'), @("$WDP\Real-Time Protection", 'DisableBehaviorMonitoring'),
  @("$WDP\Real-Time Protection", 'DisableOnAccessProtection'), @("$WDP\Real-Time Protection", 'DisableScanOnRealtimeEnable'),
  @("$WDP\Real-Time Protection", 'DisableIOAVProtection'), @("$WDP\Spynet", 'DisableBlockAtFirstSeen'))
foreach ($v in $offVals) {
  $cur = Get-RegValue $v[0] $v[1]
  if (($v[1] -eq 'ServiceKeepAlive' -and $cur -eq 0) -or ($v[1] -ne 'ServiceKeepAlive' -and $cur -eq 1)) {
    Remove-RegValue $v[0] $v[1] | Out-Null; Warn "Removed a policy that weakened Defender: $($v[1])=$cur"
  }
}
foreach ($t in 'Paths', 'Extensions', 'Processes', 'IpAddresses') {
  $k = "$WDP\Exclusions\$t"
  if (-not (Test-Path -LiteralPath $k)) { continue }
  $ex = @((Get-ItemProperty -LiteralPath $k).PSObject.Properties | Where-Object { $_.Name -notmatch '^PS(Path|ParentPath|ChildName|Drive|Provider)$' } | ForEach-Object { $_.Name })
  if (-not $ex.Count) { continue }
  Warn "Defender exclusions set by POLICY ($t): $($ex -join ', ')  (malware hides in excluded places)"
  if (Ask-YN '   Remove these exclusions?') { foreach ($x in $ex) { Remove-RegValue $k $x | Out-Null }; Log "Removed policy exclusions ($t)" }
}
if (Get-Command Set-MpPreference -ErrorAction SilentlyContinue) {
  Set-SvcStart 'WinDefend' 'Automatic' | Out-Null
  Start-Service WinDefend -ErrorAction SilentlyContinue
  $mp = $null; try { $mp = Get-MpPreference -ErrorAction Stop } catch {}
  if ($mp) {
    foreach ($pair in @(@('ExclusionPath', 'paths'), @('ExclusionExtension', 'extensions'), @('ExclusionProcess', 'processes'), @('ExclusionIpAddress', 'IP addresses'))) {
      $vals = @($mp.($pair[0]) | Where-Object { $_ -and $_ -notmatch '^N/A' })
      if (-not $vals.Count) { continue }
      Warn "Defender is told to IGNORE these $($pair[1]): $($vals -join ', ')"
      if (Ask-YN '   Remove these exclusions? (yes unless the README explains them)') {
        $hp = @{}; $hp[$pair[0]] = $vals
        try { Remove-MpPreference @hp -ErrorAction Stop; Log "Removed Defender exclusions ($($pair[1]))" } catch { Warn "Couldn't remove them (Tamper Protection?) - remove in Windows Security > Virus & threat protection > Exclusions" }
      }
    }
    $allowIds = @()
    for ($i = 0; $i -lt @($mp.ThreatIDDefaultAction_Ids).Count; $i++) { if ("$(@($mp.ThreatIDDefaultAction_Actions)[$i])" -in '6', 'Allow') { $allowIds += @($mp.ThreatIDDefaultAction_Ids)[$i] } }
    if ($allowIds.Count) { Warn "Defender was told to ALLOW threat IDs: $($allowIds -join ', ') - removing"; try { Remove-MpPreference -ThreatIDDefaultAction_Ids $allowIds -ErrorAction Stop } catch {} }
  }
  $mpSet = @(
    @{ DisableRealtimeMonitoring = $false }, @{ DisableBehaviorMonitoring = $false }, @{ DisableIOAVProtection = $false }, @{ DisableScriptScanning = $false },
    @{ DisableBlockAtFirstSeen = $false }, @{ DisableArchiveScanning = $false }, @{ DisableRemovableDriveScanning = $false }, @{ DisableEmailScanning = $false },
    @{ MAPSReporting = 'Advanced' }, @{ SubmitSamplesConsent = 'SendSafeSamples' }, @{ PUAProtection = 'Enabled' }, @{ EnableNetworkProtection = 'Enabled' },
    @{ CloudBlockLevel = 'High' }, @{ LowThreatDefaultAction = 'Quarantine' }, @{ ModerateThreatDefaultAction = 'Quarantine' },
    @{ HighThreatDefaultAction = 'Quarantine' }, @{ SevereThreatDefaultAction = 'Quarantine' }, @{ SignatureUpdateInterval = 4 })
  $okN = 0; foreach ($h in $mpSet) { try { Set-MpPreference @h -ErrorAction Stop; $okN++ } catch { Write-LogLine "    Set-MpPreference $($h.Keys) failed: $($_.Exception.Message)" } }
  Write-Host '   Updating Defender signatures...'
  try { Update-MpSignature -ErrorAction Stop; Info 'Defender signatures updated' } catch { Info 'Signature update failed (offline?) - Windows Update will retry' }
  try {
    $st = Get-MpComputerStatus -ErrorAction Stop
    Log "Defender: $okN/$($mpSet.Count) settings applied; real-time=$($st.RealTimeProtectionEnabled) antivirus=$($st.AntivirusEnabled) tamper-protection=$($st.IsTamperProtected)"
    if (-not $st.RealTimeProtectionEnabled -and -not $thirdAV.Count) { Warn 'Defender real-time protection is still OFF - turn it on in Windows Security > Virus & threat protection > Manage settings' }
  } catch { Warn 'Defender status unavailable (removed or replaced by another antivirus?)' }
} else { Warn 'Microsoft Defender cmdlets are not available on this system - make sure SOME antivirus is installed and on' }

#------------------------------ REMOTE ACCESS ---------------------------------
Section 'Remote access (Remote Desktop, WinRM, OpenSSH)'
$TS = 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server'
$TSP = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services'
if ($NEED_RDP) {
  Set-Reg $TS 'fDenyTSConnections' 0; Set-Reg $TSP 'fDenyTSConnections' 0
  foreach ($k in "$TS\WinStations\RDP-Tcp", $TSP) { Set-Reg $k 'UserAuthentication' 1; Set-Reg $k 'SecurityLayer' 2; Set-Reg $k 'MinEncryptionLevel' 3 }
  Set-Reg $TSP 'fPromptForPassword' 1; Set-Reg $TSP 'fEncryptRPCTraffic' 1; Set-Reg $TSP 'DeleteTempDirsOnExit' 1; Set-Reg $TSP 'fDisableCdm' 1
  Log 'Remote Desktop ON and hardened: Network Level Authentication, TLS, high encryption, always ask for password'
} elseif ($RDP_SESSION) {
  Warn 'You are connected over Remote Desktop - leaving RDP ON. Turn it off from the console if the README wants it off.'
} else {
  Set-Reg $TS 'fDenyTSConnections' 1; Set-Reg $TSP 'fDenyTSConnections' 1
  Log 'Remote Desktop turned OFF'
}
if (-not $NEED_WINRM -and -not $IsServer) { Stop-Service WinRM -Force -ErrorAction SilentlyContinue; if (Set-SvcStart 'WinRM' 'Disabled') { Log 'WinRM (PowerShell remoting) disabled' } }
elseif (-not $NEED_WINRM) { Info 'WinRM left running (Server Manager uses it locally); its firewall rules are off and Basic/unencrypted auth is blocked.' }

# OpenSSH Server
$SSHD_CONF = Join-Path $env:ProgramData 'ssh\sshd_config'
$SSHD_EXE = Join-Path $env:WINDIR 'System32\OpenSSH\sshd.exe'
function Set-SshdOption { param([string]$File, [string]$Key, [string]$Value)   # global scope only: before the first Match block
  $lines = @(Get-Content -LiteralPath $File); $out = New-Object System.Collections.Generic.List[string]
  $found = $false; $firstMatch = -1
  for ($i = 0; $i -lt $lines.Count; $i++) {
    $w = ($lines[$i].Trim() -split '\s+')[0]
    if ($w -ieq 'Match' -and $firstMatch -lt 0) { $firstMatch = $i }
    if ($firstMatch -lt 0 -and $w -ieq $Key) { if (-not $found) { $out.Add("$Key $Value"); $found = $true }; continue }
    $out.Add($lines[$i])
  }
  if (-not $found) { if ($firstMatch -ge 0) { $out.Insert($firstMatch, "$Key $Value") } else { $out.Add("$Key $Value") } }
  Write-TextNoBom $File $out.ToArray()
}
if ($NEED_SSH -and (Test-Path -LiteralPath $SSHD_CONF) -and (Test-Path -LiteralPath $SSHD_EXE)) {
  Backup-File $SSHD_CONF
  $opts = @(@('PermitEmptyPasswords', 'no'), @('PasswordAuthentication', 'yes'), @('PubkeyAuthentication', 'yes'), @('MaxAuthTries', '3'),
    @('LoginGraceTime', '60'), @('AllowTcpForwarding', 'no'), @('AllowAgentForwarding', 'no'), @('GatewayPorts', 'no'), @('PermitTunnel', 'no'),
    @('PermitUserEnvironment', 'no'), @('StrictModes', 'yes'), @('ClientAliveInterval', '300'), @('ClientAliveCountMax', '3'), @('LogLevel', 'VERBOSE'),
    @('MaxSessions', '4'), @('Ciphers', 'chacha20-poly1305@openssh.com,aes256-gcm@openssh.com,aes128-gcm@openssh.com,aes256-ctr,aes192-ctr,aes128-ctr'),
    @('MACs', 'hmac-sha2-512-etm@openssh.com,hmac-sha2-256-etm@openssh.com,hmac-sha2-512,hmac-sha2-256'))
  if ($SSH_ALLOWUSERS) { $opts += , @('AllowUsers', (($AUTH_ALL | ForEach-Object { $_.ToLower() }) -join ' ')) }
  $test = "$SSHD_CONF.cptest"; $applied = 0
  foreach ($o in $opts) {   # each option kept only if sshd still accepts the file with it
    Copy-Item -LiteralPath $SSHD_CONF -Destination $test -Force
    Set-SshdOption $test $o[0] $o[1]
    & $SSHD_EXE -t -f $test 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) { Copy-Item -LiteralPath $test -Destination $SSHD_CONF -Force; $applied++ } else { Write-LogLine "    sshd rejected: $($o[0]) $($o[1])" }
  }
  Remove-Item -LiteralPath $test -Force -ErrorAction SilentlyContinue
  Restart-Service sshd -ErrorAction SilentlyContinue; Start-Sleep 1
  if ((Get-Service sshd -ErrorAction SilentlyContinue).Status -eq 'Running') { Log "OpenSSH hardened ($applied options): no empty passwords, 3 tries, no forwarding/tunnels, strong ciphers" }
  else { Restore-File $SSHD_CONF; Restart-Service sshd -ErrorAction SilentlyContinue; Warn 'sshd would not start with the new config - rolled back' }
}
# authorized_keys = passwordless logins (Windows keeps admins' keys in ProgramData)
$akFiles = @()
$adminKeys = Join-Path $env:ProgramData 'ssh\administrators_authorized_keys'
if (Test-Path -LiteralPath $adminKeys) { $akFiles += $adminKeys }
foreach ($pd in @(Get-ProfileDirs)) { foreach ($n in 'authorized_keys', 'authorized_keys2') { $f = Join-Path $pd ".ssh\$n"; if (Test-Path -LiteralPath $f) { $akFiles += $f } } }
foreach ($akf in $akFiles) {
  $keys = @(Get-Content -LiteralPath $akf -ErrorAction SilentlyContinue | Where-Object { $_.Trim() -and $_ -notmatch '^\s*#' })
  if (-not $keys.Count) { continue }
  Write-Host "   $akf ($($keys.Count) key(s))" -ForegroundColor Yellow
  Review "--- SSH authorized_keys: $akf  ($($keys.Count) key(s) - each one can log in with NO password)"
  foreach ($k in $keys) { $tail = $k; if ($k.Length -gt 60) { $tail = '...' + $k.Substring($k.Length - 60) }; Review "      key: $tail" }
  if (Ask-YN "   Remove ALL SSH keys from $akf? (do this unless YOU put a key there)") {
    Backup-File $akf; Copy-Item -LiteralPath $akf -Destination (Join-Path $QUAR ((Get-RelPath $akf) -replace '\\', '_')) -Force
    Set-Content -LiteralPath $akf -Value '' -Encoding ASCII; Log "Cleared planted SSH keys from $akf (copy in $QUAR)"
  }
}

#--------------------------------- SERVICES -----------------------------------
Section 'Services'
$OFF = @('RemoteRegistry', 'SNMPTRAP', 'simptcp', 'SharedAccess', 'SSDPSRV', 'upnphost', 'RpcLocator', 'iprip', 'icssvc', 'irmon', 'LPDSVC',
         'sacsvr', 'HomeGroupListener', 'HomeGroupProvider', 'Browser', 'NetTcpPortSharing', 'MSFTPSVC', 'WMPNetworkSvc')
if (-not $IsServer) { $OFF += @('XblAuthManager', 'XblGameSave', 'XboxNetApiSvc', 'XboxGipSvc', 'Fax') }
if (-not $NEED_WEB)    { $OFF += @('W3SVC', 'WAS', 'IISADMIN', 'WMSVC', 'Apache*', 'nginx') }
if (-not $NEED_FTP)    { $OFF += @('FTPSVC', 'FileZilla Server', 'filezilla-server') }
if (-not $NEED_PRINT)  { $OFF += @('Spooler') }
if (-not $NEED_RDP -and -not $RDP_SESSION) { $OFF += @('TermService', 'SessionEnv', 'UmRdpService') }
if (-not $NEED_SSH)    { $OFF += @('sshd') }
if (-not $NEED_DNS -and $IsServer) { $OFF += @('DNS') }
if (-not $NEED_DHCP -and $IsServer) { $OFF += @('DHCPServer') }
if (-not $NEED_SQL)    { $OFF += @('MSSQLSERVER', 'MSSQL$*', 'SQLBrowser', 'SQLSERVERAGENT', 'SQLAgent$*', 'MySQL*', 'MariaDB*', 'postgresql*') }
if (-not $NEED_MAIL)   { $OFF += @('SMTPSVC', 'hMailServer') }
if (-not $NEED_TELNET) { $OFF += @('TlntSvr') }
foreach ($r in $SERVER_REMOVE) { $OFF += $r.Name }
Disable-Svc $OFF
foreach ($k in $SERVER_KEEP) { Review "Kept (README-required): $($k.Desc) ($($k.Name)) - check its configuration by hand." }

# ---- IIS web / FTP ----
if (($NEED_WEB -or $NEED_FTP) -and (Test-Path -LiteralPath $appcmd)) {
  function AppCmd { param([string[]]$A) $o = & $appcmd @A 2>&1; foreach ($l in $o) { Write-LogLine "    appcmd: $l" }; return $LASTEXITCODE }
  $bk = "CP-hardening-$STAMP"; AppCmd @('add', 'backup', $bk) | Out-Null
  $pre = 0; if ($NEED_WEB -and (Get-Service W3SVC -ErrorAction SilentlyContinue)) { $pre = Get-HttpStatus }
  if ($NEED_WEB) {
    AppCmd @('set', 'config', '/section:system.webServer/directoryBrowse', '/enabled:false', '/commit:apphost') | Out-Null
    AppCmd @('set', 'config', '/section:system.webServer/httpProtocol', "/-customHeaders.[name='X-Powered-By']", '/commit:apphost') | Out-Null
    AppCmd @('set', 'config', '/section:system.webServer/httpProtocol', "/+customHeaders.[name='X-Content-Type-Options',value='nosniff']", '/commit:apphost') | Out-Null
    AppCmd @('set', 'config', '/section:system.webServer/httpProtocol', "/+customHeaders.[name='X-Frame-Options',value='SAMEORIGIN']", '/commit:apphost') | Out-Null
    AppCmd @('set', 'config', '/section:system.webServer/security/requestFiltering', '/removeServerHeader:true', '/commit:apphost') | Out-Null
    AppCmd @('set', 'config', '/section:system.webServer/security/requestFiltering', "/+verbs.[verb='TRACE',allowed='false']", '/commit:apphost') | Out-Null
    AppCmd @('set', 'config', '/section:system.webServer/httpErrors', '/errorMode:DetailedLocalOnly', '/commit:apphost') | Out-Null
    AppCmd @('set', 'config', '/section:system.web/compilation', '/debug:false', '/commit:WEBROOT') | Out-Null
    AppCmd @('set', 'config', '/section:system.applicationHost/sites', '/siteDefaults.logFile.enabled:true', '/commit:apphost') | Out-Null
  }
  if ($NEED_FTP) {
    AppCmd @('set', 'config', '/section:system.applicationHost/sites', '/siteDefaults.ftpServer.security.authentication.anonymousAuthentication.enabled:false', '/commit:apphost') | Out-Null
    foreach ($site in @(& $appcmd list site /text:name 2>$null)) {
      AppCmd @('set', 'site', $site, '/ftpServer.security.authentication.anonymousAuthentication.enabled:false', '/ftpServer.security.authentication.basicAuthentication.enabled:true') | Out-Null
    }
  }
  $ok = $true
  if ($NEED_WEB -and (Get-Service W3SVC -ErrorAction SilentlyContinue)) {
    Restart-Service W3SVC -Force -ErrorAction SilentlyContinue; Start-Sleep 2
    $post = Get-HttpStatus
    if (((Get-Service W3SVC).Status -ne 'Running') -or ($pre -gt 0 -and $pre -lt 500 -and ($post -eq 0 -or $post -ge 500))) { $ok = $false }
  }
  if ($NEED_FTP -and (Get-Service FTPSVC -ErrorAction SilentlyContinue)) { Restart-Service FTPSVC -Force -ErrorAction SilentlyContinue; Start-Sleep 1; if ((Get-Service FTPSVC).Status -ne 'Running') { $ok = $false } }
  if ($ok) { Log 'IIS hardened: no directory listing, server/X-Powered-By headers hidden, security headers, TRACE blocked, no debug, anonymous FTP off' }
  else { AppCmd @('restore', 'backup', $bk) | Out-Null; Restart-Service W3SVC, FTPSVC -Force -ErrorAction SilentlyContinue; Warn 'IIS stopped working after hardening - restored its configuration' }
}
# ---- Apache (XAMPP / Apache Lounge) ----
if ($NEED_WEB) {
  foreach ($conf in @('C:\xampp\apache\conf\httpd.conf', 'C:\Apache24\conf\httpd.conf', "$env:ProgramFiles\Apache Software Foundation\Apache2.4\conf\httpd.conf")) {
    if (-not (Test-Path -LiteralPath $conf)) { continue }
    $httpd = Join-Path (Split-Path (Split-Path $conf)) 'bin\httpd.exe'
    Backup-File $conf
    Set-ConfLine $conf 'ServerTokens' 'Prod' ' '; Set-ConfLine $conf 'ServerSignature' 'Off' ' '; Set-ConfLine $conf 'TraceEnable' 'Off' ' '
    $lines = @(Get-Content -LiteralPath $conf | ForEach-Object {
      if ($_ -match '^\s*Options\s') { $l = $_ -replace '(?<=\s)\+?Indexes\b', ''; if ($l -match '^\s*Options\s*$') { $l = $l.TrimEnd() + ' None' }; $l } else { $_ } })
    Write-TextNoBom $conf $lines
    $valid = $true; if (Test-Path -LiteralPath $httpd) { & $httpd -t -f $conf 2>&1 | Out-Null; $valid = ($LASTEXITCODE -eq 0) }
    if ($valid) {
      foreach ($s in @(Get-CimInstance Win32_Service | Where-Object { $_.PathName -like "*$httpd*" })) { Restart-Service $s.Name -ErrorAction SilentlyContinue }
      Log "Apache ($conf): ServerTokens Prod, ServerSignature Off, TRACE off, directory listing off"
    } else { Restore-File $conf; Warn "Apache rejected the new $conf - rolled back" }
  }
  # ---- PHP ----
  $phpInis = @()
  foreach ($r in @('C:\php', 'C:\xampp\php', "$env:ProgramFiles\PHP", 'C:\tools', "${env:ProgramFiles(x86)}\PHP")) {
    if (Test-Path -LiteralPath $r) { $phpInis += @(Get-ChildItem -LiteralPath $r -Filter php.ini -Recurse -Depth 2 -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName }) }
  }
  foreach ($ini in $phpInis) {
    Backup-File $ini
    $pre = Get-HttpStatus
    foreach ($kv in @(@('expose_php', 'Off'), @('display_errors', 'Off'), @('allow_url_include', 'Off'), @('allow_url_fopen', 'Off'), @('log_errors', 'On'),
                      @('session.cookie_httponly', '1'), @('session.use_strict_mode', '1'))) { Set-ConfLine $ini $kv[0] $kv[1] }
    $cur = ''; foreach ($l in (Get-Content -LiteralPath $ini)) { if ($l -match '^\s*disable_functions\s*=\s*(.*)$') { $cur = $Matches[1].Trim('" '); break } }
    $merged = (@($cur -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ }) + @('exec', 'passthru', 'shell_exec', 'system', 'proc_open', 'popen', 'show_source') | Select-Object -Unique) -join ','
    Set-ConfLine $ini 'disable_functions' $merged
    foreach ($s in @(Get-Service -Name 'W3SVC', 'Apache*' -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Running' })) { Restart-Service $s.Name -Force -ErrorAction SilentlyContinue }
    Start-Sleep 2; $post = Get-HttpStatus
    if ($pre -gt 0 -and $pre -lt 500 -and ($post -eq 0 -or $post -ge 500)) { Restore-File $ini; Warn "The site broke after PHP hardening ($ini) - rolled back" }
    else { Log "PHP ($ini): expose_php/display_errors/allow_url_* off, web-shell functions disabled"; Review "PHP: exec/system/shell_exec/... disabled in $ini - if the README's web app needs one, remove it from disable_functions" }
  }
  $webRoots = @('C:\inetpub\wwwroot', 'C:\xampp\htdocs', 'C:\Apache24\htdocs') | Where-Object { Test-Path -LiteralPath $_ }
  $shells = @(); foreach ($wr in $webRoots) {
    $shells += @(Get-ChildItem -LiteralPath $wr -Recurse -File -Include *.php, *.asp, *.aspx, *.jsp -ErrorAction SilentlyContinue |
      Select-String -Pattern 'eval\(|base64_decode\(|shell_exec\(|passthru\(|system\(\$|Process\.Start|cmd\.exe|WScript\.Shell' -List -ErrorAction SilentlyContinue | ForEach-Object { "$($_.Path) : $($_.Line.Trim())" })
  }
  Review-Block 'Possible web shells in web roots (eval/base64_decode/system/cmd.exe)' $shells
}
# ---- MySQL / MariaDB ----
if ($NEED_SQL) {
  $myInis = @('C:\xampp\mysql\bin\my.ini') + @(Get-ChildItem -Path "$env:ProgramData\MySQL\*\my.ini", "$env:ProgramFiles\MariaDB*\data\my.ini" -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName })
  foreach ($ini in @($myInis | Where-Object { Test-Path -LiteralPath $_ })) {
    Backup-File $ini
    $vals = [ordered]@{ 'local-infile' = '0' }; if (-not $DB_REMOTE) { $vals['bind-address'] = '127.0.0.1' }
    Write-TextNoBom $ini (Set-IniLines @(Get-Content -LiteralPath $ini) 'mysqld' $vals '=')
    $svc = @(Get-CimInstance Win32_Service | Where-Object { $_.PathName -match '(?i)mysqld|mariadbd' -and $_.State -eq 'Running' })
    $bad = $false
    foreach ($s in $svc) { Restart-Service $s.Name -Force -ErrorAction SilentlyContinue; Start-Sleep 3; if ((Get-Service $s.Name).Status -ne 'Running') { $bad = $true } }
    if ($bad) { Restore-File $ini; foreach ($s in $svc) { Start-Service $s.Name -ErrorAction SilentlyContinue }; Warn "MySQL/MariaDB would not start with the new $ini - rolled back" }
    else { Log "MySQL/MariaDB ($ini): LOCAL INFILE off$(if (-not $DB_REMOTE) { ', listens on localhost only' })" }
  }
  Review '[!] Database: check for accounts with no password / remote root (MySQL: SELECT user,host FROM mysql.user;  SQL Server: disable the sa login, use Windows authentication).'
}
# ---- DNS Server ----
if ($NEED_DNS -and (Get-Command Get-DnsServerZone -ErrorAction SilentlyContinue)) {
  foreach ($z in @(Get-DnsServerZone -ErrorAction SilentlyContinue | Where-Object { -not $_.IsAutoCreated -and $_.ZoneType -eq 'Primary' -and $_.ZoneName -ne 'TrustAnchors' })) {
    try {
      if ("$($z.SecureSecondaries)" -eq 'TransferAnyServer') { Set-DnsServerPrimaryZone -Name $z.ZoneName -SecureSecondaries NoTransfer -ErrorAction Stop; Log "DNS zone $($z.ZoneName): zone transfers to ANY server blocked" }
      if ("$($z.DynamicUpdate)" -eq 'NonsecureAndSecure') {
        if ($z.IsDsIntegrated) { Set-DnsServerPrimaryZone -Name $z.ZoneName -DynamicUpdate Secure -ErrorAction Stop; Log "DNS zone $($z.ZoneName): dynamic updates now secure-only" }
        elseif (Ask-YN "DNS zone $($z.ZoneName) accepts INSECURE dynamic updates (anyone can change records). Turn dynamic updates off?") { Set-DnsServerPrimaryZone -Name $z.ZoneName -DynamicUpdate None -ErrorAction Stop; Log "DNS zone $($z.ZoneName): dynamic updates off" }
      }
    } catch { Warn "DNS zone $($z.ZoneName): $($_.Exception.Message)" }
  }
  try { Set-DnsServerCache -PollutionProtection $true -ErrorAction Stop; Info 'DNS cache pollution protection on' } catch {}
}
if ($NEED_DHCP) { Review 'DHCP Server kept - check scopes/options against the README by hand.' }
if ($NEED_MAIL) { Review '[!] Mail server kept - make sure it is not an open relay and requires authentication.' }

# ---- Shares ----
Section 'Network shares'
if ($NEED_SMB) {
  try { $sp = @{ EnableSMB1Protocol = $false; RequireSecuritySignature = $true; EnableSecuritySignature = $true; Force = $true }; if ($SMB_ENCRYPT) { $sp.EncryptData = $true; $sp.RejectUnencryptedAccess = $true }
        Set-SmbServerConfiguration @sp -ErrorAction Stop; Log "SMB server: SMBv1 off, signing required$(if ($SMB_ENCRYPT) { ', encryption required' })" } catch {}
}
$DEF_SHARES = '^(ADMIN\$|IPC\$|[A-Z]\$|print\$|NETLOGON|SYSVOL)$'
$shareInfo = @()
foreach ($sh in @(Get-SmbShare -ErrorAction SilentlyContinue | Where-Object { -not $_.Special -and $_.Name -notmatch $DEF_SHARES })) {
  if (Is-Protected "$($sh.Name) $($sh.Path)") { continue }
  $acc = @(Get-SmbShareAccess -Name $sh.Name -ErrorAction SilentlyContinue)
  $accTxt = ($acc | ForEach-Object { "$($_.AccountName)=$($_.AccessRight)" }) -join ', '
  $shareInfo += "$($sh.Name)  ->  $($sh.Path)   [$accTxt]"
  Write-Host "   Share '$($sh.Name)' -> $($sh.Path)   [$accTxt]" -ForegroundColor Yellow
  $q = "   Remove share '$($sh.Name)'? (yes unless the README needs it)"
  if ($NEED_SMB) { $q = "   Is share '$($sh.Name)' NOT required by the README? (y = remove it, n = keep it)" }
  if (Ask-YN $q) { try { Remove-SmbShare -Name $sh.Name -Force -ErrorAction Stop; Log "Removed share $($sh.Name) (the folder itself is untouched)" } catch { Warn "Could not remove share $($sh.Name)" }; continue }
  $open = @($acc | Where-Object { $_.AccessControlType -eq 'Allow' -and $_.AccessRight -in 'Full', 'Change' -and $_.AccountName -match '(?i)\\?(Everyone|Guest|Guests|ANONYMOUS LOGON)$' })
  if ($open.Count -and (Ask-YN "   '$($sh.Name)' gives Everyone/Guest write access. Change it to 'Authenticated Users: Change'?")) {
    foreach ($a in $open) { Revoke-SmbShareAccess -Name $sh.Name -AccountName $a.AccountName -Force -ErrorAction SilentlyContinue | Out-Null }
    Grant-SmbShareAccess -Name $sh.Name -AccountName 'Authenticated Users' -AccessRight Change -Force -ErrorAction SilentlyContinue | Out-Null
    Log "Share $($sh.Name): Everyone/Guest access removed, Authenticated Users can change"
  }
  try { Set-SmbShare -Name $sh.Name -FolderEnumerationMode AccessBased -Force -ErrorAction Stop } catch {}
}
Review-Block 'Shares found (check paths and permissions against the README)' $shareInfo

# ---- Critical services must be AUTOMATIC and RUNNING (attackers stop/disable them) ----
Section 'Critical services: enabled & running'
function Ensure-Running { param([string]$Desc, [string[]]$Pats)
  $cands = @(foreach ($pt in $Pats) { Get-Service -Name $pt -ErrorAction SilentlyContinue })
  if (-not $cands.Count) { Warn "README needs $Desc, but none of these services is installed: $($Pats -join ', ') - install it!"; return }
  $pick = $cands | Where-Object { $_.StartType -ne 'Disabled' } | Select-Object -First 1; if (-not $pick) { $pick = $cands[0] }
  if ($pick.StartType -ne 'Automatic') { Set-SvcStart $pick.Name 'Automatic' | Out-Null }
  Start-Service -Name $pick.Name -ErrorAction SilentlyContinue; Start-Sleep 1
  if ((Get-Service -Name $pick.Name).Status -eq 'Running') { Log "Critical service $Desc ($($pick.Name)) is Automatic and running" }
  else { Warn "Critical service $Desc ($($pick.Name)) would not start - check services.msc / Event Viewer" }
}
foreach ($c in $CRIT) { Ensure-Running $c.Desc $c.Pats }
foreach ($s in 'EventLog', 'MpsSvc', 'BFE', 'CryptSvc', 'Dnscache', 'Winmgmt') { Ensure-Running $s @($s) }
if (-not $CRIT.Count) { Info 'No README-critical services were listed.' }

# ---- Service programs: unquoted paths, programs in writable folders, backdoor services ----
Section 'Service audit (unquoted paths, odd program locations, backdoors)'
$svcHits = 0; $unsignedSvc = @()
foreach ($s in @(Get-CimInstance Win32_Service)) {
  if (-not $s.PathName -or (Is-Protected "$($s.Name) $($s.DisplayName) $($s.PathName)")) { continue }
  $sc = Split-CommandLine $s.PathName
  $exe = $sc.Exe
  # Unquoted path with spaces = any user who can write to C:\Program.exe etc. becomes SYSTEM
  if ($s.PathName -notmatch '^\s*"' -and $exe -match '\s' -and $exe -match '(?i)\.exe$' -and (Test-Path -LiteralPath $exe)) {
    $k = "HKLM:\SYSTEM\CurrentControlSet\Services\$($s.Name)"
    $raw = Get-RegValue $k 'ImagePath'
    if ($raw -and $raw -notmatch '^\s*"') {
      $idx = $raw.ToLower().IndexOf('.exe') + 4
      Set-Reg $k 'ImagePath' ('"' + $raw.Substring(0, $idx) + '"' + $raw.Substring($idx)) 'ExpandString'
      Log "Quoted the unquoted service path of $($s.Name) (privilege-escalation hole)"
    }
  }
  if ($PROTECTED_SVCS -contains $s.Name) { continue }
  $prob = Get-CommandProblem $s.PathName
  if (-not $prob) { continue }
  if ($prob.Level -ne 'high') { if ($prob.Why -notmatch 'not found') { $unsignedSvc += "$($s.Name): $($s.PathName)  ($($prob.Why))" }; continue }
  $svcHits++
  Warn "Suspicious service $($s.Name) ('$($s.DisplayName)', $($s.State), runs as $($s.StartName)): $($s.PathName)  [$($prob.Why)]"
  if (Ask-YN "   Stop it, delete the service$(if ($prob.Files.Count) { ' and quarantine ' + ($prob.Files -join ', ') })? (no if the README needs it)") {
    Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue
    & reg.exe export "HKLM\SYSTEM\CurrentControlSet\Services\$($s.Name)" (Join-Path $QUAR "service-$($s.Name).reg") /y 2>&1 | Out-Null
    & sc.exe delete $s.Name 2>&1 | Out-Null
    foreach ($f in $prob.Files) { Stop-ProcessesUsing $f; if (Quarantine-Item $f) { Log "Quarantined $f" } }
    Log "Removed backdoor service $($s.Name) (registry copy in $QUAR)"
  }
}
Review-Block 'Services running unsigned programs (usually third-party; verify each)' $unsignedSvc
if (-not $svcHits) { Info 'No backdoor-looking services found.' }

#------------------------------ WINDOWS FEATURES ------------------------------
Section 'Windows features (SMBv1, PowerShell 2.0, Telnet, TFTP, ...)'
$snmpKept = [bool]($SERVER_KEEP | Where-Object { $_.Name -eq 'SNMP' })
if ($IsServer) {
  $feat = @('FS-SMB1', 'PowerShell-V2', 'Telnet-Client', 'Telnet-Server', 'TFTP-Client', 'Simple-TCPIP')
  if (-not $NEED_WEB -and -not $NEED_FTP) { $feat += 'Web-Server' } elseif (-not $NEED_FTP) { $feat += 'Web-Ftp-Server' }
  if (-not $snmpKept) { $feat += 'SNMP-Service' }
  foreach ($f in $feat) {
    $wf = Get-WindowsFeature -Name $f -ErrorAction SilentlyContinue
    if ($wf -and $wf.Installed) {
      $r = Uninstall-WindowsFeature -Name $f -ErrorAction SilentlyContinue
      if ($r -and $r.Success) { Log "Removed Windows feature $f"; if ("$($r.RestartNeeded)" -eq 'Yes') { $RESTART_NEEDED = $true } } else { Warn "Could not remove feature $f" }
    }
  }
} else {
  $feat = @('SMB1Protocol', 'SMB1Protocol-Server', 'SMB1Protocol-Client', 'MicrosoftWindowsPowerShellV2Root', 'MicrosoftWindowsPowerShellV2', 'TelnetClient', 'TelnetServer', 'TFTP', 'SimpleTCP')
  if (-not $NEED_WEB -and -not $NEED_FTP) { $feat += 'IIS-WebServerRole' } elseif (-not $NEED_FTP) { $feat += 'IIS-FTPServer' }
  if (-not $snmpKept) { $feat += 'SNMP' }
  foreach ($f in $feat) {
    $wf = Get-WindowsOptionalFeature -Online -FeatureName $f -ErrorAction SilentlyContinue
    if ($wf -and "$($wf.State)" -eq 'Enabled') {
      $r = Disable-WindowsOptionalFeature -Online -FeatureName $f -NoRestart -ErrorAction SilentlyContinue
      if ($r) { Log "Turned off Windows feature $f"; if ($r.RestartNeeded) { $RESTART_NEEDED = $true } } else { Warn "Could not turn off feature $f" }
    }
  }
}

#--------------------------- PROHIBITED SOFTWARE ------------------------------
Section 'Prohibited software (hacking tools, P2P, remote control, games, adware)'
$BAD_SOFTWARE = @(
  @('hacking tool', '(?i)wireshark|\bnmap\b|zenmap|npcap|winpcap|cain\s*(&|and)\s*abel|\bcain\b|john the ripper|hashcat|thc.?hydra|metasploit|burp suite|owasp zap|zed attack proxy|ophcrack|l0phtcrack|angry ip scanner|advanced ip scanner|advanced port scanner|netstumbler|aircrack|ettercap|mimikatz|netcat|\bncat\b|cheat engine|softperfect network scanner|maltego|sqlmap|\bloic\b|\bhoic\b|brutus|rainbowcrack|nikto|armitage|bloodhound|passware|elcomsoft|passfab|lazagne|wifi password|network password recovery|nirsoft'),
  @('P2P / torrent', '(?i)torrent|deluge|vuze|frostwire|limewire|shareaza|emule|bitcomet|tixati|kazaa|bearshare|^ares\b|soulseek'),
  @('remote control', '(?i)teamviewer|anydesk|realvnc|vnc server|vnc viewer|tightvnc|ultravnc|tigervnc|rustdesk|ammyy|splashtop|logmein|screenconnect|connectwise control|radmin|dameware|nomachine|remote utilities|supremo|chrome remote desktop'),
  @('game', '(?i)\bsteam\b|epic games|minecraft|roblox|league of legends|fortnite|battle\.net|^origin$|\bea app\b|ubisoft connect|uplay|gog galaxy|riot (client|vanguard)|solitaire|candy crush|pinball|chess titans|minesweeper|itch\.io|valorant|overwatch'),
  @('adware / PUP', '(?i)ccleaner|driver booster|advanced systemcare|pc optimizer|mycleanpc|driver updater|ask toolbar|conduit|babylon|yontoo|superfish|sweetim|bonzi|wajam|search protect|webcompanion|reimage|segurazo|pc accelerate|bytefence|opencandy'),
  @('keylogger / spyware', '(?i)keylogger|spyrix|refog|revealer|kidlogger|ardamax|spytech|spector|mspy|flexispy|hoverwatch'),
  @('anonymizer / proxy', '(?i)tor browser|psiphon|ultrasurf|hotspot shield|hola vpn|freegate')
)
function Get-BadCategory { param([string]$Name)
  if (Is-Protected $Name) { return $null }
  foreach ($b in $BAD_SOFTWARE) { if ($Name -match $b[1]) { return $b[0] } }
  return $null
}
$REMOVED_PROGS = @()
$progs = @(Get-InstalledPrograms | Sort-Object DisplayName -Unique)
foreach ($p in $progs) {
  $cat = Get-BadCategory $p.DisplayName
  if (-not $cat) { continue }
  Write-Host "   [$cat] $($p.DisplayName) $($p.Version)  ($($p.Publisher))" -ForegroundColor Yellow
  Review "[!] Installed $cat`: $($p.DisplayName) $($p.Version) ($($p.Publisher))"
  if (-not (Ask-YN '   Uninstall it? (yes unless the README requires it)')) { Review '    (kept - confirm the README requires it)'; continue }
  if ($p.InstallLocation -and (Test-Path -LiteralPath $p.InstallLocation)) {
    foreach ($pr in @(Get-CimInstance Win32_Process | Where-Object { $_.ExecutablePath -and $_.ExecutablePath.StartsWith($p.InstallLocation, [StringComparison]::OrdinalIgnoreCase) })) { Stop-Process -Id $pr.ProcessId -Force -ErrorAction SilentlyContinue }
  }
  if (Uninstall-Program $p) { Log "Uninstalled $($p.DisplayName)"; $REMOVED_PROGS += $p.DisplayName }
  else { Warn "$($p.DisplayName) is still installed - remove it in Settings > Apps (or Control Panel > Programs), then re-check" }
}

# Programs installed only for one user (uTorrent, Steam, Discord-style installers put themselves in AppData)
Invoke-ForEachUserHive -Action {
  param($Root, $RegRoot, $User, $ProfilePath)
  $uk = "$Root\Software\Microsoft\Windows\CurrentVersion\Uninstall"
  foreach ($sub in @(Get-ChildItem -LiteralPath $uk -ErrorAction SilentlyContinue)) {
    $p = Get-ItemProperty -LiteralPath $sub.PSPath -ErrorAction SilentlyContinue
    if (-not $p.DisplayName) { continue }
    $cat = Get-BadCategory $p.DisplayName
    if (-not $cat) { continue }
    $dir = $p.InstallLocation
    if (-not $dir) { $sc = Split-CommandLine "$($p.UninstallString)"; if ($sc.Exe) { $dir = Split-Path $sc.Exe } }
    Write-Host "   [$cat] $($p.DisplayName)  (installed only for $User in $dir)" -ForegroundColor Yellow
    Review "[!] Per-user $cat for ${User}: $($p.DisplayName) ($dir)"
    if (-not (Ask-YN '   Remove it (stop it, quarantine its folder, delete its uninstall entry)?')) { continue }
    $deep = $dir -and ($dir.TrimEnd('\') -split '\\').Count -ge 6 -and $dir.StartsWith($ProfilePath, [StringComparison]::OrdinalIgnoreCase) -and (Test-Path -LiteralPath $dir)
    if ($deep) {
      foreach ($pr in @(Get-CimInstance Win32_Process | Where-Object { $_.ExecutablePath -and $_.ExecutablePath.StartsWith($dir, [StringComparison]::OrdinalIgnoreCase) })) { Stop-Process -Id $pr.ProcessId -Force -ErrorAction SilentlyContinue }
      Start-Sleep 1
      if (Quarantine-Item $dir) { Log "Quarantined $dir" }
    } else { Warn "Could not safely locate the folder of $($p.DisplayName) - delete it by hand" }
    & reg.exe delete "$RegRoot\Software\Microsoft\Windows\CurrentVersion\Uninstall\$($sub.PSChildName)" /f 2>&1 | Out-Null
    $script:REMOVED_PROGS += $p.DisplayName
    Log "Removed per-user program $($p.DisplayName) ($User)"
  }
}

# Store (Appx) games / consumer apps
$APPX_RE = '(?i)king\.com|solitaire|minecraft|roblox|candycrush|bubblewitch|marchofempires|asphalt|mahjong|sudoku|minesweeper|xboxapp|gamingapp|xboxgamingoverlay|xboxgameoverlay|spotify|disney|netflix|tiktok|facebook|twitter|instagram|hiddencity|farmville|royalrevolt|zynga|playtika|tiktok'
try {
  $appx = @(Get-AppxPackage -AllUsers -ErrorAction Stop | Where-Object { -not $_.IsFramework -and $_.Name -match $APPX_RE } | Sort-Object Name -Unique)
  if ($appx.Count) {
    Write-Host "Found $($appx.Count) Store app(s) that are games / consumer apps:" -ForegroundColor White
    $appx | ForEach-Object { Write-Host "   $($_.Name)" }
    Review-Block 'Store (Appx) games / consumer apps' @($appx | ForEach-Object { $_.Name })
    $ans = Ask-AEN 'Remove them (for all users and from the new-user image)?'
    foreach ($a in $appx) {
      if ($ans -eq 'n') { break }
      if ($ans -eq 'e' -and -not (Ask-YN "   Remove $($a.Name)?")) { continue }
      try { Remove-AppxPackage -Package $a.PackageFullName -AllUsers -ErrorAction Stop } catch { Remove-AppxPackage -Package $a.PackageFullName -ErrorAction SilentlyContinue }
      Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -eq $a.Name } | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Out-Null
      Log "Removed Store app $($a.Name)"
    }
  } else { Info 'No Store games / consumer apps found.' }
} catch { Info 'Store app check skipped (Appx not available).' }

# Portable tools copied in by hand (no installer): by file name, everywhere they usually hide
$toolRoots = @("$env:WINDIR\Temp", "$env:WINDIR\Tasks", "$env:SystemDrive\PerfLogs", "$env:SystemDrive\Intel") + @(Get-ExtraRootDirs) +
  @(Get-ChildItem -LiteralPath $env:ProgramData -Directory -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -notin 'Microsoft', 'Package Cache', 'regid.1991-06.com.microsoft' } | ForEach-Object { $_.FullName })
$tools = @(Get-UserDataFiles | Where-Object { $_.Name -match $TOOL_RE } | ForEach-Object { $_.FullName })
$tools += @(Get-FilesSafe -Roots $toolRoots -MaxDepth 6 -SkipPaths @($QUAR, $BACKROOT) | Where-Object { $_.Name -match $TOOL_RE } | ForEach-Object { $_.FullName })
foreach ($pd in @(Get-ProfileDirs)) { $tools += @(Get-FilesSafe -Roots @(Join-Path $pd 'AppData') -MaxDepth 6 | Where-Object { $_.Name -match $TOOL_RE } | ForEach-Object { $_.FullName }) }
foreach ($d in "$env:WINDIR\System32", "$env:WINDIR\SysWOW64", $env:WINDIR) {
  $tools += @(Get-ChildItem -LiteralPath $d -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -match $TOOL_RE -and (Get-SigStatus $_.FullName).Status -ne 'Valid' } | ForEach-Object { $_.FullName })
}
Quarantine-Files 'hacking / backdoor tools by file name (netcat, mimikatz, psexec, nmap, ...)' $tools

# Leftover program folders whose uninstaller is gone
$LEFT_RE = '(?i)^(nmap|wireshark|cain|john|hashcat|metasploit|ophcrack|npcap|winpcap|thc-hydra|hydra|netcat|burpsuite|zap|mimikatz|aircrack-ng|ettercap|angry ip scanner|teamviewer|anydesk|tor browser|utorrent|bittorrent|qbittorrent|steam|epic games|minecraft|roblox|cheat engine)$'
$left = @()
foreach ($pf in @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:ProgramData) + @(Get-ProfileDirs | ForEach-Object { Join-Path $_ 'AppData\Roaming'; Join-Path $_ 'AppData\Local'; Join-Path $_ 'AppData\Local\Programs' })) {
  if (-not $pf -or -not (Test-Path -LiteralPath $pf)) { continue }
  $left += @(Get-ChildItem -LiteralPath $pf -Directory -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -match $LEFT_RE } | ForEach-Object { $_.FullName })
}
Quarantine-Files 'leftover folders of hacking tools / P2P / remote-control / games' $left

#--------------------------- STARTUP PERSISTENCE ------------------------------
Section 'Startup programs (Run keys, Startup folders)'
$script:PERSIST_HITS = 0
function Test-RunKey { param([string]$Key, [string]$Owner)
  if (-not (Test-Path -LiteralPath $Key)) { return }
  $regKey = ConvertTo-RegExe $Key
  $props = @((Get-ItemProperty -LiteralPath $Key -ErrorAction SilentlyContinue).PSObject.Properties | Where-Object { $_.Name -notmatch '^PS(Path|ParentPath|ChildName|Drive|Provider)$' -and $_.Name -ne '(default)' })
  foreach ($pr in $props) {
    $cmd = "$($pr.Value)"
    Review "   startup [$Owner] $regKey : $($pr.Name) = $cmd"
    if (Is-Protected "$($pr.Name) $cmd") { continue }
    $prob = Get-CommandProblem $cmd
    if (-not $prob -or $prob.Level -ne 'high') { continue }
    $script:PERSIST_HITS++
    Warn "Suspicious startup entry ($Owner): $($pr.Name) = $cmd  [$($prob.Why)]"
    $extra = ''; if ($prob.Files.Count) { $extra = ' and stop/quarantine ' + ($prob.Files -join ', ') }
    if (Ask-YN "   Remove this startup entry$extra?") {
      & reg.exe delete $regKey /v $pr.Name /f 2>&1 | Out-Null
      foreach ($f in $prob.Files) { Stop-ProcessesUsing $f; if (Quarantine-Item $f) { Log "Quarantined $f" } }
      Log "Removed startup entry '$($pr.Name)' from $regKey"
    }
  }
}
foreach ($k in @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run', 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce',
  'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\RunOnce',
  'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer\Run', 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\RunServices',
  'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\RunServicesOnce')) { Test-RunKey $k 'all users' }
Invoke-ForEachUserHive -Action {
  param($Root, $RegRoot, $User, $ProfilePath)
  foreach ($sub in 'Software\Microsoft\Windows\CurrentVersion\Run', 'Software\Microsoft\Windows\CurrentVersion\RunOnce', 'Software\Microsoft\Windows\CurrentVersion\Policies\Explorer\Run') {
    Test-RunKey "$Root\$sub" $User
  }
  # other per-user autostart tricks
  $checks = @(
    @('Software\Microsoft\Windows NT\CurrentVersion\Windows', 'Load'), @('Software\Microsoft\Windows NT\CurrentVersion\Windows', 'Run'),
    @('Software\Microsoft\Windows NT\CurrentVersion\Winlogon', 'Shell'), @('Software\Microsoft\Command Processor', 'AutoRun'),
    @('Environment', 'UserInitMprLogonScript'))
  foreach ($c in $checks) {
    $v = "$(Get-RegValue "$Root\$($c[0])" $c[1])".Trim()
    if (-not $v -or (Is-Protected $v)) { continue }
    $script:PERSIST_HITS++
    Warn "Per-user autostart for ${User}: $($c[0])\$($c[1]) = $v (runs at every logon / every cmd.exe)"
    if (Ask-YN '   Remove it?') {
      & reg.exe delete "$RegRoot\$($c[0])" /v $c[1] /f 2>&1 | Out-Null
      $pb = Get-CommandProblem $v; if ($pb) { foreach ($f in $pb.Files) { Stop-ProcessesUsing $f; Quarantine-Item $f | Out-Null } }
      Log "Removed $($c[1]) autostart for $User"
    }
  }
  $scr = "$(Get-RegValue "$Root\Control Panel\Desktop" 'SCRNSAVE.EXE')"
  if ($scr -and $scr -notmatch '(?i)\.scr$') { Warn "Screen saver for $User is not a .scr file: $scr (screen-saver hijack)"; if (Ask-YN '   Remove it?') { & reg.exe delete "$RegRoot\Control Panel\Desktop" /v 'SCRNSAVE.EXE' /f 2>&1 | Out-Null } }
}
$startupItems = @()
foreach ($d in @("$env:ProgramData\Microsoft\Windows\Start Menu\Programs\StartUp") + @(Get-ProfileDirs | ForEach-Object { Join-Path $_ 'AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Startup' })) {
  $startupItems += @(Get-ChildItem -LiteralPath $d -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'desktop.ini' } | ForEach-Object { $_.FullName })
}
if ($startupItems.Count) {
  $wsh = New-Object -ComObject WScript.Shell
  foreach ($f in $startupItems) {
    if (Is-Protected $f) { continue }
    $target = $f; $cmd = $f
    if ($f -match '(?i)\.lnk$') { $sc = $wsh.CreateShortcut($f); $target = $sc.TargetPath; $cmd = "`"$($sc.TargetPath)`" $($sc.Arguments)" }
    $prob = Get-CommandProblem $cmd
    $why = 'program in a Startup folder'; if ($prob) { $why = $prob.Why }
    Review "   Startup folder: $f -> $cmd"
    if ($prob -and $prob.Level -eq 'high' -or $f -match '(?i)\.(bat|cmd|vbs|vbe|js|jse|wsf|ps1|hta|exe|scr)$') {
      $script:PERSIST_HITS++
      Warn "Startup-folder item $f -> $cmd  [$why]"
      if (Ask-YN '   Quarantine it (and what it runs, if suspicious)?') {
        if ($prob) { foreach ($x in $prob.Files) { Stop-ProcessesUsing $x; Quarantine-Item $x | Out-Null } }
        if (Quarantine-Item $f) { Log "Quarantined startup item $f" }
      }
    }
  }
}

Section 'Scheduled tasks'
$taskHits = 0
foreach ($t in @(Get-ScheduledTask -ErrorAction SilentlyContinue)) {
  $full = "$($t.TaskPath)$($t.TaskName)"
  if (Is-Protected $full) { continue }
  $cmdlines = @($t.Actions | Where-Object { $_.Execute } | ForEach-Object { "$($_.Execute) $($_.Arguments)".Trim() })
  if (-not $cmdlines.Count) { continue }
  if (Is-Protected ($cmdlines -join ' ')) { continue }
  $isMs = $t.TaskPath -like '\Microsoft\*'
  $probs = @($cmdlines | ForEach-Object { Get-CommandProblem $_ } | Where-Object { $_ })
  $high = @($probs | Where-Object { $_.Level -eq 'high' })
  $runsAsSystem = "$($t.Principal.UserId)" -match '(?i)SYSTEM|S-1-5-18'
  $hidden = [bool]$t.Settings.Hidden
  $flag = $high.Count -or (-not $isMs -and $probs.Count -and ($hidden -or $runsAsSystem))
  if (-not $flag) { continue }
  $taskHits++
  $why = ($probs | ForEach-Object { $_.Why }) -join '; '
  if ($hidden) { $why += '; hidden task' }; if ($runsAsSystem) { $why += '; runs as SYSTEM' }
  Warn "Suspicious scheduled task $full [$($t.State)]: $($cmdlines -join ' | ')  [$why]"
  $files = @($high | ForEach-Object { $_.Files } | Where-Object { $_ } | Sort-Object -Unique)
  $extra = ''; if ($files.Count) { $extra = ' and stop/quarantine ' + ($files -join ', ') }
  if (Ask-YN "   Delete this task$extra? (an XML copy is kept)") {
    try { Export-ScheduledTask -TaskName $t.TaskName -TaskPath $t.TaskPath | Set-Content -LiteralPath (Join-Path "$QUAR\tasks" (($full -replace '[\\/:*?"<>|]', '_') + '.xml')) -Encoding Unicode } catch {}
    Unregister-ScheduledTask -TaskName $t.TaskName -TaskPath $t.TaskPath -Confirm:$false -ErrorAction SilentlyContinue
    foreach ($f in $files) { Stop-ProcessesUsing $f; if (Quarantine-Item $f) { Log "Quarantined $f" } }
    Log "Deleted scheduled task $full"
  }
}
if (-not $taskHits) { Info 'No suspicious scheduled tasks.' }
Review-Block 'Background (BITS) download jobs - look for odd URLs' @(& bitsadmin.exe /list /allusers 2>$null)

Section 'WMI event subscriptions (fileless persistence)'
try {
  $cons = @(Get-CimInstance -Namespace root\subscription -ClassName __EventConsumer -ErrorAction Stop | Where-Object { $_.CimClass.CimClassName -in 'CommandLineEventConsumer', 'ActiveScriptEventConsumer' })
  $binds = @(Get-CimInstance -Namespace root\subscription -ClassName __FilterToConsumerBinding -ErrorAction SilentlyContinue)
  foreach ($c in $cons) {
    if (Is-Protected "$($c.Name)") { continue }
    $what = "$($c.CommandLineTemplate)$($c.ScriptText)"; if ($what.Length -gt 300) { $what = $what.Substring(0, 300) + '...' }
    Warn "WMI consumer '$($c.Name)' ($($c.CimClass.CimClassName)) runs: $what"
    if (Ask-YN '   Remove this WMI subscription (consumer + its bindings + filters)?') {
      foreach ($b in @($binds | Where-Object { "$($b.Consumer.Name)" -eq "$($c.Name)" })) {
        $fname = "$($b.Filter.Name)"
        Remove-CimInstance -InputObject $b -ErrorAction SilentlyContinue
        Get-CimInstance -Namespace root\subscription -ClassName __EventFilter -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq $fname } | Remove-CimInstance -ErrorAction SilentlyContinue
      }
      Remove-CimInstance -InputObject $c -ErrorAction SilentlyContinue
      Log "Removed WMI persistence '$($c.Name)'"
    }
  }
  if (-not $cons.Count) { Info 'No command-line/script WMI consumers.' }
} catch { Info 'WMI subscription check unavailable.' }

Section 'Hijacks: sticky keys, debuggers, Winlogon, AppInit, LSA, cmd AutoRun, profiles'
# Image File Execution Options "Debugger" = run something else instead (sethc.exe -> cmd.exe is the classic)
foreach ($base in 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows NT\CurrentVersion\Image File Execution Options') {
  foreach ($k in @(Get-ChildItem -LiteralPath $base -ErrorAction SilentlyContinue)) {
    $dbg = Get-RegValue $k.PSPath 'Debugger'
    if ($dbg -and -not (Is-Protected $dbg)) {
      Warn "IFEO debugger hijack: $($k.PSChildName) -> $dbg (runs instead of the real program)"
      if (Ask-YN '   Remove it?') { Remove-RegValue $k.PSPath 'Debugger' | Out-Null; Log "Removed IFEO debugger for $($k.PSChildName)" }
    }
    $gf = Get-RegValue $k.PSPath 'GlobalFlag'
    if ($gf -and ([int]$gf -band 0x200)) { Warn "Silent-process-exit monitor flag set on $($k.PSChildName) (persistence trick)"; if (Ask-YN '   Clear it?') { Remove-RegValue $k.PSPath 'GlobalFlag' | Out-Null } }
  }
}
foreach ($k in @(Get-ChildItem -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SilentProcessExit' -ErrorAction SilentlyContinue)) {
  $mon = Get-RegValue $k.PSPath 'MonitorProcess'
  if ($mon) { Warn "SilentProcessExit: when $($k.PSChildName) exits, $mon runs"; if (Ask-YN '   Remove it?') { Remove-Item -LiteralPath $k.PSPath -Recurse -Force -ErrorAction SilentlyContinue; Log "Removed SilentProcessExit entry $($k.PSChildName)" } }
}
# Accessibility programs replaced by cmd.exe / powershell.exe (log-in-screen backdoor)
$shellHashes = @(foreach ($n in 'cmd.exe', 'powershell.exe', 'explorer.exe', 'taskmgr.exe') { try { (Get-FileHash -LiteralPath "$env:WINDIR\System32\$n" -Algorithm SHA256).Hash } catch {} })
foreach ($b in 'sethc.exe', 'utilman.exe', 'osk.exe', 'Narrator.exe', 'Magnify.exe', 'DisplaySwitch.exe', 'AtBroker.exe') {
  $p = "$env:WINDIR\System32\$b"
  if (-not (Test-Path -LiteralPath $p)) { continue }
  $h = (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash
  $orig = "$((Get-Item -LiteralPath $p).VersionInfo.OriginalFilename)"
  $bad = ($shellHashes -contains $h) -or ((Get-SigStatus $p).Status -ne 'Valid') -or ($orig -and $orig -notmatch [regex]::Escape(($b -replace '\.exe$', '')))
  if (-not $bad) { continue }
  Warn "$p has been REPLACED (original name '$orig') - classic login-screen backdoor"
  if (Ask-YN '   Restore the real file with System File Checker?') {
    Copy-Item -LiteralPath $p -Destination (Join-Path $QUAR "replaced-$b") -Force -ErrorAction SilentlyContinue
    & sfc.exe "/scanfile=$p" 2>&1 | Out-Null
    $h2 = (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash
    if ($h2 -ne $h) { Log "Restored original $b" } else { Warn "sfc could not restore $b - run: DISM /Online /Cleanup-Image /RestoreHealth, then sfc /scannow" }
  }
}
# Winlogon Shell / Userinit
$WLk = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon'
$ui = "$(Get-RegValue $WLk 'Userinit')"
if ($ui -and $ui.Trim().TrimEnd(',') -notmatch '(?i)^(c:\\windows\\system32\\)?userinit(\.exe)?$') {
  Warn "Winlogon Userinit runs extra programs at every logon: $ui"
  if (Ask-YN '   Reset it to the default (userinit.exe only)?') { Set-Reg $WLk 'Userinit' "$env:WINDIR\system32\userinit.exe," 'String'; Log 'Winlogon Userinit reset' }
}
$sh = "$(Get-RegValue $WLk 'Shell')"
if (-not $SERVER_CORE -and $sh -and $sh.Trim() -notmatch '(?i)^explorer(\.exe)?$') {
  Warn "Winlogon Shell is not explorer.exe: $sh"
  if (Ask-YN '   Reset it to explorer.exe?') { Set-Reg $WLk 'Shell' 'explorer.exe' 'String'; Log 'Winlogon Shell reset to explorer.exe' }
}
# AppInit_DLLs: DLLs loaded into every GUI program
foreach ($k in 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Windows', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows NT\CurrentVersion\Windows') {
  $a = "$(Get-RegValue $k 'AppInit_DLLs')".Trim()
  if ($a -and -not (Is-Protected $a)) {
    Warn "AppInit_DLLs loads into every program: $a"
    if (Ask-YN '   Clear it?') { Set-Reg $k 'AppInit_DLLs' '' 'String'; Set-Reg $k 'LoadAppInit_DLLs' 0; Log "Cleared AppInit_DLLs ($k)" }
  }
}
# LSA packages: a password-stealing DLL can sit here (e.g. mimilib)
$lsaDefault = @('', 'msv1_0', 'kerberos', 'schannel', 'wdigest', 'tspkg', 'pku2u', 'scecli', 'rassfm', 'cloudap', 'negoexts', 'livessp')
$lsaOdd = @()
foreach ($v in 'Authentication Packages', 'Notification Packages', 'Security Packages') {
  foreach ($e in @(Get-RegValue 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa' $v)) { if ("$e".Trim('"').ToLower() -notin $lsaDefault) { $lsaOdd += "$v = $e" } }
}
foreach ($e in @(Get-RegValue 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa\OSConfig' 'Security Packages')) { if ("$e".Trim('"').ToLower() -notin $lsaDefault) { $lsaOdd += "OSConfig Security Packages = $e" } }
if ($lsaOdd.Count) { foreach ($o in $lsaOdd) { Warn "Non-standard LSA package: $o (could capture passwords) - remove it in regedit if you don't recognize it" } }
# cmd.exe AutoRun (runs before every command prompt)
$car = "$(Get-RegValue 'HKLM:\SOFTWARE\Microsoft\Command Processor' 'AutoRun')"
if ($car) { Warn "cmd.exe AutoRun (all users) runs: $car"; if (Ask-YN '   Remove it?') { Remove-RegValue 'HKLM:\SOFTWARE\Microsoft\Command Processor' 'AutoRun' | Out-Null; Log 'Removed cmd.exe AutoRun' } }
# The hosts file location itself can be redirected
$dbp = "$(Get-RegValue 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' 'DataBasePath')"
if ($dbp -and $dbp -notmatch '(?i)^%SystemRoot%\\System32\\drivers\\etc$|^c:\\windows\\system32\\drivers\\etc$') {
  Warn "Windows reads its hosts file from a non-standard folder: $dbp"
  if (Ask-YN '   Reset it to the default folder?') { Set-Reg 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' 'DataBasePath' '%SystemRoot%\System32\drivers\etc' 'ExpandString' }
}
# PowerShell profiles run every time PowerShell starts - they are rare on a clean machine
$psProfiles = @("$env:WINDIR\System32\WindowsPowerShell\v1.0\profile.ps1", "$env:WINDIR\System32\WindowsPowerShell\v1.0\Microsoft.PowerShell_profile.ps1",
                "$env:WINDIR\SysWOW64\WindowsPowerShell\v1.0\profile.ps1", "$env:ProgramFiles\PowerShell\7\profile.ps1")
foreach ($pd in @(Get-ProfileDirs)) { foreach ($n in 'WindowsPowerShell', 'PowerShell') { foreach ($f in 'profile.ps1', 'Microsoft.PowerShell_profile.ps1', 'Microsoft.PowerShellISE_profile.ps1') { $psProfiles += Join-Path $pd "Documents\$n\$f" } } }
foreach ($f in $psProfiles) {
  if (-not (Test-Path -LiteralPath $f) -or (Is-Protected $f)) { continue }
  $act = @(Get-Content -LiteralPath $f -ErrorAction SilentlyContinue | Where-Object { $_.Trim() -and $_ -notmatch '^\s*#' })
  if (-not $act.Count) { continue }
  $sus = @($act | Where-Object { $_ -match $SUSP_CMD -or $_ -match '(?i)set-alias|new-alias|function\s+(get-|remove-|stop-|set-)' })
  Warn "PowerShell profile $f runs code at every PowerShell start$(if ($sus.Count) { ' - includes suspicious lines' })"
  $act | Select-Object -First 10 | ForEach-Object { Write-Host "        $_" }
  if (Ask-YN '   Quarantine this profile?') { if (Quarantine-Item $f) { Log "Quarantined PowerShell profile $f" } }
}
# Local Group Policy startup/logon scripts
$gpScripts = @()
foreach ($d in "$env:WINDIR\System32\GroupPolicy\Machine\Scripts", "$env:WINDIR\System32\GroupPolicy\User\Scripts") {
  $gpScripts += @(Get-FilesSafe -Roots @($d) -MaxDepth 3 | Where-Object { $_.Name -notmatch '(?i)^(ps)?scripts\.ini$' } | ForEach-Object { $_.FullName })
}
Quarantine-Files 'local Group Policy startup/logon scripts (they run as SYSTEM or at every logon)' $gpScripts
if (-not $script:PERSIST_HITS) { Info 'No suspicious Run-key / Startup-folder / per-user autostart entries.' }

#---------------------- BACKDOOR PROCESSES & PORTS ----------------------------
Section 'Backdoor processes & listening ports'
Write-Host '   Each hit is shown with the reason. Only say yes to things you recognize as malicious'
Write-Host '   (a program in a user folder, netcat, a hidden PowerShell, something listening on an odd port).'
$LISTEN = @{}
foreach ($c in @(Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue)) { $LISTEN[[int]$c.OwningProcess] += "TCP $($c.LocalAddress):$($c.LocalPort), " }
foreach ($c in @(Get-NetUDPEndpoint -ErrorAction SilentlyContinue)) { $LISTEN[[int]$c.OwningProcess] += "UDP $($c.LocalAddress):$($c.LocalPort), " }
$svcByPid = @{}; foreach ($s in @(Get-CimInstance Win32_Service | Where-Object { $_.ProcessId })) { $svcByPid[[int]$s.ProcessId] += @($s.Name) }
$portLines = @()
$allProcs = @(Get-CimInstance Win32_Process)
$byPid = @{}; foreach ($pr in $allProcs) { $byPid[[int]$pr.ProcessId] = $pr }
foreach ($id in @($LISTEN.Keys)) {
  $pr = $byPid[$id]; $exe = "$($pr.ExecutablePath)"; $tag = ''
  if ($exe -and (Get-SigStatus $exe).Status -ne 'Valid') { $tag = '   <-- NOT signed' }
  $portLines += ('pid {0,-6} {1,-50} {2}{3}' -f $id, $exe, $LISTEN[$id].TrimEnd(', '), $tag)
}
Review-Block 'Listening ports and the program behind each (forensics often asks about these)' $portLines
$nflag = 0
foreach ($pr in $allProcs) {
  $id = [int]$pr.ProcessId
  if ($id -le 4 -or $id -eq $PID -or $SAFE_PID.ContainsKey($id) -or -not $pr.ExecutablePath) { continue }
  $exe = $pr.ExecutablePath; $cmd = "$($pr.CommandLine)"
  if (Is-Protected "$exe $cmd") { continue }
  $why = @(); $files = @()
  $leaf = Split-Path $exe -Leaf
  $r = Test-SuspiciousFile $exe
  if ($r -and $r.Level -eq 'high') { $why += $r.Why; $files += $exe }
  if ($leaf -match $NETCAT_RE) { $why += 'netcat/socat (backdoor tool)'; $files += $exe }
  if ($leaf -match $INTERP_RE) {
    $pb = Get-CommandProblem $cmd
    if ($pb -and $pb.Level -eq 'high') { $why += $pb.Why; $files += $pb.Files }
    elseif ($LISTEN.ContainsKey($id)) { $why += 'shell/script interpreter listening on the network' }
  }
  if (-not $why.Count) { continue }
  if ($LISTEN.ContainsKey($id)) { $why += "LISTENING on $($LISTEN[$id].TrimEnd(', '))" }
  $files = @($files | Where-Object { $_ } | Sort-Object -Unique)
  $nflag++
  $owner = ''; try { $o = Invoke-CimMethod -InputObject $pr -MethodName GetOwner -ErrorAction Stop; $owner = "$($o.Domain)\$($o.User)" } catch {}
  $svcs = @($svcByPid[$id])
  $short = $cmd; if ($short.Length -gt 160) { $short = $short.Substring(0, 160) + '...' }
  Write-Host "   PID $id ($owner): $short" -ForegroundColor Yellow
  Write-Host "      why: $($why -join '; ')"; if ($svcs.Count) { Write-Host "      started by service: $($svcs -join ', ')" }
  Review "[!] Suspicious process PID $id user=$owner : $cmd  ($($why -join '; '))$(if ($svcs.Count) { '  service=' + ($svcs -join ',') })"
  $extra = ''; if ($files.Count) { $extra = ", quarantine $($files -join ', ')" }; if ($svcs.Count) { $extra += ", and disable service $($svcs -join ', ')" }
  if (Ask-YN "   Kill it$extra? (NO unless you're sure)") {
    foreach ($s in $svcs) { if ($PROTECTED_SVCS -notcontains $s) { Stop-Service -Name $s -Force -ErrorAction SilentlyContinue; Set-SvcStart $s 'Disabled' | Out-Null } }
    Stop-Process -Id $id -Force -ErrorAction SilentlyContinue
    foreach ($f in $files) { Stop-ProcessesUsing $f; if (Quarantine-Item $f) { Log "Quarantined $f" } }
    Log "Killed suspicious process $id ($leaf)"
  }
}
if (-not $nflag) { Info 'No suspicious processes or listening backdoors found.' }

#------------------------ MEDIA, ARCHIVES & FILES -----------------------------
Section 'Media, archives & unauthorized files'
$skipShare = @()
if ($NEED_SMB) { $skipShare = @(Get-SmbShare -ErrorAction SilentlyContinue | Where-Object { -not $_.Special -and $_.Path } | ForEach-Object { $_.Path }) }
if ($NEED_WEB) { $skipShare += @('C:\inetpub', 'C:\xampp\htdocs', 'C:\Apache24\htdocs') }
$uf = @(Get-UserDataFiles -Refresh | Where-Object { -not (Test-UnderAny $_.FullName $skipShare) })
$inet = @(); if (-not $NEED_WEB -and (Test-Path 'C:\inetpub')) { $inet = @(Get-FilesSafe -Roots @('C:\inetpub') -MaxDepth 10) }
$MEDIA_RE = '(?i)^\.(mp3|mp4|m4a|m4b|aac|flac|ogg|oga|opus|wav|wma|aiff?|mid|midi|mov|avi|mkv|flv|wmv|mpe?g|webm|m4v|3gp|vob|gif|bmp)$'
Quarantine-Files 'media files (audio/video) in user folders and extra C:\ folders' @(($uf + $inet) | Where-Object { $_.Extension -match $MEDIA_RE } | ForEach-Object { $_.FullName })
Quarantine-Files 'picture files in user folders (only quarantine ones the README prohibits - pick [e]ach or [n]one if unsure)' @($uf | Where-Object { $_.Extension -match '(?i)^\.(jpe?g|png|tiff?|heic|webp)$' -and $_.FullName -notmatch '(?i)\\AppData\\' } | ForEach-Object { $_.FullName })
Quarantine-Files 'archives / installers / programs in user folders (tools hide in these)' @($uf | Where-Object { $_.Extension -match '(?i)^\.(zip|rar|7z|tar|tgz|gz|bz2|xz|iso|img|exe|msi|msix|appx|jar|bat|cmd|vbs|ps1|scr|hta)$' } | ForEach-Object { $_.FullName })
$tmpFiles = @(Get-FilesSafe -Roots @("$env:WINDIR\Temp", "$env:SystemDrive\PerfLogs") -MaxDepth 4 | Where-Object { $_.Extension -match '(?i)^\.(exe|dll|ps1|bat|cmd|vbs|js|hta|scr)$' -and (Get-SigStatus $_.FullName).Status -ne 'Valid' } | ForEach-Object { $_.FullName })
Quarantine-Files 'unsigned programs/scripts in C:\Windows\Temp and C:\PerfLogs' $tmpFiles
$extraRoots = @(Get-ExtraRootDirs)
if ($extraRoots.Count) { Review-Block 'Non-standard folders at the root of C:\ (someone added these - check them)' $extraRoots }
Review-Block 'Scripts in user folders (your own are normal; look for hacking tools / backdoors)' @($uf | Where-Object { $_.Extension -match '(?i)^\.(py|pl|rb|sh|ps1|bat|cmd|vbs)$' } | Select-Object -First 80 | ForEach-Object { $_.FullName })

#------------------------------- hosts / DNS ----------------------------------
Section 'hosts file, DNS and proxy'
$HOSTS = "$env:WINDIR\System32\drivers\etc\hosts"
if (Test-Path -LiteralPath $HOSTS) {
  $hi = Get-Item -LiteralPath $HOSTS -Force
  if ($hi.Attributes -band [IO.FileAttributes]::ReadOnly) { $hi.Attributes = $hi.Attributes -bxor [IO.FileAttributes]::ReadOnly; Info 'Removed the read-only flag from the hosts file (used to block fixes)' }
  $lines = @(Get-Content -LiteralPath $HOSTS); $newL = @(); $hc = 0
  foreach ($l in $lines) {
    $t = ($l -split '#')[0].Trim()
    if (-not $t) { $newL += $l; continue }
    $parts = $t -split '\s+'
    if ($parts.Count -ge 2 -and $parts[0] -match '^(127\.0\.0\.1|::1)$' -and @($parts[1..($parts.Count - 1)] | Where-Object { $_ -notmatch "(?i)^(localhost|localhost\.localdomain|$([regex]::Escape($env:COMPUTERNAME)))$" }).Count -eq 0) { $newL += $l; continue }
    Write-Host "   hosts: $l" -ForegroundColor Yellow
    Review "[!] Unusual hosts-file entry: $l"
    if (Ask-YN '   Comment out this hosts entry? (yes unless the README needs it)') { $newL += "# $l   # disabled by CP script"; $hc++ } else { $newL += $l }
  }
  if ($hc) { Backup-File $HOSTS; Set-Content -LiteralPath $HOSTS -Value $newL -Encoding ASCII; & ipconfig.exe /flushdns 2>&1 | Out-Null; Log "Disabled $hc unusual hosts entr(ies) and flushed the DNS cache" }
  & icacls.exe $HOSTS /reset 2>&1 | Out-Null
}
Review-Block 'DNS servers in use (verify they are expected, not attacker DNS)' @(Get-DnsClientServerAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object { $_.ServerAddresses } | ForEach-Object { "$($_.InterfaceAlias): $($_.ServerAddresses -join ', ')" })
$proxyLines = @(& netsh.exe winhttp show proxy 2>$null | Where-Object { $_ -match 'Proxy Server|Direct access' })
Invoke-ForEachUserHive -Action {
  param($Root, $RegRoot, $User, $ProfilePath)
  $ik = "$Root\Software\Microsoft\Windows\CurrentVersion\Internet Settings"
  if ((Get-RegValue $ik 'ProxyEnable') -eq 1) { $script:proxyLines += "${User}: proxy $(Get-RegValue $ik 'ProxyServer')" }
  $pac = Get-RegValue $ik 'AutoConfigURL'; if ($pac) { $script:proxyLines += "${User}: proxy script $pac" }
}
Review-Block 'Proxy settings (an unexpected proxy can intercept all web traffic)' $proxyLines

if (Ask-YN 'Disable USB storage devices (blocks USB flash drives - safe in a contest VM)?') {
  Set-Reg 'HKLM:\SYSTEM\CurrentControlSet\Services\USBSTOR' 'Start' 4; Log 'USB storage disabled'
}

#----------------------------- BROWSER POLICY ---------------------------------
Section 'Browser security policies (Edge, Chrome, Firefox)'
$CHROMIUM_POL = [ordered]@{
  SafeBrowsingProtectionLevel = 2; PasswordManagerEnabled = 0; AutofillAddressEnabled = 0; AutofillCreditCardEnabled = 0; MetricsReportingEnabled = 0
  BlockThirdPartyCookies = 1; DefaultPopupsSetting = 2; DownloadRestrictions = 1; DefaultGeolocationSetting = 2; DefaultNotificationsSetting = 2
  BackgroundModeEnabled = 0; ComponentUpdatesEnabled = 1
}
$EDGE_POL = [ordered]@{
  SmartScreenEnabled = 1; SmartScreenPuaEnabled = 1; PreventSmartScreenPromptOverride = 1; PreventSmartScreenPromptOverrideForFiles = 1
  PasswordManagerEnabled = 0; AutofillAddressEnabled = 0; AutofillCreditCardEnabled = 0; BlockThirdPartyCookies = 1; DefaultPopupsSetting = 2
  DownloadRestrictions = 1; DefaultGeolocationSetting = 2; BackgroundModeEnabled = 0; TrackingPrevention = 2; DiagnosticData = 0
}
foreach ($k in $EDGE_POL.Keys) { Set-Reg 'HKLM:\SOFTWARE\Policies\Microsoft\Edge' $k $EDGE_POL[$k] }
Log 'Microsoft Edge: SmartScreen (incl. unwanted apps) enforced, pop-ups & dangerous downloads blocked, no saved passwords/autofill'
if ((Test-Path "$env:ProgramFiles\Google\Chrome") -or (Test-Path "${env:ProgramFiles(x86)}\Google\Chrome") -or (Get-InstalledPrograms | Where-Object { $_.DisplayName -match 'Google Chrome' })) {
  foreach ($k in $CHROMIUM_POL.Keys) { Set-Reg 'HKLM:\SOFTWARE\Policies\Google\Chrome' $k $CHROMIUM_POL[$k] }
  Log 'Google Chrome: Enhanced Safe Browsing, pop-ups & dangerous downloads blocked, no saved passwords/autofill (check chrome://policy)'
}
$FF_POLICY = @'
{
  "policies": {
    "DisableTelemetry": true,
    "DisableFirefoxStudies": true,
    "EnableTrackingProtection": { "Value": true, "Locked": true, "Cryptomining": true, "Fingerprinting": true },
    "OfferToSaveLogins": false,
    "PasswordManagerEnabled": false,
    "DisablePocket": true,
    "DontCheckDefaultBrowser": true,
    "AppAutoUpdate": true,
    "ExtensionUpdate": true,
    "PopupBlocking": { "Default": true, "Locked": true },
    "Preferences": {
      "browser.safebrowsing.malware.enabled": { "Value": true, "Status": "locked" },
      "browser.safebrowsing.phishing.enabled": { "Value": true, "Status": "locked" },
      "browser.safebrowsing.downloads.enabled": { "Value": true, "Status": "locked" },
      "browser.safebrowsing.downloads.remote.block_potentially_unwanted": { "Value": true, "Status": "locked" },
      "browser.safebrowsing.downloads.remote.block_uncommon": { "Value": true, "Status": "locked" },
      "dom.disable_open_during_load": { "Value": true, "Status": "locked" },
      "xpinstall.whitelist.required": { "Value": true, "Status": "locked" }
    }
  }
}
'@
$ffDirs = @("$env:ProgramFiles\Mozilla Firefox", "${env:ProgramFiles(x86)}\Mozilla Firefox") | Where-Object { $_ -and (Test-Path -LiteralPath $_) }
if ($ffDirs.Count) {
  $jsonOk = $true; try { $FF_POLICY | ConvertFrom-Json | Out-Null } catch { $jsonOk = $false }
  if ($jsonOk) {
    foreach ($d in $ffDirs) {
      $dist = Join-Path $d 'distribution'; New-Item -ItemType Directory -Path $dist -Force | Out-Null
      $pj = Join-Path $dist 'policies.json'; Backup-File $pj
      Write-TextNoBom $pj @($FF_POLICY -split "`r?`n")
    }
    Log "Firefox policy installed in $($ffDirs -join ', ') (telemetry off, tracking protection, safe browsing, no saved passwords; check about:policies)"
  } else { Warn 'Firefox policy JSON failed to validate - not installed.' }
  # The in-browser Settings toggles too (user.js wins over prefs.js at every start)
  $FF_PREFS = @(
    @('browser.safebrowsing.malware.enabled', 'true'), @('browser.safebrowsing.phishing.enabled', 'true'), @('browser.safebrowsing.downloads.enabled', 'true'),
    @('browser.safebrowsing.downloads.remote.block_potentially_unwanted', 'true'), @('browser.safebrowsing.downloads.remote.block_uncommon', 'true'),
    @('dom.disable_open_during_load', 'true'), @('xpinstall.whitelist.required', 'true'), @('signon.rememberSignons', 'false'),
    @('privacy.donottrackheader.enabled', 'true'), @('privacy.trackingprotection.enabled', 'true'),
    @('datareporting.healthreport.uploadEnabled', 'false'), @('toolkit.telemetry.enabled', 'false'))
  $nprof = 0
  foreach ($pd in @(Get-ProfileDirs)) {
    foreach ($pjs in @(Get-ChildItem -Path (Join-Path $pd 'AppData\Roaming\Mozilla\Firefox\Profiles\*\prefs.js') -Force -ErrorAction SilentlyContinue)) {
      $dir = $pjs.DirectoryName; $ujs = Join-Path $dir 'user.js'
      Backup-File $pjs.FullName; Backup-File $ujs
      foreach ($file in @($pjs.FullName, $ujs)) {
        $cur = @(); if (Test-Path -LiteralPath $file) { $cur = @(Get-Content -LiteralPath $file) }
        foreach ($kv in $FF_PREFS) { $cur = @($cur | Where-Object { $_ -notmatch ('user_pref\("' + [regex]::Escape($kv[0]) + '",') }) }
        $cur += @($FF_PREFS | ForEach-Object { "user_pref(`"$($_[0])`", $($_[1]));" })
        Write-TextNoBom $file $cur
      }
      $nprof++
    }
  }
  if ($nprof) { Log "Firefox: safe browsing, pop-up blocking, add-on install warnings, no saved passwords set in $nprof profile(s) (close Firefox first if it is open)" }
}

#---------------------------- AUTOMATIC UPDATES -------------------------------
Section 'Windows Update settings (automatic updates on, no surprise reboots)'
$WU = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate'; $AU = "$WU\AU"
$wusrv = "$(Get-RegValue $WU 'WUServer')"
if ($wusrv) {
  if ($InDomain) { Review "Windows Update uses an update server set by the domain: $wusrv" }
  else {
    Warn "Windows Update is pointed at a private update server: $wusrv (this PC is not in a domain - likely planted)"
    if (Ask-YN '   Remove it so updates come from Microsoft?') {
      foreach ($v in 'WUServer', 'WUStatusServer', 'UpdateServiceUrlAlternate') { Remove-RegValue $WU $v | Out-Null }
      Set-Reg $AU 'UseWUServer' 0; Log 'Private update server removed - Windows Update uses Microsoft again'
    }
  }
}
foreach ($pair in @(@($WU, 'DisableWindowsUpdateAccess'), @($WU, 'DoNotConnectToWindowsUpdateInternetLocations'), @($WU, 'SetDisableUXWUAccess'),
                    @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer', 'NoWindowsUpdate'),
                    @('HKLM:\SYSTEM\Internet Communication Management\Internet Communication', 'DisableWindowsUpdateAccess'))) {
  if ((Get-RegValue $pair[0] $pair[1]) -eq 1) { Remove-RegValue $pair[0] $pair[1] | Out-Null; Warn "Removed a policy that blocked Windows Update: $($pair[1])" }
}
Set-Reg $AU 'NoAutoUpdate' 0; Set-Reg $AU 'AUOptions' 4; Set-Reg $AU 'ScheduledInstallDay' 0; Set-Reg $AU 'ScheduledInstallTime' 3
Set-Reg $AU 'NoAutoRebootWithLoggedOnUsers' 1; Set-Reg $AU 'AutoInstallMinorUpdates' 1
foreach ($s in @(@('wuauserv', 'Automatic'), @('UsoSvc', 'Automatic'), @('CryptSvc', 'Automatic'), @('BITS', 'Manual'), @('TrustedInstaller', 'Manual'), @('DoSvc', 'Manual'))) {
  $sv = Get-Service -Name $s[0] -ErrorAction SilentlyContinue
  if (-not $sv) { continue }
  if ($sv.StartType -eq 'Disabled' -or $s[1] -eq 'Automatic') { Set-SvcStart $s[0] $s[1] | Out-Null }
  if ($s[0] -eq 'wuauserv') { Start-Service wuauserv -ErrorAction SilentlyContinue }
}
try { (New-Object -ComObject Microsoft.Update.ServiceManager).AddService2('7971f918-a847-4430-9279-4a52d1efe18d', 7, '') | Out-Null; Info 'Microsoft Update (updates for other Microsoft products) turned on' } catch {}
Log 'Automatic updates: download + install daily at 3 AM, no automatic reboot while someone is logged in; update services enabled'

if ($UPDATE_MODE -ne 's') {
  Section 'Installing Windows updates (this can take a while)'
  try {
    $sess = New-Object -ComObject Microsoft.Update.Session
    $sess.ClientApplicationID = 'CyberPatriot script'
    Write-Host '   Searching for updates (can take several minutes)...'
    $res = $sess.CreateUpdateSearcher().Search("IsInstalled=0 and IsHidden=0 and Type='Software'")
    $list = @()
    foreach ($u in $res.Updates) {
      if ($u.Title -match '(?i)feature update|upgrade to windows|windows 11, version') { continue }   # never a whole-OS upgrade mid-round
      $cats = @($u.Categories | ForEach-Object { $_.Name })
      $isCrit = ("$($u.MsrcSeverity)" -in 'Critical', 'Important') -or (@($cats | Where-Object { $_ -match 'Security Updates|Critical Updates|Definition Updates' }).Count -gt 0)
      if ($UPDATE_MODE -eq 'c' -and -not $isCrit) { continue }
      $list += $u
    }
    Log "Found $($list.Count) update(s) to install"
    $i = 0; $okU = 0
    foreach ($u in $list) {
      $i++; Write-Host "   [$i/$($list.Count)] $($u.Title)"
      try {
        if (-not $u.EulaAccepted) { $u.AcceptEula() }
        $c = New-Object -ComObject Microsoft.Update.UpdateColl; [void]$c.Add($u)
        $d = $sess.CreateUpdateDownloader(); $d.Updates = $c; [void]$d.Download()
        $ins = $sess.CreateUpdateInstaller(); $ins.Updates = $c; $r = $ins.Install()
        if ($r.ResultCode -in 2, 3) { $okU++; Write-LogLine "    installed: $($u.Title)"; if ($r.RebootRequired) { $RESTART_NEEDED = $true } }
        else { Warn "Update failed (code $($r.ResultCode)): $($u.Title)" }
      } catch { Warn "Update failed: $($u.Title) ($($_.Exception.Message))" }
    }
    Log "Installed $okU of $($list.Count) Windows update(s)"
  } catch { Warn "Windows Update could not search for updates (offline? service broken?): $($_.Exception.Message) - use Settings > Windows Update" }
  if ($UPDATE_MODE -eq 'f') {
    $wg = Get-Command winget.exe -ErrorAction SilentlyContinue
    if ($wg) {
      Write-Host '   Upgrading other apps with winget (Firefox, Chrome, 7-Zip, Notepad++ ...)...'
      & $wg.Source upgrade --all --silent --accept-package-agreements --accept-source-agreements --disable-interactivity 2>&1 | ForEach-Object { Write-LogLine "    winget: $_" }
      Log 'winget upgrade --all finished (details in the log)'
    } else { Review '[!] winget not available - update Firefox/Chrome/other apps by hand (Help > About in each browser).' }
  }
}

#------------------------- MALWARE & INTEGRITY SCANS --------------------------
Section 'Malware & integrity scans'
$SCAN_SUMMARY = @()
if (Get-Command Start-MpScan -ErrorAction SilentlyContinue) {
  $type = 'QuickScan'; if ($FULL_SCAN) { $type = 'FullScan' }
  Write-Host "   Running a Defender $type (watch progress in Windows Security)..."
  try { Start-MpScan -ScanType $type -ErrorAction Stop; $SCAN_SUMMARY += "Defender $type done" } catch { Warn "Defender scan failed: $($_.Exception.Message)" }
  try {
    $det = @(Get-MpThreatDetection -ErrorAction Stop | ForEach-Object { "{0:yyyy-MM-dd HH:mm}  threat {1}  {2}" -f $_.InitialDetectionTime, $_.ThreatID, ($_.Resources -join ', ') })
    Review-Block 'Defender detections (forensics may ask about these; check the files were quarantined)' $det
    if ($det.Count) { Warn "Defender has $($det.Count) detection(s) - see REVIEW-ME.txt"; $SCAN_SUMMARY += "$($det.Count) detection(s)" } else { $SCAN_SUMMARY += 'no detections' }
  } catch {}
}
# Unsigned programs inside Windows = replaced or planted system files (the Windows version of debsums)
Write-Host '   Checking digital signatures of programs in C:\Windows and System32...'
$unsignedSys = @()
foreach ($d in $env:WINDIR, "$env:WINDIR\System32", "$env:WINDIR\SysWOW64") {
  foreach ($f in @(Get-ChildItem -LiteralPath $d -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.Extension -match '(?i)^\.(exe|com|scr)$' -or ($_.Extension -eq '.dll' -and $_.LastWriteTime -gt (Get-Date).AddDays(-90)) })) {
    if (Is-Protected $f.FullName) { continue }
    $st = (Get-SigStatus $f.FullName).Status
    if ($st -ne 'Valid') { $unsignedSys += "$st  $($f.LastWriteTime.ToString('yyyy-MM-dd'))  $($f.FullName)" }
  }
}
Review-Block 'UNSIGNED programs inside C:\Windows (real system files are signed - investigate each)' $unsignedSys
if ($unsignedSys.Count) { Warn "$($unsignedSys.Count) unsigned program(s) inside C:\Windows - see REVIEW-ME.txt"; $SCAN_SUMMARY += "$($unsignedSys.Count) unsigned system file(s)" } else { $SCAN_SUMMARY += 'system files signed' }
if ($RUN_SFC) {
  Write-Host '   Running System File Checker (sfc /scannow, 10-20 minutes)...'
  & sfc.exe /scannow 2>&1 | Out-Null
  $cbs = Join-Path $env:WINDIR 'Logs\CBS\CBS.log'
  $repairs = @(Get-Content -LiteralPath $cbs -Tail 4000 -ErrorAction SilentlyContinue | Select-String '\[SR\].*(Repairing|Cannot repair)' | ForEach-Object { $_.Line })
  Review-Block 'System File Checker repairs (from CBS.log)' $repairs
  $SCAN_SUMMARY += "sfc: $($repairs.Count) repair line(s)"; $RESTART_NEEDED = $true
}
Log "Scan summary: $($SCAN_SUMMARY -join '; ')"

#------------------------------- INVENTORIES ----------------------------------
Section 'System inventories (for manual comparison)'
try {
  Get-InstalledPrograms | Sort-Object DisplayName | Export-Csv -LiteralPath "$LOGDIR\programs.csv" -NoTypeInformation
  Get-CimInstance Win32_Service | Select-Object Name, DisplayName, State, StartMode, StartName, PathName | Export-Csv -LiteralPath "$LOGDIR\services.csv" -NoTypeInformation
  Get-CimInstance Win32_Process | Select-Object ProcessId, ParentProcessId, Name, ExecutablePath, CommandLine | Export-Csv -LiteralPath "$LOGDIR\processes.csv" -NoTypeInformation
  Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue | Select-Object LocalAddress, LocalPort, OwningProcess | Export-Csv -LiteralPath "$LOGDIR\listening-ports.csv" -NoTypeInformation
  Get-ScheduledTask -ErrorAction SilentlyContinue | Select-Object TaskPath, TaskName, State, Author | Export-Csv -LiteralPath "$LOGDIR\scheduled-tasks.csv" -NoTypeInformation
  Get-NetFirewallRule -Direction Inbound -Enabled True -ErrorAction SilentlyContinue | Select-Object DisplayName, DisplayGroup, Action, Profile | Export-Csv -LiteralPath "$LOGDIR\firewall-inbound.csv" -NoTypeInformation
  & secedit.exe /export /cfg "$LOGDIR\secpol-after.inf" /quiet 2>&1 | Out-Null
  & auditpol.exe /get /category:* 2>$null | Out-File -LiteralPath "$LOGDIR\auditpol-after.txt" -Encoding UTF8
  & net.exe accounts 2>$null | Out-File -LiteralPath "$LOGDIR\net-accounts.txt" -Encoding UTF8
  Log "Inventories written to $LOGDIR"
} catch {}

#-------------------------------- FINAL CHECKS --------------------------------
Section 'Final sanity checks'
$PROBLEMS = 0
$adminsNow = @(foreach ($g in $ADMIN_GROUPS) { Get-GroupUserMembers $g })
if ($adminsNow -notcontains $MAIN_USER) { Warn "YOU ($MAIN_USER) are NOT an administrator! Fix it NOW: net localgroup Administrators $MAIN_USER /add"; $PROBLEMS++ }
$mo = Get-UserObj $MAIN_USER
if ($mo -and -not $mo.Enabled) { Warn "YOUR account ($MAIN_USER) is disabled! Fix it NOW: net user $MAIN_USER /active:yes"; $PROBLEMS++ }
try { foreach ($fp in @(Get-NetFirewallProfile -PolicyStore ActiveStore -ErrorAction Stop)) { if ("$($fp.Enabled)" -ne 'True') { Warn "Firewall profile $($fp.Name) is still OFF"; $PROBLEMS++ } } } catch {}
if ((Get-RegValue $POL 'EnableLUA') -ne 1) { Warn 'UAC is not enabled'; $PROBLEMS++ }
try { $st = Get-MpComputerStatus -ErrorAction Stop; if (-not $st.RealTimeProtectionEnabled -and -not $thirdAV.Count) { Warn 'Defender real-time protection is OFF'; $PROBLEMS++ } } catch {}
$pol = Get-SecPol
if ([int]"0$($pol['System Access|MinimumPasswordLength'])" -lt 12 -and -not $IsDC) { Warn "Minimum password length is only $($pol['System Access|MinimumPasswordLength'])"; $PROBLEMS++ }
foreach ($c in $CRIT) {
  $ok = $false; foreach ($pt in $c.Pats) { if (@(Get-Service -Name $pt -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Running' }).Count) { $ok = $true } }
  if (-not $ok) { Warn "README-critical service '$($c.Desc)' is NOT running ($($c.Pats -join ', ')) - penalty risk! Check services.msc"; $PROBLEMS++ }
}
if (@(Get-HumanUsers | Where-Object { $AUTH_ALL -notcontains $_ -and $_ -ne $MAIN_USER }).Count) { Warn "Unauthorized accounts still exist: $((@(Get-HumanUsers | Where-Object { $AUTH_ALL -notcontains $_ -and $_ -ne $MAIN_USER })) -join ', ')" }

Add-Content -LiteralPath $REPORT -Encoding UTF8 -Value @(
  '', '=== QUICK MANUAL CHECKLIST (things a script should not automate) ===',
  ' [ ] Re-read the README; do every FORENSICS question and scored task it lists.',
  ' [ ] Confirm the admin / standard-user split matches the README exactly (lusrmgr.msc or AD Users and Computers).',
  ' [ ] Windows, Firefox/Chrome/Edge and other apps fully updated (Settings > Windows Update; Help > About in each browser).',
  ' [ ] Review services.csv and listening-ports.csv; disable anything unexplained.',
  ' [ ] Look over the unsigned-file, share, firewall-rule and startup lists above.',
  ' [ ] For each required service, check its config against the README (IIS sites, FTP users, shares, SQL logins).',
  ' [ ] secpol.msc > Local Policies: spot-check Security Options and User Rights Assignment.',
  ' [ ] Empty Recycle Bins only after you have answered the forensics questions.', '')

#---------------------------------- DONE --------------------------------------
& icacls.exe $OUT /inheritance:r /grant:r "${MAIN_USER}:(OI)(CI)F" '*S-1-5-32-544:(OI)(CI)F' '*S-1-5-18:(OI)(CI)F' 2>&1 | Out-Null
& gpupdate.exe /force 2>&1 | Out-Null
Section 'Done'
Log "Hardening finished in $(TS)."
Write-Host ''
Write-Host '================= SCRIPT COMPLETE =================' -ForegroundColor Green
Write-Host " Programs removed : $($REMOVED_PROGS.Count)"
Write-Host " Report (READ IT) : $REPORT"
Write-Host " Forensics notes  : $FOR   (snapshot from BEFORE any changes)"
Write-Host " Full log         : $LOG"
Write-Host " Backups          : $BACKUP   (RESTORE.txt explains how to undo)"
Write-Host " Quarantine       : $QUAR"
if ($PROBLEMS) { Write-Host " $PROBLEMS CRITICAL ISSUE(S) - fix them before you log out (see above)." -ForegroundColor Red }
else { Write-Host ' No critical issues detected by the self-check.' -ForegroundColor Green }
Write-Host ''
Write-Host 'DO THIS NOW:' -ForegroundColor Yellow
Write-Host '   1. Open REVIEW-ME.txt and work through it - a lot of points live there.'
Write-Host '      FORENSICS.txt has histories, hashes, recent files, logins and the Recycle Bin for the forensics questions.'
Write-Host '   2. Before rebooting, open a NEW admin PowerShell (or sign out and back in) to confirm your password and admin rights still work.'
Write-Host '      5 wrong passwords now LOCK an account for 30 minutes.'
if ($RESTART_NEEDED) { Write-Host '   3. REBOOT when ready (Restart-Computer): LSA protection, SMBv1 removal, UAC and some updates only apply after a restart.' -ForegroundColor Yellow }
Write-Host ''
Write-Host 'Reminder: the biggest point gains are the README''s scored tasks and forensics' -ForegroundColor Cyan
Write-Host 'questions - this script handles the generic hardening, not the scenario-specific items.' -ForegroundColor Cyan
