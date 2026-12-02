#Requires -Version 7

git -C $PSScriptRoot pull origin main
git -C $PSScriptRoot submodule update --init --recursive .psmux/psmux-plugins

function Copy-Files {
    $ppm = Join-Path $HOME '.psmux' 'plugins' 'ppm'
    New-Item -ItemType Directory -Force (Split-Path $PROFILE.CurrentUserAllHosts), $ppm | Out-Null
    Copy-Item "$PSScriptRoot/profile.ps1" $PROFILE.CurrentUserAllHosts -Force
    Copy-Item "$PSScriptRoot/.vimrc" "$HOME/_vimrc" -Force
    Copy-Item "$PSScriptRoot/.psmux.conf" "$HOME/.psmux.conf" -Force
    Copy-Item "$PSScriptRoot/.psmux/psmux-plugins/ppm/*" $ppm -Recurse -Force
}

$reply = Read-Host 'This may overwrite existing files in your home directory. Are you sure? (y/n)'
if ($reply -match '^[Yy]$') {
    Copy-Files
    Write-Host 'Files copied successfully. Now you can restart PowerShell.'
}
