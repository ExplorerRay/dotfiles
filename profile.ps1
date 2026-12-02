# PowerShell 7 profile (Windows counterpart of .bashrc).
# Installed by bootstrap.ps1 to $PROFILE.CurrentUserAllHosts.
# Machine-specific additions belong in profile.local.ps1 next to this file;
# bootstrap.ps1 never touches that file.

#region Environment
$env:EDITOR = 'vim'
$env:VISUAL = 'vim'

# Prepend ~/.local/bin to PATH when it exists (skip if already present so
# re-sourcing the profile stays idempotent).
$localBin = Join-Path $HOME '.local' 'bin'
if (Test-Path -LiteralPath $localBin -PathType Container) {
    $sep = [IO.Path]::PathSeparator
    if (($env:PATH -split [regex]::Escape($sep)) -notcontains $localBin) {
        $env:PATH = "$localBin$sep$env:PATH"
    }
}
Remove-Variable localBin
#endregion

#region PSReadLine
# Only meaningful in interactive hosts that load PSReadLine; each option is
# guarded because some (e.g. predictions) fail when output is redirected.
if (Get-Command Set-PSReadLineOption -ErrorAction Ignore) {
    $psrlOptions = @(
        @{ EditMode = 'Emacs' }                  # bash-like key bindings
        @{ BellStyle = 'None' }
        @{ HistoryNoDuplicates = $true }
        @{ HistorySearchCursorMovesToEnd = $true }
        @{ PredictionSource = 'History' }
    )
    foreach ($opt in $psrlOptions) {
        try { Set-PSReadLineOption @opt -ErrorAction Stop } catch { }
    }
    Remove-Variable psrlOptions, opt -ErrorAction Ignore

    # Prefix history search on Up/Down, like bash's history-search-backward.
    Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
    Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
}
#endregion

#region Local overrides
$localProfile = Join-Path $PSScriptRoot 'profile.local.ps1'
if (Test-Path -LiteralPath $localProfile) { . $localProfile }
Remove-Variable localProfile
#endregion
