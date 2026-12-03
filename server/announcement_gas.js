/********************************************************************************************************
  목적: 이 function은 주일 광고내용을 Spreadsheet에서 Fetch 한 후, 모바일 앱의 주일광고 screen에 Display합니다.
  최종수정일: 9/23/2024
  수정자: 김학수
*********************************************************************************************************/

function doGet(e) {

  // Logger.log(JSON.stringify(e));
  // Logger.log(e.parameter['year']);

  let year;

  if(!e.parameter['year'])
  {
    const d = new Date();
    year = d.getFullYear();
  }
  else
  {
      year = Number(e.parameter['year']);
  }

  var ss = SpreadsheetApp.openByUrl("https://docs.google.com/spreadsheets/d/1BbV0jfdcHInKpPSACvbCSnrY8f9_NaKIhDegV4I905Y/edit?usp=sharing");
  var sheet = ss.getSheetByName(year);
  var target_folder = year;
  var folders = DriveApp.getFolders();

  while (folders.hasNext()) {
    var folder = folders.next();

    if (folder == target_folder){
      //Logger.log(folder.getName());
      var files = folder.getFiles()
    }
  }

  return getList(sheet, getFiles(files));
}
function getFiles(files){
  var root_download_url = "https://docs.google.com/uc?export=download&confirm=no_antivirus&id="
  var jsonObject = {};
  var dataArray = [];

  while (files.hasNext()) {
    var file = files.next();
    // Logger.log(file.getName());
    var record = {};

    record["file_name"] = file.getName();
    record["file_id"] = file.getId();
    record["file_url"] = root_download_url + file.getId();
    dataArray.push(record);
  }

  return dataArray;
}

function getList(sheet, fileList){
  var jo = {};
  var dataArray = [];
  var rows = sheet.getRange(4, 1, sheet.getLastRow()-1, sheet.getLastColumn()).getValues();
  var today = Utilities.formatDate(new Date(), "GMT", "yyyy-MM-dd");

  // Convert formatted strings back to Date objects for comparison
  var todayDate = new Date(today);

  for (var i = 0, l = rows.length; i<l; i++){
    var dataRow = rows[i];
    var record= {};
    var sunday = Utilities.formatDate(new Date(dataRow[0]), "GMT", "yyyy-MM-dd");

    // Convert formatted strings back to Date objects for comparison
    var sundayDate = new Date(sunday);

    var tuesday;
    var file_url = "";

    for (index = 0; index < fileList.length; index++) {
      //console.log(fileList[index]["file_url"]);
      if (String(fileList[index]["file_name"]) === sunday + ".pdf"){
        file_url = fileList[index]["file_url"];
        // Logger.log(file_url)
        break;
      }else{
        file_url = "";
        continue;
      }
    }

    // Calculate the difference in time (milliseconds) and convert to days
    var differenceInMillis = sundayDate.getTime() - todayDate.getTime();
    var differenceInDays = differenceInMillis / (1000 * 3600 * 24);

    record["date"] = sunday;
    record["announcement"] = dataRow[1];
    record["preacher"] = dataRow[2];
    record["prayer"] = dataRow[4];
    record["Jorcorner"] = dataRow[5];
    record["food"] = dataRow[6];

    temp = new Date(dataRow[7]);
    tuesday = Utilities.formatDate(temp, "GMT", "yyyy-MM-dd");
    record["tuesday_pray_meeting"] = tuesday;
    record["babysitter"] = dataRow[8];
    record["offering"] = dataRow[9];
    record["File_url"] = file_url;

    Logger.log("SUNDAY:" + sunday);
    Logger.log("DIFF:" + differenceInDays);

    // The following logic limits the size of return payload by date difference
    // Check if sunday is within the next 2 days
    // if (differenceInDays >= -40 && differenceInDays <= 2.0) {
    //   if (sunday != '1970-01-01'){
    //     Logger.log("===>>> ADDED");
    //     dataArray.push(record);
    //   }
    // }

    if (sunday != '1970-01-01' && differenceInDays <= 3) {
        Logger.log("===>>> ADDED");
        dataArray.push(record);
    }
  }

  jo.announcements = dataArray;
  var result = JSON.stringify(jo)
  return ContentService.createTextOutput(result).setMimeType(ContentService.MimeType.JSON);
}

function fakeGet() {
  //Function for debugging purpose.
  var eventObject =
    {
      "parameter": {
        "year": "2026"
      },
      "contextPath": "",
      "contentLength": -1,
      "queryString": "name=Message",
    }
  doGet(eventObject);
}
