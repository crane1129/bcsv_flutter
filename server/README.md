# Server Scripts

Google Apps Script files that power the BCSV app's backend APIs.
These scripts run in Google Apps Script and are deployed as web apps.

## Google Apps Scripts

| File | Endpoint Key | Description |
|------|-------------|-------------|
| `serving_turn_gas.js` | `SERVING_TURN` | Serving turn schedule from Google Sheets |
| `announcement_gas.js` | `ANNOUNCEMENT` | Weekly announcement from Google Sheets + Drive |
| `bible_review_gas.js` | `BIBLE_REVIEW` | Sermon review from Google Docs |
| `sunday_bible_text_gas.js` | (hardcoded) | Sunday sermon Bible text |
| `bulletin_pdf_generator_gas.js` | (scheduler) | 주일 광고지 PDF 자동 생성 (시간 트리거) |
| `sermon_text_pdf_generator_gas.js` | (scheduler) | 주일 설교 본문 PDF 자동 생성 + 이메일 발송 (시간 트리거) |

## External APIs (not managed here)

| Endpoint Key | Description |
|-------------|-------------|
| `APP_VERSION` | Deprecated — replaced by `upgrader` package (store check) |
| `DAILY_BIBLE1`, `DAILY_BIBLE2` | External Korean Bible API (header + verses) |
| `FEEDBACK` | Google Form URL |
| `YOUTUBE_LIVE`, `SERMON_YOUTUBE`, `REIMBURSEMENT` | Static URLs |

## Deployment

1. Open the Google Apps Script editor for the target project
2. Replace the script content with the corresponding `*_gas.js` file
3. Deploy as a new version (Manage Deployments > New Deployment)
4. Update the endpoint URL if the deployment ID changes

## Cloudflare Workers

Cloudflare Worker endpoints (`/api/endpoints`, `/api/activeMessages`, `/api/keyVerse`, `/api/unconfirmedOpinions`) are managed separately via the Cloudflare dashboard.
