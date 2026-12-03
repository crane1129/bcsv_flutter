# Cloudflare Migration Plan: Wix → Cloudflare Workers + D1 + R2

## Overview

Replace all 9 Wix Velo HTTP function endpoints with Cloudflare Workers backed by D1 (SQLite) for data and R2 for image storage. The Flutter app changes are minimal — swap base URLs and simplify JSON field mapping.

## Architecture

```
┌─────────────┐      HTTPS       ┌──────────────────────┐
│ Flutter App  │ ───────────────► │  Cloudflare Worker    │
│  (mobile)    │                  │  (API router)         │
└─────────────┘                  └──────┬───────┬────────┘
                                        │       │
                                  ┌─────▼──┐  ┌─▼────┐
                                  │  D1     │  │  R2   │
                                  │ (SQLite)│  │(imgs) │
                                  └────────┘  └──────┘
```

**Free tier limits (more than enough):**
- Workers: 100K requests/day
- D1: 5GB storage, 5M reads/day, 100K writes/day
- R2: 10GB storage, no egress fees

---

## Phase 1: Cloudflare Infrastructure Setup

**Goal:** Set up Cloudflare account, D1 database, R2 bucket, and Worker project.

### 1.1 Create Cloudflare Account & Project
```bash
npm install -g wrangler
wrangler login
mkdir bcsv-api && cd bcsv-api
wrangler init
```

### 1.2 Create D1 Database
```bash
wrangler d1 create bcsv-db
```

### 1.3 Create R2 Bucket (for images)
```bash
wrangler r2 bucket create bcsv-images
```

### 1.4 Configure `wrangler.toml`
```toml
name = "bcsv-api"
main = "src/index.js"
compatibility_date = "2024-01-01"

[[d1_databases]]
binding = "DB"
database_name = "bcsv-db"
database_id = "<your-db-id>"

[[r2_buckets]]
binding = "IMAGES"
bucket_name = "bcsv-images"

[vars]
STAFF_OPINION_PASSWORD_HASH = "<sha256-hash>"
STAFF_MESSAGE_PASSWORD_HASH = "<sha256-hash>"
```

### 1.5 Create D1 Schema
```sql
-- schema.sql

-- Messages (announcements)
CREATE TABLE IF NOT EXISTS messages (
  id TEXT PRIMARY KEY DEFAULT (lower(hex(randomblob(16)))),
  title TEXT NOT NULL,
  message TEXT NOT NULL,           -- HTML content
  category TEXT NOT NULL DEFAULT 'Announcement',
  start_date TEXT NOT NULL,        -- YYYY-MM-DD
  end_date TEXT,                   -- YYYY-MM-DD, nullable
  image_url TEXT DEFAULT '',
  external_link TEXT DEFAULT '',
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

-- Key Verses
CREATE TABLE IF NOT EXISTS key_verses (
  id TEXT PRIMARY KEY DEFAULT (lower(hex(randomblob(16)))),
  year INTEGER NOT NULL,
  title TEXT NOT NULL,
  verse TEXT NOT NULL,
  description TEXT DEFAULT '',
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

-- Opinions/Suggestions
CREATE TABLE IF NOT EXISTS opinions (
  id TEXT PRIMARY KEY DEFAULT (lower(hex(randomblob(16)))),
  category TEXT NOT NULL,
  message TEXT NOT NULL,
  name TEXT,
  email TEXT,
  file_name TEXT DEFAULT '',
  file_key TEXT DEFAULT '',        -- R2 object key
  confirmed INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

-- Bible text (for search)
CREATE TABLE IF NOT EXISTS bible_verses (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  book TEXT NOT NULL,
  chapter INTEGER NOT NULL,
  verse INTEGER NOT NULL,
  text_ko TEXT NOT NULL,
  text_en TEXT
);

-- Full-text search index for Bible keyword search
CREATE VIRTUAL TABLE IF NOT EXISTS bible_fts USING fts5(
  book, text_ko, text_en,
  content='bible_verses',
  content_rowid='id'
);

-- Endpoints config (self-referencing, optional)
CREATE TABLE IF NOT EXISTS endpoints (
  id TEXT PRIMARY KEY,
  endpoint TEXT NOT NULL UNIQUE,
  url TEXT NOT NULL
);
```

Apply:
```bash
wrangler d1 execute bcsv-db --file=schema.sql
```

---

## Phase 2: Cloudflare Worker API Implementation

**Goal:** Implement all 9 endpoints in a single Cloudflare Worker.

### 2.1 Worker Router (`src/index.js`)

```javascript
export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const path = url.pathname;

    // CORS headers
    const corsHeaders = {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type',
    };

    if (request.method === 'OPTIONS') {
      return new Response(null, { headers: corsHeaders });
    }

    try {
      let result;

      switch (path) {
        case '/api/endpoints':
          result = await handleEndpoints(env);
          break;
        case '/api/activeMessages':
          result = await handleActiveMessages(env);
          break;
        case '/api/scheduleMessages':
          result = await handleScheduleMessages(env);
          break;
        case '/api/messageSubmit':
          result = await handleMessageSubmit(request, env);
          break;
        case '/api/messageUpdate':
          result = await handleMessageUpdate(request, env);
          break;
        case '/api/keyVerse':
          result = await handleKeyVerse(url, env);
          break;
        case '/api/bibleSearch':
          result = await handleBibleSearch(url, env);
          break;
        case '/api/opinionSubmit':
          result = await handleOpinionSubmit(request, env);
          break;
        case '/api/unconfirmedOpinions':
          result = await handleUnconfirmedOpinions(env);
          break;
        case '/api/confirmOpinion':
          result = await handleConfirmOpinion(request, env);
          break;
        default:
          return new Response('Not Found', { status: 404 });
      }

      return new Response(JSON.stringify(result), {
        headers: { 'Content-Type': 'application/json', ...corsHeaders },
      });
    } catch (err) {
      return new Response(JSON.stringify({ error: err.message }), {
        status: 500,
        headers: { 'Content-Type': 'application/json', ...corsHeaders },
      });
    }
  },
};
```

### 2.2 Endpoint Implementations (summary)

| Endpoint | Method | D1 Query | Notes |
|---|---|---|---|
| `/api/activeMessages` | GET | `SELECT * FROM messages WHERE start_date <= date('now') AND (end_date IS NULL OR end_date >= date('now')) ORDER BY created_at DESC` | Return `{ items: [...] }` |
| `/api/scheduleMessages` | GET | `SELECT * FROM messages ORDER BY created_at DESC` | Includes future messages for staff |
| `/api/messageSubmit` | POST | `INSERT INTO messages (...)` | Upload image to R2, store R2 URL |
| `/api/messageUpdate` | POST | `UPDATE messages SET ... WHERE id = ?` | Handle image replacement in R2 |
| `/api/keyVerse` | GET | `SELECT * FROM key_verses WHERE year = ?` | Return `{ results: [...] }` |
| `/api/bibleSearch` | GET | Range: `SELECT * FROM bible_verses WHERE book = ? AND chapter BETWEEN ? AND ? ...` / Keyword: `SELECT * FROM bible_fts WHERE bible_fts MATCH ?` | Return `{ result: [...] }` |
| `/api/opinionSubmit` | POST | `INSERT INTO opinions (...)` | Upload attachment to R2 |
| `/api/unconfirmedOpinions` | GET | `SELECT * FROM opinions WHERE confirmed = 0` | Return `{ result: [...], count: N }` |
| `/api/confirmOpinion` | POST | `UPDATE opinions SET confirmed = 1 WHERE id = ?` | — |
| `/api/endpoints` | GET | `SELECT * FROM endpoints` | Return `{ results: [...] }` — or hardcode since you control the API |

### 2.3 Image Upload to R2

When `messageSubmit` or `messageUpdate` includes `fileData` (base64):

```javascript
async function uploadImage(env, fileName, base64Data) {
  const buffer = Uint8Array.from(atob(base64Data), c => c.charCodeAt(0));
  const key = `images/${Date.now()}_${fileName}`;
  await env.IMAGES.put(key, buffer);
  // R2 public URL (after enabling public access on the bucket)
  return `https://pub-<hash>.r2.dev/${key}`;
}
```

### 2.4 Deploy
```bash
wrangler deploy
```

Worker URL: `https://bcsv-api.<your-subdomain>.workers.dev`

---

## Phase 3: Data Migration (Wix → D1)

**Goal:** Export existing data from Wix and import into D1.

### 3.1 Export from Wix
- **Messages**: Call `/_functions/scheduleMessages` → save JSON
- **Key Verses**: Call `/_functions/keyVerse?year=2024` (+ other years) → save JSON
- **Opinions**: Export from Wix Data dashboard (CSV/JSON)
- **Bible data**: Call `/_functions/bibleSearch` with full ranges, or export from original source

### 3.2 Transform & Import to D1

Write a migration script that:
1. Transforms Wix field names (`_id` → `id`, `_createdDate` → `created_at`, etc.)
2. Downloads images from `static.wixstatic.com` and uploads to R2
3. Replaces Wix image URLs with R2 URLs
4. Inserts into D1 tables

```bash
# Insert via wrangler
wrangler d1 execute bcsv-db --command="INSERT INTO messages ..."
# Or use a bulk import script
```

### 3.3 Populate Bible FTS Index
```sql
INSERT INTO bible_fts(rowid, book, text_ko, text_en)
  SELECT id, book, text_ko, text_en FROM bible_verses;
```

---

## Phase 4: Flutter App Changes

**Goal:** Point the app to Cloudflare and simplify the data layer.

### 4.1 Update Base URL

Create a new config constant:

```dart
// lib/core/config/api_config.dart
class ApiConfig {
  static const String baseUrl = 'https://bcsv-api.<subdomain>.workers.dev';
}
```

### 4.2 File-by-File Changes

| # | File | Change |
|---|---|---|
| 1 | `lib/services/api_endpoint.dart:134` | Change `Uri.https('www.bridgeway.online', '/_functions/endpoints')` → `Uri.parse('${ApiConfig.baseUrl}/api/endpoints')` |
| 2 | `lib/data/datasources/remote/message_remote_datasource.dart:10-11` | Change `_wixEndpoint` to `'${ApiConfig.baseUrl}/api/activeMessages'` |
| 3 | `lib/screens/message_management_screen.dart:92` | Change URL to `'${ApiConfig.baseUrl}/api/scheduleMessages'` |
| 4 | `lib/screens/message_management_screen.dart:524` | Change URL to `'${ApiConfig.baseUrl}/api/messageUpdate'` |
| 5 | `lib/screens/message_upload_screen.dart:1060` | Change URL to `'${ApiConfig.baseUrl}/api/messageSubmit'` |
| 6 | `lib/data/datasources/remote/keyverse_remote_datasource.dart:10` | Change `_baseUrl` to `'${ApiConfig.baseUrl}/api/keyVerse'` |
| 7 | `lib/services/keyverse_service.dart:13-14` | Change `_baseUrl` and `_endpoint` to use `ApiConfig.baseUrl` |
| 8 | `lib/screens/bible_search_screen.dart:1394` | Change `Uri.https('www.bridgeway.online', '/_functions/bibleSearch', query)` → `Uri.parse('${ApiConfig.baseUrl}/api/bibleSearch').replace(queryParameters: query)` |
| 9 | `lib/screens/bible_keyword_search_screen.dart:1167` | Same as above |
| 10 | `lib/screens/submit_opinion_screen.dart:848` | Change URL to `'${ApiConfig.baseUrl}/api/opinionSubmit'` |
| 11 | `lib/nav_bar.dart:113` | Change fallback URL to use `ApiConfig.baseUrl` |
| 12 | `lib/presentation/providers/opinion_provider.dart:22` | Change fallback URL to use `ApiConfig.baseUrl` |
| 13 | `lib/screens/unconfirmed_opinion_screen.dart:86` | Change URL to `'${ApiConfig.baseUrl}/api/unconfirmedOpinions'` |
| 14 | `lib/screens/unconfirmed_opinion_screen.dart:878` | Change URL to `'${ApiConfig.baseUrl}/api/confirmOpinion'` |

### 4.3 Simplify `MessageModel` (can do now or later)

If your new API returns clean field names:

| Wix field | Cloudflare field |
|---|---|
| `_id` | `id` |
| `_createdDate` | `created_at` |
| `title` (lowercase) | `title` |
| `titleImage` (wix:image://...) | `image_url` (plain HTTPS) |

Then you can simplify `MessageModel`:
- Remove `_normalizeJson()` — the new API returns already-clean JSON
- Remove `_convertWixImageUrl()` — images are already HTTPS URLs from R2
- Remove `@JsonKey(name: '_id')` remappings — field names match directly

### 4.4 Remove Dead Wix Code

- `lib/utilities/constants.dart:11` — remove `kBaseUrl` (unused)
- `lib/data/models/message_model.dart` — remove `_convertWixImageUrl()`, simplify `_normalizeJson()`
- `lib/screens/message_list.dart:131-132` — remove `wixstatic.com` URL check
- `lib/domain/entities/message.dart` — remove Wix schema comments

### 4.5 Update Tests

- `test/widget_test.dart:316-378` — Update 3 tests to use new field names and HTTP URLs instead of `wix:image://` format

---

## Phase 5: Validation & Cutover

### 5.1 Parallel Running (1-2 weeks)
1. Deploy Cloudflare Worker
2. Add a feature flag or build variant to switch between Wix and Cloudflare
3. Test all features against Cloudflare backend:
   - [ ] Home screen loads messages
   - [ ] Message images display correctly
   - [ ] Bible search (by reference) works
   - [ ] Bible keyword search works
   - [ ] Key verse displays
   - [ ] Opinion submission works
   - [ ] Staff: message management (list, create, update)
   - [ ] Staff: unconfirmed opinion review + confirm
   - [ ] Nav bar badge count shows correctly

### 5.2 Cutover
1. Point `ApiConfig.baseUrl` to Cloudflare (or custom domain)
2. Remove Wix fallback code
3. Release app update

### 5.3 Post-Cutover Cleanup
- Remove all `wix:image://` handling code
- Remove Wix field name mapping in `MessageModel`
- Remove `_normalizeJson()` complexity
- Update `docs/TROUBLESHOOTING_EMPTY_SCREENS.md` curl examples
- Update memory file `reference_staff_password.md` (passwords now in Cloudflare env vars)

---

## Optional: Custom Domain

Instead of `bcsv-api.<subdomain>.workers.dev`, you can use a custom domain:

```bash
# In wrangler.toml
routes = [
  { pattern = "api.bridgeway.online/*", zone_name = "bridgeway.online" }
]
```

This requires the `bridgeway.online` domain to be on Cloudflare DNS (you may need to transfer it from Wix).

---

## Effort Estimate

| Phase | Effort | Description |
|---|---|---|
| Phase 1: Infrastructure | 1-2 hours | Account setup, D1/R2 creation, schema |
| Phase 2: Worker API | 4-6 hours | 9 endpoints + image upload |
| Phase 3: Data Migration | 2-3 hours | Export Wix, transform, import |
| Phase 4: Flutter Changes | 2-3 hours | 14 URL swaps + model simplification |
| Phase 5: Validation | 2-3 hours | Test all features end-to-end |
| **Total** | **~11-17 hours** | |

---

## Risk Mitigation

| Risk | Mitigation |
|---|---|
| Bible data is large | D1 supports 5GB free; Bible text is ~30MB, well within limits |
| Image migration breaks | Keep `_convertWixImageUrl()` as fallback until all images verified on R2 |
| Wix goes down during migration | Export data early; Cloudflare can run in parallel |
| D1 FTS5 keyword search differs from Wix | Test Korean text search thoroughly; D1 FTS5 supports Unicode |
