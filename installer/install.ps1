# Flicklance installer: downloads the latest GitHub release and installs Flicklance.
#
# PowerShell:
#   irm https://raw.githubusercontent.com/0xmefju/flicklance-app/main/installer/install.ps1 | iex
# Command Prompt:
#   powershell -NoProfile -Command "irm https://raw.githubusercontent.com/0xmefju/flicklance-app/main/installer/install.ps1 | iex"

& {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'

    if ($PSVersionTable.PSVersion.Major -lt 6) {
        $tls = [int][Net.SecurityProtocolType]::Tls12
        $tls13 = 0
        try { $tls13 = [int][Net.SecurityProtocolType]::Tls13 } catch { $tls13 = 0 }
        $set = $false
        if ($tls13 -gt 0) {
            try {
                [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]($tls -bor $tls13)
                $set = $true
            } catch { $set = $false }
        }
        if (-not $set) {
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]$tls
        }
    }

    $releaseUrl = 'https://api.github.com/repos/0xmefju/flicklance-app/releases/latest'
    $uninstallKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Flicklance'
    $tempDir = $null
    $setupStarted = $false
    $installed = $false

    $E = [string][char]27
    $G = @{
        TL = [string][char]0x256D; TR = [string][char]0x256E
        BL = [string][char]0x2570; BR = [string][char]0x256F
        H = [string][char]0x2500; V = [string][char]0x2502
        LT = [string][char]0x251C; RT = [string][char]0x2524
        GT = [string][char]0x203A; OK = [string][char]0x221A
        DOT = [string][char]0x25CF; RING = [string][char]0x25CB
        X = [string][char]0x00D7; LOWER = [string][char]0x2584
        UPPER = [string][char]0x2580; FULL = [string][char]0x2588
        ARROW = [string][char]0x2192; MID = [string][char]0x00B7
        ELL = [string][char]0x2026
    }
    $CLR = @{
        Red = '38;2;230;57;70'
        Bright = '38;2;255;79;94'
        Dark = '38;2;166;30;43'
        Dim = '38;2;128;128;128'
        Green = '38;2;46;158;74'
        Bold = '1'
    }
    $W = 52
    $st = @{
        Mode = 'plain'
        CursorHidden = $false
        CardDrawn = $false
        CardH = 13
        WinW = 0
        WinH = 0
        Steps = @(0, 0, 0, 0)
        Values = @('', '', '', '')
        Kind = 'Install'
        HeaderText = 'install flicklance'
        HeaderBold = $false
        FooterError = ''
        FooterSafe = $false
        DownloadPercent = 0
        DownloadMb = '0.0'
        DownloadTotalKnown = $false
        Pulse = 0
        ActiveStep = 0
        CompactOpen = $false
        CompactStep = -1
        Logo = @()
        FolderText = ''
        StartText = 'Start menu'
        StartMissing = $false
        DesktopText = 'Desktop'
        DesktopMissing = $false
    }

    function Style([string]$sgr, [string]$text) {
        if ($sgr -eq '') { return $text }
        return $E + '[' + $sgr + 'm' + $text + $E + '[0m'
    }

    function PadR([string]$s, [int]$w) {
        if ($null -eq $s) { $s = '' }
        if ($s.Length -ge $w) { return $s.Substring(0, $w) }
        return $s + (' ' * ($w - $s.Length))
    }

    function PadL([string]$s, [int]$w) {
        if ($null -eq $s) { $s = '' }
        if ($s.Length -ge $w) { return $s.Substring($s.Length - $w) }
        return (' ' * ($w - $s.Length)) + $s
    }

    function Clip([string]$s, [int]$w) {
        if ($w -le 0 -or $null -eq $s) { return '' }
        if ($s.Length -le $w) { return $s }
        return $s.Substring(0, $w)
    }

    function FrameLine([string]$l, [string]$r) {
        return '  ' + (Style $CLR.Dim ($l + ($G.H * $W) + $r))
    }

    function RowLine([string]$interior) {
        return '  ' + (Style $CLR.Dim $G.V) + $interior + (Style $CLR.Dim $G.V)
    }

    function TopLine { FrameLine $G.TL $G.TR }
    function SepLine { FrameLine $G.LT $G.RT }
    function BottomLine { FrameLine $G.BL $G.BR }
    function BlankRow { RowLine (' ' * $W) }

    function FormatVersion([string]$v) {
        if ($null -eq $v) { return '' }
        $s = $v.Trim()
        if ($s.StartsWith('v') -or $s.StartsWith('V')) { $s = $s.Substring(1) }
        $parts = $s.Split('.')
        if ($parts.Length -ge 4 -and $parts[$parts.Length - 1] -eq '0') {
            $s = ($parts[0..($parts.Length - 2)] -join '.')
        }
        return $s
    }

    function LogoColor([string]$kind, [int]$row) {
        $t = $row / 9.0
        if ($kind -eq 'T') {
            $pr = [int][math]::Round(31 + (18 - 31) * $t)
            $pg = [int][math]::Round(31 + (18 - 31) * $t)
            $pb = [int][math]::Round(40 + (23 - 40) * $t)
            return "$pr;$pg;$pb"
        }
        if ($kind -eq 'B') {
            return '248;248;252'
        }
        $fr = 255
        $fg = [int][math]::Round(122 + (78 - 122) * $t)
        $fb = [int][math]::Round(144 + (106 - 144) * $t)
        return "$fr;$fg;$fb"
    }

    function BuildLogo {
        # Twin // squircle: Infrared Carbon tile, cool silver back lance, Infrared Coral front lance.
        $art = @(
            '.TTTTTTTTTTT.',
            'TTTTTBBTTFFTT',
            'TTTTBBTTFFTTT',
            'TTTTBBTTFFTTT',
            'TTTBBTTFFTTTT',
            'TTTBBTTFFTTTT',
            'TTBBTTFFTTTTT',
            'TTBBTTFFTTTTT',
            'TBBTTFFTTTTTT',
            '.TTTTTTTTTTT.'
        )
        $rows = @()
        for ($k = 0; $k -lt 5; $k++) {
            $line = ''
            $tr = $k * 2
            $br = $k * 2 + 1
            for ($c = 0; $c -lt 13; $c++) {
                $tc = [string]$art[$tr][$c]
                $bc = [string]$art[$br][$c]
                if ($tc -eq '.' -and $bc -eq '.') {
                    $line += ' '
                } elseif ($tc -ne '.' -and $bc -eq '.') {
                    $line += (Style ('38;2;' + (LogoColor $tc $tr)) $G.UPPER)
                } elseif ($tc -eq '.' -and $bc -ne '.') {
                    $line += (Style ('38;2;' + (LogoColor $bc $br)) $G.LOWER)
                } elseif ($tc -eq $bc) {
                    $line += (Style ('38;2;' + (LogoColor $tc $tr)) $G.FULL)
                } else {
                    $line += (Style ('38;2;' + (LogoColor $tc $tr) + ';48;2;' + (LogoColor $bc $br)) $G.UPPER)
                }
            }
            $rows += $line
        }
        return $rows
    }

    function PulseColor([int]$phase) {
        if ($phase -eq 1) { return $CLR.Dark }
        return $CLR.Bright
    }

    function GetPulsePhase {
        $ms = [DateTime]::UtcNow.Ticks / 10000
        return [int]([math]::Floor($ms / 300) % 2)
    }

    function StepLabel([int]$i, [int]$state) {
        if ($i -eq 0) {
            if ($state -eq 1) { return 'Finding' }
            if ($state -eq 2) { return 'Found' }
            return 'Find'
        }
        if ($i -eq 1) {
            if ($state -eq 1) { return 'Downloading' }
            if ($state -eq 2) { return 'Downloaded' }
            return 'Download'
        }
        if ($i -eq 2) {
            if ($state -eq 1) { return 'Verifying' }
            if ($state -eq 2) { return 'Verified' }
            return 'Verify'
        }
        if ($st.Kind -eq 'Update') {
            if ($state -eq 1) { return 'Updating' }
            if ($state -eq 2) { return 'Updated' }
            return 'Update'
        }
        if ($st.Kind -eq 'Reinstall') {
            if ($state -eq 1) { return 'Reinstalling' }
            if ($state -eq 2) { return 'Reinstalled' }
            return 'Reinstall'
        }
        if ($state -eq 1) { return 'Installing' }
        if ($state -eq 2) { return 'Installed' }
        return 'Install'
    }

    function DownloadValue([int]$percent, [string]$mb, [bool]$known) {
        if ($known) { return ([string]$percent) + '%  ' + $mb + ' MB' }
        return $mb + ' MB'
    }

    function StepRight([int]$i) {
        $state = [int]$st.Steps[$i]
        $marker = $G.RING
        $mclr = $CLR.Dim
        $lclr = $CLR.Dim
        $vclr = $CLR.Dim
        $label = StepLabel $i $state
        $value = [string]$st.Values[$i]
        if ($state -eq 1) {
            $marker = $G.DOT
            $mclr = PulseColor ([int]$st.Pulse)
            $lclr = ''
            $vclr = ''
            if ($i -eq 1) {
                $value = DownloadValue ([int]$st.DownloadPercent) ([string]$st.DownloadMb) ([bool]$st.DownloadTotalKnown)
            }
        } elseif ($state -eq 2) {
            $marker = $G.OK
            $mclr = $CLR.Green
            $lclr = ''
            $vclr = ''
        } elseif ($state -eq 3) {
            $marker = $G.X
            $mclr = $CLR.Red
            $lclr = ''
            $vclr = ''
            $value = ''
        }
        $field = 27 - $label.Length
        $shown = $G.ELL
        if ($value.Length -lt $field) {
            $shown = PadL $value $field
        } elseif ($field -gt 1) {
            $shown = $G.ELL + $value.Substring($value.Length - ($field - 1))
        }
        return (Style $mclr $marker) + '  ' + (Style $lclr $label) + (Style $vclr $shown)
    }

    function LeftBlock([int]$c) {
        if ($c -lt 5) {
            return '  ' + $st.Logo[$c] + (' ' * 5)
        }
        if ($c -eq 5) {
            return (' ' * 20)
        }
        return (' ' * 4) + (Style $CLR.Bold 'Flicklance') + (' ' * 7)
    }

    function ContentStepRow([int]$i) {
        $c = $i * 2
        return (RowLine ((LeftBlock $c) + (StepRight $i) + '  '))
    }

    function ConnectorRight([int]$j, [bool]$showBar) {
        $vclr = $CLR.Dim
        if ([int]$st.Steps[$j] -eq 2) { $vclr = $CLR.Red }
        $s = (Style $vclr $G.V) + '  '
        if ($showBar -and [bool]$st.DownloadTotalKnown) {
            $filled = [int][math]::Floor(([int]$st.DownloadPercent * 27) / 100)
            if ($filled -lt 0) { $filled = 0 }
            if ($filled -gt 27) { $filled = 27 }
            for ($b = 0; $b -lt 27; $b++) {
                if ($b -lt $filled) {
                    if ($filled -gt 1) { $t = $b / ($filled - 1.0) } else { $t = 0.0 }
                    $cr = [int][math]::Round(230 + (255 - 230) * $t)
                    $cg = [int][math]::Round(57 + (79 - 57) * $t)
                    $cb = [int][math]::Round(70 + (94 - 70) * $t)
                    $s += Style ("38;2;$cr;$cg;$cb") $G.UPPER
                } else {
                    $s += Style $CLR.Dim $G.UPPER
                }
            }
        } else {
            $s += (' ' * 27)
        }
        return $s
    }

    function ContentConnectorRow([int]$j) {
        $c = $j * 2 + 1
        $showBar = ($j -eq 1 -and [int]$st.Steps[1] -eq 1)
        return (RowLine ((LeftBlock $c) + (ConnectorRight $j $showBar) + '  '))
    }

    function HeaderRow {
        $plain = PadR ([string]$st.HeaderText) 46
        if ([bool]$st.HeaderBold) { $plain = Style $CLR.Bold $plain }
        return (RowLine ('  ' + (Style $CLR.Red $G.GT) + ' ' + $plain + '  '))
    }

    function CardRow([int]$index) {
        if ($index -eq 0) { return (TopLine) }
        if ($index -eq 1) { return (HeaderRow) }
        if ($index -eq 2) { return (SepLine) }
        if ($index -eq 3) { return (BlankRow) }
        if ($index -ge 4 -and $index -le 10) {
            $c = $index - 4
            if (($c % 2) -eq 0) { return (ContentStepRow ([int]($c / 2))) }
            return (ContentConnectorRow ([int](($c - 1) / 2)))
        }
        if ($index -eq 11) { return (BlankRow) }
        if ($index -eq 12) { return (BottomLine) }
        return (BlankRow)
    }

    function DrawInitialCard {
        $rows = @()
        for ($i = 0; $i -lt 13; $i++) { $rows += (CardRow $i) }
        $out = $E + '[?25l' + "`r`n" + ($rows -join "`r`n") + "`r`n`r`n"
        $Host.UI.Write($out)
        $st.CursorHidden = $true
        $st.CardDrawn = $true
        $st.CardH = 13
    }

    function CardUpdate([int[]]$indices) {
        if (-not [bool]$st.CardDrawn) { return }
        $sorted = @($indices | Sort-Object -Unique)
        if ($sorted.Count -eq 0) { return }
        $H = [int]$st.CardH
        $out = ''
        $prev = -1
        foreach ($idx in $sorted) {
            if ($prev -lt 0) {
                $up = ($H + 1) - $idx
                if ($up -gt 0) { $out += $E + '[' + $up + 'A' }
            } else {
                $down = $idx - $prev
                if ($down -gt 0) { $out += "`r" + $E + '[' + $down + 'B' }
            }
            $out += (CardRow ([int]$idx))
            $prev = [int]$idx
        }
        $back = ($H + 1) - $prev
        if ($back -gt 0) { $out += "`r" + $E + '[' + $back + 'B' }
        $Host.UI.Write($out)
    }

    function CardFinish([int[]]$indices, [string[]]$footerRows) {
        $H = [int]$st.CardH
        $sorted = @($indices | Sort-Object -Unique | Where-Object { $_ -lt ($H - 1) })
        $out = ''
        $prev = -1
        foreach ($idx in $sorted) {
            if ($prev -lt 0) {
                $up = ($H + 1) - $idx
                if ($up -gt 0) { $out += $E + '[' + $up + 'A' }
            } else {
                $down = $idx - $prev
                if ($down -gt 0) { $out += "`r" + $E + '[' + $down + 'B' }
            }
            $out += (CardRow ([int]$idx))
            $prev = [int]$idx
        }
        if ($prev -ge 0) {
            $back = ($H + 1) - $prev
            if ($back -gt 0) { $out += "`r" + $E + '[' + $back + 'B' }
        }
        $out += $E + '[2A'
        $out += (SepLine)
        foreach ($fr in $footerRows) {
            $out += "`r`n" + $fr
        }
        $out += "`r`n" + (BottomLine) + "`r`n`r`n"
        $Host.UI.Write($out)
        $st.CardH = $H + $footerRows.Count + 1
    }

    function TestResize {
        if ($st.Mode -ne 'card') { return $false }
        try {
            $w = [Console]::WindowWidth
            $h = [Console]::WindowHeight
        } catch {
            return $true
        }
        if ($w -ne [int]$st.WinW -or $h -ne [int]$st.WinH) { return $true }
        return $false
    }

    function GetCompactWidth {
        try { $w = [Console]::WindowWidth } catch { $w = 80 }
        if ($w -lt 2) { $w = 2 }
        return $w - 1
    }

    function CompactLine([int]$i) {
        $state = [int]$st.Steps[$i]
        $marker = $G.RING
        $mclr = $CLR.Dim
        $lclr = $CLR.Dim
        $vclr = $CLR.Dim
        $label = StepLabel $i $state
        $value = [string]$st.Values[$i]
        if ($state -eq 1) {
            $marker = $G.DOT
            $mclr = PulseColor ([int]$st.Pulse)
            $lclr = ''
            $vclr = ''
            if ($i -eq 1) {
                $value = DownloadValue ([int]$st.DownloadPercent) ([string]$st.DownloadMb) ([bool]$st.DownloadTotalKnown)
            }
        } elseif ($state -eq 2) {
            $marker = $G.OK
            $mclr = $CLR.Green
            $lclr = ''
            $vclr = ''
        } elseif ($state -eq 3) {
            $marker = $G.X
            $mclr = $CLR.Red
            $lclr = ''
            $vclr = ''
            $value = ''
        }
        $max = GetCompactWidth
        $avail = $max - 2
        if ($avail -lt 1) { $avail = 1 }
        if (($label.Length + 1 + $value.Length) -gt $avail) {
            if ($state -eq 0 -or $state -eq 3) {
                $label = Clip $label $avail
                $value = ''
            } else {
                $room = $avail - $label.Length - 1
                if ($room -lt 0) {
                    $label = Clip $label $avail
                    $value = ''
                } else {
                    $value = Clip $value $room
                }
            }
        }
        $line = (Style $mclr $marker) + ' ' + (Style $lclr $label)
        if ($value -ne '') { $line += ' ' + (Style $vclr $value) }
        return $line
    }

    function CompactWriteActive([int]$i) {
        $Host.UI.Write("`r" + (CompactLine $i) + $E + '[K')
        $st.CompactOpen = $true
        $st.CompactStep = $i
    }

    function CompactFinishLine([int]$i) {
        if ([bool]$st.CompactOpen) {
            $Host.UI.Write("`r" + (CompactLine $i) + $E + '[K' + "`r`n")
        } else {
            $Host.UI.Write((CompactLine $i) + "`r`n")
        }
        $st.CompactOpen = $false
        $st.CompactStep = -1
    }

    function EnterCompactBelow {
        $st.Mode = 'compact'
        $out = $E + '[0m' + "`r`n"
        if ([bool]$st.CursorHidden) {
            $out += $E + '[?25h'
            $st.CursorHidden = $false
        }
        $Host.UI.Write($out)
        $st.CompactOpen = $false
        $st.CompactStep = -1
        for ($i = 0; $i -lt 4; $i++) {
            $s = [int]$st.Steps[$i]
            if ($s -eq 2) {
                $Host.UI.Write((CompactLine $i) + "`r`n")
            } elseif ($s -eq 1) {
                $Host.UI.Write((CompactLine $i))
                $st.CompactOpen = $true
                $st.CompactStep = $i
                break
            } elseif ($s -eq 3) {
                $Host.UI.Write((CompactLine $i) + "`r`n")
                break
            }
        }
    }

    function GetFolderDisplay([string]$dir) {
        $defaultDir = Join-Path $env:LOCALAPPDATA 'Programs\Flicklance'
        $d = $dir.TrimEnd([char[]]@('\', '/'))
        $def = $defaultDir.TrimEnd([char[]]@('\', '/'))
        if ($d -ieq $def) { return 'Programs\Flicklance' }
        return $dir
    }

    function ShortenPath([string]$path, [int]$max) {
        if ($max -le 0) { return '' }
        if ($path.Length -le $max) { return $path }
        if ($max -eq 1) { return $G.ELL }
        return $G.ELL + $path.Substring($path.Length - ($max - 1))
    }

    function FooterReadyRow {
        $rightPlain = $st.StartText + '  ' + $G.MID + '  ' + $st.DesktopText
        $rightLen = $rightPlain.Length
        $leftMax = 48 - $rightLen - 2
        if ($leftMax -lt 1) { $leftMax = 1 }
        $left = ShortenPath ([string]$st.FolderText) $leftMax
        $gap = 48 - $left.Length - $rightLen
        if ($gap -lt 1) { $gap = 1 }
        $right = ''
        if ([bool]$st.StartMissing) { $right += (Style $CLR.Dim $st.StartText) }
        else { $right += $st.StartText }
        $right += (Style $CLR.Dim ('  ' + $G.MID + '  '))
        if ([bool]$st.DesktopMissing) { $right += (Style $CLR.Dim $st.DesktopText) }
        else { $right += $st.DesktopText }
        return (RowLine ('  ' + $left + (' ' * $gap) + $right + '  '))
    }

    function WrapText([string]$text, [int]$width) {
        if ($width -lt 1) { $width = 1 }
        $clean = ($text -replace '\s+', ' ').Trim()
        if ($clean.Length -eq 0) { return @('') }
        $words = $clean.Split(' ')
        $lines = @()
        $cur = ''
        foreach ($w in $words) {
            $word = $w
            while ($word.Length -gt $width) {
                if ($cur.Length -gt 0) { $lines += $cur; $cur = '' }
                $lines += $word.Substring(0, $width)
                $word = $word.Substring($width)
            }
            if ($word.Length -eq 0) { continue }
            if ($cur.Length -eq 0) { $cur = $word }
            elseif (($cur.Length + 1 + $word.Length) -le $width) { $cur += ' ' + $word }
            else { $lines += $cur; $cur = $word }
        }
        if ($cur.Length -gt 0 -or $lines.Count -eq 0) { $lines += $cur }
        return $lines
    }

    function FooterErrorRows {
        $rows = @()
        $lines = WrapText ([string]$st.FooterError) 48
        foreach ($ln in $lines) {
            $rows += (RowLine ('  ' + (PadR $ln 48) + '  '))
        }
        if ([bool]$st.FooterSafe) {
            $rows += (RowLine ('  ' + (Style $CLR.Dim (PadR 'Safe to run the command again' 48)) + '  '))
        }
        return $rows
    }

    function GetPlainShortcuts([bool]$startAdded, [bool]$desktopAdded) {
        $a = 'Start menu'
        if (-not $startAdded) { $a = 'Start menu missing' }
        $b = 'Desktop'
        if (-not $desktopAdded) { $b = 'Desktop missing' }
        return $a + ', ' + $b
    }

    function WriteCompactReady {
        $max = GetCompactWidth
        $ready = 'flicklance ' + [string]$st.Values[3] + ' is ready'
        if ((2 + $ready.Length) -gt $max) { $ready = Clip $ready ([math]::Max(0, $max - 2)) }
        $line = (Style $CLR.Red $G.GT) + ' ' + (Style $CLR.Bold $ready)
        $folder = ShortenPath ([string]$st.FolderText) ([math]::Max(1, $max))
        $rightPlain = $st.StartText + '  ' + $G.MID + '  ' + $st.DesktopText
        $right = ''
        if ($rightPlain.Length -le $max) {
            if ([bool]$st.StartMissing) { $right += (Style $CLR.Dim $st.StartText) }
            else { $right += $st.StartText }
            $right += (Style $CLR.Dim ('  ' + $G.MID + '  '))
            if ([bool]$st.DesktopMissing) { $right += (Style $CLR.Dim $st.DesktopText) }
            else { $right += $st.DesktopText }
        } else {
            $right = Clip $rightPlain $max
        }
        $Host.UI.Write($line + "`r`n" + $folder + "`r`n" + $right + "`r`n")
    }

    function WriteCompactFailureTail([int]$failedStep, [string]$message) {
        $max = GetCompactWidth
        for ($j = $failedStep + 1; $j -lt 4; $j++) {
            if ([int]$st.Steps[$j] -eq 0) {
                $Host.UI.Write((CompactLine $j) + "`r`n")
            }
        }
        $header = (Style $CLR.Red $G.GT) + ' ' + (Clip ([string]$st.HeaderText) ([math]::Max(0, $max - 2)))
        $out = $header + "`r`n"
        $lines = WrapText $message $max
        foreach ($ln in $lines) { $out += $ln + "`r`n" }
        if ([bool]$st.FooterSafe) {
            $out += (Style $CLR.Dim (Clip 'Safe to run the command again' $max)) + "`r`n"
        }
        $Host.UI.Write($out)
    }

    function Start-Step([int]$i) {
        $st.Steps[$i] = 1
        $st.Pulse = 0
        $st.ActiveStep = $i
        if ($st.Mode -eq 'plain') { return }
        if ($st.Mode -eq 'card') {
            if (TestResize) { EnterCompactBelow; return }
            CardUpdate @(4 + 2 * $i)
            return
        }
        CompactWriteActive $i
    }

    function Complete-Step([int]$i, [string]$value) {
        $st.Steps[$i] = 2
        $st.Values[$i] = $value
        if ($st.Mode -eq 'plain') {
            $line = StepLabel $i 2
            if ($value -ne '') { $line += ' ' + $value }
            Write-Host $line
            return
        }
        if ($st.Mode -eq 'card') {
            if (TestResize) { EnterCompactBelow; return }
            $idx = @(4 + 2 * $i)
            if ($i -lt 3) { $idx += (5 + 2 * $i) }
            if ($i -eq 0) { $idx += 10 }
            CardUpdate $idx
            return
        }
        CompactFinishLine $i
    }

    function Update-Download([int]$percent, [string]$mb, [bool]$known, [int]$phase) {
        $st.DownloadPercent = $percent
        $st.DownloadMb = $mb
        $st.DownloadTotalKnown = $known
        $st.Pulse = $phase
        if ($st.Mode -eq 'plain') { return }
        if ($st.Mode -eq 'card') {
            if (TestResize) { EnterCompactBelow; return }
            CardUpdate @(6, 7)
            return
        }
        if ([bool]$st.CompactOpen) {
            $Host.UI.Write("`r" + (CompactLine 1) + $E + '[K')
        } else {
            CompactWriteActive 1
        }
    }

    function Update-Pulse([int]$phase) {
        $st.Pulse = $phase
        if ($st.Mode -eq 'plain') { return }
        if ($st.Mode -eq 'card') {
            if (TestResize) { EnterCompactBelow; return }
            CardUpdate @(10)
            return
        }
        if ([bool]$st.CompactOpen) {
            $Host.UI.Write("`r" + (CompactLine ([int]$st.CompactStep)) + $E + '[K')
        }
    }

    function Complete-Install([string]$displayNew, [string]$installDir, [bool]$startAdded, [bool]$desktopAdded) {
        $st.Steps[3] = 2
        $st.Values[3] = $displayNew
        $st.HeaderText = 'flicklance ' + $displayNew + ' is ready'
        $st.HeaderBold = $true
        $st.FolderText = GetFolderDisplay $installDir
        $st.StartMissing = -not $startAdded
        if ($st.StartMissing) { $st.StartText = 'Start menu missing' } else { $st.StartText = 'Start menu' }
        $st.DesktopMissing = -not $desktopAdded
        if ($st.DesktopMissing) { $st.DesktopText = 'Desktop missing' } else { $st.DesktopText = 'Desktop' }
        if ($st.Mode -eq 'plain') {
            Write-Host ((StepLabel 3 2) + ' ' + $displayNew)
            Write-Host ('flicklance ' + $displayNew + ' is ready')
            Write-Host ([string]$st.FolderText)
            Write-Host (GetPlainShortcuts $startAdded $desktopAdded)
            return
        }
        if ($st.Mode -eq 'card') {
            if (TestResize) {
                EnterCompactBelow
                WriteCompactReady
                return
            }
            $footer = @(FooterReadyRow)
            CardFinish @(1, 10) $footer
            return
        }
        CompactFinishLine 3
        WriteCompactReady
    }

    function Show-Failure([int]$failedStep, [string]$message, [string]$header = 'installation failed', [bool]$stepDone = $false) {
        if ($stepDone) { $st.Steps[$failedStep] = 2 } else { $st.Steps[$failedStep] = 3 }
        $st.HeaderText = $header
        $st.HeaderBold = $stepDone
        $st.FooterError = $message
        if ($st.Mode -eq 'card') {
            if (TestResize) {
                EnterCompactBelow
                WriteCompactFailureTail $failedStep $message
                return
            }
            $idx = @(1, (4 + 2 * $failedStep))
            if ($failedStep -eq 1) { $idx += 7 }
            $footer = @(FooterErrorRows)
            CardFinish $idx $footer
            return
        }
        if ([bool]$st.CompactOpen) {
            $Host.UI.Write("`r" + (CompactLine $failedStep) + $E + '[K' + "`r`n")
            $st.CompactOpen = $false
            $st.CompactStep = -1
        } else {
            $Host.UI.Write((CompactLine $failedStep) + "`r`n")
        }
        WriteCompactFailureTail $failedStep $message
    }

    function Test-NonInteractiveCommand {
        try {
            $argsList = [Environment]::GetCommandLineArgs()
        } catch {
            return $false
        }
        $hasCommand = $false
        $noExit = $false
        foreach ($a in $argsList) {
            if ($null -eq $a) { continue }
            $s = $a.Trim().ToLowerInvariant()
            if ($s -eq '-noexit' -or $s -eq '-noe') { $noExit = $true }
            if ($s -eq '-command' -or $s -eq '-c' -or $s -eq '-encodedcommand' -or $s -eq '-e' -or $s -eq '-ec' -or $s -eq '-file' -or $s -eq '-f') {
                $hasCommand = $true
            }
        }
        return ($hasCommand -and -not $noExit)
    }

    $st.Logo = BuildLogo

    $mode = 'plain'
    $canVt = $false
    if ($Host.Name -eq 'ConsoleHost') {
        try {
            if (-not [Console]::IsOutputRedirected) {
                $canVt = [bool]$Host.UI.SupportsVirtualTerminal
            }
        } catch {
            $canVt = $false
        }
    }
    if (-not $canVt -or -not [string]::IsNullOrEmpty($env:NO_COLOR)) {
        $mode = 'plain'
    } else {
        try {
            $cw = [Console]::WindowWidth
            $ch = [Console]::WindowHeight
            if ($cw -lt 60 -or $ch -lt 22) {
                $mode = 'compact'
            } else {
                $mode = 'card'
                $st.WinW = $cw
                $st.WinH = $ch
            }
        } catch {
            $mode = 'plain'
        }
    }
    $st.Mode = $mode

    try {
        if ($st.Mode -eq 'plain') {
            Write-Host 'Flicklance installer'
            Write-Host ''
        } elseif ($st.Mode -eq 'card') {
            DrawInitialCard
        }

        Start-Step 0
        try {
            $release = Invoke-RestMethod -Uri $releaseUrl -UseBasicParsing -UserAgent 'FlicklanceInstaller'
        } catch {
            $err = $_
            $status = 0
            $message = [string]$err.Exception.Message
            $ex = $err.Exception
            while ($null -ne $ex) {
                try {
                    if ($ex -is [Net.WebException] -and $null -ne $ex.Response -and $null -ne $ex.Response.StatusCode) {
                        $status = [int]$ex.Response.StatusCode
                    }
                } catch { }
                if ($null -ne $ex.Message -and $ex.Message.Length -gt 0) {
                    $message = [string]$ex.Message
                }
                $ex = $ex.InnerException
            }
            if ($status -eq 404 -or $message -match '\b404\b') {
                throw 'No Flicklance release was found (GitHub returned 404).'
            }
            throw "Could not fetch the latest Flicklance release: $message"
        }

        if ($null -eq $release) {
            throw 'No Flicklance release was found.'
        }
        $version = [string]$release.tag_name
        if ([string]::IsNullOrWhiteSpace($version)) {
            $version = [string]$release.name
        }
        if ([string]::IsNullOrWhiteSpace($version)) {
            $version = 'latest'
        }

        $existingDir = $null
        $legacyInstall = $false
        try {
            $entry = Get-ItemProperty -LiteralPath $uninstallKey -Name 'InstallLocation' -ErrorAction Stop
            if ($null -ne $entry -and -not [string]::IsNullOrWhiteSpace([string]$entry.InstallLocation)) {
                $existingDir = [string]$entry.InstallLocation
            }
        } catch { }
        if ([string]::IsNullOrWhiteSpace($existingDir)) {
            $legacyKeys = @(
                'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Aorta',
                'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\{13a9c91d-d678-41d1-803b-082b7602a815}_is1'
            )
            foreach ($legacyKey in $legacyKeys) {
                try {
                    if (Test-Path -LiteralPath $legacyKey) {
                        $legacyInstall = $true
                        try {
                            $entry = Get-ItemProperty -LiteralPath $legacyKey -Name 'InstallLocation' -ErrorAction Stop
                            if ($null -ne $entry -and -not [string]::IsNullOrWhiteSpace([string]$entry.InstallLocation)) {
                                $existingDir = [string]$entry.InstallLocation
                                break
                            }
                        } catch { }
                    }
                } catch { }
            }
        }
        if ([string]::IsNullOrWhiteSpace($existingDir)) {
            if ($legacyInstall) {
                $existingDir = Join-Path $env:LOCALAPPDATA 'Programs\Aorta'
            } else {
                $existingDir = Join-Path $env:LOCALAPPDATA 'Programs\Flicklance'
            }
        }
        $installedExeExisted = $legacyInstall
        $oldVersion = $null
        $oldExeCandidates = @(
            (Join-Path $existingDir 'flicklance.exe'),
            (Join-Path $existingDir 'aorta.exe')
        )
        foreach ($oldExe in $oldExeCandidates) {
            try {
                if (Test-Path -LiteralPath $oldExe) {
                    $installedExeExisted = $true
                    try {
                        $oldItem = Get-Item -LiteralPath $oldExe -ErrorAction Stop
                        if ($null -ne $oldItem -and $null -ne $oldItem.VersionInfo) {
                            $oldVersion = [string]$oldItem.VersionInfo.FileVersion
                            if ([string]::IsNullOrWhiteSpace($oldVersion)) {
                                $oldVersion = [string]$oldItem.VersionInfo.ProductVersion
                            }
                        }
                    } catch { }
                    if (-not [string]::IsNullOrWhiteSpace([string]$oldVersion)) { break }
                }
            } catch { }
        }

        $oldVersionText = ''
        if ($null -ne $oldVersion) { $oldVersionText = $oldVersion.Trim() }
        $newNorm = $version.Trim()
        if ($newNorm.StartsWith('v') -or $newNorm.StartsWith('V')) { $newNorm = $newNorm.Substring(1) }
        $newNorm = $newNorm -replace '(\.0)+$', ''
        $oldNorm = $oldVersionText
        if ($oldNorm.StartsWith('v') -or $oldNorm.StartsWith('V')) { $oldNorm = $oldNorm.Substring(1) }
        $oldNorm = $oldNorm -replace '(\.0)+$', ''

        if (-not $installedExeExisted) {
            $st.Kind = 'Install'
        } elseif ($oldVersionText -ne '' -and $oldNorm -eq $newNorm) {
            $st.Kind = 'Reinstall'
        } else {
            $st.Kind = 'Update'
        }

        $displayNew = FormatVersion $version
        $displayOld = FormatVersion $oldVersionText
        $foundValue = $displayNew
        if ($installedExeExisted -and $oldVersionText -ne '' -and $oldNorm -ne $newNorm) {
            $arrow = $G.ARROW
            if ($st.Mode -eq 'plain') { $arrow = '->' }
            $foundValue = $displayOld + ' ' + $arrow + ' ' + $displayNew
        }
        Complete-Step 0 $foundValue

        Start-Step 1
        $asset = $null
        if ($null -ne $release.assets) {
            $asset = @($release.assets | Where-Object { $_.name -eq 'flicklance.exe' }) | Select-Object -First 1
        }
        if ($null -eq $asset) {
            throw "Flicklance release $version does not contain flicklance.exe."
        }
        if ([string]::IsNullOrWhiteSpace([string]$asset.browser_download_url)) {
            throw "Flicklance release $version has no download URL for flicklance.exe."
        }

        $downloadUrl = [string]$asset.browser_download_url
        $downloadUri = $null
        try {
            $downloadUri = [Uri]$downloadUrl
        } catch {
            throw 'The flicklance.exe download URL is not valid.'
        }
        if ($null -eq $downloadUri -or -not $downloadUri.IsAbsoluteUri -or $downloadUri.Scheme -ine 'https') {
            throw 'The flicklance.exe download URL is not HTTPS; refusing to download it.'
        }
        $downloadHost = $downloadUri.Host.ToLowerInvariant()
        $hostAllowed = ($downloadHost -eq 'github.com') -or $downloadHost.EndsWith('.github.com') -or $downloadHost.EndsWith('.githubusercontent.com')
        if (-not $hostAllowed) {
            throw "The flicklance.exe download URL is not hosted by GitHub ($downloadHost); refusing to download it."
        }
        $tempDir = Join-Path ([IO.Path]::GetTempPath()) ('FlicklanceInstall-' + [Guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path $tempDir | Out-Null
        $downloadPath = Join-Path $tempDir 'flicklance.exe'

        $maxDownloadBytes = [long](64 * 1024 * 1024)
        $downloaded = [long]0
        $total = [long]-1
        $response = $null
        $stream = $null
        $fileStream = $null
        try {
            $request = [Net.HttpWebRequest]::Create($downloadUrl)
            $request.Method = 'GET'
            $request.UserAgent = 'FlicklanceInstaller'
            $request.AllowAutoRedirect = $true
            $response = $request.GetResponse()
            $total = [long]$response.ContentLength
            if ($total -gt $maxDownloadBytes) {
                throw "The flicklance.exe download is larger than the 64 MB limit ($total bytes)."
            }
            $stream = $response.GetResponseStream()
            $fileStream = [IO.File]::Create($downloadPath)
            $buffer = New-Object byte[] 65536
            $lastPercent = -1
            $lastTenths = -1
            $lastPhase = -1
            while (($read = $stream.Read($buffer, 0, $buffer.Length)) -gt 0) {
                if (($downloaded + $read) -gt $maxDownloadBytes) {
                    throw 'The flicklance.exe download exceeded the 64 MB limit.'
                }
                $fileStream.Write($buffer, 0, $read)
                $downloaded += $read
                if ($st.Mode -ne 'plain') {
                    $phase = GetPulsePhase
                    if ($total -gt 0) {
                        $percent = [int][math]::Floor(($downloaded * 100) / $total)
                        if ($percent -gt 100) { $percent = 100 }
                        if ($percent -ne $lastPercent -or $phase -ne $lastPhase) {
                            $lastPercent = $percent
                            $lastPhase = $phase
                            $dlMb = ([double]$downloaded / 1MB).ToString('0.0', [Globalization.CultureInfo]::InvariantCulture)
                            Update-Download $percent $dlMb $true $phase
                        }
                    } else {
                        $tenths = [int][math]::Floor(($downloaded * 10) / 1MB)
                        if ($tenths -ne $lastTenths -or $phase -ne $lastPhase) {
                            $lastTenths = $tenths
                            $lastPhase = $phase
                            $dlMb = ([double]$downloaded / 1MB).ToString('0.0', [Globalization.CultureInfo]::InvariantCulture)
                            Update-Download 0 $dlMb $false $phase
                        }
                    }
                }
            }
            if ($total -ge 0 -and $downloaded -ne $total) {
                throw "The flicklance.exe download was incomplete (got $downloaded of $total bytes)."
            }
        } catch {
            $err = $_
            $webError = $null
            $ioError = $null
            $ex = $err.Exception
            while ($null -ne $ex) {
                if ($null -eq $webError -and $ex -is [Net.WebException]) { $webError = $ex }
                if ($null -eq $ioError -and $ex -is [IO.IOException]) { $ioError = $ex }
                $ex = $ex.InnerException
            }
            if (($null -ne $webError -or $null -ne $ioError) -and $total -ge 0 -and $downloaded -lt $total) {
                throw "The flicklance.exe download was incomplete (got $downloaded of $total bytes)."
            }
            if ($null -ne $webError) {
                $status = 0
                $errResponse = $null
                try {
                    $errResponse = $webError.Response
                    if ($null -ne $errResponse -and $null -ne $errResponse.StatusCode) {
                        $status = [int]$errResponse.StatusCode
                    }
                } catch { }
                if ($null -ne $errResponse -and -not [object]::ReferenceEquals($errResponse, $response)) {
                    try { $errResponse.Close() } catch { }
                }
                if ($status -ne 0) {
                    throw "Could not download flicklance.exe (HTTP $status)."
                }
                throw "Could not download flicklance.exe: $($webError.Message)"
            }
            if ($null -ne $ioError) {
                throw "Could not download flicklance.exe: $($ioError.Message)"
            }
            throw
        } finally {
            if ($null -ne $fileStream) { try { $fileStream.Dispose() } catch { } }
            if ($null -ne $stream) { try { $stream.Dispose() } catch { } }
            if ($null -ne $response) { try { $response.Close() } catch { } }
        }

        $dlMb = ([double]$downloaded / 1MB).ToString('0.0', [Globalization.CultureInfo]::InvariantCulture)
        Complete-Step 1 ($dlMb + ' MB')

        Start-Step 2
        $digest = [string]$asset.digest
        if ($digest -notmatch '^(?i:sha256):[0-9a-fA-F]{64}$') {
            throw 'The flicklance.exe release asset has no valid sha256 digest; refusing to run it.'
        }
        $expected = $digest.Substring(7).ToLowerInvariant()
        $actual = (Get-FileHash -LiteralPath $downloadPath -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($actual -ne $expected) {
            throw "SHA-256 mismatch for flicklance.exe (expected $expected, got $actual); refusing to run it."
        }
        Complete-Step 2 'SHA-256'

        Start-Step 3
        try {
            $installer = Start-Process -FilePath $downloadPath -ArgumentList '--install' -PassThru
        } catch {
            throw "Could not start the Flicklance installer: $($_.Exception.Message)"
        }
        $setupStarted = $true
        if ($null -ne $installer) {
            if ($PSVersionTable.PSVersion.Major -lt 6) {
                try { $null = $installer.Handle } catch { }
            }
            $lastPhase = [int]$st.Pulse
            while (-not $installer.HasExited) {
                $phase = GetPulsePhase
                if ($phase -ne $lastPhase) {
                    $lastPhase = $phase
                    Update-Pulse $phase
                }
                $null = $installer.WaitForExit(80)
            }
        }
        if ($null -eq $installer -or $installer.ExitCode -ne 0) {
            $code = 'unknown'
            if ($null -ne $installer) { $code = $installer.ExitCode }
            throw "Flicklance installation failed (code $code)."
        }

        $installDir = $null
        try {
            $entry = Get-ItemProperty -LiteralPath $uninstallKey -Name 'InstallLocation' -ErrorAction Stop
            if ($null -ne $entry -and -not [string]::IsNullOrWhiteSpace([string]$entry.InstallLocation)) {
                $installDir = [string]$entry.InstallLocation
            }
        } catch { }
        if ([string]::IsNullOrWhiteSpace($installDir)) {
            throw 'Flicklance installation finished but did not register an InstallLocation.'
        }
        $installedExe = Join-Path $installDir 'flicklance.exe'
        if (-not (Test-Path -LiteralPath $installedExe)) {
            throw "Flicklance installation finished but $installedExe was not found."
        }
        try {
            $installedHash = (Get-FileHash -LiteralPath $installedExe -Algorithm SHA256).Hash.ToLowerInvariant()
        } catch {
            throw "Could not verify the installed flicklance.exe: $($_.Exception.Message)"
        }
        if ($installedHash -ne $actual) {
            throw 'The installed flicklance.exe does not match the downloaded flicklance.exe (SHA-256 mismatch).'
        }
        $installed = $true

        $startShortcut = $null
        try {
            $programsDir = [System.Environment]::GetFolderPath([System.Environment+SpecialFolder]::Programs)
            if ([string]::IsNullOrWhiteSpace($programsDir)) {
                $programsDir = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'
            }
            $startShortcut = Join-Path $programsDir 'Flicklance.lnk'
        } catch {
            $startShortcut = $null
        }
        $startShortcutAdded = $false
        if (-not [string]::IsNullOrWhiteSpace($startShortcut)) {
            try {
                $startShortcutAdded = [bool](Test-Path -LiteralPath $startShortcut)
            } catch {
                $startShortcutAdded = $false
            }
        }

        $desktopShortcut = $null
        try {
            $desktopDir = [System.Environment]::GetFolderPath([System.Environment+SpecialFolder]::DesktopDirectory)
            if ([string]::IsNullOrWhiteSpace($desktopDir)) {
                $desktopDir = Join-Path $env:USERPROFILE 'Desktop'
            }
            $desktopShortcut = Join-Path $desktopDir 'Flicklance.lnk'
        } catch {
            $desktopShortcut = $null
        }
        $desktopShortcutAdded = $false
        if (-not [string]::IsNullOrWhiteSpace($desktopShortcut)) {
            try {
                $desktopShortcutAdded = [bool](Test-Path -LiteralPath $desktopShortcut)
            } catch {
                $desktopShortcutAdded = $false
            }
        }

        try {
            Start-Process -FilePath $installedExe
        } catch {
            if ($installed) {
                throw "Flicklance installed successfully, but could not be opened automatically: $($_.Exception.Message)"
            }
            throw "Could not open Flicklance: $($_.Exception.Message)"
        }
        Complete-Install $displayNew $installDir $startShortcutAdded $desktopShortcutAdded
    } catch {
        if ($st.Mode -eq 'plain') {
            throw
        }
        $failureMessage = [string]$_.Exception.Message
        $st.FooterSafe = -not $setupStarted
        try {
            if ($installed) {
                if ($failureMessage -notmatch 'installed successfully') {
                    $failureMessage = "Flicklance installed successfully, but could not be opened automatically: $failureMessage"
                }
                Show-Failure ([int]$st.ActiveStep) $failureMessage 'flicklance installed' $true
            } else {
                Show-Failure ([int]$st.ActiveStep) $failureMessage
            }
        } catch {
            try { Write-Host $failureMessage } catch { }
        }
        if (Test-NonInteractiveCommand) {
            try { $Host.SetShouldExit(1) } catch { }
        }
    } finally {
        if ($st.Mode -ne 'plain') {
            try { $Host.UI.Write($E + '[0m' + $E + '[?25h') } catch { }
        }
        if ($null -ne $tempDir) {
            Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}
