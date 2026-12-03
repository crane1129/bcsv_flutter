/********************************************************************************************************
  목적: 이 function은 주일설교 본문 Spreadsheet에서 해당 년/월/주일에 해당하는 본문이 있을때 Fetch 한 후,
  모바일 앱의 본문말씀 screen에 Display합니다.
  최종수정일: 8/2/2025
  수정자: 김학수

  Filter by title keyword only
    ?year=2025&keyword=창세기

    Filter by keyword + exact month
    ?year=2025&month=3&keyword=창세기

    Filter by keyword + month range
    ?year=2025&start=2&end=4&keyword=kingdom
*********************************************************************************************************/

function doGet(e) {
  const year = getTargetYear(e);
  const sheet = getSheetByYear(year);
  if (!sheet) return createErrorResponse(`Sheet for year ${year} not found.`);

  const folder = getBibleFolder(year);
  if (!folder) return createErrorResponse(`Folder "Bible_${year}" not found.`);

  const files = folder.getFiles();
  const fileList = extractFileMetadata(files);

  const monthFilter = getMonthFilters(e);
  const keywordFilter = getKeywordFilter(e);

  return createStructuredJsonResponse(sheet, fileList, monthFilter, keywordFilter);
}

// --- HELPERS ---

function getTargetYear(e) {
  return e.parameter['year'] ? Number(e.parameter['year']) : new Date().getFullYear();
}

function getSheetByYear(year) {
  const SPREADSHEET_URL = "https://docs.google.com/spreadsheets/d/1K6ovRg0AaKTOPh_z2Egla9bIzbJt6hGgyr0A96aQ5HE/edit#gid=0";
  const ss = SpreadsheetApp.openByUrl(SPREADSHEET_URL);
  return ss.getSheetByName(year.toString());
}

function getBibleFolder(year) {
  const folderName = `Bible_${year}`;
  const folderIterator = DriveApp.getFoldersByName(folderName);
  return folderIterator.hasNext() ? folderIterator.next() : null;
}

function extractFileMetadata(files) {
  const baseUrl = "https://docs.google.com/uc?export=download&confirm=no_antivirus&id=";
  const fileList = [];

  while (files.hasNext()) {
    const file = files.next();
    fileList.push({
      file_name: file.getName(),
      file_id: file.getId(),
      file_url: baseUrl + file.getId()
    });
  }

  return fileList;
}

function getMonthFilters(e) {
  const month = e.parameter['month'] ? parseInt(e.parameter['month'], 10) : null;
  const start = e.parameter['start'] ? parseInt(e.parameter['start'], 10) : null;
  const end = e.parameter['end'] ? parseInt(e.parameter['end'], 10) : null;

  if (month && month >= 1 && month <= 12) {
    return { startMonth: month, endMonth: month };
  } else if (start && end && start >= 1 && end <= 12 && start <= end) {
    return { startMonth: start, endMonth: end };
  }
  return null;
}

function getKeywordFilter(e) {
  return e.parameter['keyword'] ? decodeURIComponent(e.parameter['keyword']).toString().toLowerCase().trim() : null;
}

function createStructuredJsonResponse(sheet, fileList, monthFilter, keywordFilter) {
  const data = sheet.getRange(2, 1, sheet.getLastRow() - 1, sheet.getLastColumn()).getValues();

  const result = [];
  let current = null;

  for (let i = 0; i < data.length; i++) {
    const [rawDate, title, textClass, chapter, text] = data[i];
    const cleanTextClass = (textClass || "").toString().trim();

    if (cleanTextClass === "MainText" || cleanTextClass === "주본문") {
      let dateObj;
      try {
        dateObj = (rawDate instanceof Date) ? rawDate : new Date(rawDate);
        if (isNaN(dateObj.getTime())) continue;
      } catch (e) {
        continue;
      }

      const month = dateObj.getMonth() + 1;
      const dateStr = Utilities.formatDate(dateObj, Session.getScriptTimeZone(), "yyyy-MM-dd");

      if (monthFilter) {
        const { startMonth, endMonth } = monthFilter;
        if (month < startMonth || month > endMonth) continue;
      }

      if (keywordFilter && (!title || !title.toLowerCase().includes(keywordFilter))) continue;

      const file = fileList.find(f => f.file_name === `${dateStr}.pdf`);
      const file_url = file ? file.file_url : "";

      if (current) result.push(current);

      current = {
        Date: dateStr,
        Title: title,
        Bible_chapter: chapter,
        Bible_text: text,
        File_url: file_url,
        References: [],
        ReviewQuestion: null
      };
    }

    else if ((cleanTextClass === "ReferenceText" || cleanTextClass === "참고 본문") && current) {
      current.References.push({
        Bible_chapter: chapter,
        Bible_text: text,
        Text_Class: cleanTextClass
      });
    }

    else if (cleanTextClass === "ReviewQuestion" && current && !current.ReviewQuestion) {
      current.ReviewQuestion = {
        Bible_chapter: chapter,
        Bible_text: text,
        Text_Class: cleanTextClass
      };
    }
  }

  if (current) result.push(current);

  return ContentService.createTextOutput(JSON.stringify({ bibleText: result }))
    .setMimeType(ContentService.MimeType.JSON);
}

function createErrorResponse(message) {
  return ContentService.createTextOutput(JSON.stringify({ error: message }))
    .setMimeType(ContentService.MimeType.JSON);
}

function fakeGet() {
  const eventObject = {
    parameter: {
      year: "2025",
      month: "3"
    }
  };
  return doGet(eventObject);
}
