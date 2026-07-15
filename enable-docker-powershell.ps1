param(
    [switch]$InstallToProfile,
    [string]$Distro = "Ubuntu"
)

if ($InstallToProfile) {
    $profilePath = $PROFILE.CurrentUserCurrentHost
    $profileDir = Split-Path -Parent $profilePath
    if (-not (Test-Path $profileDir)) {
        New-Item -ItemType Directory -Path $profileDir -Force | Out-Null
    }

    $markerStart = "# >>> WSL Docker forwarding >>>"
    $markerEnd = "# <<< WSL Docker forwarding <<<"
    $block = @"
$markerStart
function docker { wsl.exe -d $Distro -- docker @args }
function docker-compose { wsl.exe -d $Distro -- docker compose @args }
$markerEnd
"@

    $profileContent = ""
    if (Test-Path $profilePath) {
        $profileContent = Get-Content $profilePath -Raw
    }

    if ($profileContent -match [regex]::Escape($markerStart)) {
        $profileContent = [regex]::Replace($profileContent, "(?s)\Q$markerStart\E.*?\Q$markerEnd\E", [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $block })
    }
    else {
        if ($profileContent.Length -gt 0 -and -not $profileContent.EndsWith("`n")) {
            $profileContent += "`r`n"
        }
        $profileContent += $block + "`r`n"
    }

    Set-Content -Path $profilePath -Value $profileContent -Encoding UTF8
    Write-Host "Installed Docker forwarding in profile: $profilePath" -ForegroundColor Green
    Write-Host "Restart PowerShell, then run: docker version" -ForegroundColor Cyan
    return
}

Write-Host "Temporary Docker forwarding loaded for this session only." -ForegroundColor Green
$dockerFunction = { wsl.exe -d $using:Distro -- docker @args }
$dockerComposeFunction = { wsl.exe -d $using:Distro -- docker compose @args }
Set-Item -Path function:docker -Value $dockerFunction
Set-Item -Path function:docker-compose -Value $dockerComposeFunction
Write-Host "Try: docker version" -ForegroundColor Cyan

