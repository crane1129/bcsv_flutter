/********************************************************************************************************
  목적: 이 스크립트는 주일 광고지(Bulletin) PDF를 자동 생성합니다.
  Google Apps Script의 시간 기반 트리거(Scheduler)에 의해 매주 자동 실행됩니다.

  동작 순서:
    1. 봉사 순서 Spreadsheet에서 해당 주일 데이터를 읽어옵니다.
    2. Google Docs 템플릿의 플레이스홀더(%date%, %prayer% 등)를 실제 데이터로 치환합니다.
    3. 이번 주 + 다음 2주의 봉사 순서를 함께 포함합니다.
    4. 헤더 이미지, 로고, QR 코드(iOS/Android) 이미지를 삽입합니다.
    5. 완성된 문서를 Letter 사이즈 PDF로 변환하여 Google Drive 폴더에 저장합니다.
    6. 모바일 앱의 주일광고 화면에서 이 PDF를 다운로드하여 표시합니다.

  관련 리소스:
    - 데이터 소스 Spreadsheet: 1BbV0jfdcHInKpPSACvbCSnrY8f9_NaKIhDegV4I905Y
    - 문서 템플릿: 1SvXjrgEsffrpENAVuG85aWTolfhcLaKf3BOW5VfPez8
    - PDF 저장 폴더: 0B7Hz7CyE1r1TbnBWcEV2LTFUVFU

  주의사항:
    - 현재 날짜 비교가 하드코딩('2020-03-01')되어 있으므로, 실제 사용 시
      해당 값을 동적 비교(예: today == sunday)로 변경해야 합니다.
    - 스케줄러 설정: Google Apps Script 에디터 > 트리거 > 시간 기반 트리거 추가

  수정자: 김학수
*********************************************************************************************************/

function AutofillDocFromTemplate(){
  var timeZone = Session.getScriptTimeZone();

  // INSERT the destination folder ID. Once again, this can be found in the URL once you have the folder openned in your browser
  var FOLDER = "0B7Hz7CyE1r1TbnBWcEV2LTFUVFU"
  var FOLDER_NAME = "HMA"; // Enter the name of the folder where you want to save your new documents. for example, this could be "Output Folder".

  // this is the template file id. You can find this in the URL of the google document template.
  var TEMPLATE_DOC = "1SvXjrgEsffrpENAVuG85aWTolfhcLaKf3BOW5VfPez8"

  var now = new Date();
  var year = now.getFullYear();
  var today = Utilities.formatDate(new Date(), timeZone, "yyyy-MM-dd");
//  var next_sunday1 = getSundayDate(7, timeZone);
//  var next_sunday2 = getSundayDate(14, timeZone);

  var ss = SpreadsheetApp.openByUrl("https://docs.google.com/spreadsheets/d/1BbV0jfdcHInKpPSACvbCSnrY8f9_NaKIhDegV4I905Y/edit#gid=1589220708");
  var sheet = ss.getSheetByName(year);
  var rows = sheet.getRange(4, 1, sheet.getLastRow()-1, sheet.getLastColumn()).getValues();

  var dataRow;
  var jsnObj = {};

  for (var i = 0, l = rows.length; i<l; i++){
    var temp = new Date(rows[i][0]);
    var sunday = Utilities.formatDate(new Date(temp), timeZone, "yyyy-MM-dd");

    if (sunday == '2020-03-01'){
      //Delete a file if same name exists
      deleteFile(sunday + ".pdf", FOLDER);

      Logger.log("Found")
      var newDoc = DocumentApp.create(sunday);
      var file = DriveApp.getFileById(newDoc.getId());
      var folder = DriveApp.getFolderById(FOLDER);
      folder.addFile(file)

      var docid = DriveApp.getFileById(TEMPLATE_DOC).makeCopy().getId();
      var doc = DocumentApp.openById(docid);
      var body = doc.getActiveSection();

      // Get today's row
      dataRow = rows[i];
      jsnObj = appendJson(dataRow, jsnObj);

//      for(var k in jsnObj){
//        Logger.log(jsnObj[k]);
//      }

      body.replaceText("%date%", jsnObj['date']);
      body.replaceText("%announcement%", jsnObj['announcement']);
      body.replaceText("%preacher%", jsnObj['preacher']);
      body.replaceText("%prayer%", jsnObj['prayer']);
      body.replaceText("%offering%", jsnObj['offering']);
      body.replaceText("%prayermeeting1%", jsnObj['prayermeeting']);
      body.replaceText("%babysitting1%", jsnObj['babysitting']);

      // Get next Sunday turn
      if (i+1 < l){
        dataRow = rows[i+1];
        jsnObj = appendJson(dataRow, jsnObj);

        body.replaceText("%next_sunday1%", jsnObj['date'].substring(5));
        body.replaceText("%prayer1%", jsnObj['prayer']);
        body.replaceText("%joycorner1%", jsnObj['joycorner']);
        body.replaceText("%food1%", jsnObj['food']);
        body.replaceText("%prayermeeting2%", jsnObj['prayermeeting']);
        body.replaceText("%babysitting2%", jsnObj['babysitting']);
      }else{
        body.replaceText("%next_sunday1%", '');
        body.replaceText("%prayer1%", "");
        body.replaceText("%joycorner1%", '');
        body.replaceText("%food1%", '');
        body.replaceText("%prayermeeting2%", '');
        body.replaceText("%babysitting2%", '');
      }

      // Get The week after next Sunday turn
      if (i+2 < l){
        dataRow = rows[i+2];
        jsnObj = appendJson(dataRow, jsnObj);

        body.replaceText("%next_sunday2%", jsnObj['date'].substring(5));
        body.replaceText("%prayer2%", jsnObj['prayer']);
        body.replaceText("%joycorner2%", jsnObj['joycorner']);
        body.replaceText("%food2%", jsnObj['food']);
      }else{
        body.replaceText("%next_sunday2%", "");
        body.replaceText("%prayer2%", '');
        body.replaceText("%joycorner2%", '');
        body.replaceText("%food2%", '');
      }

      paper_size(newDoc, "letter_size", false);
      //insertImage(newDoc)
      appendToDoc(doc, newDoc);

      doc.saveAndClose()
      newDoc.saveAndClose()

      convertToPDF(newDoc.getId(), FOLDER);

      //
      //
      //    var message = "Attached is an auto generated template. O YEA!"; // Customize message
      //    var emailTo = "crane1129@gmail.com" // replace with your email
      //    var subject = "auto generated weekly report"; // customize subject
      //    var pdf = DriveApp.getFileById(newDoc.getId()).getAs('application/pdf').getBytes();
      //    var attach = {fileName:'Autogenerated template.pdf',content:pdf, mimeType:'application/pdf'}; // customize file name: "Autogenerated template"
      //    MailApp.sendEmail(emailTo, subject, message, {attachments:[attach]});

      DriveApp.getFileById(docid).setTrashed(true);
    }else{
     Logger.log("Today is not Sunday!. There's no record found.");
    }
  }
}

function appendJson(dataRow, jsnObject){

  if (dataRow != null){
    var temp = new Date(dataRow[0]);
    sunday = Utilities.formatDate(temp, "GMT", "yyyy-MM-dd");

    temp = new Date(dataRow[7]);
    tuesday = Utilities.formatDate(temp, "GMT", "yyyy-MM-dd");

    jsnObject = {'date': sunday,
                 'announcement': dataRow[1],
                 'preacher': dataRow[2],
                 'prayer': dataRow[4],
                 'joycorner': dataRow[5],
                 'food': dataRow[6],
                 'prayermeeting': tuesday.substring(5),
                 'babysitting': dataRow[8],
                 'offering': dataRow[9]}
  }

  return jsnObject;
}

function getSundayDate(day_offset, timeZone){
  var temp_day = new Date(Date.now() + day_offset * 24 * 60 * 60 * 1000);
  var offset_day = Utilities.formatDate(new Date(temp_day), timeZone, "yyyy-MM-dd");
  return offset_day;
}

function appendToDoc(src, dst) {
  for (var i = 0; i < src.getNumChildren(); i++) {
    //Logger.log(src.getChild(i).getType())
    appendElementToDoc(dst, src.getChild(i));
  }

  var tables = dst.getTables();
  for (var k in tables)
  {
    var table = tables[k];
    var tablerows=table.getNumRows();
    for ( var row = 0; row < tablerows; ++row ) {
      var tablerow = table.getRow(row);
      for ( var cell=0; cell < tablerow.getNumCells(); ++cell) {
        var celltext = tablerow.getChild(cell).getText();

        if(celltext == "%HEADER_IMAGE%") {
          var fileId = '1aNleQZpvXDh_kEBtyIiOaOxtjPytMDFP';
          var img = DriveApp.getFileById(fileId).getBlob();
          tablerow.getChild(cell).clear();
          table.getCell(row, cell).appendImage(img).setWidth(490).setHeight(130);
        }

        if(celltext == "%LOGO_IMAGE%") {
          var fileId = '1X_HrXcfUdYottTm30FvrU7RW8--NEw5I';
          var img = DriveApp.getFileById(fileId).getBlob();
          tablerow.getChild(cell).clear();
          table.getCell(row, cell).insertImage(0, img).setWidth(110).setHeight(35);
        }

        if(celltext == "%ios%") {
          var fileId = '1szWbFJr_Xku_nbiwSGpHvJw9d-larHj9';
          var img = DriveApp.getFileById(fileId).getBlob();
          tablerow.getChild(cell).clear();
          table.getCell(row, cell).insertImage(0, img).setWidth(65).setHeight(65);
        }

        if(celltext == "%android%") {
          var fileId = '1RORJuVSDbsATKEye5Y74O2AG8Ju-kHLW';
          var img = DriveApp.getFileById(fileId).getBlob();
          tablerow.getChild(cell).clear();
          table.getCell(row, cell).insertImage(0, img).setWidth(65).setHeight(65);
        }
      }
    }
  }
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

function insertImage(doc) {
  // Retrieve an image from the web.
  var resp = UrlFetchApp.fetch("http://www.google.com/intl/en_com/images/srpr/logo2w.png");

  // Append the image to the first paragraph.
  doc.getChild(0).asParagraph().appendInlineImage(resp.getBlob());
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

  doc.getBody().setMarginTop(5);
  doc.getBody().setMarginBottom(5);
  doc.getBody().setMarginLeft(15);
  doc.getBody().setMarginRight(15);

  if(portrait===true){
    doc.getBody().setPageWidth(paper[paperSize][0]).setPageHeight(paper[paperSize][1]);
  }else if(portrait === false){
    doc.getBody().setPageHeight(paper[paperSize][0]).setPageWidth(paper[paperSize][1]);
  }else{
    Logger.log("No boolean selected");
    return;
  };
};

function deleteFile(fileName, folder_id) {
  var  myFolder, allFiles, file;
  myFolder = DriveApp.getFolderById(folder_id);

  allFiles = myFolder.getFilesByName(fileName);

  while (allFiles.hasNext()) {
    allFiles.next().setTrashed(true);
  }
}

function convertToPDF(docID, folderID) {

  // ID of current Google doc
  //var docID = '123456789';

  // ID of new folder location
  //var folderID = '987654321';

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
