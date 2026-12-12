@echo off
rem ==========================================================================
rem  CyberPatriot Windows hardening - PURE BATCH (no PowerShell needed)
rem  Windows 10 / 11 and Windows Server 2016 / 2019 / 2022
rem
rem  HOW TO RUN: right-click this file and choose Run as administrator.
rem  BEFORE RUNNING: answer the forensics questions and read the README.
rem  Have ready: the authorized admins, the authorized users, and the
rem  services the README says are required.
rem
rem  Safety: anything destructive asks you first. Your own account is never
rem  touched. Media and hacking-tool files are MOVED to C:\CP-Quarantine,
rem  never deleted. Backups are saved to the CP-Batch folder on your Desktop.
rem ==========================================================================
setlocal
title CyberPatriot Windows hardening (batch)

fltmc >nul 2>&1
if errorlevel 1 goto notadmin
goto isadmin
:notadmin
echo.
echo  This script must be run as Administrator.
echo  Close this window, right-click the .bat file, choose Run as administrator.
echo.
pause
exit /b 1
:isadmin
cd /d %SystemRoot%\System32

cls
echo ==========================================================================
echo   CyberPatriot Windows hardening (pure batch)
echo ==========================================================================
echo.
echo  Answer the forensics questions BEFORE running this. It can delete users
echo  and move media files that those questions ask about.
echo.
call :yn "Have you answered the forensics questions and read the README"
if "%YES%"=="0" goto quit

rem ----------------------------- paths ------------------------------------
set "DESK=%USERPROFILE%\Desktop"
if not exist "%DESK%" set "DESK=%PUBLIC%\Desktop"
set "STAMP=%DATE:/=-%_%TIME::=-%"
set "STAMP=%STAMP: =-%"
set "STAMP=%STAMP:,=-%"
set "STAMP=%STAMP:.=-%"
set "OUT=%DESK%\CP-Batch"
set "BAK=%OUT%\backup-%STAMP%"
set "LOG=%OUT%\log.txt"
set "REPORT=%OUT%\REVIEW-ME.txt"
set "FOR=%OUT%\FORENSICS.txt"
set "QUAR=C:\CP-Quarantine"
set "TMPD=%TEMP%\cpbatch"
if not exist "%OUT%" mkdir "%OUT%"
if not exist "%BAK%" mkdir "%BAK%"
if not exist "%QUAR%" mkdir "%QUAR%"
if not exist "%TMPD%" mkdir "%TMPD%"
>>"%LOG%" echo ===== Run started %DATE% %TIME% by %USERNAME% =====
>"%REPORT%" echo CyberPatriot review list - %DATE% %TIME%
>>"%REPORT%" echo Items here need YOU to check them by hand.
>>"%REPORT%" echo Backups: %BAK%     Quarantine: %QUAR%
>>"%REPORT%" echo.
set "PW="
set "ADMINS="
set "USERS="

rem ======================= ask questions up front ==========================
call :section "Questions (answer from the README)"
echo  Your account is %USERNAME% - it is always kept as an admin.
echo  Type names separated by spaces. Leave BOTH blank to skip user changes.
echo.
set /p "ADMINS=Authorized ADMINISTRATORS (not counting you): "
set /p "USERS=Authorized standard USERS: "
if defined ADMINS set "ADMINS=%ADMINS:,= %"
if defined USERS set "USERS=%USERS:,= %"
echo.
echo  Password to set on every authorized account except yours.
echo  Use 10+ characters with upper, lower, number and symbol.
echo  Do not use the characters  "  or  %%  in it. Blank = do not change.
set /p "PW=New password: "
echo.
call :yn "Is Remote Desktop (RDP) required by the README"
set "NEED_RDP=%YES%"
call :yn "Is FTP required"
set "NEED_FTP=%YES%"
call :yn "Is a web server (IIS / Apache) required"
set "NEED_WEB=%YES%"
call :yn "Is printing / print sharing required"
set "NEED_PRINT=%YES%"
call :yn "Is SSH (OpenSSH server) required"
set "NEED_SSH=%YES%"
call :yn "Is file sharing (SMB shared folders) required"
set "NEED_SMB=%YES%"

if "%SESSIONNAME:~0,4%"=="RDP-" if "%NEED_RDP%"=="0" (
  echo.
  echo  You are connected over Remote Desktop, so RDP will NOT be disabled.
  set "NEED_RDP=1"
)

rem ========================== forensics snapshot ===========================
call :section "Forensics snapshot (read-only, saved before any change)"
>"%FOR%" echo Forensics snapshot - %DATE% %TIME%
call :snap "Users" net user
call :snap "Administrators group" net localgroup Administrators
call :snap "All local groups" net localgroup
call :snap "Password and lockout policy" net accounts
call :snap "Shares" net share
call :snap "Running services" net start
call :snap "Network connections" netstat -ano
call :snap "Running processes" tasklist /svc
call :snap "IP configuration" ipconfig /all
call :snap "Startup - HKLM Run" reg query HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run
call :snap "Startup - HKLM RunOnce" reg query HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce
call :snap "Startup - HKCU Run" reg query HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Run
call :snap "Startup - WOW64 Run" reg query HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run
call :snap "Startup folder (all users)" dir /b "%ProgramData%\Microsoft\Windows\Start Menu\Programs\Startup"
call :snap "Hosts file" type %SystemRoot%\System32\drivers\etc\hosts
call :snap "Installed programs" reg query HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall /s /v DisplayName
call :snap "Installed programs (32-bit)" reg query HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall /s /v DisplayName
call :snap "Defender exclusions" reg query "HKLM\SOFTWARE\Microsoft\Windows Defender\Exclusions" /s
call :snap "Scheduled tasks" schtasks /query /fo LIST /v
call :log "Forensics snapshot saved to %FOR%"

rem ================================ backups ================================
call :section "Backups"
secedit /export /cfg "%BAK%\secpol.inf" /quiet >nul 2>&1
auditpol /backup /file:"%BAK%\audit.csv" >nul 2>&1
netsh advfirewall export "%BAK%\firewall.wfw" >nul 2>&1
copy /y %SystemRoot%\System32\drivers\etc\hosts "%BAK%\hosts" >nul 2>&1
reg export HKLM\SYSTEM\CurrentControlSet\Control\Lsa "%BAK%\lsa.reg" /y >nul 2>&1
reg export HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies "%BAK%\policies.reg" /y >nul 2>&1
reg export HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer "%BAK%\lanmanserver.reg" /y >nul 2>&1
reg export HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation "%BAK%\lanmanws.reg" /y >nul 2>&1
reg export "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server" "%BAK%\terminalserver.reg" /y >nul 2>&1
reg export "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" "%BAK%\winlogon.reg" /y >nul 2>&1
reg export HKLM\SOFTWARE\Policies "%BAK%\swpolicies.reg" /y >nul 2>&1
call :backupservices
>"%BAK%\RESTORE.txt" echo How to undo (run in an Administrator Command Prompt):
>>"%BAK%\RESTORE.txt" echo   Security policy: secedit /configure /db %%TEMP%%\r.sdb /cfg secpol.inf
>>"%BAK%\RESTORE.txt" echo   Audit policy:    auditpol /restore /file:audit.csv
>>"%BAK%\RESTORE.txt" echo   Firewall:        netsh advfirewall import firewall.wfw
>>"%BAK%\RESTORE.txt" echo   Registry:        double-click the .reg file
>>"%BAK%\RESTORE.txt" echo   Services:        see services.txt for the old start types
>>"%BAK%\RESTORE.txt" echo   Quarantined files: see C:\CP-Quarantine\manifest.txt
call :log "Backups saved to %BAK%"
wmic /namespace:\\root\default path SystemRestore call CreateRestorePoint "CP-Batch", 100, 7 >nul 2>&1
call :log "System Restore point requested (works on Windows 10/11 desktops)"

rem ============================ users & groups =============================
call :section "Users and groups"
if not defined ADMINS if not defined USERS (
  call :warn "No authorized lists given - user and group changes were skipped"
  goto users_done
)
set "ALLOWED= %ADMINS% %USERS% %USERNAME% "
set "ADMALLOW= %ADMINS% %USERNAME% Administrator "
set "BUILTIN= Administrator Guest DefaultAccount WDAGUtilityAccount krbtgt defaultuser0 "

echo  Checking for accounts that are not on your lists...
set "INM=0"
for /f "delims=" %%L in ('net user 2^>nul') do call :userline "%%L"

echo  Checking the Administrators group...
call :cleangroup "Administrators" "%ADMALLOW%"
for %%G in ("Backup Operators" "Power Users" "Hyper-V Administrators" "Remote Management Users" "Network Configuration Operators" "Account Operators" "Server Operators" "Print Operators") do call :cleangroup %%G "%ADMALLOW%"
call :cleangroup "Remote Desktop Users" "%ALLOWED%"

for %%U in (%ADMINS%) do call :ensureuser "%%U" admin
for %%U in (%USERS%) do call :ensureuser "%%U" user

call :log "Disabling the Guest account"
net user Guest /active:no >nul 2>&1
net user DefaultAccount /active:no >nul 2>&1
net user WDAGUtilityAccount /active:no >nul 2>&1
if /i not "%USERNAME%"=="Administrator" (
  net user Administrator /active:no >nul 2>&1
  call :log "Disabled the built-in Administrator account"
)
net user "%USERNAME%" /passwordreq:yes >nul 2>&1
:users_done

rem ===================== password, lockout, user rights ====================
call :section "Password, lockout and user-rights policy"
net accounts /minpwlen:10 /maxpwage:60 /minpwage:1 /uniquepw:24 >nul 2>&1
net accounts /lockoutthreshold:5 /lockoutduration:30 /lockoutwindow:30 >nul 2>&1
set "INF=%TMPD%\cpsec.inf"
>"%INF%" echo [Unicode]
>>"%INF%" echo Unicode=yes
>>"%INF%" echo [System Access]
>>"%INF%" echo MinimumPasswordAge = 1
>>"%INF%" echo MaximumPasswordAge = 60
>>"%INF%" echo MinimumPasswordLength = 10
>>"%INF%" echo PasswordComplexity = 1
>>"%INF%" echo PasswordHistorySize = 24
>>"%INF%" echo ClearTextPassword = 0
>>"%INF%" echo LockoutBadCount = 5
>>"%INF%" echo ResetLockoutCount = 30
>>"%INF%" echo LockoutDuration = 30
>>"%INF%" echo EnableGuestAccount = 0
>>"%INF%" echo LSAAnonymousNameLookup = 0
>>"%INF%" echo [Privilege Rights]
>>"%INF%" echo SeTrustedCredManAccessPrivilege =
>>"%INF%" echo SeTcbPrivilege =
>>"%INF%" echo SeCreateTokenPrivilege =
>>"%INF%" echo SeCreatePermanentPrivilege =
>>"%INF%" echo SeLockMemoryPrivilege =
>>"%INF%" echo SeDebugPrivilege = *S-1-5-32-544
>>"%INF%" echo SeTakeOwnershipPrivilege = *S-1-5-32-544
>>"%INF%" echo SeLoadDriverPrivilege = *S-1-5-32-544
>>"%INF%" echo SeRemoteShutdownPrivilege = *S-1-5-32-544
>>"%INF%" echo SeDenyNetworkLogonRight = *S-1-5-32-546
>>"%INF%" echo SeDenyRemoteInteractiveLogonRight = *S-1-5-32-546
>>"%INF%" echo [Version]
>>"%INF%" echo signature="$CHICAGO$"
>>"%INF%" echo Revision=1
secedit /configure /db "%TMPD%\cpsec.sdb" /cfg "%INF%" /areas SECURITYPOLICY USER_RIGHTS /quiet >nul 2>&1
if errorlevel 1 (call :warn "secedit reported a problem - check Local Security Policy by hand") else (call :log "Password complexity, history, lockout and user rights set")
call :log "Min length 10, max age 60, min age 1, history 24, lockout 5 tries / 30 min"

rem =========================== security options ============================
call :section "Security options"
set "SYS=HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System"
set "LSA=HKLM\SYSTEM\CurrentControlSet\Control\Lsa"
set "SRV=HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters"
set "WKS=HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters"
set "WL=HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon"
set "EXPL=HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer"
rem UAC
call :reg "%SYS%" EnableLUA 1
call :reg "%SYS%" ConsentPromptBehaviorAdmin 2
call :reg "%SYS%" ConsentPromptBehaviorUser 0
call :reg "%SYS%" PromptOnSecureDesktop 1
call :reg "%SYS%" EnableInstallerDetection 1
call :reg "%SYS%" EnableSecureUIAPaths 1
call :reg "%SYS%" EnableVirtualization 1
call :reg "%SYS%" FilterAdministratorToken 1
rem logon screen
call :reg "%SYS%" DontDisplayLastUserName 1
call :reg "%SYS%" DisableCAD 0
call :reg "%SYS%" InactivityTimeoutSecs 900
call :reg "%SYS%" ShutdownWithoutLogon 0
call :reg "%SYS%" LocalAccountTokenFilterPolicy 0
call :reg "%WL%" AutoAdminLogon 0 REG_SZ
reg delete "%WL%" /v DefaultPassword /f >nul 2>&1
call :reg "%WL%" AllocateCDRoms 1 REG_SZ
call :reg "%WL%" AllocateFloppies 1 REG_SZ
call :reg "%WL%" CachedLogonsCount 4 REG_SZ
rem credentials and anonymous access
call :reg "%LSA%" LimitBlankPasswordUse 1
call :reg "%LSA%" RestrictAnonymous 1
call :reg "%LSA%" RestrictAnonymousSAM 1
call :reg "%LSA%" EveryoneIncludesAnonymous 0
call :reg "%LSA%" NoLMHash 1
call :reg "%LSA%" LmCompatibilityLevel 5
call :reg "%LSA%" DisableDomainCreds 1
call :reg "%LSA%" UseMachineId 1
call :reg "%LSA%" AuditBaseObjects 1
call :reg "%LSA%" SCENoApplyLegacyAuditPolicy 1
call :reg "%LSA%" RestrictRemoteSAM "O:BAG:BAD:(A;;RC;;;BA)" REG_SZ
call :reg "%LSA%\MSV1_0" NTLMMinClientSec 537395200
call :reg "%LSA%\MSV1_0" NTLMMinServerSec 537395200
call :reg "HKLM\SYSTEM\CurrentControlSet\Control\SecurityProviders\WDigest" UseLogonCredential 0
rem SMB
call :reg "%SRV%" RequireSecuritySignature 1
call :reg "%SRV%" EnableSecuritySignature 1
call :reg "%SRV%" RestrictNullSessAccess 1
call :reg "%SRV%" SMB1 0
call :reg "%SRV%" AutoDisconnect 15
reg add "%SRV%" /v NullSessionPipes /t REG_MULTI_SZ /d "" /f >nul 2>&1
reg add "%SRV%" /v NullSessionShares /t REG_MULTI_SZ /d "" /f >nul 2>&1
call :reg "%WKS%" RequireSecuritySignature 1
call :reg "%WKS%" EnableSecuritySignature 1
call :reg "%WKS%" EnablePlainTextPassword 0
call :reg "HKLM\SOFTWARE\Policies\Microsoft\Windows\LanmanWorkstation" AllowInsecureGuestAuth 0
rem AutoPlay / AutoRun off
call :reg "%EXPL%" NoDriveTypeAutoRun 255
call :reg "%EXPL%" NoAutorun 1
call :reg "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" NoAutoplayfornonVolume 1
rem Remote Assistance off, misc
call :reg "HKLM\SYSTEM\CurrentControlSet\Control\Remote Assistance" fAllowToGetHelp 0
call :reg "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" ClearPageFileAtShutdown 1
call :reg "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager" ProtectionMode 1
call :reg "HKLM\SOFTWARE\Policies\Microsoft\Windows\Installer" AlwaysInstallElevated 0
call :reg "HKCU\SOFTWARE\Policies\Microsoft\Windows\Installer" AlwaysInstallElevated 0
call :reg "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" EnableSmartScreen 1
call :reg "HKLM\SYSTEM\CurrentControlSet\Control\Print\Providers\LanMan Print Services\Servers" AddPrinterDrivers 1
call :reg "HKLM\SYSTEM\CurrentControlSet\Services\Netlogon\Parameters" RequireSignOrSeal 1
call :reg "HKLM\SYSTEM\CurrentControlSet\Services\Netlogon\Parameters" SealSecureChannel 1
call :reg "HKLM\SYSTEM\CurrentControlSet\Services\Netlogon\Parameters" SignSecureChannel 1
call :reg "HKLM\SYSTEM\CurrentControlSet\Services\Netlogon\Parameters" RequireStrongKey 1
call :reg "HKLM\SYSTEM\CurrentControlSet\Services\Netlogon\Parameters" DisablePasswordChange 0
rem screen saver lock for the current user
call :reg "HKCU\Control Panel\Desktop" ScreenSaveActive 1 REG_SZ
call :reg "HKCU\Control Panel\Desktop" ScreenSaverIsSecure 1 REG_SZ
call :reg "HKCU\Control Panel\Desktop" ScreenSaveTimeOut 900 REG_SZ
call :log "UAC, logon, credential, anonymous access, SMB signing and AutoRun settings applied"

rem ============================ Remote Desktop =============================
call :section "Remote Desktop"
set "TS=HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server"
if "%NEED_RDP%"=="1" goto rdp_on
call :reg "%TS%" fDenyTSConnections 1
netsh advfirewall firewall set rule group="remote desktop" new enable=No >nul 2>&1
call :svcoff TermService
call :svcoff SessionEnv
call :svcoff UmRdpService
call :log "Remote Desktop disabled"
goto rdp_done
:rdp_on
call :reg "%TS%" fDenyTSConnections 0
call :reg "%TS%\WinStations\RDP-Tcp" UserAuthentication 1
call :reg "%TS%\WinStations\RDP-Tcp" SecurityLayer 2
call :reg "%TS%\WinStations\RDP-Tcp" MinEncryptionLevel 3
call :reg "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" fDisableCdm 1
call :reg "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" fPromptForPassword 1
call :reg "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" fEncryptRPCTraffic 1
netsh advfirewall firewall set rule group="remote desktop" new enable=Yes >nul 2>&1
sc config TermService start= auto >nul 2>&1
sc start TermService >nul 2>&1
call :log "Remote Desktop kept on and hardened (NLA, high encryption)"
:rdp_done

rem ============================= audit policy ==============================
call :section "Audit policy and event logs"
auditpol /set /category:* /success:enable /failure:enable >nul 2>&1
if errorlevel 1 (call :warn "auditpol failed - set audit policy by hand") else (call :log "All audit categories: success and failure")
wevtutil sl Security /ms:209715200 >nul 2>&1
wevtutil sl Application /ms:67108864 >nul 2>&1
wevtutil sl System /ms:67108864 >nul 2>&1
call :log "Event log sizes increased"

rem =============================== firewall ================================
call :section "Windows Firewall"
call :yn "Reset firewall rules to Windows defaults (removes any planted allow rules)"
if "%YES%"=="1" (
  netsh advfirewall reset >nul 2>&1
  call :log "Firewall rules reset to defaults"
)
netsh advfirewall set allprofiles state on >nul 2>&1
netsh advfirewall set allprofiles firewallpolicy blockinbound,allowoutbound >nul 2>&1
netsh advfirewall set allprofiles logging droppedconnections enable >nul 2>&1
netsh advfirewall set allprofiles logging allowedconnections enable >nul 2>&1
netsh advfirewall set allprofiles logging maxfilesize 16384 >nul 2>&1
netsh advfirewall set allprofiles settings inboundusernotification enable >nul 2>&1
if "%NEED_RDP%"=="1" netsh advfirewall firewall set rule group="remote desktop" new enable=Yes >nul 2>&1
if "%NEED_SMB%"=="1" netsh advfirewall firewall set rule group="File and Printer Sharing" new enable=Yes >nul 2>&1
if "%NEED_WEB%"=="1" netsh advfirewall firewall add rule name="CP Web 80" dir=in action=allow protocol=TCP localport=80 >nul 2>&1
if "%NEED_WEB%"=="1" netsh advfirewall firewall add rule name="CP Web 443" dir=in action=allow protocol=TCP localport=443 >nul 2>&1
if "%NEED_FTP%"=="1" netsh advfirewall firewall add rule name="CP FTP 21" dir=in action=allow protocol=TCP localport=21 >nul 2>&1
if "%NEED_SSH%"=="1" netsh advfirewall firewall add rule name="CP SSH 22" dir=in action=allow protocol=TCP localport=22 >nul 2>&1
sc config mpssvc start= auto >nul 2>&1
sc start mpssvc >nul 2>&1
call :log "Firewall on for all profiles, inbound blocked by default, logging on"
>>"%REPORT%" echo [ ] Firewall: review inbound ALLOW rules in wf.msc for anything odd.

rem =============================== services ================================
call :section "Services"
for %%S in (TlntSvr SNMP SNMPTRAP RemoteRegistry SSDPSRV upnphost RemoteAccess SharedAccess simptcp iprip Fax WMSvc lfsvc MapsBroker XblAuthManager XblGameSave XboxNetApiSvc XboxGipSvc irmon WMPNetworkSvc icssvc RpcLocator HomeGroupListener HomeGroupProvider NetTcpPortSharing tftpd TapiSrv p2psvc p2pimsvc PNRPsvc PNRPAutoReg WerSvc) do call :svcoff %%S
if "%NEED_FTP%"=="0" for %%S in (ftpsvc MSFTPSVC "FileZilla Server" filezilla-server) do call :svcoff %%S
if "%NEED_WEB%"=="0" for %%S in (W3SVC IISADMIN Apache2.4 Apache2.2 nginx) do call :svcoff %%S
if "%NEED_PRINT%"=="0" call :svcoff Spooler
if "%NEED_SSH%"=="0" call :svcoff sshd
for %%S in (EventLog mpssvc BFE WinDefend wscsvc) do sc start %%S >nul 2>&1
sc config EventLog start= auto >nul 2>&1
sc config wuauserv start= demand >nul 2>&1
sc start wuauserv >nul 2>&1
call :log "Risky services disabled; Event Log, Firewall, Defender and Windows Update running"

rem =========================== Windows features ============================
call :section "Windows features (Telnet, TFTP, SMBv1, PowerShell 2.0) - this can take a few minutes"
for %%F in (TelnetClient TelnetServer TFTP SimpleTCP SMB1Protocol SMB1Protocol-Client SMB1Protocol-Server MicrosoftWindowsPowerShellV2 MicrosoftWindowsPowerShellV2Root) do call :featoff %%F
if "%NEED_FTP%"=="0" for %%F in (IIS-FTPServer IIS-FTPSvc IIS-FTPExtensibility) do call :featoff %%F
call :log "Windows feature check finished"

rem ================================ shares =================================
call :section "Shared folders"
set "INM=0"
for /f "delims=" %%L in ('net share 2^>nul') do call :shareline "%%L"
call :log "Share check finished"

rem =============================== Defender ================================
call :section "Windows Defender"
set "WDP=HKLM\SOFTWARE\Policies\Microsoft\Windows Defender"
reg delete "%WDP%" /v DisableAntiSpyware /f >nul 2>&1
reg delete "%WDP%" /v DisableAntiVirus /f >nul 2>&1
reg delete "%WDP%\Real-Time Protection" /v DisableRealtimeMonitoring /f >nul 2>&1
reg delete "%WDP%\Real-Time Protection" /v DisableBehaviorMonitoring /f >nul 2>&1
reg delete "%WDP%\Real-Time Protection" /v DisableOnAccessProtection /f >nul 2>&1
reg delete "%WDP%\Real-Time Protection" /v DisableIOAVProtection /f >nul 2>&1
reg delete "%WDP%\Spynet" /v SpynetReporting /f >nul 2>&1
sc start WinDefend >nul 2>&1
set "MPCMD=%ProgramFiles%\Windows Defender\MpCmdRun.exe"
if exist "%MPCMD%" start "" /b "%MPCMD%" -SignatureUpdate >nul 2>&1
call :log "Defender policy blocks removed, signature update started"
reg query "HKLM\SOFTWARE\Microsoft\Windows Defender\Exclusions" /s 2>nul | findstr /i "REG_" >nul
if not errorlevel 1 >>"%REPORT%" echo [!] Defender has EXCLUSIONS - see FORENSICS.txt and remove bad ones in Windows Security.

rem ============================ Windows Update =============================
call :section "Windows Update"
set "WU=HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"
call :reg "%WU%\AU" NoAutoUpdate 0
call :reg "%WU%\AU" AUOptions 4
call :reg "%WU%\AU" ScheduledInstallDay 0
reg delete "%WU%" /v DisableWindowsUpdateAccess /f >nul 2>&1
reg delete "%WU%\AU" /v UseWUServer /f >nul 2>&1
call :reg "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update" AUOptions 4
start "" /b UsoClient StartScan >nul 2>&1
call :log "Automatic updates turned on; update scan started"
>>"%REPORT%" echo [ ] Open Settings - Windows Update and install updates. Update Firefox / Chrome too.

rem =================== accessibility backdoors (sticky keys) ================
call :section "Accessibility backdoors (sticky keys etc.)"
set "IFEO=HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options"
for %%E in (sethc.exe utilman.exe osk.exe magnify.exe narrator.exe displayswitch.exe atbroker.exe) do call :ifeo %%E
for %%E in (sethc.exe utilman.exe osk.exe magnify.exe narrator.exe) do call :fakeexe %%E
reg query "%IFEO%" /s /v Debugger >"%TMPD%\ifeo.txt" 2>nul
findstr /i "Debugger" "%TMPD%\ifeo.txt" >nul
if not errorlevel 1 (
  >>"%REPORT%" echo [!] Other Image File Execution Options Debugger values exist:
  type "%TMPD%\ifeo.txt" >>"%REPORT%"
)
call :log "Accessibility backdoor check finished"

rem =============================== hosts file ==============================
call :section "Hosts file"
findstr /v /r /c:"^#" /c:"^ *$" %SystemRoot%\System32\drivers\etc\hosts >"%TMPD%\hosts.txt" 2>nul
for %%A in ("%TMPD%\hosts.txt") do if %%~zA GTR 0 (
  echo  The hosts file has these entries:
  type "%TMPD%\hosts.txt"
)
for %%A in ("%TMPD%\hosts.txt") do if %%~zA GTR 0 call :resethosts

rem =========================== prohibited software =========================
call :section "Prohibited software (report only - uninstall in Control Panel)"
set "BADLIST=%TMPD%\badsoft.txt"
>"%BADLIST%" (
  echo wireshark
  echo nmap
  echo zenmap
  echo cain
  echo john the ripper
  echo hashcat
  echo ophcrack
  echo l0phtcrack
  echo metasploit
  echo burp suite
  echo netcat
  echo angry ip
  echo advanced ip scanner
  echo nessus
  echo aircrack
  echo cheat engine
  echo torrent
  echo vuze
  echo limewire
  echo frostwire
  echo shareaza
  echo emule
  echo kazaa
  echo teamviewer
  echo anydesk
  echo vnc
  echo logmein
  echo ammyy
  echo radmin
  echo tor browser
  echo npcap
  echo winpcap
  echo steam
  echo epic games
  echo minecraft
  echo roblox
  echo itunes
  echo spotify
  echo game
)
>"%TMPD%\apps.txt" reg query HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall /s /v DisplayName 2>nul
>>"%TMPD%\apps.txt" reg query HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall /s /v DisplayName 2>nul
>>"%TMPD%\apps.txt" reg query HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall /s /v DisplayName 2>nul
findstr /i "DisplayName" "%TMPD%\apps.txt" | findstr /i /g:"%BADLIST%" >"%TMPD%\badapps.txt"
for %%A in ("%TMPD%\badapps.txt") do if %%~zA GTR 0 (
  echo  Possibly prohibited programs found:
  type "%TMPD%\badapps.txt"
  >>"%REPORT%" echo [!] Possibly prohibited programs - uninstall in Control Panel if the README does not allow them:
  type "%TMPD%\badapps.txt" >>"%REPORT%"
)
for %%A in ("%TMPD%\badapps.txt") do if %%~zA EQU 0 echo  No known prohibited programs found in the installed list.

echo.
echo  Searching C:\ for hacking tool files (this can take a minute)...
set "HL=%OUT%\hacktools-found.txt"
dir /s /b /a-d C:\nc.exe C:\nc64.exe C:\ncat.exe C:\nmap.exe C:\wireshark.exe C:\john.exe C:\hashcat.exe C:\ophcrack.exe C:\cain.exe C:\hydra.exe C:\mimikatz.exe C:\pwdump*.exe C:\fgdump.exe C:\wce.exe C:\lazagne.exe C:\procdump*.exe C:\psexec*.exe C:\netcat*.exe 2>nul | findstr /v /i /c:"\CP-Quarantine\" /c:"\WinSxS\" >"%HL%"
call :quarantinelist "%HL%" "hacking tool files"

rem ============================== media files ==============================
call :section "Media files in C:\Users"
set "ML=%OUT%\media-found.txt"
pushd C:\Users
dir /s /b /a-d *.mp3 *.mp4 *.m4a *.m4v *.wav *.wma *.wmv *.flac *.aac *.ogg *.avi *.mkv *.mov *.flv *.mpg *.mpeg *.3gp *.webm 2>nul | findstr /v /i /c:"\AppData\" /c:"\CP-Batch\" >"%ML%"
popd
call :quarantinelist "%ML%" "media files"
>>"%REPORT%" echo [ ] Also look for prohibited pictures, documents with passwords, and files the README mentions.

rem ================================= finish ================================
call :section "Finishing"
gpupdate /force >nul 2>&1
ipconfig /flushdns >nul 2>&1
>>"%REPORT%" echo.
>>"%REPORT%" echo [ ] Things this script cannot do safely - check by hand:
>>"%REPORT%" echo     - Scheduled tasks and startup programs (listed in FORENSICS.txt)
>>"%REPORT%" echo     - Browser settings, add-ons, and updates
>>"%REPORT%" echo     - Programs that are out of date
>>"%REPORT%" echo     - Users with Password never expires (lusrmgr.msc)
>>"%REPORT%" echo     - On a domain controller: Group Policy overrides local policy; check gpmc.msc
>>"%REPORT%" echo       and the Domain Admins / Enterprise Admins groups
>>"%REPORT%" echo [ ] Reboot when finished.
>>"%LOG%" echo ===== Run finished %DATE% %TIME% =====
echo.
echo ==========================================================================
echo   DONE.  Read the review list that is opening now:
echo     %REPORT%
echo   Log and forensics snapshot are in %OUT%
echo   Reboot when you are finished so every setting takes effect.
echo ==========================================================================
start "" notepad "%REPORT%"
:quit
echo.
pause
endlocal
exit /b 0


rem ==========================================================================
rem                               SUBROUTINES
rem ==========================================================================

:yn
rem  usage: call :yn "question"   ->  YES=1 or YES=0
set "YES=0"
choice /c YN /n /m "[?] %~1 [Y/N] "
if errorlevel 2 goto :eof
set "YES=1"
goto :eof

:section
echo.
echo ==== %~1 ====
>>"%LOG%" echo ==== %~1 ====
goto :eof

:log
echo [+] %~1
>>"%LOG%" echo [%TIME%] %~1
goto :eof

:warn
echo [!] %~1
>>"%LOG%" echo [%TIME%] WARNING: %~1
>>"%REPORT%" echo [!] %~1
goto :eof

:snap
rem  usage: call :snap "title" command args...
set "SNAPT=%~1"
>>"%FOR%" echo.
>>"%FOR%" echo ==================== %SNAPT% ====================
shift
set "SNAPC="
:snap_args
if "%~1"=="" goto snap_run
set SNAPC=%SNAPC% %1
shift
goto snap_args
:snap_run
%SNAPC% >>"%FOR%" 2>&1
goto :eof

:reg
rem  usage: call :reg "key" name value [type]
set "RT=%~4"
if not defined RT set "RT=REG_DWORD"
reg add "%~1" /v %2 /t %RT% /d "%~3" /f >nul 2>&1
if errorlevel 1 >>"%LOG%" echo [%TIME%] could not set %~1\%~2
goto :eof

:svcoff
rem  usage: call :svcoff servicename
sc query "%~1" >nul 2>&1
if errorlevel 1 goto :eof
sc stop "%~1" >nul 2>&1
sc config "%~1" start= disabled >nul 2>&1
if errorlevel 1 (call :warn "Could not disable service %~1") else (call :log "Disabled service %~1")
goto :eof

:featoff
rem  usage: call :featoff FeatureName
dism /online /english /get-featureinfo /featurename:%1 2>nul | findstr /i /c:"State : Enabled" >nul
if errorlevel 1 goto :eof
dism /online /disable-feature /featurename:%1 /norestart /quiet >nul 2>&1
call :log "Disabled Windows feature %1"
goto :eof

:backupservices
>"%BAK%\services.txt" echo Service start types before the script ran:
for /f "tokens=2" %%S in ('sc query type^= service state^= all ^| findstr /b /c:"SERVICE_NAME"') do (
  for /f "tokens=3" %%T in ('sc qc "%%S" 2^>nul ^| findstr /c:"START_TYPE"') do >>"%BAK%\services.txt" echo %%S %%T
)
goto :eof

:inlist
rem  usage: call :inlist "name" " list of names "  ->  errorlevel 0 if found
echo(%~2| findstr /i /c:" %~1 " >nul
goto :eof

:userline
rem  one line of "net user" output
set "L=%~1"
if "%L:~0,3%"=="---" (
  set "INM=1"
  goto :eof
)
if "%INM%"=="0" goto :eof
echo(%L%| findstr /b /c:"The command completed" >nul && goto :eof
for %%u in (%L%) do call :checkuser "%%u"
goto :eof

:checkuser
set "U=%~1"
if /i "%U%"=="%USERNAME%" goto :eof
call :inlist "%U%" "%BUILTIN%"
if not errorlevel 1 goto :eof
call :inlist "%U%" "%ALLOWED%"
if not errorlevel 1 goto :eof
echo.
echo   User %U% is NOT on your authorized lists.
choice /c DSK /n /m "  [D]elete it, di[S]able it, or [K]eep it? "
if errorlevel 3 goto cu_keep
if errorlevel 2 goto cu_disable
net user "%U%" /delete >nul 2>&1
if errorlevel 1 (call :warn "Could not delete user %U%") else (call :log "Deleted user %U%")
goto :eof
:cu_disable
net user "%U%" /active:no >nul 2>&1
call :log "Disabled user %U%"
goto :eof
:cu_keep
>>"%REPORT%" echo [ ] Kept unlisted user %U% - make sure the README allows it.
goto :eof

:cleangroup
rem  usage: call :cleangroup "Group Name" " allowed names "
set "CG=%~1"
set "CGA=%~2"
net localgroup "%CG%" >nul 2>&1
if errorlevel 1 goto :eof
set "INM=0"
for /f "delims=" %%M in ('net localgroup "%CG%" 2^>nul') do call :grpline "%%M"
goto :eof

:grpline
set "L=%~1"
if "%L:~0,3%"=="---" (
  set "INM=1"
  goto :eof
)
if "%INM%"=="0" goto :eof
echo(%L%| findstr /b /c:"The command completed" >nul && goto :eof
set "M=%L%"
set "M=%M:*\=%"
if /i "%M%"=="%USERNAME%" goto :eof
if /i "%M%"=="Domain Admins" goto :eof
if /i "%M%"=="Enterprise Admins" goto :eof
if /i "%M%"=="Administrator" if /i "%CG%"=="Administrators" goto :eof
call :inlist "%M%" "%CGA%"
if not errorlevel 1 goto :eof
call :yn "Remove %L% from the %CG% group"
if "%YES%"=="0" goto gl_keep
net localgroup "%CG%" "%L%" /delete >nul 2>&1
if errorlevel 1 (call :warn "Could not remove %L% from %CG%") else (call :log "Removed %L% from %CG%")
goto :eof
:gl_keep
>>"%REPORT%" echo [ ] Kept %L% in the %CG% group.
goto :eof

:ensureuser
rem  usage: call :ensureuser "name" admin|user
set "EU=%~1"
if /i "%EU%"=="%USERNAME%" goto :eof
net user "%EU%" >nul 2>&1
if not errorlevel 1 goto eu_exists
call :yn "Authorized user %EU% does not exist. Create it"
if "%YES%"=="0" goto :eof
if defined PW (net user "%EU%" "%PW%" /add >nul 2>&1) else (net user "%EU%" /add >nul 2>&1)
if errorlevel 1 (
  call :warn "Could not create user %EU% - the password may not meet the policy"
  goto :eof
)
call :log "Created user %EU%"
:eu_exists
net user "%EU%" /active:yes /passwordreq:yes /passwordchg:yes >nul 2>&1
if not defined PW goto eu_group
net user "%EU%" "%PW%" >nul 2>&1
if errorlevel 1 (call :warn "Could not set the password for %EU%") else (call :log "Password set for %EU%")
:eu_group
if /i "%~2"=="admin" (
  net localgroup Administrators "%EU%" /add >nul 2>&1
  call :log "%EU% is in Administrators"
) else (
  net localgroup Users "%EU%" /add >nul 2>&1
)
goto :eof

:shareline
rem  one line of "net share" output
set "L=%~1"
if "%L:~0,3%"=="---" (
  set "INM=1"
  goto :eof
)
if "%INM%"=="0" goto :eof
if "%L:~0,1%"==" " goto :eof
echo(%L%| findstr /b /c:"The command completed" >nul && goto :eof
for /f "tokens=1" %%s in ("%L%") do set "SH=%%s"
if "%SH:~-1%"=="$" goto :eof
if /i "%SH%"=="NETLOGON" goto :eof
if /i "%SH%"=="SYSVOL" goto :eof
if /i "%SH%"=="Users" if "%NEED_SMB%"=="1" goto :eof
echo.
echo   Shared folder: %L%
call :yn "Stop sharing %SH%"
if "%YES%"=="0" goto sl_keep
net share "%SH%" /delete /y >nul 2>&1
if errorlevel 1 (call :warn "Could not remove share %SH%") else (call :log "Removed share %SH%")
goto :eof
:sl_keep
>>"%REPORT%" echo [ ] Kept share %SH% - check its permissions.
goto :eof

:ifeo
reg query "%IFEO%\%~1" /v Debugger >nul 2>&1
if errorlevel 1 goto :eof
reg delete "%IFEO%\%~1" /v Debugger /f >nul 2>&1
call :warn "Removed a Debugger backdoor on %~1"
goto :eof

:fakeexe
rem  is an accessibility program really a copy of cmd / powershell / explorer?
set "FX=%SystemRoot%\System32\%~1"
if not exist "%FX%" goto :eof
for %%C in (cmd.exe taskmgr.exe) do (
  fc /b "%FX%" "%SystemRoot%\System32\%%C" >nul 2>&1 && call :fakefound "%~1" "%%C"
)
fc /b "%FX%" "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" >nul 2>&1 && call :fakefound "%~1" "powershell.exe"
goto :eof

:fakefound
call :warn "%~1 is really a copy of %~2 - a logon-screen backdoor. Repairing with sfc"
sfc /scanfile=%SystemRoot%\System32\%~1 >nul 2>&1
goto :eof

:resethosts
call :yn "Reset the hosts file to the Windows default (a backup was saved)"
if "%YES%"=="0" goto rh_keep
set "HF=%SystemRoot%\System32\drivers\etc\hosts"
attrib -r -s -h "%HF%" >nul 2>&1
>"%HF%" echo # Copyright (c) 1993-2009 Microsoft Corp.
>>"%HF%" echo #
>>"%HF%" echo # This is a sample HOSTS file used by Microsoft TCP/IP for Windows.
>>"%HF%" echo #
>>"%HF%" echo # localhost name resolution is handled within DNS itself.
>>"%HF%" echo #	127.0.0.1       localhost
>>"%HF%" echo #	::1             localhost
call :log "Hosts file reset to default"
goto :eof
:rh_keep
>>"%REPORT%" echo [ ] Hosts file has custom entries - check them.
goto :eof

:quarantinelist
rem  usage: call :quarantinelist "listfile" "description"
set "QL=%~1"
set "QD=%~2"
set "QN=0"
for /f "usebackq delims=" %%F in ("%QL%") do set /a QN+=1
if "%QN%"=="0" (
  echo  No %QD% found.
  goto :eof
)
echo.
echo  Found %QN% %QD%:
type "%QL%" | more
echo  The full list is saved in %QL%
call :yn "Move ALL of these %QD% to %QUAR%\files (they are not deleted)"
if "%YES%"=="0" goto ql_keep
if not exist "%QUAR%\files" mkdir "%QUAR%\files"
for /f "usebackq delims=" %%F in ("%QL%") do call :quarone "%%F"
call :log "Moved %QN% %QD% to %QUAR%\files (see manifest.txt)"
goto :eof
:ql_keep
>>"%REPORT%" echo [!] %QN% %QD% were left in place - see %QL%
goto :eof

:quarone
set /a QI+=1
move /y "%~1" "%QUAR%\files\%QI%_%~nx1" >nul 2>&1
if errorlevel 1 (
  >>"%LOG%" echo [%TIME%] could not move %~1
  goto :eof
)
>>"%QUAR%\manifest.txt" echo %QI%_%~nx1 was %~1
goto :eof
