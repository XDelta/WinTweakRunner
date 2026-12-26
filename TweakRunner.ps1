# Delta's tweaks to Windows 10/11
# Any assumptions made by this script are based on a fresh windows installation
# Reverting a tweak should return stuff to the state it would be in a fresh install, 
# if you made some of these tweaks yourself or otherwise have different stuff done, 
# this script may revert some of those as well.

# Report any issues at https://github.com/XDelta/WinTweakRunner

$Tweaks = @(
    # Show seconds in system clock
    @{
        Name = "Show seconds in system clock"
        Description = "Displays seconds in the system tray clock"

        Check = {
            $path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"

            $value = Try-Get-RegistryValue `
                -Path $path `
                -Name "ShowSecondsInSystemClock"

            return $value -eq 1
        }

        Apply = {
            $path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"

            Set-ItemProperty `
                -Path $path `
                -Name "ShowSecondsInSystemClock" `
                -Value 1
        }

        Revert = {
            $path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"

            # This key does not exist by default
            Remove-ItemProperty `
                -Path $path `
                -Name "ShowSecondsInSystemClock" `
                -ErrorAction SilentlyContinue
        }
    },

    # Show file extensions
    @{
        Name = "Show file extensions"
        Description = "Shows all file extensions in file explorer. Press F5 to refresh the file view."

        Check = {
            $path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"

            $value = Try-Get-RegistryValue `
                -Path $path `
                -Name "HideFileExt" `

            return $value -eq 0
        }

        Apply = {
            $path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"

            Set-ItemProperty `
                -Path $path `
                -Name "HideFileExt" `
                -Value 0
        }

        Revert = {
            $path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"

            # This key exists by default
            Set-ItemProperty `
                -Path $path `
                -Name "HideFileExt" `
                -Value 1
        }
    },

    # Add Command Prompt to context menu
    @{
        Name = "Add Command Prompt to context menu"
        Description = "Adds 'Command Prompt' to the context menu"

        Check = {
            $path = "HKCU:\Software\Classes\Directory\shell\cmd"

            if (-not (Test-Path $path)) {
                return $false
            }

            $hidden = Try-Get-RegistryValue `
                -Path $path `
                -Name "HideBasedOnVelocityId"

            $unhidden = Try-Get-RegistryValue `
                -Path $path `
                -Name "_HideBasedOnVelocityId"

            return (
                $null -eq $hidden -and
                $unhidden -eq 0x00639bc8
            )
        }

        Apply = {
            $path = "HKCU:\Software\Classes\Directory\shell\cmd"

            # Create the per-user override.
            New-Item -Path $path -Force | Out-Null

            # Remove the hidden marker.
            Remove-ItemProperty `
                -Path $path `
                -Name "HideBasedOnVelocityId" `
                -ErrorAction SilentlyContinue

            # Add the alternate marker.
            Set-ItemProperty `
                -Path $path `
                -Name "_HideBasedOnVelocityId" `
                -Value 0x00639bc8
        }

        Revert = {
            $path = "HKCU:\Software\Classes\Directory\shell\cmd"

            Remove-ItemProperty `
                -Path $path `
                -Name "_HideBasedOnVelocityId" `
                -ErrorAction SilentlyContinue

            # Do not remove the parent hierarchy.
            # Remove the cmd key only if it has become completely empty.
            if (Test-Path $path) {
                $key = Get-Item $path

                $hasValues = $key.Property.Count -gt 0
                $hasSubKeys = $key.SubKeyCount -gt 0

                if (-not $hasValues -and -not $hasSubKeys) {
                    Remove-Item -Path $path -Force
                }
            }
        }
    },

    # Disable Aero Peek
    @{
        Name = "Disable Aero Peek"
        Description = "Disables 'Aero Peek' which hides all other windows when hovering over the 'Show Desktop' button and hovering over windows in the taskbar."

        Check = {
            $path = "HKCU:\Software\Microsoft\Windows\DWM"

            $value = Try-Get-RegistryValue `
                -Path $path `
                -Name "EnableAeroPeek"

            return $value -eq 0
        }

        Apply = {
            $path = "HKCU:\Software\Microsoft\Windows\DWM"

            Set-ItemProperty `
                -Path $path `
                -Name "EnableAeroPeek" `
                -Value 0
        }

        Revert = {
            $path = "HKCU:\Software\Microsoft\Windows\DWM"

            # Restore the normal Windows setting.
            Set-ItemProperty `
                -Path $path `
                -Name "EnableAeroPeek" `
                -Value 1
        }
    }

    # Disable the search box in task bar
    @{
        Name = "Disable search box"
        Description = "Hides the search box in the taskbar. Revert restores the default setting, not what was previously set"

        Check = {
            $path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search"

            $value = Try-Get-RegistryValue `
                -Path $path `
                -Name "SearchboxTaskbarMode"

            return $value -eq 1
        }

        Apply = {
            $path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search"

            Set-ItemProperty `
                -Path $path `
                -Name "SearchboxTaskbarMode" `
                -Value 0
        }

        Revert = {
            $path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search"

            # Reverts to the windows 11 default, not necessarily what was previously set 
            Set-ItemProperty `
                -Path $path `
                -Name "SearchboxTaskbarMode" `
                -Value 2
        }
    }

    # No Auto reboot with logged on users
    @{
        Name = "Disable Auto Reboot With Logged On Users"
        Description = "Disables auto rebooting while there are users logged in. Helps prevent updates from logging you out and restarting while the computer is in use. [Applies to all users.]"
        RequiresAdmin = $true

        # Check still fails 
        # [ERROR] checking current state:
        # Elevated operation failed with exit code 1.
        Check = {
            $path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU"

            if (-not (Test-Path $path)) {
                return $false
            }

            $value = Try-Get-RegistryValue `
                -Path $path `
                -Name "NoAutoRebootWithLoggedOnUsers"

            return $value -eq 1
        }

        Apply = {
            $path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU"

            if (-not (Test-Path $path)) {
                New-Item -Path $path -Force -ErrorAction Stop | Out-Null
            }

            Set-ItemProperty `
                -Path $path `
                -Name "NoAutoRebootWithLoggedOnUsers" `
                -Value 1 `
                -ErrorAction Stop
        }

        Revert = {
            $path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU"


            # This key does not exist by default
            Remove-ItemProperty `
                -Path $path `
                -Name "NoAutoRebootWithLoggedOnUsers" `
                -ErrorAction SilentlyContinue
        }
    }

    # Enable Sandbox
    @{
        Name = "Enable Windows Sandbox"
        Description = "Enables the Windows Sandbox. Requires Administrator to check status as well as applying"
        RequiresAdmin = $true

        Check = {
            $feature = Get-WindowsOptionalFeature `
                -Online `
                -FeatureName "Containers-DisposableClientVM" `
                -ErrorAction Stop

            return $feature.State -eq "Enabled"
        }

        Apply = {
            Enable-WindowsOptionalFeature `
                -Online `
                -FeatureName "Containers-DisposableClientVM" `
                -All `
                -NoRestart `
                -ErrorAction Stop
        }

        Revert = {
            Disable-WindowsOptionalFeature `
                -Online `
                -FeatureName "Containers-DisposableClientVM" `
                -NoRestart `
                -ErrorAction Stop
        }
    }

# Get-RegistryValue can throw an exception for non-existant keys
function Try-Get-RegistryValue {
    param (
        [string]$Path,
        [string]$Name
    )

    try {
        return Get-ItemPropertyValue `
            -Path $Path `
            -Name $Name `
            -ErrorAction Stop
    }
    catch {
        return $null
    }
}

function Invoke-Elevated {
    param (
        [Parameter(Mandatory)]
        [scriptblock]$ScriptBlock
    )

    if (Test-IsAdministrator) {
        return & $ScriptBlock
    }

    $tempFile = [System.IO.Path]::GetTempFileName() + ".ps1"
    $resultFile = [System.IO.Path]::GetTempFileName()

    try {
        $command = @"
`$ErrorActionPreference = 'Stop'

try {
    `$result = & {
$($ScriptBlock.ToString())
    }

    if (`$null -ne `$result) {
        `$result | ConvertTo-Json -Compress |
            Set-Content -Path '$resultFile' -Encoding UTF8
    }
}
catch {
    Write-Error `$_.Exception.ToString()
    exit 1
}
"@

        Set-Content `
            -Path $tempFile `
            -Value $command `
            -Encoding UTF8 `
            -ErrorAction Stop

        $process = Start-Process `
            -FilePath "powershell.exe" `
            -Verb RunAs `
            -Wait `
            -PassThru `
            -ArgumentList @(
                "-NoProfile"
                "-ExecutionPolicy", "Bypass"
                "-File", "`"$tempFile`""
            )

        if ($process.ExitCode -ne 0) {
            throw "Elevated operation failed with exit code $($process.ExitCode)."
        }

        if (Test-Path $resultFile) {
            $result = Get-Content $resultFile -Raw

            if (-not [string]::IsNullOrWhiteSpace($result)) {
                return $result | ConvertFrom-Json
            }
        }
    }
    finally {
        Remove-Item $tempFile -Force -ErrorAction SilentlyContinue
        Remove-Item $resultFile -Force -ErrorAction SilentlyContinue
    }
}

function Test-IsAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)

    return $principal.IsInRole(
        [Security.Principal.WindowsBuiltInRole]::Administrator
    )
}

function Invoke-TweakOperation {
    param (
        [hashtable]$Tweak,
        [scriptblock]$Operation
    )

    if ($Tweak.RequiresAdmin) {
        return Invoke-Elevated $Operation
    }

    return & $Operation
}

function Invoke-Tweak {
    param (
        [hashtable]$Tweak,
        [int]$Index,
        [int]$Total
    )

    Write-Host ""
    Write-Host "[$Index/$Total] $($Tweak.Name)" -ForegroundColor Cyan
    Write-Host "      $($Tweak.Description)"

    # Check current state.
    try {
        $applied = Invoke-TweakOperation `
            -Tweak $Tweak `
            -Operation $Tweak.Check
    }
    catch {
        Write-Host ""
        Write-Host "[ERROR] checking current state:" -ForegroundColor Red
        Write-Host "      $($_.Exception.Message)" -ForegroundColor Red
        Write-Host ""
        Write-Host "This tweak is unavailable to change as its current state could not be determined"
        return
    }

    if ($applied) {
        Write-Host "      Status: Active" -ForegroundColor Green
        Write-Host ""
        Write-Host "      [K] Keep current status"
        Write-Host "      [D] Disable Tweak"

        do {
            $choice = Read-Host "      Choice"

            if ([string]::IsNullOrWhiteSpace($choice)) {
                $choice = "K"
            }
            else {
                $choice = $choice.ToUpper()
            }
        }
        while ($choice -notin @("K", "D"))

        switch ($choice) {
            "K" {
                Write-Host "      Keeping current setting"
            }

            "D" {
                try {
                    Invoke-TweakOperation `
                        -Tweak $Tweak `
                        -Operation $Tweak.Revert

                    Write-Host "      Disabled tweak" -ForegroundColor Yellow
                }
                catch {
                    Write-Host "[ERROR] reverting tweak:" -ForegroundColor Red
                    Write-Host "      $($_.Exception.Message)" -ForegroundColor Red
                }
            }
        }

        return
    }

    Write-Host "      Status: Inactive" -ForegroundColor Yellow

    do {
        $choice = Read-Host "      Enable this tweak? [Y/N]"

        if ([string]::IsNullOrWhiteSpace($choice)) {
            $choice = "N"
        }
        else {
            $choice = $choice.ToUpper()
        }
    }
    while ($choice -notin @("Y", "N"))

    if ($choice -eq "N") {
        Write-Host "      Skipped"
        return
    }

    try {
        Invoke-TweakOperation `
            -Tweak $Tweak `
            -Operation $Tweak.Apply

        Write-Host "      Applied" -ForegroundColor Green
    }
    catch {
        Write-Host "[ERROR] applying tweak:" -ForegroundColor Red
        Write-Host "      $($_.Exception.Message)" -ForegroundColor Red
    }
}


# Main

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "        Delta's Windows Tweaks" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Just a collection of tweaks that I apply on a fresh install of windows"
Write-Host "put into one place to quickly apply them along with being able to revert the tweaks back to default"
Write-Host ""
Write-Host "All registry tweaks apply under the current user unless listed otherwise (HKCU)"
Write-Host "Pressing Enter will skip the current tweak as well"
Write-Host ""
if (-not (Test-IsAdministrator)) {
    Write-Host ""
    Write-Host "[WARNING] Script is not running as Administrator." -ForegroundColor Yellow
    Write-Host "Some tweaks will prompt to check or enable" -ForegroundColor Yellow
    Write-Host ""
}
Write-Host "========================================" -ForegroundColor Green

$total = $Tweaks.Count

for ($i = 0; $i -lt $total; $i++) {
    Invoke-Tweak `
        -Tweak $Tweaks[$i] `
        -Index ($i + 1) `
        -Total $total
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Read-Host "Press Enter to exit"