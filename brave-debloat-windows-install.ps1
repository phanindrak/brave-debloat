#
# Brave Debloat installer for Windows
# Reads policies from policies.json (single source of truth) and applies them.
#
# Usage (Admin - mandatory policy enforcement, system-wide):
#   Right-click PowerShell > Run as Administrator
#   .\brave-debloat-windows-install.ps1
#
# Usage (User - mandatory policy enforcement for current user only, no admin required):
#   .\brave-debloat-windows-install.ps1 -User
#

# PSScriptAnalyzer suppression: Write-Host is intentional for this interactive installer
# script to provide colored user feedback. This is not a library function.
[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidUsingWriteHost', '')]
[CmdletBinding()]
param(
    [switch]$User
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# --- Resolve policies.json relative to the script location ---
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$PoliciesJson = Join-Path $ScriptDir "policies.json"

if (-not (Test-Path $PoliciesJson)) {
    Write-Error "policies.json not found at $PoliciesJson`nMake sure policies.json is in the same directory as this script."
    exit 1
}

# --- Determine registry path based on mode ---
if ($User) {
    $RegRoot = "HKCU:\Software\Policies\BraveSoftware\Brave"
    $Scope = "Current User"
    $Level = "Mandatory (user cannot override in Brave settings)"
    Write-Host "Starting Brave Debloat installer for Windows"
    Write-Host "Mode: user (no admin required)"
    Write-Host ""
} else {
    $RegRoot = "HKLM:\Software\Policies\BraveSoftware\Brave"
    $Scope = "Machine (all users)"
    $Level = "Mandatory (user cannot override in Brave settings)"

    # Check for admin privileges
    $IsAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
        [Security.Principal.WindowsBuiltInRole]::Administrator
    )
    if (-not $IsAdmin) {
        Write-Host "Error: System-wide installation requires Administrator privileges." -ForegroundColor Red
        Write-Host ""
        Write-Host "Options:"
        Write-Host "  1. Right-click PowerShell > 'Run as Administrator' and re-run this script"
        Write-Host "  2. Run with -User flag for current-user-only policies (no admin needed):"
        Write-Host "     .\brave-debloat-windows-install.ps1 -User"
        exit 1
    }

    Write-Host "Starting Brave Debloat installer for Windows"
    Write-Host "Mode: system-wide (requires admin)"
    Write-Host ""
}

# --- Read and parse policies.json ---
try {
    $Policies = Get-Content -Raw $PoliciesJson | ConvertFrom-Json
} catch {
    Write-Error "Failed to parse policies.json: $_"
    exit 1
}

# --- Create registry path if it doesn't exist ---
if (-not (Test-Path $RegRoot)) {
    New-Item -Path $RegRoot -Force | Out-Null
}

# --- Apply each policy ---
$Count = 0
foreach ($Property in $Policies.PSObject.Properties) {
    $Name = $Property.Name
    $Value = $Property.Value

    # Map JSON types to registry types
    if ($Value -is [bool]) {
        $RegValue = if ($Value) { 1 } else { 0 }
        Set-ItemProperty -Path $RegRoot -Name $Name -Value $RegValue -Type DWord
    } elseif ($Value -is [int] -or $Value -is [long]) {
        Set-ItemProperty -Path $RegRoot -Name $Name -Value $Value -Type DWord
    } elseif ($Value -is [string]) {
        Set-ItemProperty -Path $RegRoot -Name $Name -Value $Value -Type String
    } else {
        Write-Warning "Skipping $Name : unsupported type $($Value.GetType().Name)"
        continue
    }

    Write-Host "  Set $Name = $Value"
    $Count++
}

Write-Host ""
Write-Host "Brave Debloat installed successfully!" -ForegroundColor Green
Write-Host ""
Write-Host "  Policies applied: $Count"
Write-Host "  Registry path:    $RegRoot"
Write-Host "  Scope:            $Scope"
Write-Host "  Level:            $Level"
Write-Host ""
Write-Host "Restart Brave and visit brave://policy to verify."
