# PC Inspection (one-click, from a flash disk)

Double-click `PC-Inspection.exe` on a flash disk and it:

1. Asks for admin rights (needed to install drivers and add Wi-Fi).
1. Copies itself and `config.json` - plus only the Wi-Fi driver this PC needs - to `C:\ProgramData\PC-Inspection`
   and continues from there - **the flash disk can be removed right away**
   and taken to the next PC. Results are copied back to the flash disk at
   the end if it is still plugged in.
2. Asks the inspector's name (remembered on the flash disk; Enter reuses it).
3. **Network:** if the Wi-Fi card has no working driver, installs drivers from
   `drivers\` on the flash disk, or downloads them from the links in
   `config.json`. Then adds your Wi-Fi networks and connects.
4. **Specs:** checks the PC against its RISA contract: the **Lot 2 laptops
   contract** (000008/G/ICB/2024/2025/RISA, SALTEL, Amendment No. 2) or the
   **Desktops contract** (000002/G/ICB/2024/2025/RISA, MAICO LTD, Amendment
   No. 2). See below.
5. Shows **PASS / FAIL**, saves a row to `inspection-log.csv` on the flash
   disk, and uploads it to the Google Sheet.

## What is checked

The contract models of both contracts live in one table in
`scripts/Contract-Spec.ps1`.

### Lot 2 laptops (SALTEL)

| Category | Contract model | Approved alternative (Amendment 2) | RAM / SSD |
|---|---|---|---|
| 5 | HP EliteBook 640 14 inch G11, Core Ultra 7, non-touch | HP OmniBook 5 Flip, Core 7 | 8GB / 512GB (alt. 16GB / 1TB) |
| 6 | HP EliteBook 640 14 inch G11, Core Ultra 7, touch | HP OmniBook 5 Flip, Core 7, touch | 16GB / 1TB |
| 7 | HP ZBook Fury 16 G11, i7-14650HX, RTX 40 series 8GB | HP OMEN 16, Core Ultra 7 255H, RTX 5060 | 16GB / 1TB |
| 8 | GETAC X600 Pro, i7-11850HE, Quadro RTX 3000 | none | 32GB / 2TB |

### Desktops (MAICO LTD)

| Category | Contract model | CPU | Graphics | RAM / SSD | Monitor |
|---|---|---|---|---|---|
| 1 | HP Pro Mini 400 G9 Desktop PC | i5-14500T | Intel UHD | 8GB / 256GB | HP E22 G5, 21.5 inch, 1920x1080 |
| 2 | HP Pro Mini 400 G9 Desktop PC | i7-14700T | Intel UHD | 8GB / 512GB | HP E22 G5, 21.5 inch, 1920x1080 |
| 3 | HP Pro Mini 400 G9 Desktop PC | i7-14700T | Intel UHD | 16GB / 1TB | HP P24h G5, 23.8 inch, 1920x1080 |
| 4 | HP Z2 Tower G9 Workstation Desktop PC | i9-14900 | RTX 4070 16GB | 32GB / 2x1TB | HP Z27n G2, 27 inch, 2560x1440 |
| 5 | HP Z2 Tower G9 Workstation Desktop PC | i9-14900K | RTX 4070 16GB | 64GB / 2x1TB | HP OMEN 32c, curved 31.5 inch, 3840x2160 |

Desktop rows go to the same Sheet, with Category **Desktop 1** to **Desktop 5**.
Laptop rows keep the bare category number (5 to 8).
The screen check reads the monitor plugged into the desktop. Storage is the
total of all the PC's own disks. The flash disk is not counted.
Desktops have no camera, touch, fingerprint or battery check.

Desktops are also checked on every other spec item Windows can read. Each one
has its own column in the Sheet, after **Inspection #**:

- CPU cores, threads and cache (for example 14 cores, 20 threads, 24MB on the i5-14500T).
- RAM type is DDR5. DDR4 fails. LPDDR5 is checked by hand.
- Disks: the number of SSDs and the size of each. Categories 4 and 5 need two
  1TB SSDs, so one 2TB disk fails. A hard disk fails.
- Graphics: Intel UHD Graphics on categories 1 to 3. The graphics memory on
  categories 4 and 5. The contract says 16GB, but an RTX 4070 has 12GB, so a
  real RTX 4070 fails this check.
- Audio: Realtek HD Audio on categories 1 to 3, any sound device on 4 and 5.
- A wired (RJ-45) network adapter.
- Form factor: Mini PC on categories 1 to 3, Tower on 4 and 5. A laptop chassis fails.
- Monitor: the model name, 16:9, and the refresh rate (75Hz, 144Hz on the
  Z27n G2, 240Hz on the OMEN 32c).
- A keyboard and a mouse are connected.
- The Wi-Fi card is the Intel AX211 named in the contract.
- Bluetooth version: 5.2 on categories 1 to 3, 5.3 on 4 and 5.
- The self-healing BIOS (HP Sure Start).

When Windows cannot read one of these, or its reading may be incomplete, the
item is *Check by hand*. It never fails a good PC. A monitor often lists fewer
refresh rates than it has, so a low reading is also *Check by hand*.

Windows cannot see the rest of the desktop contract. The notes list it after
**Check by eye**: the keyboard (UK layout, numeric keypad, backlight), the
mouse (buttons, dpi), ports and audio jacks, DisplayPort and HDMI cables, Type G
power cables, the Kensington slot, the monitor stand and curved screen, USB
control in the BIOS, the eco labels, and the 3-year warranty.

### How the category is found

The category is detected, never asked. The PC's model name gives the contract
models it can be. Some models share a name: the EliteBook 640 G11 is laptop
category 5 and 6, the Pro Mini 400 G9 is desktop 1, 2 and 3, and the Z2 Tower
G9 is desktop 4 and 5. The tool then checks the PC against each of them and
keeps the closest:

1. The exact contract CPU first, then a better CPU. The CPU names the category.
2. Fewest *Below spec* on CPU, RAM, storage and graphics.
3. Most exact *Meets spec* on those. A wrong monitor or touch screen cannot
   move the PC into a lower category.
4. Fewest *Below spec*, then most *Meets spec*, over all checks.
5. If still tied, the lower category.

So a Pro Mini with an i7-14700T, 8GB and 256GB is held to desktop 2 and fails
on storage. It does not pass as desktop 1.
Every row also carries what the tool saw (CPU, RAM, disk, graphics, screen,
touch, fingerprint reader, battery, TPM, BIOS), so a PC that is in neither
contract is still described.

Each check is **Meets spec**, **Above spec**, **Below spec** or **Check by hand**.
The PC **FAILs** on any *Below spec*, and when the model, CPU, RAM, storage,
graphics (laptop categories 7 and 8, desktop categories 4 and 5), Wi-Fi 6E
card, Windows 11 Pro or activation cannot be read. *Check by hand* on the
screen, touch, fingerprint reader, battery, Bluetooth, camera, TPM or any of
the desktop items above only goes into the notes. The laptop amendment lists only CPU, graphics, RAM, storage and
screen for the alternative models, so the fingerprint and battery checks are
skipped for them.
For laptops, things Windows cannot see (keyboard backlight, ports, carry bag,
privacy shutter, power adapter) are listed on the Sheet's **Contract Specs**
tab for a look by eye.

## Set up a flash disk

1. Download `PC-Inspection-<version>.zip` from
   [Releases](../../releases/latest), unzip it, and copy the single
   `PC-Inspection` folder onto the flash disk. Everything needed is inside it:
   ```
   PC-Inspection\
   ├─ PC-Inspection.exe   <- double-click
   ├─ PC-Inspection.bat   <- backup if the exe is blocked
   ├─ config.json
   ├─ drivers\            (Wi-Fi drivers, included)
   └─ RUNME.txt
   ```
2. Edit `config.json`:

| Field | What to put |
|---|---|
| `WebhookUrl` | Google Apps Script web-app URL (from `AppsScript/Code.gs`) |
| `Inspectors` | List of inspector names shown as a numbered menu, e.g. `["Hugues", "Vanessa"]`. Empty = type the name. |
| `WifiNetworks` | List of `{ "Ssid", "Password", "Security" }`. Security: `WPA2PSK` (default), `WPA3SAE`, `WPAPSK`, `OPEN`. Add `"Hidden": true` for hidden networks. Tried in order. |
| `DriverPackages` | Network driver links: `Name`, `Url`, `Type` (`zip`, `exe`, `msi`, `inf`, `cab`), optional `SilentArgs` (for `exe`), optional `MatchHardwareIds` (e.g. `VEN_8086` Intel, `VEN_10EC` Realtek, `VEN_14C3` MediaTek, `VEN_17CB` Qualcomm) |
| `TimeZoneOffsetHours` | Hours added to UTC for the time saved in the Sheet. `2` = Rwanda (the PCs' own time zone is often wrong) |

3. The Wi-Fi drivers (Intel + Realtek, from the team's WifiDrivers pack)
   are already in `drivers\` in the zip - nothing to copy. Add more driver folders (with `.inf`
   files) there if a PC model needs them. This works with **no internet**.

> Keep `config.json` only on the flash disk. Never commit Wi-Fi passwords or
> the webhook URL to this repo — it is public.

## Auto-run when the flash disk is plugged in?

Not possible on stock Windows 7/10/11: Windows blocks AutoRun from USB flash
disks (it was the main way USB viruses spread).
The inspector double-clicks `PC-Inspection.exe`.

## Google Sheet (automatic upload)

One-time setup, done by the Sheet owner:

1. Open the Google Sheet → **Extensions → Apps Script**.
2. Paste all of `AppsScript/Code.gs` (replace what is there).
3. `Code.gs` writes only to the `Inspections` tab (`SHEET_GID = 1001`).
   For another Sheet set `SHEET_GID` to the number after `gid=` in its URL.
4. **Deploy → New deployment → Web app**, Execute as **Me**, Who has access
   **Anyone**. Copy the URL.
5. Put that URL in `WebhookUrl` in `config.json` on the flash disk.

After that every inspection uploads its own row, **once**. A PC that is
inspected again (for example after a Wi-Fi card was added) gets a **new row**;
earlier rows stay, and the Sheet's **Inspection #** column (column 50) numbers them
(1 = first inspection of that serial number, 2 = next, ...). Nothing is
queued or re-sent by other PCs, so old failed uploads can never come back.
If a PC could not upload (no internet), its row is in `inspection-log.csv`
with `uploadStatus = failed`: run the inspection on that PC again when it is
online. The Sheet only refuses the very same inspection twice (same serial
number and same timestamp), e.g. when an answer got lost and it was resent.

After changing `Code.gs`, use **Deploy → Manage deployments → Edit → New
version** so the URL stays the same.

## Logs (kept for debugging)

Every run is logged and nothing is ever deleted automatically. On each PC, in
`C:\ProgramData\PC-Inspection\logs\`:

| File | What it holds |
|---|---|
| `usage-log.csv` | One line per run: when, tool version, computer, serial, inspector, result, upload status, Wi-Fi, seconds, exit code |
| `run-<time>-<computer>.txt` | Exactly what was shown on screen |
| `detail-<time>-<computer>.txt` | Technical detail: driver install output, `netsh` output, devices without a driver, errors with stack traces |
| `prepare-…` / `detail-prepare-…` | The driver-copy step (runs while the flash disk is plugged in) |
| `launcher.log` | Every start/exit of the exe or .bat, with exit codes |

If the flash disk is still plugged in at the end, all of this is also copied to
`logs\` on the flash disk (`logs\usage-log.csv` = every run of every PC, and
a folder per computer). If it was removed early, run `COLLECT-LOGS.bat` from the
flash disk on that PC later. Wi-Fi passwords are never written to the logs.

## Build / release

- Every push builds the exe on GitHub Actions and runs it on a Windows VM.
- To publish a release: push a tag `v1.2.3`, run the workflow manually with a
  version, or put `[release]` in the commit message.
- Local build: `GOOS=windows GOARCH=amd64 go build -o PC-Inspection.exe .`

## Files

- `main.go` — the exe: elevates, unpacks the embedded scripts, runs them.
- `scripts/Inspect-PC.ps1` — the inspection (reads the PC, log, upload).
- `scripts/Contract-Spec.ps1` — the laptop and desktop contract models and the PASS/FAIL rules (tested by `tests/Test-ContractSpec.ps1`).
- `scripts/Setup-Network.ps1` — drivers + Wi-Fi + internet check.
- `flashdisk/` — files that go on the flash disk next to the exe.
- `build/make-bat.py` — builds `PC-Inspection.bat`, a one-file backup of the exe (scripts embedded) for PCs where antivirus blocks the exe.
