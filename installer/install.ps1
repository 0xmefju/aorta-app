# Aorta installer: downloads the latest GitHub release and runs its Inno Setup installer.
#
# PowerShell:
#   irm https://raw.githubusercontent.com/0xmefju/aorta-app/main/installer/install.ps1 | iex
# Command Prompt:
#   powershell -NoProfile -Command "irm https://raw.githubusercontent.com/0xmefju/aorta-app/main/installer/install.ps1 | iex"

& {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'

    if ($PSVersionTable.PSVersion.Major -lt 6) {
        $protocol = [int][Net.ServicePointManager]::SecurityProtocol
        $tls12 = [int][Net.SecurityProtocolType]::Tls12
        if (($protocol -band $tls12) -eq 0) {
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]($protocol -bor $tls12)
        }
    }

    $releaseUrl = 'https://api.github.com/repos/0xmefju/aorta-app/releases/latest'
    $uninstallKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\{13a9c91d-d678-41d1-803b-082b7602a815}_is1'
    $tempDir = $null

    try {
        Write-Host 'Checking the latest Aorta release...'
        try {
            $release = Invoke-RestMethod -Uri $releaseUrl
        } catch {
            $err = $_
            $status = 0
            try {
                if ($null -ne $err.Exception.Response -and $null -ne $err.Exception.Response.StatusCode) {
                    $status = [int]$err.Exception.Response.StatusCode
                }
            } catch { }
            if ($status -eq 404 -or [string]$err.Exception.Message -match '\b404\b') {
                throw 'No Aorta release was found (GitHub returned 404).'
            }
            throw "Could not fetch the latest Aorta release: $($err.Exception.Message)"
        }

        if ($null -eq $release) {
            throw 'No Aorta release was found.'
        }
        $version = [string]$release.tag_name
        if ([string]::IsNullOrWhiteSpace($version)) {
            $version = [string]$release.name
        }
        if ([string]::IsNullOrWhiteSpace($version)) {
            $version = 'latest'
        }

        $asset = $null
        if ($null -ne $release.assets) {
            $asset = @($release.assets | Where-Object { $_.name -eq 'AortaSetup.exe' }) | Select-Object -First 1
        }
        if ($null -eq $asset) {
            throw "Aorta release $version does not contain AortaSetup.exe."
        }
        if ([string]::IsNullOrWhiteSpace([string]$asset.browser_download_url)) {
            throw "Aorta release $version has no download URL for AortaSetup.exe."
        }

        Write-Host "Downloading Aorta $version installer..."
        $tempDir = Join-Path ([IO.Path]::GetTempPath()) ('AortaSetup-' + [Guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path $tempDir | Out-Null
        $setupPath = Join-Path $tempDir 'AortaSetup.exe'
        Invoke-WebRequest -Uri ([string]$asset.browser_download_url) -OutFile $setupPath -UseBasicParsing

        Write-Host 'Verifying SHA-256...'
        $digest = [string]$asset.digest
        if ($digest -notmatch '^sha256:[0-9a-fA-F]{64}$') {
            throw 'The AortaSetup.exe release asset has no valid sha256 digest; refusing to run it.'
        }
        $expected = $digest.Substring(7).ToLowerInvariant()
        $actual = (Get-FileHash -LiteralPath $setupPath -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($actual -ne $expected) {
            throw "SHA-256 mismatch for AortaSetup.exe (expected $expected, got $actual); refusing to run it."
        }

        Write-Host "Running Aorta $version setup..."
        $setup = Start-Process -FilePath $setupPath -ArgumentList '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -Wait -PassThru
        if ($setup.ExitCode -ne 0) {
            throw "Aorta setup failed with exit code $($setup.ExitCode)."
        }

        $installDir = $null
        try {
            $entry = Get-ItemProperty -LiteralPath $uninstallKey -Name 'InstallLocation' -ErrorAction Stop
            if ($null -ne $entry -and -not [string]::IsNullOrWhiteSpace([string]$entry.InstallLocation)) {
                $installDir = [string]$entry.InstallLocation
            }
        } catch { }
        if ([string]::IsNullOrWhiteSpace($installDir)) {
            $installDir = Join-Path $env:LOCALAPPDATA 'Programs\Aorta'
        }

        Write-Host "Starting Aorta $version..."
        Start-Process -FilePath (Join-Path $installDir 'aorta.exe')
        Write-Host "Aorta $version installed."
    } finally {
        if ($null -ne $tempDir -and (Test-Path -LiteralPath $tempDir)) {
            Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}
