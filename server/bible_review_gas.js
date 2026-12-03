/********************************************************************************************************
  목적: 이 function은 주일 설교 리뷰를 Spreadsheet에서 Fetch 한 후,
  모바일 앱의 설교 리뷰 screen에 Display합니다.
  최종수정일: (unknown)
  수정자: 김학수
  Note:
    - Spreadsheet: 1zVZeSmGxw2gI459cFbQBeJ9RY86QKfGhLTTWTk_Wn-w
*********************************************************************************************************/

function doGet(e) {
  var ss = SpreadsheetApp.openByUrl("https://docs.google.com/spreadsheets/d/1zVZeSmGxw2gI459cFbQBeJ9RY86QKfGhLTTWTk_Wn-w/edit#gid=0");
  var now = new Date();
  var year = now.getYear();
  var sheet = ss.getSheetByName(year);
  return getList(sheet);
}

function getList(sheet){
  var jo = {};
  var dataArray = [];
  var rows = sheet.getRange(2, 1, sheet.getLastRow()-1, sheet.getLastColumn()).getValues();

  for (var i = 0, l = rows.length; i<l; i++){
    var dataRow = rows[i];
    var record= {};
    var temp = new Date(dataRow[0]);
    var sunday = Utilities.formatDate(new Date(temp), "GMT", "yyyy-MM-dd");

    record["date"] = sunday;
    record["title"] = dataRow[1];
    record["chapter"] = dataRow[2];
    record["review"] = dataRow[3];
    record["application"] = dataRow[4];
    record["in_depth"] = dataRow[5];
    dataArray.push(record);
  }

  jo.sundayReview = dataArray;
  var result = JSON.stringify(jo)
  return ContentService.createTextOutput(result).setMimeType(ContentService.MimeType.JSON);
}
