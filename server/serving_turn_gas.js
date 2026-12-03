/********************************************************************************************************
  목적: 이 function은 주일 당번순서를 모바일앱에 제공합니다.
  최종수정일: 10/13/2026
  수정자: 김학수
  Note:
    - 연말에는 다음해 1월까지 시트에 입력되어야 다음 4~5주간 순서 확인 가능
    - Spreadsheet: 1BbV0jfdcHInKpPSACvbCSnrY8f9_NaKIhDegV4I905Y
    - 수요일 당번이 목요일까지 앱에 표시되도록, 지난 7일 이내 주일도 응답에 포함
*********************************************************************************************************/

const CONFIG = {
  SPREADSHEET_ID: "1BbV0jfdcHInKpPSACvbCSnrY8f9_NaKIhDegV4I905Y",
  MAX_RETURN_COUNT: 5,

  // Prefer spreadsheet timezone for consistent date formatting vs sheet data entry.
  // If you want fixed TZ, set: "America/Los_Angeles"
  TIMEZONE: null,

  // If true, and current year's sheet doesn't have enough future rows,
  // it will also look into next year's sheet.
  FALLBACK_TO_NEXT_YEAR_SHEET: true,
};

function doGet(e) {
  try {
    const ss = SpreadsheetApp.openById(CONFIG.SPREADSHEET_ID);

    const tz = CONFIG.TIMEZONE || ss.getSpreadsheetTimeZone() || "America/Los_Angeles";
    const now = new Date();

    // Include Sundays from the past 7 days so Wednesday duties remain visible
    const cutoff = new Date(now);
    cutoff.setDate(cutoff.getDate() - 7);
    const cutoffIso = isoDate_(cutoff, tz);

    const year = now.getFullYear();
    const sheetName = String(year);

    const sheet = ss.getSheetByName(sheetName);
    if (!sheet) {
      return json_({ error: `Sheet not found: ${sheetName}` });
    }

    const rows = sheet.getDataRange().getValues();
    const turns = collectServingTurns_(rows, cutoffIso, tz, CONFIG.MAX_RETURN_COUNT);

    // Optional year-end fallback into next year's sheet
    if (CONFIG.FALLBACK_TO_NEXT_YEAR_SHEET && turns.length < CONFIG.MAX_RETURN_COUNT) {
      const nextSheetName = String(year + 1);
      const nextSheet = ss.getSheetByName(nextSheetName);
      if (nextSheet) {
        const nextRows = nextSheet.getDataRange().getValues();
        const more = collectServingTurns_(nextRows, cutoffIso, tz, CONFIG.MAX_RETURN_COUNT - turns.length);
        turns.push(...more);
      }
    }

    const payload = { servingTurns: turns };
    return json_(payload);
  } catch (err) {
    console.error("doGet error:", err && err.stack ? err.stack : err);
    return json_({ error: "internal_error", message: String(err && err.message ? err.message : err) });
  }
}

/**
 * Collect next N serving turns from rows.
 * Expected columns (0-index):
 * 0: Sunday date
 * 4: prayer
 * 5: joycorner
 * 6: food
 * 7: Tuesday pray meeting date
 * 8: babysitter
 */
function collectServingTurns_(rows, cutoffIso, tz, limit) {
  const result = [];

  if (!rows || rows.length === 0 || limit <= 0) return result;

  for (let i = 0; i < rows.length; i++) {
    const r = rows[i];

    const sundayDate = parseSheetDate_(r[0]);
    if (!sundayDate) continue;

    const sundayIso = isoDate_(sundayDate, tz);

    if (sundayIso < cutoffIso) continue;

    const tuesdayDate = parseSheetDate_(r[7]);
    const tuesdayIso = tuesdayDate ? isoDate_(tuesdayDate, tz) : "";

    result.push({
      date: sundayIso,
      prayer: safeString_(r[4]),
      joycorner: safeString_(r[5]),
      food: safeString_(r[6]),
      tuesday_pray_meeting: tuesdayIso,
      babysitter: safeString_(r[8]),
    });

    if (result.length >= limit) break;
  }

  return result;
}

/**
 * Parses Apps Script sheet values into a Date safely.
 * - If already a Date, return it.
 * - If string/number, try to parse.
 * - Otherwise return null.
 */
function parseSheetDate_(v) {
  if (!v) return null;

  if (Object.prototype.toString.call(v) === "[object Date]" && !isNaN(v.getTime())) {
    return v;
  }

  // Some sheets may store date as string like "2026-02-07"
  if (typeof v === "string") {
    const d = new Date(v);
    return isNaN(d.getTime()) ? null : d;
  }

  // Sometimes numeric serials occur (rare with getValues(), but safe)
  if (typeof v === "number") {
    // Google Sheets serial date: days since 1899-12-30
    const epoch = new Date(Date.UTC(1899, 11, 30));
    const d = new Date(epoch.getTime() + v * 24 * 60 * 60 * 1000);
    return isNaN(d.getTime()) ? null : d;
  }

  return null;
}

function isoDate_(dateObj, tz) {
  return Utilities.formatDate(dateObj, tz, "yyyy-MM-dd");
}

function safeString_(v) {
  if (v === null || v === undefined) return "";
  return String(v).trim();
}

function json_(obj) {
  return ContentService
    .createTextOutput(JSON.stringify(obj))
    .setMimeType(ContentService.MimeType.JSON);
}

// Debug helper (call from editor)
function fakeGet() {
  const eventObject = { parameter: {} };
  return doGet(eventObject);
}
