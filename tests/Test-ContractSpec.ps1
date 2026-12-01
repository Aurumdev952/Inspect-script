param([string]$Scripts = (Join-Path $PSScriptRoot '..\scripts'))
$ErrorActionPreference = 'Stop'
. (Join-Path $Scripts 'Contract-Spec.ps1')
$fail = 0
function Check($name, $ok) { if ($ok) { "PASS  $name" } else { "FAIL  $name"; $script:fail++ } }
function Status($r, $key) { ($r.Checks | Where-Object Key -eq $key).Status }

function Pc([hashtable]$Over) {
    $f = @{
        Manufacturer = 'HP'; Model = 'HP EliteBook 640 14 inch G11 Notebook PC'
        CpuName = 'Intel(R) Core(TM) Ultra 7 155U'; RamGB = 15.6; DiskGB = 1024; DiskMediaType = 'SSD'
        GpuNames = @('Intel(R) Graphics'); PanelWidth = 1920; PanelHeight = 1200; PanelInches = 14.0
        HasTouch = $true; WifiAdapter = 'Intel(R) Wi-Fi 6E AX211 160MHz'; HasBluetooth = $true; HasCamera = $true
        FingerprintName = 'Synaptics FP Sensors (WBF)'; TpmVersion = '2.0'; BatteryWh = 56
        OsCaption = 'Microsoft Windows 11 Pro'; Activation = 'Licensed'
    }
    foreach ($k in $Over.Keys) { $f[$k] = $Over[$k] }
    $f
}

$r = Get-ContractEvaluation (Pc @{})
Check 'EliteBook 640 G11 with touch, 16GB, 1TB -> category 6, PASS' ($r.Category -eq '6' -and $r.Pass -and $r.Source -like 'model name + specs*' -and ($r.Checks | Where-Object Key -eq model).Text -like '*= Lot 2 laptops category 6*')

$r = Get-ContractEvaluation (Pc @{ HasTouch = $false; RamGB = 7.7; DiskGB = 512; BatteryWh = 60 })
Check 'EliteBook 640 G11 without touch, 8GB, 512GB -> category 5, PASS' ($r.Category -eq '5' -and $r.Pass)

$r = Get-ContractEvaluation (Pc @{ HasTouch = $false })
Check 'EliteBook 16GB/1TB without touch -> closest is category 6, FAIL on touch only' ($r.Category -eq '6' -and -not $r.Pass -and (Status $r touch) -eq 'Below' -and $r.Failed.Count -eq 1)

$r = Get-ContractEvaluation (Pc @{ HasTouch = $false; RamGB = 7.7; DiskGB = 256; BatteryWh = 60 })
Check 'EliteBook 8GB/256GB -> closest is category 5, FAIL on storage' ($r.Category -eq '5' -and -not $r.Pass -and (Status $r storage) -eq 'Below')

$r = Get-ContractEvaluation (Pc @{ Model = 'HP ProBook 450 G10'; CpuName = 'Intel(R) Core(TM) i5-1335U' })
Check 'model not in contract -> FAIL, common checks still reported' (-not $r.Pass -and (Status $r model) -eq 'Below' -and -not $r.Model -and (Status $r wifi6e) -eq 'Meets' -and (Status $r os) -eq 'Meets')

$r = Get-ContractEvaluation (Pc @{ Model = 'HP OmniBook 5 Flip Laptop 14-fp0xxx'; CpuName = 'Intel(R) Core(TM) 7 150U'; FingerprintName = $null; BatteryWh = 43 })
Check 'OmniBook 5 Flip (alternative) with Core 7 150U -> PASS, no fingerprint/battery check' ($r.Pass -and $r.Model.Alternative -and -not (Status $r fingerprint) -and -not (Status $r battery))

$r = Get-ContractEvaluation (Pc @{ Model = 'HP ZBook Fury 16 inch G11 Mobile Workstation PC'; CpuName = 'Intel(R) Core(TM) i7-14650HX'
    GpuNames = @('Intel(R) UHD Graphics', 'NVIDIA RTX 4060 Laptop GPU'); PanelWidth = 1920; PanelHeight = 1200; PanelInches = 16.1; HasTouch = $false; BatteryWh = 83 })
Check 'ZBook Fury 16 G11, i7-14650HX, RTX 4060 -> category 7, PASS' ($r.Category -eq '7' -and $r.Pass)

$r = Get-ContractEvaluation (Pc @{ Model = 'HP ZBook Fury 16 inch G11 Mobile Workstation PC'; CpuName = 'Intel(R) Core(TM) i7-14650HX'
    GpuNames = @('Microsoft Basic Display Adapter'); PanelInches = 16; BatteryWh = 83 })
Check 'category 7 with no NVIDIA driver -> GPU unknown, FAIL (core check)' (-not $r.Pass -and (Status $r gpu) -eq 'Unknown')

$r = Get-ContractEvaluation (Pc @{ Model = 'HP ZBook Fury 16 inch G11 Mobile Workstation PC'; CpuName = 'Intel(R) Core(TM) i7-14650HX'
    GpuNames = @('NVIDIA GeForce RTX 4050 Laptop GPU'); PanelInches = 16; BatteryWh = 83 })
Check 'category 7 with RTX 4050 (6GB) -> FAIL' (-not $r.Pass -and (Status $r gpu) -eq 'Below')

$r = Get-ContractEvaluation (Pc @{ Model = 'OMEN Gaming Laptop 16-ap0xxx'; CpuName = 'Intel(R) Core(TM) Ultra 7 255H'
    GpuNames = @('NVIDIA GeForce RTX 5060 Laptop GPU'); PanelInches = 16.1; HasTouch = $false; FingerprintName = $null; BatteryWh = $null })
Check 'OMEN 16 (alternative for category 7) -> PASS' ($r.Category -eq '7' -and $r.Model.Alternative -and $r.Pass)

$r = Get-ContractEvaluation (Pc @{ Manufacturer = 'Getac'; Model = 'X600 Pro'; CpuName = '11th Gen Intel(R) Core(TM) i7-11850HE @ 2.60GHz'
    RamGB = 31.7; DiskGB = 2048; GpuNames = @('NVIDIA Quadro RTX 3000'); PanelWidth = 1920; PanelHeight = 1080; PanelInches = 15.6
    HasTouch = $false; FingerprintName = $null; WifiAdapter = 'Intel(R) Wi-Fi 6E AX210 160MHz'; BatteryWh = $null })
Check 'Getac X600 Pro -> category 8, PASS' ($r.Category -eq '8' -and $r.Pass)

$r = Get-ContractEvaluation (Pc @{ OsCaption = 'Microsoft Windows 11 Home' })
Check 'Windows 11 Home -> FAIL' (-not $r.Pass -and (Status $r os) -eq 'Below')

$r = Get-ContractEvaluation (Pc @{ Activation = 'Notification' })
Check 'not activated -> FAIL' (-not $r.Pass)

$r = Get-ContractEvaluation (Pc @{ WifiAdapter = 'Intel(R) Wi-Fi 6 AX201 160MHz' })
Check 'Wi-Fi 6 (not 6E) AX201 -> FAIL' (-not $r.Pass -and (Status $r wifi6e) -eq 'Below')

$r = Get-ContractEvaluation (Pc @{ WifiAdapter = $null })
Check 'no Wi-Fi card -> FAIL' (-not $r.Pass)

$r = Get-ContractEvaluation (Pc @{ WifiAdapter = 'Some New Wireless Card'; FingerprintName = $null; HasCamera = $false })
Check 'unrecognised Wi-Fi name, no fingerprint, no camera -> PASS with checks by hand' ($r.Pass -and $r.ByHand.Count -eq 3)

$r = Get-ContractEvaluation (Pc @{ DiskMediaType = 'HDD' })
Check 'hard disk instead of SSD -> FAIL' (-not $r.Pass -and (Status $r storage) -eq 'Below')

$r = Get-ContractEvaluation (Pc @{ PanelWidth = 1366; PanelHeight = 768 })
Check 'low-resolution screen -> FAIL' (-not $r.Pass -and (Status $r display) -eq 'Below')

$r = Get-ContractEvaluation (Pc @{ TpmVersion = '1.2' })
Check 'TPM 1.2 -> FAIL' (-not $r.Pass -and (Status $r tpm) -eq 'Below')

# Desktops contract. Default: a fully compliant category 1 HP Pro Mini 400 G9
# with its HP E22 G5 monitor. Desktop merges any number of override tables.
$cpu = @{
    'i5-14500T' = @{ CpuName = 'Intel(R) Core(TM) i5-14500T'; CpuCores = 14; CpuThreads = 20; CpuL3KB = 24576 }
    'i7-14700T' = @{ CpuName = 'Intel(R) Core(TM) i7-14700T'; CpuCores = 20; CpuThreads = 28; CpuL3KB = 33792 }
    'i9-14900'  = @{ CpuName = 'Intel(R) Core(TM) i9-14900'; CpuCores = 24; CpuThreads = 32; CpuL3KB = 36864 }
    'i9-14900K' = @{ CpuName = 'Intel(R) Core(TM) i9-14900K'; CpuCores = 24; CpuThreads = 32; CpuL3KB = 36864 }
}
function Ssds([int[]]$GB) { , @($GB | ForEach-Object { @{ GB = $_; MediaType = 'SSD'; Bus = 'NVMe' } }) }
function Desktop {
    $f = Pc @{
        Model = 'HP Pro Mini 400 G9 Desktop PC'; RamGB = 7.7; RamType = 'DDR5'; DiskGB = 256; DiskCount = 1; Disks = (Ssds 256)
        GpuNames = @('Intel(R) UHD Graphics 770'); PanelWidth = 1920; PanelHeight = 1080; PanelInches = 21.5; MonitorName = 'HP E22 G5'
        MonitorMaxHz = 75; HasTouch = $false; HasCamera = $false; FingerprintName = $null; BatteryWh = $null
        AudioDevices = @('Realtek High Definition Audio', 'Intel(R) Display Audio'); EthernetAdapter = 'Realtek PCIe GbE Family Controller'
        ChassisTypes = @(35); Keyboards = @('HID Keyboard Device'); PointingDevices = @('HID-compliant mouse'); BluetoothLmp = 12
        SureStartSettings = @('Sure Start BIOS Settings Protection=Disable', 'Sure Start Security Event Policy=Log Event Only')
    }
    foreach ($o in @($cpu['i5-14500T']) + $args) { foreach ($k in $o.Keys) { $f[$k] = $o[$k] } }
    $f
}
$z2 = @{ Model = 'HP Z2 Tower G9 Workstation Desktop PC'; RamGB = 31.7; DiskGB = 2048; DiskCount = 2; Disks = (Ssds 1024, 1024)
    GpuNames = @('Intel(R) UHD Graphics 770', 'NVIDIA GeForce RTX 4070'); GpuMemoryGB = 16; PanelWidth = 2560; PanelHeight = 1440; PanelInches = 27
    MonitorName = 'HP Z27n G2'; MonitorMaxHz = 144; AudioDevices = @('NVIDIA High Definition Audio'); ChassisTypes = @(7) }
$mini3 = @{ RamGB = 15.7; DiskGB = 1024; Disks = (Ssds 1024); PanelInches = 23.8; MonitorName = 'HP P24h G5' }
$omen = @{ RamGB = 63.7; PanelWidth = 3840; PanelHeight = 2160; PanelInches = 31.5; MonitorName = 'OMEN 32c'; MonitorMaxHz = 240 }
$newFacts = 'CpuCores', 'CpuThreads', 'CpuL3KB', 'RamType', 'Disks', 'GpuMemoryGB', 'AudioDevices', 'EthernetAdapter', 'ChassisTypes',
    'MonitorMaxHz', 'Keyboards', 'PointingDevices', 'BluetoothLmp', 'SureStartSettings'
$noNewFacts = @{}; foreach ($k in $newFacts) { $noNewFacts[$k] = $null }
$detailKeys = 'cpuCores', 'ramType', 'disks', 'igpu', 'gpuMemory', 'audio', 'formFactor', 'monitorModel', 'monitorAspect',
    'monitorRefresh', 'bluetoothVersion', 'wifiModel', 'ethernet', 'keyboard', 'mouse', 'sureStart'
function Failed($r) { (@($r.Failed | ForEach-Object Key) | Sort-Object) -join ',' }

$r = Get-ContractEvaluation (Desktop)
Check 'Pro Mini, i5-14500T, 8GB, 256GB, E22 21.5 inch -> Desktop 1, PASS' ($r.Category -eq 'Desktop 1' -and $r.Pass -and (Status $r model) -eq 'Meets' -and $r.Source -like 'model name + specs*')
Check 'compliant Desktop 1 -> every detail check meets or is above, nothing by hand' ($r.ByHand.Count -eq 0 -and -not @($detailKeys | Where-Object { $_ -ne 'gpuMemory' -and (Status $r $_) -notin 'Meets', 'Above' }))
Check 'desktop -> no camera, touch, battery, fingerprint or GPU memory check' (-not (Status $r camera) -and -not (Status $r touch) -and -not (Status $r battery) -and -not (Status $r fingerprint) -and -not (Status $r gpuMemory))
Check 'desktop -> by-eye list from the contract (keyboard, Kensington, warranty)' ($r.ByEye.Count -ge 8 -and ($r.ByEye -match 'keyboard') -and ($r.ByEye -match 'Kensington') -and ($r.ByEye -match 'warranty'))

$r = Get-ContractEvaluation (Desktop $noNewFacts)
Check 'Desktop 1 with every new probe unreadable -> still PASS, details to check by hand' ($r.Category -eq 'Desktop 1' -and $r.Pass -and (($r.ByHand | ForEach-Object Key) -join ',') -eq 'cpuCores,ramType,disks,audio,formFactor,monitorRefresh,bluetoothVersion,ethernet,keyboard,mouse,sureStart')

$r = Get-ContractEvaluation (Desktop $cpu['i7-14700T'] @{ DiskGB = 512; Disks = (Ssds 512) })
Check 'Pro Mini, i7-14700T, 8GB, 512GB -> Desktop 2, PASS' ($r.Category -eq 'Desktop 2' -and $r.Pass -and $r.ByHand.Count -eq 0)

$r = Get-ContractEvaluation (Desktop $cpu['i7-14700T'] $mini3)
Check 'Pro Mini, i7-14700T, 16GB, 1TB, P24h 23.8 inch -> Desktop 3, PASS' ($r.Category -eq 'Desktop 3' -and $r.Pass -and $r.ByHand.Count -eq 0)

$r = Get-ContractEvaluation (Desktop $cpu['i7-14700T'] $mini3 @{ PanelInches = 21.5; MonitorName = 'HP E22 G5' })
Check 'Desktop 3 hardware with the smaller E22 monitor -> stays Desktop 3, FAIL on the monitor only' ($r.Category -eq 'Desktop 3' -and -not $r.Pass -and (Failed $r) -eq 'display,monitorModel')

$r = Get-ContractEvaluation (Desktop $cpu['i7-14700T'])
Check 'Pro Mini, i7-14700T, 8GB, 256GB -> closest is Desktop 2, FAIL on storage only' ($r.Category -eq 'Desktop 2' -and -not $r.Pass -and (Failed $r) -eq 'disks,storage')

$r = Get-ContractEvaluation (Desktop @{ RamGB = 15.7; DiskGB = 1024; Disks = (Ssds 1024) })
Check 'Pro Mini, i5-14500T with more RAM and disk -> Desktop 1 (above spec), PASS' ($r.Category -eq 'Desktop 1' -and $r.Pass -and (Status $r ram) -eq 'Above')

$r = Get-ContractEvaluation (Desktop $noNewFacts @{ CpuName = $null; RamGB = $null; DiskGB = $null; PanelWidth = $null; PanelHeight = $null; PanelInches = $null })
Check 'Pro Mini with nothing readable -> full tie goes to the lower category, Desktop 1, FAIL' ($r.Category -eq 'Desktop 1' -and -not $r.Pass)

$r = Get-ContractEvaluation (Desktop @{ PanelWidth = $null; PanelHeight = $null; PanelInches = $null; MonitorName = $null; MonitorMaxHz = $null })
Check 'monitor not connected -> PASS, screen to check by hand' ($r.Category -eq 'Desktop 1' -and $r.Pass -and (Status $r display) -eq 'Unknown' -and ($r.Checks | Where-Object Key -eq display).Text -like '*HP E22 G5*' -and (Status $r monitorModel) -eq 'Unknown')

$r = Get-ContractEvaluation (Desktop $cpu['i9-14900'] $z2)
Check 'Z2 Tower, i9-14900, RTX 4070 16GB, 32GB, 2x1TB, Z27n 27 inch -> Desktop 4, PASS' ($r.Category -eq 'Desktop 4' -and $r.Pass -and $r.ByHand.Count -eq 0 -and ($r.Checks | Where-Object Key -eq storage).Text -like '*2 disks*' -and -not (Status $r igpu) -and -not (Status $r monitorAspect))

$r = Get-ContractEvaluation (Desktop $cpu['i9-14900K'] $z2 $omen)
Check 'Z2 Tower, i9-14900K, 64GB, OMEN 32c 4K -> Desktop 5, PASS' ($r.Category -eq 'Desktop 5' -and $r.Pass -and $r.ByHand.Count -eq 0)

$r = Get-ContractEvaluation (Desktop $cpu['i9-14900K'] $z2)
Check 'Z2 Tower, i9-14900K but 32GB -> closest is Desktop 5, FAIL on RAM' ($r.Category -eq 'Desktop 5' -and -not $r.Pass -and (Status $r ram) -eq 'Below')

$r = Get-ContractEvaluation (Desktop $cpu['i9-14900'] $z2 @{ GpuNames = @('Microsoft Basic Display Adapter'); GpuMemoryGB = $null })
Check 'Z2 Tower with no NVIDIA driver -> GPU unknown, FAIL' ($r.Category -eq 'Desktop 4' -and -not $r.Pass -and (Status $r gpu) -eq 'Unknown' -and (Status $r gpuMemory) -eq 'Unknown')

$r = Get-ContractEvaluation (Desktop $cpu['i9-14900'] $z2 @{ DiskGB = 1024; DiskCount = 1; Disks = (Ssds 1024) })
Check 'Z2 Tower with one 1TB disk -> FAIL on storage' ($r.Category -eq 'Desktop 4' -and -not $r.Pass -and (Status $r storage) -eq 'Below' -and (Status $r disks) -eq 'Below')

$r = Get-ContractEvaluation (Desktop $cpu['i9-14900'] $z2 @{ DiskCount = 1; Disks = (Ssds 2048) })
Check 'Z2 Tower with one 2TB SSD -> total meets, FAIL on the two SSDs' ($r.Category -eq 'Desktop 4' -and -not $r.Pass -and (Status $r storage) -eq 'Meets' -and (Failed $r) -eq 'disks')

$r = Get-ContractEvaluation (Desktop $cpu['i9-14900'] $z2 @{ Disks = @(@{ GB = 1024; MediaType = 'SSD'; Bus = 'NVMe' }, @{ GB = 1000; MediaType = 'HDD'; Bus = 'SATA' }) })
Check 'Z2 Tower with 1TB SSD + 1TB hard disk -> FAIL on disks' (-not $r.Pass -and (Failed $r) -eq 'disks')

$r = Get-ContractEvaluation (Desktop $cpu['i9-14900'] $z2 @{ DiskCount = 1; Disks = @(@{ GB = 2048; MediaType = $null; Bus = 'RAID' }) })
Check 'Z2 Tower with a RAID volume -> disks by hand, PASS' ($r.Pass -and (Status $r disks) -eq 'Unknown')

$r = Get-ContractEvaluation (Desktop $cpu['i9-14900'] $z2 @{ GpuMemoryGB = 12 })
Check 'Z2 Tower with a real RTX 4070 (12GB) -> GPU memory below the 16GB contract, FAIL' (-not $r.Pass -and (Failed $r) -eq 'gpuMemory' -and ($r.Checks | Where-Object Key -eq gpuMemory).Text -like '*12GB*16GB*')

$r = Get-ContractEvaluation (Desktop @{ CpuCores = 12; CpuThreads = 16; CpuL3KB = 18432 })
Check 'Desktop 1 CPU with fewer cores, threads and cache -> FAIL on cores' ($r.Category -eq 'Desktop 1' -and -not $r.Pass -and (Failed $r) -eq 'cpuCores')

$r = Get-ContractEvaluation (Desktop @{ CpuL3KB = $null })
Check 'cache unreadable, cores and threads right -> cores by hand, PASS' ($r.Pass -and (Status $r cpuCores) -eq 'Unknown')

$r = Get-ContractEvaluation (Desktop @{ RamType = 'DDR4' })
Check 'DDR4 instead of DDR5 -> FAIL' (-not $r.Pass -and (Failed $r) -eq 'ramType')

$r = Get-ContractEvaluation (Desktop @{ RamType = 'LPDDR5' })
Check 'LPDDR5 -> RAM type by hand, PASS' ($r.Pass -and (Status $r ramType) -eq 'Unknown')

$r = Get-ContractEvaluation (Desktop @{ GpuNames = @('Microsoft Basic Display Adapter') })
Check 'Pro Mini with no Intel graphics driver -> graphics by hand, PASS' ($r.Pass -and (Status $r igpu) -eq 'Unknown')

$r = Get-ContractEvaluation (Desktop @{ AudioDevices = @('High Definition Audio Device', 'Intel(R) Display Audio') })
Check 'Pro Mini without Realtek audio -> audio by hand, PASS' ($r.Pass -and (Status $r audio) -eq 'Unknown' -and ($r.ByHand | ForEach-Object Key) -contains 'audio')

$r = Get-ContractEvaluation (Desktop $cpu['i9-14900'] $z2 @{ AudioDevices = @() })
Check 'Z2 Tower with no sound device -> audio by hand, PASS' ($r.Pass -and (Status $r audio) -eq 'Unknown')

$r = Get-ContractEvaluation (Desktop @{ EthernetAdapter = $null })
Check 'no wired adapter found -> Ethernet by hand, PASS' ($r.Pass -and (Status $r ethernet) -eq 'Unknown')

$r = Get-ContractEvaluation (Desktop @{ ChassisTypes = @(10) })
Check 'Pro Mini model reporting a notebook chassis -> FAIL on form factor' (-not $r.Pass -and (Failed $r) -eq 'formFactor')

$r = Get-ContractEvaluation (Desktop @{ ChassisTypes = @(3) })
Check 'Pro Mini reporting a plain desktop chassis -> form factor by hand, PASS' ($r.Pass -and (Status $r formFactor) -eq 'Unknown')

$r = Get-ContractEvaluation (Desktop $cpu['i9-14900'] $z2 @{ ChassisTypes = @(35) })
Check 'Z2 Tower reporting a mini chassis -> form factor by hand, PASS' ($r.Pass -and (Status $r formFactor) -eq 'Unknown')

$r = Get-ContractEvaluation (Desktop @{ MonitorName = 'HP P22 G5' })
Check 'wrong monitor model -> FAIL' (-not $r.Pass -and (Failed $r) -eq 'monitorModel')

$r = Get-ContractEvaluation (Desktop @{ MonitorName = $null })
Check 'monitor name unreadable -> monitor model by hand, PASS' ($r.Pass -and (Status $r monitorModel) -eq 'Unknown')

$r = Get-ContractEvaluation (Desktop @{ PanelWidth = 1920; PanelHeight = 1200 })
Check '16:10 monitor -> FAIL on aspect ratio' (-not $r.Pass -and (Failed $r) -eq 'monitorAspect')

$r = Get-ContractEvaluation (Desktop $cpu['i9-14900K'] $z2 $omen @{ MonitorMaxHz = 60 })
Check 'OMEN 32c reporting only 60Hz -> refresh by hand, PASS' ($r.Pass -and (Status $r monitorRefresh) -eq 'Unknown' -and ($r.Checks | Where-Object Key -eq monitorRefresh).Text -like '*up to 60Hz*240Hz*')

$r = Get-ContractEvaluation (Desktop @{ MonitorMaxHz = $null })
Check 'refresh rate unreadable -> by hand, PASS' ($r.Pass -and (Status $r monitorRefresh) -eq 'Unknown')

$r = Get-ContractEvaluation (Desktop @{ MonitorMaxHz = 74.97 })
Check 'E22 G5 at 74.97Hz -> meets 75Hz' ((Status $r monitorRefresh) -eq 'Meets')

$r = Get-ContractEvaluation (Desktop @{ Keyboards = @(); PointingDevices = $null })
Check 'no keyboard or mouse found -> by hand, PASS' ($r.Pass -and (Status $r keyboard) -eq 'Unknown' -and (Status $r mouse) -eq 'Unknown')

$r = Get-ContractEvaluation (Desktop @{ WifiAdapter = 'Intel(R) Wi-Fi 6E AX210 160MHz' })
Check 'AX210 on a desktop -> Wi-Fi 6E meets, model by hand, PASS' ($r.Pass -and (Status $r wifi6e) -eq 'Meets' -and (Status $r wifiModel) -eq 'Unknown' -and ($r.Checks | Where-Object Key -eq wifiModel).Text -like '*not the Intel Wi-Fi 6E AX211*')

$r = Get-ContractEvaluation (Desktop @{ WifiAdapter = 'Intel(R) Wi-Fi 6 AX201 160MHz' })
Check 'Wi-Fi 6 AX201 on a desktop -> FAIL on Wi-Fi 6E' (-not $r.Pass -and (Failed $r) -eq 'wifi6e')

$r = Get-ContractEvaluation (Desktop $cpu['i9-14900'] $z2 @{ BluetoothLmp = 10 })
Check 'Bluetooth 5.1 (LMP 10) on Desktop 4 -> FAIL' (-not $r.Pass -and (Failed $r) -eq 'bluetoothVersion')

$r = Get-ContractEvaluation (Desktop @{ BluetoothLmp = 11 })
Check 'Bluetooth 5.2 (LMP 11) on Desktop 1 -> meets' ($r.Pass -and (Status $r bluetoothVersion) -eq 'Meets')

$r = Get-ContractEvaluation (Desktop @{ BluetoothLmp = $null })
Check 'Bluetooth version unreadable -> by hand, PASS' ($r.Pass -and (Status $r bluetoothVersion) -eq 'Unknown')

$r = Get-ContractEvaluation (Desktop @{ SureStartSettings = @() })
Check 'HP BIOS readable but no Sure Start setting -> by hand, PASS' ($r.Pass -and (Status $r sureStart) -eq 'Unknown')

$r = Get-ContractEvaluation (Pc @{})
Check 'laptop -> none of the desktop detail checks and no by-eye list' (-not @($detailKeys | Where-Object { Status $r $_ }) -and -not $r.ByEye)

$r = Get-ContractEvaluation (Desktop @{ Model = 'HP ProDesk 400 G7 Small Form Factor PC' })
Check 'desktop in neither contract -> FAIL, says so' (-not $r.Pass -and -not $r.Model -and -not $r.ByEye -and ($r.Checks | Where-Object Key -eq model).Text -like '*not a model in the Lot 2 laptops or Desktops contract*')

$ps = Get-Content (Join-Path $Scripts 'Inspect-PC.ps1') -Raw
$recordBlock = [regex]::Match($ps, '(?s)\$record = \[ordered\]@\{(.*?)\r?\n\}').Groups[1].Value
$recordKeys = @([regex]::Matches($recordBlock, '(?m)^\s{4}(\w+)\s*=') | ForEach-Object { $_.Groups[1].Value })
$gs = Get-Content (Join-Path $Scripts '..\AppsScript\Code.gs') -Raw
$sheetKeys = @([regex]::Matches([regex]::Match($gs, '(?s)var COLUMNS = \[(.*?)\n\];').Groups[1].Value, "(?m)^\s*\[(?:'(\w+)'|(NUMBER_KEY))\s*,") |
    ForEach-Object { if ($_.Groups[2].Success) { '#' } else { $_.Groups[1].Value } })
Check "Code.gs COLUMNS match the record Inspect-PC.ps1 sends ($($recordKeys.Count) fields)" (($recordKeys -join ',') -eq (($sheetKeys | Where-Object { $_ -ne '#' }) -join ','))
Check "Code.gs keeps 'Inspection #' in column 50, where the live Sheet has it" ([array]::IndexOf($sheetKeys, '#') -eq 49)

if ($fail) { "$fail test(s) failed"; exit 1 }
'All contract spec tests passed'
exit 0
