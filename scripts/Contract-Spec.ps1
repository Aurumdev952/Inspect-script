<#
  The two RISA contracts the tool inspects against, and one row per contract
  model. Each row points at its contract; the contract carries what differs
  between them (camera required, how the category is written to the Sheet).

  Lot 2 laptops: 000008/G/ICB/2024/2025/RISA (SALTEL), Amendment No. 2.
  Categories 5-8 and the alternative model the amendment allows for each.
  Specs not listed for an alternative are not checked for it (the amendment
  lists only CPU, graphics, RAM, storage and display for alternatives).

  Desktops: 000002/G/ICB/2024/2025/RISA (MAICO LTD), Amendment No. 2.
  Categories 1-5. Screen is the monitor delivered with the desktop. Every
  spec item Windows can read is checked; the rest is in the contract's ByEye
  list for the inspector to look at.

  A spec field that is missing or $null on a row or contract is not checked
  for it, so laptop rows simply leave the desktop-only fields out.

  Get-ContractEvaluation takes the facts read from a PC and returns the chosen
  contract model and one result per check. It reads nothing from Windows, so
  tests can feed it any PC.
#>

# CategoryPrefix: the Sheet's Summary formulas count laptop categories as the
# bare values '5'..'8', so laptops keep them; desktops become 'Desktop 1'..'5'.
$script:LaptopContract = [pscustomobject]@{
    Name = 'Lot 2 laptops'; Reference = '000008/G/ICB/2024/2025/RISA'; Supplier = 'SALTEL'
    CameraRequired = $true; CategoryPrefix = ''
    WifiModel = $null; Ethernet = $null; KeyboardMouse = $null; SelfHealingBios = $null; ByEye = $null
}
$script:DesktopContract = [pscustomobject]@{
    Name = 'Desktops'; Reference = '000002/G/ICB/2024/2025/RISA'; Supplier = 'MAICO LTD'
    CameraRequired = $false; CategoryPrefix = 'Desktop '
    WifiModel = @{ Label = 'Intel Wi-Fi 6E AX211'; Match = 'AX211' }
    Ethernet = $true; KeyboardMouse = $true; SelfHealingBios = $true
    ByEye = @(
        'keyboard (wired, QWERTY English UK, numeric keypad, backlit on categories 4-5 only, 1.5m cable on 1-3)'
        'mouse (USB-A optical, 3 buttons, up to 1600 dpi)'
        'ports and audio jacks'
        'DisplayPort and HDMI cables (1.8m)'
        'Type G power cables'
        'Kensington lock slot'
        'monitor stand (tilt, height, pivot) and curved screen on category 5'
        'USB ports can be turned on and off in the BIOS'
        'Energy Star, RoHS and EPEAT Silver labels'
        '3-year warranty'
    )
}
$script:Contracts = @($script:LaptopContract, $script:DesktopContract)

$script:IntelUhd     = @{ Label = 'Intel UHD Graphics'; Match = 'Intel.*Graphics' }
$script:RealtekAudio = @{ Label = 'Realtek HD Audio'; Match = 'Realtek' }
$script:AnyAudio     = @{ Label = 'audio device'; Match = '.' }

$script:ContractModels = @(
    [pscustomobject]@{
        Contract = $script:LaptopContract; Id = '5'; Category = 5; Alternative = $false; PriceRwf = 2009540
        Name = 'HP EliteBook 640 14 inch G11'; ModelMatch = 'EliteBook 640.*G11'
        Cpu = @{ Label = 'Intel Core Ultra 7'; Meets = 'Ultra 7'; Above = 'Ultra 9' }
        RamGB = 8; DiskGB = 512; Gpu = $null
        Screen = @{ Width = 1920; Height = 1200; Inches = 14 }; Touch = $false
        Fingerprint = $true; BatteryWh = 60
    }
    [pscustomobject]@{
        Contract = $script:LaptopContract; Id = '5-alt'; Category = 5; Alternative = $true; PriceRwf = 2009540
        Name = 'HP OmniBook 5 Flip'; ModelMatch = 'OmniBook 5 Flip'
        Cpu = @{ Label = 'Intel Core 7 (10 cores, 12 threads)'; Meets = 'Core\(TM\) 7 \d|Core 7 \d'; Above = 'Ultra [79]|Core\(TM\) 9 \d|Core 9 \d' }
        RamGB = 16; DiskGB = 1000; Gpu = $null
        Screen = @{ Width = 1920; Height = 1200; Inches = 14 }; Touch = $false
        Fingerprint = $null; BatteryWh = $null
    }
    [pscustomobject]@{
        Contract = $script:LaptopContract; Id = '6'; Category = 6; Alternative = $false; PriceRwf = 1964700
        Name = 'HP EliteBook 640 14 inch G11'; ModelMatch = 'EliteBook 640.*G11'
        Cpu = @{ Label = 'Intel Core Ultra 7'; Meets = 'Ultra 7'; Above = 'Ultra 9' }
        RamGB = 16; DiskGB = 1000; Gpu = $null
        Screen = @{ Width = 1920; Height = 1200; Inches = 14 }; Touch = $true
        Fingerprint = $true; BatteryWh = 55
    }
    [pscustomobject]@{
        Contract = $script:LaptopContract; Id = '6-alt'; Category = 6; Alternative = $true; PriceRwf = 1964700
        Name = 'HP OmniBook 5 Flip'; ModelMatch = 'OmniBook 5 Flip'
        Cpu = @{ Label = 'Intel Core 7 (10 cores, 12 threads)'; Meets = 'Core\(TM\) 7 \d|Core 7 \d'; Above = 'Ultra [79]|Core\(TM\) 9 \d|Core 9 \d' }
        RamGB = 16; DiskGB = 1000; Gpu = $null
        Screen = @{ Width = 1920; Height = 1200; Inches = 14 }; Touch = $true
        Fingerprint = $null; BatteryWh = $null
    }
    [pscustomobject]@{
        Contract = $script:LaptopContract; Id = '7'; Category = 7; Alternative = $false; PriceRwf = 5900000
        Name = 'HP ZBook Fury 16 G11'; ModelMatch = 'ZBook Fury 16.*G11'
        Cpu = @{ Label = 'Intel Core i7-14650HX'; Meets = 'i7-14\d{3}HX'; Above = 'i9-1[4-9]\d{3}HX' }
        RamGB = 16; DiskGB = 1000
        Gpu = @{ Label = 'NVIDIA GeForce RTX 40 series, 8GB'; Meets = 'RTX 40[6-9]0'; Above = 'RTX 50[6-9]0' }
        Screen = @{ Width = 1920; Height = 1080; Inches = 16 }; Touch = $null
        Fingerprint = $true; BatteryWh = 80
    }
    [pscustomobject]@{
        Contract = $script:LaptopContract; Id = '7-alt'; Category = 7; Alternative = $true; PriceRwf = 5900000
        Name = 'HP OMEN 16'; ModelMatch = 'OMEN.*16'
        Cpu = @{ Label = 'Intel Core Ultra 7 255H'; Meets = 'Ultra 7 2\d\dH'; Above = 'Ultra 9 2\d\dH' }
        RamGB = 16; DiskGB = 1000
        Gpu = @{ Label = 'NVIDIA GeForce RTX 5060, 8GB'; Meets = 'RTX 5060'; Above = 'RTX 50[7-9]0' }
        Screen = @{ Width = 1920; Height = 1200; Inches = 16 }; Touch = $null
        Fingerprint = $null; BatteryWh = $null
    }
    [pscustomobject]@{
        Contract = $script:LaptopContract; Id = '8'; Category = 8; Alternative = $false; PriceRwf = 2006000
        Name = 'GETAC X600 Pro'; ModelMatch = 'X600'
        Cpu = @{ Label = 'Intel Core i7-11850HE'; Meets = 'i7-11850HE'; Above = 'i9-11\d{3}H' }
        RamGB = 32; DiskGB = 2000
        Gpu = @{ Label = 'NVIDIA Quadro RTX 3000, 6GB'; Meets = 'RTX 3000'; Above = 'RTX A?[45]000' }
        Screen = @{ Width = 1920; Height = 1080; Inches = 15.6 }; Touch = $null
        Fingerprint = $null; BatteryWh = $null
    }
    [pscustomobject]@{
        Contract = $script:DesktopContract; Id = 'D1'; Category = 1; Alternative = $false; PriceRwf = 1628400
        Name = 'HP Pro Mini 400 G9 Desktop PC'; ModelMatch = 'Pro Mini 400 G9'
        Cpu = @{ Label = 'Intel Core i5-14500T'; Meets = 'i5-14500T\b'; Above = 'i7-14700|i9-14\d{3}'; Cores = 14; Threads = 20; CacheMB = 24 }
        RamGB = 8; RamType = 'DDR5'; DiskGB = 256; SsdCount = 1
        Gpu = $null; IntegratedGpu = $script:IntelUhd; GpuMemoryGB = $null
        Screen = @{ Width = 1920; Height = 1080; Inches = 21.5; Name = 'HP E22 G5'; NameMatch = 'E22\s*G5'; Aspect = '16:9'; RefreshHz = 75 }
        Touch = $null; Fingerprint = $null; BatteryWh = $null
        Audio = $script:RealtekAudio; FormFactor = 'Mini'; BluetoothVersion = 5.2
    }
    [pscustomobject]@{
        Contract = $script:DesktopContract; Id = 'D2'; Category = 2; Alternative = $false; PriceRwf = 1852600
        Name = 'HP Pro Mini 400 G9 Desktop PC'; ModelMatch = 'Pro Mini 400 G9'
        Cpu = @{ Label = 'Intel Core i7-14700T'; Meets = 'i7-14700T\b'; Above = 'i9-14\d{3}'; Cores = 20; Threads = 28; CacheMB = 33 }
        RamGB = 8; RamType = 'DDR5'; DiskGB = 512; SsdCount = 1
        Gpu = $null; IntegratedGpu = $script:IntelUhd; GpuMemoryGB = $null
        Screen = @{ Width = 1920; Height = 1080; Inches = 21.5; Name = 'HP E22 G5'; NameMatch = 'E22\s*G5'; Aspect = '16:9'; RefreshHz = 75 }
        Touch = $null; Fingerprint = $null; BatteryWh = $null
        Audio = $script:RealtekAudio; FormFactor = 'Mini'; BluetoothVersion = 5.2
    }
    [pscustomobject]@{
        Contract = $script:DesktopContract; Id = 'D3'; Category = 3; Alternative = $false; PriceRwf = 2076800
        Name = 'HP Pro Mini 400 G9 Desktop PC'; ModelMatch = 'Pro Mini 400 G9'
        Cpu = @{ Label = 'Intel Core i7-14700T'; Meets = 'i7-14700T\b'; Above = 'i9-14\d{3}'; Cores = 20; Threads = 28; CacheMB = 33 }
        RamGB = 16; RamType = 'DDR5'; DiskGB = 1000; SsdCount = 1
        Gpu = $null; IntegratedGpu = $script:IntelUhd; GpuMemoryGB = $null
        Screen = @{ Width = 1920; Height = 1080; Inches = 23.8; Name = 'HP P24h G5'; NameMatch = 'P24h\s*G5'; Aspect = '16:9'; RefreshHz = 75 }
        Touch = $null; Fingerprint = $null; BatteryWh = $null
        Audio = $script:RealtekAudio; FormFactor = 'Mini'; BluetoothVersion = 5.2
    }
    # The contract asks for an RTX 4070 with 16GB, but every RTX 4070 has
    # 12GB, so the GPU memory check reports the real size against 16GB.
    # The Z27n G2 is 144Hz over HDMI and 180Hz over DisplayPort; 144 is checked.
    [pscustomobject]@{
        Contract = $script:DesktopContract; Id = 'D4'; Category = 4; Alternative = $false; PriceRwf = 7080000
        Name = 'HP Z2 Tower G9 Workstation Desktop PC'; ModelMatch = 'Z2 Tower G9'
        Cpu = @{ Label = 'Intel Core i9-14900'; Meets = 'i9-14900\b'; Above = 'i9-14900K'; Cores = 24; Threads = 32; CacheMB = 36 }
        RamGB = 32; RamType = 'DDR5'; DiskGB = 2000; SsdCount = 2
        Gpu = @{ Label = 'NVIDIA GeForce RTX 4070, 16GB'; Meets = 'RTX 4070'; Above = 'RTX 40[89]0|RTX 50[789]0' }
        IntegratedGpu = $null; GpuMemoryGB = 16
        Screen = @{ Width = 2560; Height = 1440; Inches = 27; Name = 'HP Z27n G2'; NameMatch = 'Z27n\s*G2'; Aspect = $null; RefreshHz = 144 }
        Touch = $null; Fingerprint = $null; BatteryWh = $null
        Audio = $script:AnyAudio; FormFactor = 'Tower'; BluetoothVersion = 5.3
    }
    [pscustomobject]@{
        Contract = $script:DesktopContract; Id = 'D5'; Category = 5; Alternative = $false; PriceRwf = 7186200
        Name = 'HP Z2 Tower G9 Workstation Desktop PC'; ModelMatch = 'Z2 Tower G9'
        Cpu = @{ Label = 'Intel Core i9-14900K'; Meets = 'i9-14900K\b'; Above = 'i9-14900KS'; Cores = 24; Threads = 32; CacheMB = 36 }
        RamGB = 64; RamType = 'DDR5'; DiskGB = 2000; SsdCount = 2
        Gpu = @{ Label = 'NVIDIA GeForce RTX 4070, 16GB'; Meets = 'RTX 4070'; Above = 'RTX 40[89]0|RTX 50[789]0' }
        IntegratedGpu = $null; GpuMemoryGB = 16
        Screen = @{ Width = 3840; Height = 2160; Inches = 31.5; Name = 'HP OMEN 32c (curved)'; NameMatch = 'OMEN\s*32c'; Aspect = '16:9'; RefreshHz = 240 }
        Touch = $null; Fingerprint = $null; BatteryWh = $null
        Audio = $script:AnyAudio; FormFactor = 'Tower'; BluetoothVersion = 5.3
    }
)

# Wi-Fi 6E (6 GHz) cards and the Wi-Fi 6 cards that are often mistaken for them.
$script:Wifi6ENames = '6E|AX21[01]|AX411|BE20[0-2]|Wi-?Fi 7|MT7922|RZ61[68]|RZ7\d\d|QCNCM|FastConnect 7'
$script:Wifi6Only   = 'AX20[0-3]|AX101|MT7921|RTL8852|RTL8822|RTL8821|Wireless-AC|802\.11ac'

# Win32_SystemEnclosure ChassisTypes. HP minis do not always report 35, so a
# desktop type that is not the contract's asks for a look instead of failing.
$script:ChassisNames = @{
    3 = 'Desktop'; 4 = 'Low Profile Desktop'; 5 = 'Pizza Box'; 6 = 'Mini Tower'; 7 = 'Tower'; 8 = 'Portable'
    9 = 'Laptop'; 10 = 'Notebook'; 13 = 'All in One'; 14 = 'Sub Notebook'; 15 = 'Space-saving'; 16 = 'Lunch Box'
    30 = 'Tablet'; 31 = 'Convertible'; 32 = 'Detachable'; 35 = 'Mini PC'; 36 = 'Stick PC'
}
$script:PortableChassis = 8, 9, 10, 14, 30, 31, 32
$script:FormFactors = @{
    Mini  = @{ Label = 'Mini PC'; Meets = @(35) }
    Tower = @{ Label = 'Tower'; Meets = @(6, 7) }
}

# Bluetooth LMP version -> Bluetooth Core Specification version.
$script:LmpVersions = @{ 6 = 4.0; 7 = 4.1; 8 = 4.2; 9 = 5.0; 10 = 5.1; 11 = 5.2; 12 = 5.3; 13 = 5.4; 14 = 6.0 }

$script:StandardRamGB  = 4, 6, 8, 12, 16, 24, 32, 48, 64, 96, 128
$script:StandardDiskGB = 128, 240, 250, 256, 480, 500, 512, 960, 1000, 1024, 2000, 2048, 4000, 4096

function Get-NearestSize {
    param([double]$Value, [double[]]$Sizes)
    $Sizes | Sort-Object { [math]::Abs($_ - $Value) } | Select-Object -First 1
}

function Format-Size([double]$GB) {
    if ($GB -ge 1000) { '{0:0.#}TB' -f ($GB / 1000) } else { "${GB}GB" }
}

# Status: Meets | Above | Below | Unknown. Core checks that come back Unknown
# fail the PC; other Unknowns only ask the inspector to look by hand.
function New-Check {
    param([string]$Key, [string]$Status, [string]$Detail, [switch]$Core)
    $prefix = @{ Meets = 'Meets spec'; Above = 'Above spec'; Below = 'Below spec'; Unknown = 'Check by hand' }[$Status]
    [pscustomobject]@{ Key = $Key; Status = $Status; Core = [bool]$Core; Text = "$prefix ($Detail)" }
}

function Get-WorstStatus([string[]]$Statuses) {
    $rank = 'Meets', 'Above', 'Unknown', 'Below'
    $rank[($Statuses | ForEach-Object { [array]::IndexOf($rank, $_) } | Measure-Object -Maximum).Maximum]
}

function Test-PatternCheck {
    param([string]$Key, [string]$Actual, [hashtable]$Spec, [switch]$Core)
    if (-not $Actual) { return New-Check $Key Unknown "not readable; contract: $($Spec.Label)" -Core:$Core }
    if ($Actual -match $Spec.Meets) { return New-Check $Key Meets $Actual -Core:$Core }
    if ($Spec.Above -and $Actual -match $Spec.Above) { return New-Check $Key Above $Actual -Core:$Core }
    New-Check $Key Below "$Actual; contract: $($Spec.Label)" -Core:$Core
}

function Get-ModelChecks {
    # The checks that depend on which contract model the PC is held to.
    param($m, [hashtable]$Facts)
    $checks = [System.Collections.Generic.List[object]]::new()
    $checks.Add((Test-PatternCheck cpu $Facts.CpuName $m.Cpu -Core))

    if ($null -eq $Facts.RamGB) { $checks.Add((New-Check ram Unknown 'not readable' -Core)) }
    else {
        $ram = Get-NearestSize $Facts.RamGB $script:StandardRamGB
        $st = if ($ram -lt $m.RamGB) { 'Below' } elseif ($ram -gt $m.RamGB) { 'Above' } else { 'Meets' }
        $checks.Add((New-Check ram $st "${ram}GB; contract: $($m.RamGB)GB" -Core))
    }

    if ($null -eq $Facts.DiskGB) { $checks.Add((New-Check storage Unknown 'not readable' -Core)) }
    else {
        $disk = Get-NearestSize $Facts.DiskGB $script:StandardDiskGB
        $type = if ($Facts.DiskMediaType) { $Facts.DiskMediaType } else { 'type unknown' }
        $count = if ($Facts.DiskCount -gt 1) { ", $($Facts.DiskCount) disks" } else { '' }
        $detail = "$(Format-Size $disk) $type$count; contract: $(Format-Size $m.DiskGB) SSD"
        $st = if ($disk -lt $m.DiskGB * 0.98) { 'Below' } elseif ($Facts.DiskMediaType -and $Facts.DiskMediaType -ne 'SSD') { 'Below' }
              elseif (-not $Facts.DiskMediaType) { 'Unknown' } elseif ($disk -gt $m.DiskGB * 1.05) { 'Above' } else { 'Meets' }
        $checks.Add((New-Check storage $st $detail -Core))
    }

    if ($m.Gpu) {
        $gpus = @($Facts.GpuNames | Where-Object { $_ })
        $hit = $gpus | Where-Object { $_ -match $m.Gpu.Meets -or ($m.Gpu.Above -and $_ -match $m.Gpu.Above) } | Select-Object -First 1
        if ($hit) { $checks.Add((Test-PatternCheck gpu $hit $m.Gpu -Core)) }
        elseif ($gpus -match 'NVIDIA') { $checks.Add((Test-PatternCheck gpu (@($gpus -match 'NVIDIA')[0]) $m.Gpu -Core)) }
        else { $checks.Add((New-Check gpu Unknown "found: $(if ($gpus) { $gpus -join ', ' } else { 'none' }) - NVIDIA driver missing?; contract: $($m.Gpu.Label)" -Core)) }
    }

    $s = $m.Screen
    $wanted = "$(if ($s.Name) { "$($s.Name) " })$($s.Inches) inch $($s.Width)x$($s.Height)"
    if (-not $Facts.PanelWidth) { $checks.Add((New-Check display Unknown "not readable; contract: $wanted")) }
    else {
        $size = if ($Facts.PanelInches) { ' {0:0.#} inch' -f $Facts.PanelInches } else { '' }
        $name = if ($Facts.MonitorName) { " $($Facts.MonitorName)" } else { '' }
        $detail = "$($Facts.PanelWidth)x$($Facts.PanelHeight)$size$name; contract: $wanted"
        $pixels = $Facts.PanelWidth * $Facts.PanelHeight
        $st = if ($pixels -lt $s.Width * $s.Height) { 'Below' }
              elseif ($Facts.PanelInches -and [math]::Abs($Facts.PanelInches - $s.Inches) -gt 0.8) { 'Below' }
              elseif ($pixels -gt $s.Width * $s.Height) { 'Above' } else { 'Meets' }
        $checks.Add((New-Check display $st $detail))
    }
    foreach ($c in @(Get-DetailChecks $m $Facts)) { $checks.Add($c) }

    if ($null -ne $m.Touch) {
        $has = [bool]$Facts.HasTouch
        $st = if ($has -eq $m.Touch) { 'Meets' } elseif ($has) { 'Above' } else { 'Below' }
        $checks.Add((New-Check touch $st "$(if ($has) { 'touch screen' } else { 'no touch screen' }); contract: $(if ($m.Touch) { 'touch' } else { 'non-touch' })"))
    }

    if ($m.Fingerprint) {
        if ($Facts.FingerprintName) { $checks.Add((New-Check fingerprint Meets $Facts.FingerprintName)) }
        else { $checks.Add((New-Check fingerprint Unknown 'no fingerprint reader found by Windows; contract: fingerprint reader')) }
    }

    if ($m.BatteryWh) {
        if (-not $Facts.BatteryWh) { $checks.Add((New-Check battery Unknown "not readable; contract: $($m.BatteryWh)Wh")) }
        else {
            $st = if ($Facts.BatteryWh -lt $m.BatteryWh * 0.97) { 'Below' } elseif ($Facts.BatteryWh -gt $m.BatteryWh * 1.05) { 'Above' } else { 'Meets' }
            $checks.Add((New-Check battery $st ('{0:0}Wh design capacity; contract: {1}Wh' -f $Facts.BatteryWh, $m.BatteryWh)))
        }
    }
    $checks
}

function Get-DetailChecks {
    # The finer spec items of a model (the desktop contract lists them all).
    # Each runs only when the row sets its spec field. Windows' reading of
    # these is less certain than of CPU or RAM, so none is a core check, and
    # where a reading can be missing or incomplete it asks for a look
    # (Unknown) rather than failing the PC.
    param($m, [hashtable]$Facts)

    if ($m.Cpu.Cores) {
        $cacheMB = if ($Facts.CpuL3KB) { [math]::Round($Facts.CpuL3KB / 1024) } else { $null }
        $parts = @(
            @{ Unit = 'cores'; Have = $Facts.CpuCores; Want = $m.Cpu.Cores }
            @{ Unit = 'threads'; Have = $Facts.CpuThreads; Want = $m.Cpu.Threads }
            @{ Unit = 'MB cache'; Have = $cacheMB; Want = $m.Cpu.CacheMB }
        )
        $st = Get-WorstStatus @($parts | ForEach-Object {
            if ($null -eq $_.Have) { 'Unknown' } elseif ($_.Have -lt $_.Want) { 'Below' } elseif ($_.Have -gt $_.Want) { 'Above' } else { 'Meets' } })
        $have = ($parts | ForEach-Object { "$(if ($null -ne $_.Have) { $_.Have } else { '?' }) $($_.Unit)" }) -join ', '
        $want = ($parts | ForEach-Object { "$($_.Want) $($_.Unit)" }) -join ', '
        New-Check cpuCores $st "$have; contract: $want"
    }

    if ($m.RamType) {
        $t = "$($Facts.RamType)"
        $gen = { param($x) if ($x -match '^DDR(\d)$') { [int]$matches[1] } }
        if (-not $t) { New-Check ramType Unknown "not readable; contract: $($m.RamType)" }
        elseif ($t -eq $m.RamType) { New-Check ramType Meets $t }
        elseif ((& $gen $t) -and (& $gen $t) -lt (& $gen $m.RamType)) { New-Check ramType Below "$t; contract: $($m.RamType)" }
        elseif (& $gen $t) { New-Check ramType Above "$t; contract: $($m.RamType)" }
        else { New-Check ramType Unknown "$t; contract: $($m.RamType)" }
    }

    if ($m.SsdCount) {
        $each = $m.DiskGB / $m.SsdCount
        $wanted = "$($m.SsdCount) x $(Format-Size $each) SSD"
        $disks = @($Facts.Disks | Where-Object { $_ } | ForEach-Object {
            [pscustomobject]@{ GB = (Get-NearestSize $_.GB $script:StandardDiskGB); MediaType = $_.MediaType; Bus = $_.Bus } } |
            Sort-Object { $_.GB } -Descending)
        if (-not $disks) { New-Check disks Unknown "not readable; contract: $wanted" }
        else {
            $seen = ($disks | ForEach-Object { "$(Format-Size $_.GB) $(if ($_.MediaType) { $_.MediaType } else { 'type unknown' })" }) -join ' + '
            $bigEnough = @($disks | Where-Object { $_.GB -ge $each * 0.98 })
            $bigSsds = @($bigEnough | Where-Object { $_.MediaType -eq 'SSD' })
            # A RAID volume hides the SSDs behind it, so they cannot be counted.
            $raid = [bool]($disks | Where-Object { $_.Bus -eq 'RAID' })
            if ($raid) { $seen += ' (RAID)' }
            $st = if ($raid) { 'Unknown' }
                  elseif ($disks | Where-Object { $_.MediaType -and $_.MediaType -ne 'SSD' }) { 'Below' }
                  elseif ($bigEnough.Count -lt $m.SsdCount) { 'Below' }
                  elseif ($disks | Where-Object { -not $_.MediaType }) { 'Unknown' }
                  elseif ($disks.Count -gt $m.SsdCount -or @($bigSsds | Where-Object { $_.GB -gt $each * 1.05 }).Count) { 'Above' }
                  else { 'Meets' }
            New-Check disks $st "$seen; contract: $wanted"
        }
    }

    if ($m.IntegratedGpu) {
        $gpus = @($Facts.GpuNames | Where-Object { $_ })
        $hit = @($gpus -match $m.IntegratedGpu.Match)[0]
        if ($hit) { New-Check igpu Meets $hit }
        else { New-Check igpu Unknown "found: $(if ($gpus) { $gpus -join ', ' } else { 'none' }) - Intel graphics driver missing?; contract: $($m.IntegratedGpu.Label)" }
    }

    if ($m.GpuMemoryGB) {
        if (-not $Facts.GpuMemoryGB) { New-Check gpuMemory Unknown "not readable; contract: $($m.GpuMemoryGB)GB" }
        else {
            $gb = [math]::Round($Facts.GpuMemoryGB)
            $st = if ($gb -lt $m.GpuMemoryGB) { 'Below' } elseif ($gb -gt $m.GpuMemoryGB) { 'Above' } else { 'Meets' }
            New-Check gpuMemory $st "${gb}GB on the graphics card; contract: $($m.GpuMemoryGB)GB"
        }
    }

    if ($m.Audio) {
        $devs = @($Facts.AudioDevices | Where-Object { $_ })
        $hit = @($devs -match $m.Audio.Match)[0]
        if ($hit) { New-Check audio Meets $hit }
        elseif ($devs) { New-Check audio Unknown "found: $($devs -join ', '); contract: $($m.Audio.Label)" }
        else { New-Check audio Unknown "no sound device found by Windows; contract: $($m.Audio.Label)" }
    }

    if ($m.FormFactor) {
        $ff = $script:FormFactors[$m.FormFactor]
        $types = @($Facts.ChassisTypes | Where-Object { $_ } | ForEach-Object { [int]$_ })
        $seen = ($types | ForEach-Object { if ($script:ChassisNames[$_]) { "$($script:ChassisNames[$_]) ($_)" } else { "chassis type $_" } }) -join ', '
        if (-not $types) { New-Check formFactor Unknown "not readable; contract: $($ff.Label)" }
        elseif ($types | Where-Object { $ff.Meets -contains $_ }) { New-Check formFactor Meets $seen }
        elseif ($types | Where-Object { $script:PortableChassis -contains $_ }) { New-Check formFactor Below "$seen; contract: $($ff.Label)" }
        else { New-Check formFactor Unknown "$seen; contract: $($ff.Label)" }
    }

    $s = $m.Screen
    if ($s.NameMatch) {
        if (-not $Facts.MonitorName) { New-Check monitorModel Unknown "monitor name not readable; contract: $($s.Name)" }
        elseif ($Facts.MonitorName -match $s.NameMatch) { New-Check monitorModel Meets $Facts.MonitorName }
        else { New-Check monitorModel Below "$($Facts.MonitorName); contract: $($s.Name)" }
    }
    if ($s.Aspect) {
        $w, $h = [double[]]($s.Aspect -split ':')
        if (-not $Facts.PanelWidth -or -not $Facts.PanelHeight) { New-Check monitorAspect Unknown "not readable; contract: $($s.Aspect)" }
        elseif ([math]::Abs($Facts.PanelWidth / $Facts.PanelHeight - $w / $h) -lt 0.02) { New-Check monitorAspect Meets "$($s.Aspect) ($($Facts.PanelWidth)x$($Facts.PanelHeight))" }
        else { New-Check monitorAspect Below "$($Facts.PanelWidth)x$($Facts.PanelHeight) is not $($s.Aspect)" }
    }
    if ($s.RefreshHz) {
        # The monitor's EDID mode list can leave out its fastest modes, so a
        # lower reading asks for a look in the monitor's menu instead of failing.
        $hz = if ($Facts.MonitorMaxHz) { [math]::Round($Facts.MonitorMaxHz) } else { $null }
        if (-not $hz) { New-Check monitorRefresh Unknown "not readable; contract: $($s.RefreshHz)Hz" }
        elseif ($hz -ge $s.RefreshHz) { New-Check monitorRefresh Meets "up to ${hz}Hz; contract: $($s.RefreshHz)Hz" }
        else { New-Check monitorRefresh Unknown "monitor reports up to ${hz}Hz; contract: $($s.RefreshHz)Hz" }
    }

    if ($m.BluetoothVersion) {
        $want = 'Bluetooth {0:0.0}' -f $m.BluetoothVersion
        $lmp = $Facts.BluetoothLmp
        $v = if ($null -ne $lmp) { $script:LmpVersions[[int]$lmp] } else { $null }
        if ($null -eq $lmp) { New-Check bluetoothVersion Unknown "not readable; contract: $want" }
        elseif ($null -eq $v) { New-Check bluetoothVersion Unknown "LMP $lmp; contract: $want" }
        else {
            $st = if ($v -lt $m.BluetoothVersion) { 'Below' } elseif ($v -gt $m.BluetoothVersion) { 'Above' } else { 'Meets' }
            New-Check bluetoothVersion $st ('Bluetooth {0:0.0} (LMP {1}); contract: {2}' -f $v, $lmp, $want)
        }
    }
}

function Get-CommonChecks {
    # Every model in both contracts: Wi-Fi 6E, Bluetooth, TPM 2.0, Windows 11
    # Pro activated, and a camera where the contract asks for one. A PC in
    # neither contract ($Contract = $null) still gets every check reported.
    param([hashtable]$Facts, $Contract)
    $wifi = $Facts.WifiAdapter
    if (-not $wifi) { New-Check wifi6e Below 'no working Wi-Fi card' -Core }
    elseif ($wifi -match $script:Wifi6ENames) { New-Check wifi6e Meets $wifi -Core }
    elseif ($wifi -match $script:Wifi6Only) { New-Check wifi6e Below "$wifi is not Wi-Fi 6E" -Core }
    else { New-Check wifi6e Unknown "$wifi - confirm it is Wi-Fi 6E" }

    if ($wifi -and $Contract.WifiModel) {
        if ($wifi -match $Contract.WifiModel.Match) { New-Check wifiModel Meets $wifi }
        else { New-Check wifiModel Unknown "$wifi is not the $($Contract.WifiModel.Label) named in the contract" }
    }

    if ($Facts.HasBluetooth) { New-Check bluetooth Meets 'present' } else { New-Check bluetooth Unknown 'not found by Windows' }
    if (-not $Contract -or $Contract.CameraRequired) {
        if ($Facts.HasCamera) { New-Check camera Meets 'present' } else { New-Check camera Unknown 'not found by Windows' }
    }

    $tpm = "$($Facts.TpmVersion)"
    if (-not $tpm) { New-Check tpm Unknown 'not readable; contract: TPM 2.0' }
    elseif ($tpm -match '^2\.') { New-Check tpm Meets "TPM $tpm" }
    else { New-Check tpm Below "TPM $tpm; contract: TPM 2.0" }

    if ($Contract.Ethernet) {
        # A wired adapter without its driver is not listed, so none found asks for a look.
        if ($Facts.EthernetAdapter) { New-Check ethernet Meets $Facts.EthernetAdapter }
        else { New-Check ethernet Unknown 'no wired network adapter found by Windows (driver missing?); contract: RJ-45 Ethernet' }
    }
    if ($Contract.KeyboardMouse) {
        $kb = @($Facts.Keyboards | Where-Object { $_ })
        if ($kb) { New-Check keyboard Meets (($kb | Select-Object -Unique) -join ', ') } else { New-Check keyboard Unknown 'no keyboard found by Windows' }
        $mouse = @($Facts.PointingDevices | Where-Object { $_ })
        if ($mouse) { New-Check mouse Meets (($mouse | Select-Object -Unique) -join ', ') } else { New-Check mouse Unknown 'no mouse found by Windows' }
    }
    if ($Contract.SelfHealingBios) {
        # No HP BIOS setting turns Sure Start itself off, so this never fails the PC.
        $sure = $Facts.SureStartSettings
        if ($null -eq $sure) { New-Check sureStart Unknown 'HP BIOS settings not readable; contract: self-healing BIOS (HP Sure Start)' }
        elseif (@($sure).Count -eq 0) { New-Check sureStart Unknown 'no Sure Start setting in the HP BIOS; contract: self-healing BIOS (HP Sure Start)' }
        else { New-Check sureStart Meets "HP Sure Start ($(@($sure).Count) BIOS settings)" }
    }

    $os = "$($Facts.OsCaption)"
    if (-not $os) { New-Check os Unknown 'not readable' -Core }
    elseif ($os -match 'Windows 11 Pro') { New-Check os Meets $os -Core }
    elseif ($os -match 'Windows 11 (Enterprise|Education)') { New-Check os Above $os -Core }
    else { New-Check os Below "$os; contract: Windows 11 Pro" -Core }

    $act = "$($Facts.Activation)"
    if ($act -eq 'Licensed') { New-Check activation Meets 'Licensed' -Core }
    elseif (-not $act) { New-Check activation Unknown 'not readable (run slmgr /xpr)' -Core }
    else { New-Check activation Below $act -Core }
}

function Get-ContractEvaluation {
    <#
      Facts (hashtable; any value may be $null when Windows could not read it):
        Manufacturer, Model, CpuName, RamGB, DiskGB, DiskCount, DiskMediaType,
        GpuNames[], PanelWidth, PanelHeight, PanelInches, MonitorName, HasTouch,
        WifiAdapter, HasBluetooth, HasCamera, FingerprintName, TpmVersion,
        BatteryWh, OsCaption, Activation,
        CpuCores, CpuThreads, CpuL3KB, RamType ('DDR5', 'DDR4', ...),
        Disks[] (each GB, MediaType 'SSD'/'HDD'/$null, Bus), GpuMemoryGB,
        AudioDevices[], EthernetAdapter, ChassisTypes[], MonitorMaxHz,
        Keyboards[], PointingDevices[], BluetoothLmp,
        SureStartSettings[] ($null when the HP BIOS could not be read)

      The category is detected, never asked. The PC's model name picks the
      contract models it can be. Several models share a name (EliteBook 640
      G11 is laptop category 5 and 6, Pro Mini 400 G9 is desktop 1, 2 and 3,
      Z2 Tower G9 is desktop 4 and 5), so the closest one wins, judged in
      this order:
        1. the CPU is the exact contract CPU (then a better one), because the
           CPU names the category while RAM and disks are what can be short;
        2. fewest "Below spec" on the core checks (CPU, RAM, storage, GPU);
        3. most exact "Meets spec" on the core checks, so a monitor or touch
           screen that does not match cannot pull the PC into a lower category;
        4. fewest "Below spec", then most "Meets spec", over all checks;
        5. a full tie goes to the first row of the table (the lower category).
    #>
    param([hashtable]$Facts)

    $pcName = "$($Facts.Manufacturer) $($Facts.Model)".Trim()
    $cpuRank = @{ Meets = 0; Above = 1 }

    $m = $null; $source = 'not a contract model'
    $checks = [System.Collections.Generic.List[object]]::new()
    $scored = for ($i = 0; $i -lt $script:ContractModels.Count; $i++) {
        $c = $script:ContractModels[$i]
        if ($pcName -notmatch $c.ModelMatch) { continue }
        $mc = @(Get-ModelChecks $c $Facts)
        $core = @($mc | Where-Object Core)
        $cpu = ($mc | Where-Object Key -eq 'cpu').Status
        [pscustomobject]@{
            Model = $c; Checks = $mc; Order = $i
            Cpu       = if ($cpuRank.ContainsKey($cpu)) { $cpuRank[$cpu] } else { 2 }
            CoreBelow = @($core | Where-Object Status -eq 'Below').Count
            CoreMeets = @($core | Where-Object Status -eq 'Meets').Count
            Below     = @($mc | Where-Object Status -eq 'Below').Count
            Meets     = @($mc | Where-Object Status -eq 'Meets').Count
        }
    }
    $scored = @($scored)
    if ($scored.Count -eq 0) {
        $names = ($script:Contracts | ForEach-Object Name) -join ' or '
        $checks.Add((New-Check model Below "$pcName is not a model in the $names contract" -Core))
    } else {
        $best = $scored | Sort-Object Cpu, CoreBelow, @{ Expression = 'CoreMeets'; Descending = $true },
            Below, @{ Expression = 'Meets'; Descending = $true }, Order | Select-Object -First 1
        $m = $best.Model
        $source = if ($scored.Count -eq 1) { 'model name' }
                  else { 'model name + specs (closest of categories ' + (($scored | ForEach-Object { $_.Model.Category }) -join ', ') + ')' }
        $alt = if ($m.Alternative) { ', approved alternative' } else { '' }
        $checks.Add((New-Check model Meets "$pcName = $($m.Contract.Name) category $($m.Category)$alt" -Core))
        foreach ($c in $best.Checks) { $checks.Add($c) }
    }
    foreach ($c in @(Get-CommonChecks $Facts $(if ($m) { $m.Contract }))) { $checks.Add($c) }

    $failed = @($checks | Where-Object { $_.Status -eq 'Below' -or ($_.Status -eq 'Unknown' -and $_.Core) })
    $byHand = @($checks | Where-Object { $_.Status -eq 'Unknown' -and -not $_.Core })

    [pscustomobject]@{
        Model    = $m
        Category = if ($m) { "$($m.Contract.CategoryPrefix)$($m.Category)" } else { '' }
        Source   = $source
        Checks   = $checks
        Pass     = $failed.Count -eq 0
        Failed   = $failed
        ByHand   = $byHand
        ByEye    = if ($m) { $m.Contract.ByEye } else { $null }
    }
}
