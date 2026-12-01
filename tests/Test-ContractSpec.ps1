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

# Desktops contract. Default: a category 1 HP Pro Mini 400 G9 with its HP E22 G5 monitor.
function Desktop([hashtable]$Over) {
    $f = Pc @{
        Model = 'HP Pro Mini 400 G9 Desktop PC'; CpuName = 'Intel(R) Core(TM) i5-14500T'; RamGB = 7.7; DiskGB = 256; DiskCount = 1
        GpuNames = @('Intel(R) UHD Graphics 770'); PanelWidth = 1920; PanelHeight = 1080; PanelInches = 21.5; MonitorName = 'HP E22 G5'
        HasTouch = $false; HasCamera = $false; FingerprintName = $null; BatteryWh = $null
    }
    foreach ($k in $Over.Keys) { $f[$k] = $Over[$k] }
    $f
}
$z2 = @{ Model = 'HP Z2 Tower G9 Workstation Desktop PC'; CpuName = 'Intel(R) Core(TM) i9-14900'; RamGB = 31.7; DiskGB = 2048; DiskCount = 2
    GpuNames = @('Intel(R) UHD Graphics 770', 'NVIDIA GeForce RTX 4070'); PanelWidth = 2560; PanelHeight = 1440; PanelInches = 27; MonitorName = 'HP Z27n G2' }

$r = Get-ContractEvaluation (Desktop @{})
Check 'Pro Mini, i5-14500T, 8GB, 256GB, E22 21.5 inch -> Desktop 1, PASS' ($r.Category -eq 'Desktop 1' -and $r.Pass -and (Status $r model) -eq 'Meets' -and $r.Source -like 'model name + specs*')

$r = Get-ContractEvaluation (Desktop @{})
Check 'desktop without camera -> no camera check, nothing to check by hand' (-not (Status $r camera) -and -not (Status $r touch) -and -not (Status $r battery) -and -not (Status $r fingerprint) -and $r.ByHand.Count -eq 0)

$r = Get-ContractEvaluation (Desktop @{ CpuName = 'Intel(R) Core(TM) i7-14700T'; DiskGB = 512 })
Check 'Pro Mini, i7-14700T, 8GB, 512GB -> Desktop 2, PASS' ($r.Category -eq 'Desktop 2' -and $r.Pass)

$r = Get-ContractEvaluation (Desktop @{ CpuName = 'Intel(R) Core(TM) i7-14700T'; RamGB = 15.7; DiskGB = 1024; PanelInches = 23.8; MonitorName = 'HP P24h G5' })
Check 'Pro Mini, i7-14700T, 16GB, 1TB, P24h 23.8 inch -> Desktop 3, PASS' ($r.Category -eq 'Desktop 3' -and $r.Pass)

$r = Get-ContractEvaluation (Desktop @{ CpuName = 'Intel(R) Core(TM) i7-14700T'; RamGB = 15.7; DiskGB = 1024; PanelInches = 21.5 })
Check 'Desktop 3 hardware with the smaller E22 monitor -> stays Desktop 3, FAIL on the screen only' ($r.Category -eq 'Desktop 3' -and -not $r.Pass -and (Status $r display) -eq 'Below' -and $r.Failed.Count -eq 1)

$r = Get-ContractEvaluation (Desktop @{ CpuName = 'Intel(R) Core(TM) i7-14700T' })
Check 'Pro Mini, i7-14700T, 8GB, 256GB -> closest is Desktop 2, FAIL on storage' ($r.Category -eq 'Desktop 2' -and -not $r.Pass -and (Status $r storage) -eq 'Below' -and $r.Failed.Count -eq 1)

$r = Get-ContractEvaluation (Desktop @{ CpuName = 'Intel(R) Core(TM) i5-14500T'; RamGB = 15.7; DiskGB = 1024 })
Check 'Pro Mini, i5-14500T with more RAM and disk -> Desktop 1 (above spec), PASS' ($r.Category -eq 'Desktop 1' -and $r.Pass -and (Status $r ram) -eq 'Above')

$r = Get-ContractEvaluation (Desktop @{ CpuName = $null; RamGB = $null; DiskGB = $null; PanelWidth = $null; PanelHeight = $null; PanelInches = $null })
Check 'Pro Mini with nothing readable -> full tie goes to the lower category, Desktop 1, FAIL' ($r.Category -eq 'Desktop 1' -and -not $r.Pass)

$r = Get-ContractEvaluation (Desktop @{ PanelWidth = $null; PanelHeight = $null; PanelInches = $null; MonitorName = $null })
Check 'monitor not connected -> PASS, screen to check by hand' ($r.Category -eq 'Desktop 1' -and $r.Pass -and (Status $r display) -eq 'Unknown' -and ($r.Checks | Where-Object Key -eq display).Text -like '*HP E22 G5*')

$r = Get-ContractEvaluation (Desktop $z2)
Check 'Z2 Tower, i9-14900, RTX 4070, 32GB, 2x1TB, Z27n 27 inch -> Desktop 4, PASS' ($r.Category -eq 'Desktop 4' -and $r.Pass -and ($r.Checks | Where-Object Key -eq storage).Text -like '*2 disks*')

$o = $z2.Clone(); $o.CpuName = 'Intel(R) Core(TM) i9-14900K'; $o.RamGB = 63.7; $o.PanelWidth = 3840; $o.PanelHeight = 2160; $o.PanelInches = 31.5; $o.MonitorName = 'OMEN 32c'
$r = Get-ContractEvaluation (Desktop $o)
Check 'Z2 Tower, i9-14900K, 64GB, OMEN 32c 4K -> Desktop 5, PASS' ($r.Category -eq 'Desktop 5' -and $r.Pass)

$o = $z2.Clone(); $o.CpuName = 'Intel(R) Core(TM) i9-14900K'
$r = Get-ContractEvaluation (Desktop $o)
Check 'Z2 Tower, i9-14900K but 32GB -> closest is Desktop 5, FAIL on RAM' ($r.Category -eq 'Desktop 5' -and -not $r.Pass -and (Status $r ram) -eq 'Below')

$o = $z2.Clone(); $o.GpuNames = @('Microsoft Basic Display Adapter')
$r = Get-ContractEvaluation (Desktop $o)
Check 'Z2 Tower with no NVIDIA driver -> GPU unknown, FAIL' ($r.Category -eq 'Desktop 4' -and -not $r.Pass -and (Status $r gpu) -eq 'Unknown')

$o = $z2.Clone(); $o.DiskGB = 1024; $o.DiskCount = 1
$r = Get-ContractEvaluation (Desktop $o)
Check 'Z2 Tower with one 1TB disk -> FAIL on storage' ($r.Category -eq 'Desktop 4' -and -not $r.Pass -and (Status $r storage) -eq 'Below')

$r = Get-ContractEvaluation (Desktop @{ Model = 'HP ProDesk 400 G7 Small Form Factor PC' })
Check 'desktop in neither contract -> FAIL, says so' (-not $r.Pass -and -not $r.Model -and ($r.Checks | Where-Object Key -eq model).Text -like '*not a model in the Lot 2 laptops or Desktops contract*')

$ps = Get-Content (Join-Path $Scripts 'Inspect-PC.ps1') -Raw
$recordBlock = [regex]::Match($ps, '(?s)\$record = \[ordered\]@\{(.*?)\r?\n\}').Groups[1].Value
$recordKeys = @([regex]::Matches($recordBlock, '(?m)^\s{4}(\w+)\s*=') | ForEach-Object { $_.Groups[1].Value })
$gs = Get-Content (Join-Path $Scripts '..\AppsScript\Code.gs') -Raw
$sheetKeys = @([regex]::Matches([regex]::Match($gs, '(?s)var COLUMNS = \[(.*?)\];').Groups[1].Value, "'(\w+)'") | ForEach-Object { $_.Groups[1].Value })
Check "Code.gs COLUMNS match the record Inspect-PC.ps1 sends ($($recordKeys.Count) fields)" (($recordKeys -join ',') -eq ($sheetKeys -join ','))

if ($fail) { "$fail test(s) failed"; exit 1 }
'All contract spec tests passed'
exit 0
