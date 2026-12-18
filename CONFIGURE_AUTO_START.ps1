param([switch]$Disable)
$ErrorActionPreference = 'Stop'
try {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $admin = (New-Object Security.Principal.WindowsPrincipal($identity)).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $admin) { throw 'Right-click the ENABLE or DISABLE AUTO START.bat file and select Run as administrator.' }
    $taskName = 'RonoTech School Server'
    if ($Disable) {
        $existing = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
        if ($existing) { Unregister-ScheduledTask -TaskName $taskName -Confirm:$false }
        Write-Host 'Automatic startup disabled. The currently running server is unchanged.'
        exit 0
    }
    if (-not (Test-Path -LiteralPath (Join-Path $PSScriptRoot 'server.js'))) { throw 'Copy these setup files into the existing school system folder first.' }
    $node = (Get-Command node.exe -ErrorAction Stop).Source
    if ($node.StartsWith($env:USERPROFILE, [StringComparison]::OrdinalIgnoreCase)) { throw 'Install Node.js for all users (normally C:\Program Files\nodejs), then run setup again.' }
    Push-Location $PSScriptRoot
    try { & $node -e "require('express'); require('better-sqlite3')"; if ($LASTEXITCODE -ne 0) { throw 'Dependencies are not ready. Run the existing system successfully before enabling automatic startup.' } } finally { Pop-Location }
    $runner = Join-Path $PSScriptRoot 'AUTO_START_SERVER.ps1'
    Set-Content -LiteralPath (Join-Path $PSScriptRoot 'autostart-node.txt') -Value $node -Encoding UTF8
    $action = New-ScheduledTaskAction -Execute "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" -Argument ('-NoProfile -NonInteractive -ExecutionPolicy Bypass -File "' + $runner + '"') -WorkingDirectory $PSScriptRoot
    $trigger = New-ScheduledTaskTrigger -AtStartup
    $trigger.Delay = 'PT20S'
    $principal = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest
    $settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit ([TimeSpan]::Zero) -RestartCount 10 -RestartInterval (New-TimeSpan -Minutes 1) -MultipleInstances IgnoreNew
    Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Description 'Starts the RonoTech school server at Windows boot, before sign-in.' -Force | Out-Null
    Write-Host 'Automatic startup enabled. Restart the PC to test. Do not move this school system folder.'
    Write-Host 'No browser window is opened. Use the existing school URL from any device.'
} catch { Write-Host ('ERROR: ' + $_.Exception.Message) -ForegroundColor Red; exit 1 }
