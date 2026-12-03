/********************************************************************************************************
  목적: 이 스크립트는 주일 설교 본문 PDF를 자동 생성하고 이메일로 발송합니다.
  Google Apps Script의 시간 기반 트리거(Scheduler)에 의해 매주 주일에 자동 실행됩니다.

  동작 순서:
    1. 주일설교 본문 Spreadsheet에서 오늘 날짜에 해당하는 본문 데이터를 읽어옵니다.
    2. 주본문(MainText)과 참고 본문(ReferenceText)을 분리하여 수집합니다.
    3. Google Docs 템플릿의 플레이스홀더(%date%, %title%, %main%, %reference%)를 치환합니다.
    4. Letter 사이즈(세로) PDF로 변환하여 Google Drive 폴더에 저장합니다.
    5. 생성된 PDF를 이메일 첨부파일로 발송합니다.
    6. 모바일 앱의 설교 본문 화면에서 이 PDF를 다운로드하여 표시합니다.

  연말 관리 작업:
    1. MyDrive > SundayBibleText 폴더에 새해 연도 폴더 생성 (예: Bible_2027)
    2. Spreadsheet에 새해 연도 이름의 탭 생성

  관련 리소스:
    - 데이터 소스 Spreadsheet: 1K6ovRg0AaKTOPh_z2Egla9bIzbJt6hGgyr0A96aQ5HE
    - 문서 템플릿: 1TmA61w0w9suOxZJURWKadVrZbOzG4WBD-mrCBdcDeSI
    - PDF 저장 폴더: MyDrive > SundayBibleText > Bible_{year}
    - 이메일 수신: crane1129@gmail.com

  최종수정일: 1/16/2022
  수정자: 김학수
*********************************************************************************************************/

function doGet(e) {

  var TEMPLATE_DOC = "1TmA61w0w9suOxZJURWKadVrZbOzG4WBD-mrCBdcDeSI"
  var now = new Date();
  var year = now.getFullYear();

  // pdf문서가 저장될 폴더의 이름.
  var FOLDER_NAME = "Bible_" + year;

  // pdf문서가 저장될 폴더의 ID.
  var parentFolderId = DriveApp.getFoldersByName('SundayBibleText').next().getId();
  var FOLDER = DriveApp.getFolderById(parentFolderId).getFoldersByName(FOLDER_NAME).next().getId();

  var timeZone = Session.getScriptTimeZone();
  var ss = SpreadsheetApp.openById("1K6ovRg0AaKTOPh_z2Egla9bIzbJt6hGgyr0A96aQ5HE");

  var sheet = ss.getSheetByName(year);
  var today = Utilities.formatDate(new Date(), timeZone, "yyyy-MM-dd");
  var dataArray = getData(sheet);
  var date;
  var title;
  var main_text;
  var reference_text = '';
  var bible_chapter;
  var arrayLength = dataArray.length;

  if(arrayLength > 0){
    //Delete a file if same name exists
    deleteFile(today + ".pdf", FOLDER);
    var newDoc = DocumentApp.create(today);
    var file = DriveApp.getFileById(newDoc.getId());
    var folder = DriveApp.getFolderById(FOLDER);
    folder.addFile(file);

    var docid = DriveApp.getFileById(TEMPLATE_DOC).makeCopy().getId();
    var doc = DocumentApp.openById(docid);
    var body = doc.getActiveSection();

    for (var i = 0; i < arrayLength; i++)
    {
      if(dataArray[i]["Date"] !== "n/a"){
        //This is main text area
        date = dataArray[i]["Date"];
        main_text = dataArray[i]["Bible_chapter"] + "\n" + dataArray[i]["Bible_text"];
        title = dataArray[i]["Title"];
      }else{
        reference_text += dataArray[i]["Bible_chapter"] + "\n" + dataArray[i]["Bible_text"] + "\n\n";
      }
    }

    body.replaceText("%date%", date);
    body.replaceText("%title%", title);
    body.replaceText("%main%", main_text);
    body.replaceText("%reference%", reference_text);

    paper_size(newDoc, "letter_size", true);
    appendToDoc(doc, newDoc);
    doc.saveAndClose();
    newDoc.saveAndClose();
    convertToPDF(newDoc.getId(), FOLDER);

    DriveApp.getFileById(docid).setTrashed(true);
    Logger.log("Report is generated successfully.");

    var title = "Bridgeway 주일 설교 본문";
    var message = "주일 설교 본문입니다. 예배전 묵상하시기 바랍니다.";

    sendEmail(title, message, today, true, newDoc);
  }
  else{
    var title = "No file created";
    var message = "No contents found for today. Please check google doc";
    sendEmail(title, message, today, false, newDoc);
  }
}

function paper_size(doc, paperSize, portrait) {
  //Dictionary of Paper sizes by width and height in portrait.
  var paper = {
     letter_size:[612.283,790.866],
     tabloid_size:[790.866,1224.57],
     legal_size:[612.283,1009.13],
     statement_size:[396.85,612.283],
     executive_size:[521.575,756.85],
     folio_size:[612.283,935.433],
     a3_size:[841.89,1190.55],
     a4_size:[595.276,841.89],
     a5_size:[419.528,595.276],
     b4_size:[708.661,1000.63],
     b5_size:[498.898,708.661]};

  doc.getBody().setMarginTop(30);
  doc.getBody().setMarginBottom(15);
  doc.getBody().setMarginLeft(30);
  doc.getBody().setMarginRight(15);

  if(portrait===true){
    doc.getBody().setPageWidth(paper[paperSize][0]).setPageHeight(paper[paperSize][1]);
  }else if(portrait === false){
    doc.getBody().setPageHeight(paper[paperSize][0]).setPageWidth(paper[paperSize][1]);
  }else{
    Logger.log("No boolean selected");
    return;
  }
}

function convertToPDF(docID, folderID) {

  // create PDF version of doc *************************************************
  var docFile = DriveApp.getFileById(docID);
  var blobFile = docFile.getAs('application/pdf');
  var pdfVersion = DriveApp.createFile(blobFile);

  // get ID of PDF version
  var pdfVersionID = pdfVersion.getId();

  // get PDF file
  var pdfFile = DriveApp.getFileById(pdfVersionID);

  // get location of where PDF file currently exists (so 'My Drive')
  var parents = pdfFile.getParents();

  /* add PDF file to new folder location (so is ignored from above 'parents'
  and hence will not be removed from this new location) */
  DriveApp.getFolderById(folderID).addFile(pdfVersion);

  /* once PDF file has moved, remove it from any other locations so it
  only exists in the new location */
  while (parents.hasNext()) {
    var parent = parents.next();
    parent.removeFile(pdfFile);
  }

  // delete the original Google doc file
  docFile.setTrashed(true);

  //end of create PDF version of doc ******************************************

}

function deleteFile(fileName, folder_id) {
  var  myFolder, allFiles, file;
  myFolder = DriveApp.getFolderById(folder_id);

  allFiles = myFolder.getFilesByName(fileName);

  while (allFiles.hasNext()) {
    allFiles.next().setTrashed(true);
  }
}

function getData(sheet){

  var timeZone = Session.getScriptTimeZone();
  var dataArray1 = [];
  var rows = sheet.getRange(2, 1, sheet.getLastRow()-1, sheet.getLastColumn()).getValues();
  var today = Utilities.formatDate(new Date(), timeZone, "yyyy-MM-dd");

  for (var i = 0, l = rows.length; i<l; i++){
    var temp = new Date(rows[i][0]);
    var sunday = Utilities.formatDate(new Date(temp), timeZone, "yyyy-MM-dd");

    if (sunday == today){
      // Get today's row
      var dataRow = rows[i];

      var temp = new Date(dataRow[0]);
      var date = Utilities.formatDate(temp, "GMT", "yyyy-MM-dd");
      var record= {};

      record["Date"] = date;
      record["Title"] = dataRow[1];
      record["Bible_chapter"] = dataRow[3];
      record["Bible_text"] = dataRow[4];
      dataArray1.push(record);

      var start;
      if(i < rows.length){
        start = i+1;
      }else{
       break;
      }

      for (var j = start; j<rows.length; j++){
        dataRow = rows[j];
        if (dataRow[0] !== ''){
          break;
        }else{
          var record= {};
          record["Date"] = "n/a";
          record["Title"] = "n/a";
          record["Bible_chapter"] = dataRow[3];
          record["Bible_text"] = dataRow[4];
          dataArray1.push(record);
        }
      }
      break;
    }
  }

  return dataArray1;
}

function appendElementToDoc(doc, object) {
  var type = object.getType();
  var element = object.removeFromParent();
  Logger.log("Element type is "+type);
  if (type == "PARAGRAPH") {
    doc.appendParagraph(element);
  } else if (type == "TABLE") {
    doc.appendTable(element);
  }
}

function appendToDoc(src, dst) {
  for (var i = 0; i < src.getNumChildren(); i++) {
    //Logger.log(src.getChild(i).getType())
    appendElementToDoc(dst, src.getChild(i));
  }
}

function sendEmail(title, message, sunday, is_success, newDoc){
  var header_msg = sunday + " 주일 설교본문\n예배시간: 오후 2:00\n\n"
  var special_msg = message
  var footer_msg = "\n\n-브릿지웨이 침례교회 드림-";
  var emailTo = "crane1129@gmail.com"
  var subject = title; // customize subject

  if (is_success){
    var pdf = DriveApp.getFileById(newDoc.getId()).getAs('application/pdf').getBytes();
    var attached_pdf_file_name = 'SundayBibleText_' + sunday + '.pdf'
    var attach = {fileName:attached_pdf_file_name,content:pdf, mimeType:'application/pdf'}; // customize file name: "Autogenerated template"
    MailApp.sendEmail(emailTo, subject, header_msg+special_msg+footer_msg, {attachments:[attach]});
  }else{
    var message = "Fail to create Sunday Bible Text. Please check the log message.\n";
    var emailTo = "crane1129@gmail.com"
    var subject = "Fail to generate Bridgeway Sunday Bible Text";
    MailApp.sendEmail(emailTo, subject, message);
  }
}
