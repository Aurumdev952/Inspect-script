/**
 * Paste this into Extensions > Apps Script on the Google Sheet that should
 * collect inspection records, then deploy it as a Web App (Execute as: Me,
 * Who has access: Anyone). The deployment URL is the WebhookUrl that
 * Inspect-PC.ps1 posts records to (config.json on the flash disk).
 */

var SHEET_NAME = 'Inspections';

// Optional: write to a specific tab instead of SHEET_NAME. Use the number
// after "gid=" in the Sheet's URL (e.g. ...edit#gid=1001 -> 1001).
var SHEET_GID = 1001;

var NUMBER_KEY = 'inspectionNumber';

// [key the PC sends, Sheet header], in column order. 'Inspection #' stays in
// column 50, where the live Sheet already has it.
var COLUMNS = [
  ['timestamp', 'Timestamp'],
  ['inspector', 'Inspector'],
  ['serialNumber', 'Serial Number'],
  ['hostname', 'Hostname'],
  ['manufacturer', 'Manufacturer'],
  ['model', 'Model'],
  ['category', 'Category'],
  ['categorySource', 'Category From'],
  ['contractModel', 'Contract Model'],
  ['overallResult', 'Overall Result'],
  ['notes', 'Notes'],
  ['modelCheck', 'Model Check'],
  ['cpuModel', 'CPU'],
  ['cpuCheck', 'CPU Check'],
  ['ramGB', 'RAM (GB)'],
  ['ramCheck', 'RAM Check'],
  ['diskGB', 'Disk (GB)'],
  ['diskMediaType', 'Disk Type'],
  ['storageCheck', 'Storage Check'],
  ['gpuNames', 'Graphics'],
  ['gpuCheck', 'Graphics Check'],
  ['screen', 'Screen'],
  ['displayCheck', 'Screen Check'],
  ['touchScreen', 'Touch Screen'],
  ['touchCheck', 'Touch Check'],
  ['fingerprintReader', 'Fingerprint Reader'],
  ['fingerprintCheck', 'Fingerprint Check'],
  ['batteryWh', 'Battery (Wh)'],
  ['batteryCheck', 'Battery Check'],
  ['wifi6eCheck', 'Wi-Fi 6E Check'],
  ['bluetooth', 'Bluetooth'],
  ['bluetoothCheck', 'Bluetooth Check'],
  ['camera', 'Camera'],
  ['cameraCheck', 'Camera Check'],
  ['tpmVersion', 'TPM Version'],
  ['tpmCheck', 'TPM Check'],
  ['biosVersion', 'BIOS Version'],
  ['os', 'OS'],
  ['osBuild', 'OS Build'],
  ['osCheck', 'OS Check'],
  ['activationCheck', 'Activation Check'],
  ['condition', 'Condition (New?)'],
  ['diskPowerOnHours', 'Disk Power-On Hours'],
  ['wifiAdapter', 'Wi-Fi Adapter'],
  ['wifiDriverVersion', 'Wi-Fi Driver Version'],
  ['networkDriverStatus', 'Network Driver Status'],
  ['wifiConnected', 'Wi-Fi Connected'],
  ['internetOk', 'Internet OK'],
  ['toolVersion', 'Tool Version'],
  // Filled in by this script, not sent by the PC: 1 for the first inspection
  // of a serial number in this tab, 2 for the next one, and so on.
  [NUMBER_KEY, 'Inspection #'],
  // Added after 'Inspection #' so rows written by older versions stay aligned.
  ['cpuCores', 'CPU Cores / Threads / Cache'],
  ['cpuCoresCheck', 'CPU Cores Check'],
  ['ramType', 'RAM Type'],
  ['ramTypeCheck', 'RAM Type Check'],
  ['disks', 'Disks'],
  ['disksCheck', 'Disks Check'],
  ['igpuCheck', 'Intel Graphics Check'],
  ['gpuMemoryGB', 'Graphics Memory (GB)'],
  ['gpuMemoryCheck', 'Graphics Memory Check'],
  ['audio', 'Audio'],
  ['audioCheck', 'Audio Check'],
  ['ethernet', 'Ethernet'],
  ['ethernetCheck', 'Ethernet Check'],
  ['chassisTypes', 'Chassis Type'],
  ['formFactorCheck', 'Form Factor Check'],
  ['monitorModelCheck', 'Monitor Model Check'],
  ['monitorAspectCheck', 'Aspect Ratio Check'],
  ['monitorMaxHz', 'Monitor Max Hz'],
  ['monitorRefreshCheck', 'Refresh Rate Check'],
  ['keyboards', 'Keyboard'],
  ['keyboardCheck', 'Keyboard Check'],
  ['mice', 'Mouse'],
  ['mouseCheck', 'Mouse Check'],
  ['wifiModelCheck', 'Wi-Fi Model Check'],
  ['bluetoothLmp', 'Bluetooth LMP'],
  ['bluetoothVersionCheck', 'Bluetooth Version Check'],
  ['sureStart', 'HP Sure Start'],
  ['sureStartCheck', 'Sure Start Check']
];

var KEYS = COLUMNS.map(function (c) { return c[0]; });
var HEADER_ROW = COLUMNS.map(function (c) { return c[1]; });

function doPost(e) {
  // One upload at a time: two requests can't both pass the duplicate check
  // and then both append the same serial number.
  var lock = LockService.getScriptLock();
  lock.waitLock(30000);
  try {
    return handlePost_(e);
  } finally {
    lock.releaseLock();
  }
}

function handlePost_(e) {
  var sheet = getTargetSheet_();
  if (sheet.getLastRow() === 0) {
    sheet.appendRow(HEADER_ROW);
  } else if (sheet.getLastColumn() < HEADER_ROW.length) {
    // Sheet was created by an older version - add the new column headers.
    if (sheet.getMaxColumns() < HEADER_ROW.length) {
      sheet.insertColumnsAfter(sheet.getMaxColumns(), HEADER_ROW.length - sheet.getMaxColumns());
    }
    sheet.getRange(1, 1, 1, HEADER_ROW.length).setValues([HEADER_ROW]);
  }

  var data = JSON.parse(e.postData.contents);
  var found = findInspections_(sheet, data.serialNumber, data.timestamp);

  // Every inspection is its own row, so a PC inspected again (for example
  // after a Wi-Fi card was added) keeps its earlier rows. The only thing
  // refused is the very same inspection arriving twice (same serial number
  // AND same timestamp), e.g. when the answer to an upload got lost and the
  // PC sent it again.
  if (found.sameRun) {
    return ContentService
      .createTextOutput(JSON.stringify({
        status: 'duplicate',
        message: 'Serial number ' + data.serialNumber + ' was already saved for this inspection (' +
          found.sameRun.timestamp + ' by ' + found.sameRun.inspector + ').'
      }))
      .setMimeType(ContentService.MimeType.JSON);
  }

  // A PC running an older tool version sends fewer keys; its new cells stay blank.
  var row = KEYS.map(function (key) {
    if (key === NUMBER_KEY) return found.count + 1;
    return data[key] !== undefined ? data[key] : '';
  });
  sheet.appendRow(row);

  return ContentService
    .createTextOutput(JSON.stringify({ status: 'ok', inspectionNumber: found.count + 1 }))
    .setMimeType(ContentService.MimeType.JSON);
}

function getTargetSheet_() {
  var ss = SpreadsheetApp.getActiveSpreadsheet();
  if (SHEET_GID !== null) {
    var tabs = ss.getSheets();
    for (var i = 0; i < tabs.length; i++) {
      if (tabs[i].getSheetId() === Number(SHEET_GID)) return tabs[i];
    }
  }
  return ss.getSheetByName(SHEET_NAME) || ss.insertSheet(SHEET_NAME);
}

// Looks only at this tab. Returns how many rows already have this serial
// number, and the row that is the very same inspection (same serial number
// and same timestamp), if any.
function findInspections_(sheet, serialNumber, timestamp) {
  var result = { count: 0, sameRun: null };
  var serial = String(serialNumber || '').trim();
  var lastRow = sheet.getLastRow();
  if (!serial || lastRow < 2) return result;

  var serialIdx = KEYS.indexOf('serialNumber');
  var tsIdx = KEYS.indexOf('timestamp');
  var inspectorIdx = KEYS.indexOf('inspector');
  var tz = SpreadsheetApp.getActiveSpreadsheet().getSpreadsheetTimeZone();
  var width = Math.max(serialIdx, tsIdx, inspectorIdx) + 1;
  var values = sheet.getRange(2, 1, lastRow - 1, width).getValues();

  // Sheets turns "2026-10-23 11:23:47" into a date; turn it back into text
  // before comparing with what the PC sent.
  function asText(v) {
    return v instanceof Date ? Utilities.formatDate(v, tz, 'yyyy-MM-dd HH:mm:ss') : String(v).trim();
  }

  for (var i = 0; i < values.length; i++) {
    if (String(values[i][serialIdx]).trim() !== serial) continue;
    result.count++;
    if (!result.sameRun && asText(values[i][tsIdx]) === String(timestamp || '').trim()) {
      result.sameRun = { row: i + 2, timestamp: asText(values[i][tsIdx]), inspector: values[i][inspectorIdx] };
    }
  }
  return result;
}
