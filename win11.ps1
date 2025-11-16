# Windows Terminal + PowerShell + Starship Setup Script
# Run this script in PowerShell as Administrator

Write-Host "Setting up Windows Terminal with PowerShell and Starship..." -ForegroundColor Green

# Check if running as Administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Warning "This script needs to be run as Administrator. Please restart PowerShell with Administrator privileges."
    Read-Host "Press Enter to exit"
    exit
}

# Install Windows Terminal from Microsoft Store (if not already installed)
Write-Host "Checking for Windows Terminal..." -ForegroundColor Yellow
if (-not (Get-AppxPackage -Name "Microsoft.WindowsTerminal")) {
    Write-Host "Installing Windows Terminal from Microsoft Store..." -ForegroundColor Yellow
    try {
        Start-Process "ms-windows-store://pdp/?productId=9N0DX20HK701" -Wait
        Write-Host "Please complete the Windows Terminal installation from the Microsoft Store and then press Enter to continue..." -ForegroundColor Cyan
        Read-Host
    }
    catch {
        Write-Warning "Could not open Microsoft Store. Please install Windows Terminal manually."
    }
}
else {
    Write-Host "Windows Terminal is already installed." -ForegroundColor Green
}

# Install PowerShellGet (if not already installed)
Write-Host "Checking for PowerShellGet..." -ForegroundColor Yellow
if (-not (Get-Module -ListAvailable -Name PowerShellGet)) {
    Write-Host "Installing PowerShellGet..." -ForegroundColor Yellow
    Install-Module -Name PowerShellGet -Force -Scope CurrentUser
}
else {
    Write-Host "PowerShellGet is already installed." -ForegroundColor Green
}

# Install Starship (if not already installed)
Write-Host "Checking for Starship..." -ForegroundColor Yellow
if (-not (Get-Command starship -ErrorAction SilentlyContinue)) {
    Write-Host "Installing Starship..." -ForegroundColor Yellow
    try {
        # Method 1: Using winget (Windows 10 1809+)
        if (Get-Command winget -ErrorAction SilentlyContinue) {
            winget install --id Starship.Starship -e --source winget
        }
        # Method 2: Using Chocolatey (if winget is not available)
        elseif (Get-Command choco -ErrorAction SilentlyContinue) {
            choco install starship
        }
        # Method 3: Manual download and install
        else {
            Write-Host "Downloading Starship..." -ForegroundColor Yellow
            $url = "https://github.com/starship/starship/releases/latest/download/starship-x86_64-pc-windows-msvc.zip"
            $output = "$env:TEMP\starship.zip"
            Invoke-WebRequest -Uri $url -OutFile $output
            
            $destination = "$env:USERPROFILE\.local\bin"
            if (-not (Test-Path $destination)) {
                New-Item -ItemType Directory -Path $destination -Force
            }
            
            Expand-Archive -Path $output -DestinationPath $destination
            Remove-Item $output
            
            # Add to PATH
            $path = [Environment]::GetEnvironmentVariable("PATH", "User")
            if ($path -notlike "*$destination*") {
                [Environment]::SetEnvironmentVariable("PATH", "$path;$destination", "User")
                $env:PATH += ";$destination"
            }
        }
        
        # Verify installation
        if (Get-Command starship -ErrorAction SilentlyContinue) {
            Write-Host "Starship installed successfully." -ForegroundColor Green
        }
        else {
            Write-Warning "Starship installation may have failed. Please install it manually."
        }
    }
    catch {
        Write-Warning "Could not install Starship automatically. Please install it manually from https://starship.rs/guide/"
    }
}
else {
    Write-Host "Starship is already installed." -ForegroundColor Green
}

# Install and configure PowerShell modules
Write-Host "Installing PowerShell modules..." -ForegroundColor Yellow

# Install PSReadLine (for better autocomplete and history)
Install-Module -Name PSReadLine -Force -Scope CurrentUser -SkipPublisherCheck

# Install Terminal-Icons (for better icons in the terminal)
Install-Module -Name Terminal-Icons -Repository PSGallery -Force -Scope CurrentUser

# Install z (for directory jumping)
Install-Module -Name z -Force -Scope CurrentUser

# Create or update PowerShell profile
Write-Host "Configuring PowerShell profile..." -ForegroundColor Yellow

 $profilePath = $PROFILE.CurrentUserCurrentHost
 $profileDir = Split-Path $profilePath -Parent

if (-not (Test-Path $profileDir)) {
    New-Item -ItemType Directory -Path $profileDir -Force
}

# Check if profile exists and contains our configuration
 $profileExists = Test-Path $profilePath
 $hasStarship = $false
 $hasPSReadLine = $false

if ($profileExists) {
    $profileContent = Get-Content $profilePath -Raw
    $hasStarship = $profileContent -like "*Invoke-Expression (&starship init powershell)*"
    $hasPSReadLine = $profileContent -like "*Import-Module PSReadLine*"
}

# Create a backup of existing profile if it exists but doesn't have our configuration
if ($profileExists -and -not ($hasStarship -and $hasPSReadLine)) {
    $backupPath = "$profilePath.backup.$(Get-Date -Format 'yyyyMMddHHmmss')"
    Copy-Item $profilePath $backupPath
    Write-Host "Created backup of existing profile at $backupPath" -ForegroundColor Cyan
}

# Create or update profile with our configuration
 $profileContent = @"
# PowerShell Profile Configuration
# Generated by Windows Terminal + PowerShell + Starship Setup Script

# Import necessary modules
Import-Module PSReadLine
Import-Module Terminal-Icons
Import-Module z

# Initialize Starship
Invoke-Expression (&starship init powershell)

# PSReadLine Configuration
Set-PSReadLineOption -PredictionSource History
Set-PSReadLineOption -PredictionViewStyle ListView
Set-PSReadLineOption -HistoryNoDuplicates
Set-PSReadLineOption -HistorySearchCursorMovesToEnd
Set-PSReadLineOption -BellStyle None

# Key bindings
Set-PSReadLineKeyHandler -Key Tab -Function Complete
Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
Set-PSReadLineKeyHandler -Key Ctrl+r -Function ReverseSearchHistory
Set-PSReadLineKeyHandler -Key Ctrl+w -Function BackwardDeleteWord
Set-PSReadLineKeyHandler -Key Ctrl+u -Function BackwardDeleteLine
Set-PSReadLineKeyHandler -Key Ctrl+a -Function BeginningOfLine
Set-PSReadLineKeyHandler -Key Ctrl+e -Function EndOfLine

# Custom functions
function Edit-Profile {
    code $PROFILE
}
Set-Alias -Name ep -Value Edit-Profile

function Reload-Profile {
    . $PROFILE
}
Set-Alias -Name rp -Value Reload-Profile

# Useful aliases
Set-Alias -Name ll -Value Get-ChildItem -Force
Set-Alias -Name la -Value Get-ChildItem -Force -Hidden
Set-Alias -Name grep -Value Select-String
Set-Alias -Name .. -Value "Set-Location .."
Set-Alias -Name ... -Value "Set-Location ..\.."
Set-Alias -Name .... -Value "Set-Location ..\..\.."

# Welcome message
Write-Host "PowerShell with Starship initialized!" -ForegroundColor Green
"@

# Write the profile
Set-Content -Path $profilePath -Value $profileContent -Force

# Create or update Starship configuration
Write-Host "Configuring Starship..." -ForegroundColor Yellow

 $starshipConfigPath = "$env:USERPROFILE\.config\starship.toml"
 $starshipConfigDir = Split-Path $starshipConfigPath -Parent

if (-not (Test-Path $starshipConfigDir)) {
    New-Item -ItemType Directory -Path $starshipConfigDir -Force
}

# Check if starship config exists
if (-not (Test-Path $starshipConfigPath)) {
    # Create a basic Starship configuration
    $starshipConfig = @"
# Get editor completions based on the config schema
"$schema" = 'https://starship.rs/config-schema.json'

# Inserts a blank line between shell prompts
add_newline = true

# Replace the '❯' symbol in the prompt with '➜'
[character]
success_symbol = '[➜](bold green)'
error_symbol = '[➜](bold red)'

# Configure the format of the prompt
format = """
[┌───────────────────>](bold green)
[│](bold green)\$directory\$rust\$package\$nodejs\$php\$python\$lua\$go\$java\$kotlin\$c\$cmake\$docker_context\$git_branch\$git_status\$git_commit\$git_state\$git_metrics\$hg_branch\$docker_context\$package\$buf\$nix_shell\$conda\$memory_usage\$aws\$gcloud\$openstack\$azure\$env_var\$crystal\$elixir\$elm\$erlang\$fossil_branch\$guix_shell\$haskell\$helm\$julia\$kotlin\$nim\$ocaml\$opam\$perl\$pulumi\$purescript\$raku\$rlang\$red\$ruby\$scala\$swift\$terraform\$vlang\$vagrant\$zig\$buf\$nix_shell\$conda\$memory_usage\$aws\$gcloud\$openstack\$azure\$env_var\$custom\$sudo\$cmd_duration\$jobs\$battery\$time\$status\$container\$shell
[└─>](bold green) \$character
"""

# Disable the package module, hiding it from the prompt completely
[package]
disabled = true

[nodejs]
format = 'via [⬢ $version](bold green) '

[python]
format = 'via [\${symbol}\${pyenv_prefix}(\${version} )(\$virtualenv )](\$style)'
symbol = '🐍 '

[git_branch]
format = 'on [\[$symbol$branch\]]($style) '
symbol = '🌱 '

[git_status]
format = '([\[$all_status$ahead_behind\]]($style) )'

[directory]
truncation_length = 3
truncation_symbol = '…/'
"@

    Set-Content -Path $starshipConfigPath -Value $starshipConfig -Force
    Write-Host "Created Starship configuration at $starshipConfigPath" -ForegroundColor Green
}
else {
    Write-Host "Starship configuration already exists at $starshipConfigPath" -ForegroundColor Green
}

# Final message
Write-Host "Setup complete!" -ForegroundColor Green
Write-Host "Please restart PowerShell or Windows Terminal to apply all changes." -ForegroundColor Cyan
Write-Host "You can customize your Starship prompt by editing $starshipConfigPath" -ForegroundColor Cyan
Write-Host "You can customize your PowerShell profile by editing $profilePath" -ForegroundColor Cyan

Read-Host "Press Enter to exit"
