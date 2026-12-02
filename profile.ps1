# PowerShell 7 profile (Windows counterpart of .bashrc).
# Installed by bootstrap.ps1 to $PROFILE.CurrentUserAllHosts.
# Machine-specific additions belong in profile.local.ps1 next to this file;
# bootstrap.ps1 never touches that file.

#region Environment
$env:EDITOR = 'vim'
$env:VISUAL = 'vim'
$env:CLAUDE_CODE_DISABLE_MOUSE_CLICKS = '1'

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

#region Prompt
# Mirrors the bash PS1: user@host:cwd$  (green user@host, blue cwd; '#' when elevated).
$global:__ProfilePromptIsAdmin = if ($IsWindows) {
    ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
        [Security.Principal.WindowsBuiltInRole]::Administrator)
} else {
    (id -u) -eq 0
}

function prompt {
    $lastExit = $global:LASTEXITCODE

    $cwd = $executionContext.SessionState.Path.CurrentLocation.ProviderPath
    if (-not $cwd) { $cwd = $executionContext.SessionState.Path.CurrentLocation.Path }
    if ($cwd -eq $HOME) {
        $cwd = '~'
    } elseif ($cwd.StartsWith($HOME + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
        $cwd = '~' + $cwd.Substring($HOME.Length)
    }

    $user = [Environment]::UserName
    $hostName = [Environment]::MachineName
    $symbol = if ($global:__ProfilePromptIsAdmin) { '#' } else { '$' }

    $global:LASTEXITCODE = $lastExit
    if ($Host.UI.SupportsVirtualTerminal) {
        $g = "$($PSStyle.Bold)$($PSStyle.Foreground.Green)"
        $b = "$($PSStyle.Bold)$($PSStyle.Foreground.Blue)"
        $r = $PSStyle.Reset
        "$g$user@$hostName${r}:$b$cwd$r$symbol "
    } else {
        "$user@${hostName}:$cwd$symbol "
    }
}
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
