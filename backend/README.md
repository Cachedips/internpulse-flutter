# InternPulse — Backend REST API & AI Engine

<p align="left">
  <img src="https://img.shields.io/badge/PHP-%5E8.1-777BB4?logo=php&logoColor=white" alt="PHP" />
  <img src="https://img.shields.io/badge/Laravel-10.x-FF2D20?logo=laravel&logoColor=white" alt="Laravel 10" />
  <img src="https://img.shields.io/badge/Auth-Laravel_Sanctum-orange" alt="Sanctum" />
  <img src="https://img.shields.io/badge/Database-MariaDB_%2F_MySQL-003545?logo=mariadb&logoColor=white" alt="MariaDB" />
  <img src="https://img.shields.io/badge/AI-Google_Gemini_%2B_Local_Fallback-4285F4?logo=google&logoColor=white" alt="Gemini AI" />
</p>

The **InternPulse Backend** is a Laravel 10 RESTful API powering the InternPulse Flutter client. It provides Sanctum token authentication, curated internship feeds, Kanban application tracking, market & skill-scarcity analytics, local PDF text extraction, and Generative AI career tools backed by deterministic local fallbacks.

---

## Architecture & Two-Stage AI Pipeline

```mermaid
flowchart TD
    Client[Flutter Client] -->|Bearer Token + JSON / PDF| API[Laravel 10 REST API]
    API --> DB[(MariaDB / MySQL)]
    API --> Cache[(Local Cache)]
    API -->|POST /profile/extract-cv| PDF[Smalot PdfParser\nUTF-8 Sanitizer]
    PDF -->|Clean Text <= 12k chars| Gemini[Google Gemini API\nconnectTimeout: 5s, timeout: 12s]
    Gemini -->|Success| Resp[HTTP 200 JSON Response]
    Gemini -->|Timeout / 429 / 503 / SSL Error| Fallback[Local Regex & Stats Fallback]
    Fallback --> Resp
```

### Engineering Highlights
1. **Two-Stage PDF CV Extraction (`GeminiService`):**
   - Uploaded `.pdf` files are parsed locally via `\Smalot\PdfParser\Parser` (`extractCleanTextFromPdf()`), rejecting raw PDF binaries (`isRawPdfBinary()`) and normalizing UTF-8 text (`cleanExtractedText()`).
   - Sending clean extracted text instead of Base64 PDF binaries cuts payload size dramatically and avoids token exhaustion.
2. **Strict External Timeouts + Instant Local Fallbacks:**
   - All Gemini API requests use `Http::withoutVerifying()`, `connectTimeout(5)`, and a strict `timeout(12)` ceiling (`<= 12s`), with fail-fast exception handling.
   - If Gemini is unreachable, throttled (`HTTP 429`), or experiences high load (`HTTP 503`), endpoints automatically fall back without returning `5xx` errors:
     - `POST /api/profile/extract-cv` → `fallbackExtractCvFromCleanText()` (section parser + 10-category word-boundary regex skill dictionary + major detection + role mapping).
     - `POST /api/jobs/skill-gap` → `fallbackSkillGap()` (regex skill matching & readiness percentage).
     - `GET /api/trackers/insights` → `fallbackInsights()` (data-driven career strategy & recommendations from user application statistics, always returning `HTTP 200`).
3. **Zero Blocking External Calls on Core Screens:**
   - `GET /api/jobs`, `GET /api/analytics/market-trends`, `GET /api/analytics/skill-scarcity`, and `GET /api/analytics/recommendations` read strictly from the local MariaDB database (`custom_jobs`, `users`) and warm local cache (`remotive_internships`), ensuring sub-second responses during normal operation and demos.

---

## Database Schema (8 Tables)

| Table | Category | Purpose | Key Columns / Relations |
| :--- | :--- | :--- | :--- |
| `users` | Core | Student accounts, major & extracted skills | `id` (PK), `email` (unique), `major`, `user_skills` (JSON) |
| `custom_jobs` | Core | Curated local & remote internship listings | `id` (PK), `stipend_type`, `major_category`, `is_active` |
| `internships` | Core | Aggregated internship records & skills | `id` (PK), `source_url` (unique), `extracted_skills` (JSON) |
| `application_trackers` | Core | Kanban tracker, AI scores & interview logs | `id` (PK), `user_id` (FK → `users.id` cascade), index `(user_id, status)` |
| `personal_access_tokens` | Auth | Laravel Sanctum API Bearer tokens | `id` (PK), `tokenable` (morphs), `token` (unique) |
| `password_reset_tokens` | Auth | Password recovery tokens | `email` (PK), `token`, `created_at` |
| `migrations` | System | Laravel schema migration history | `id` (PK), `migration`, `batch` |
| `failed_jobs` | System | Failed queued job logs | `id` (PK), `uuid` (unique), `queue`, `exception` |

---

## REST API Reference

Base URL: `http://127.0.0.1:8000/api`

### Public Endpoints
| Method | Endpoint | Controller | Description |
| :--- | :--- | :--- | :--- |
| `POST` | `/register` | `AuthController@register` | Register student account & issue Sanctum token |
| `POST` | `/login` | `AuthController@login` | Authenticate credentials & issue Sanctum token |

### Protected Endpoints (`Authorization: Bearer <token>`)
| Method | Endpoint | Controller | Description |
| :--- | :--- | :--- | :--- |
| `POST` | `/logout` | `AuthController@logout` | Revoke current access token |
| `GET` | `/me` | `AuthController@me` | Fetch authenticated user profile & skills |
| `PUT` | `/profile` | `AuthController@updateProfile` | Update name, major, or skill list |
| `POST` | `/profile/extract-cv` | `AnalyticsController@extractCv` | Parse PDF/TXT/text CV via Gemini + regex fallback |
| `GET` | `/jobs` | `JobController@index` | Query internships (`location`, `major`, `search`) |
| `POST` | `/jobs/skill-gap` | `AnalyticsController@skillGap` | Compare user skills vs. job requirements |
| `GET` | `/analytics/market-trends` | `AnalyticsController@marketTrends` | Stipend, location, top 8 skills & recommendations |
| `GET` | `/analytics/skill-scarcity` | `AnalyticsController@skillScarcity` | Demand vs. supply scarcity index across skills |
| `GET` | `/analytics/recommendations` | `AnalyticsController@recommendations` | Personalized internship matches with reasoning |
| `GET` | `/trackers` | `TrackerController@index` | List user's Kanban application trackers |
| `POST` | `/trackers` | `TrackerController@store` | Save or apply to an internship (deduplicated) |
| `PUT` | `/trackers/{id}` | `TrackerController@update` | Update tracker details & personal notes |
| `PATCH` | `/trackers/{id}/status` | `TrackerController@updateStatus` | Move card (`saved`, `applied`, `interview`, `accepted`, `rejected`) |
| `DELETE` | `/trackers/{id}` | `TrackerController@destroy` | Remove a tracker item |
| `POST` | `/jobs/analyze` | `AiController@analyzeJob` | Detailed AI job match score & learning steps |
| `GET` | `/trackers/insights` | `AiController@insights` | Career strategy & conversion rate insights (+ fallback) |
| `POST` | `/trackers/{id}/followup` | `AiController@followup` | Generate Email or LinkedIn follow-up draft |
| `POST` | `/trackers/{id}/interview/question` | `AiController@interviewQuestion` | Generate next behavioral/technical interview question |
| `POST` | `/trackers/{id}/interview/answer` | `AiController@interviewAnswer` | Evaluate candidate answer (score 0–100 + feedback) |

---

## Directory Structure

```text
backend/
├── app/
│   ├── Http/Controllers/Api/
│   │   ├── AuthController.php
│   │   ├── JobController.php
│   │   ├── TrackerController.php
│   │   ├── AnalyticsController.php
│   │   └── AiController.php
│   ├── Models/
│   │   ├── User.php
│   │   ├── CustomJob.php
│   │   └── ApplicationTracker.php
│   └── Services/
│       ├── GeminiService.php
│       ├── GeminiException.php
│       └── RemotiveService.php
├── database/
│   ├── migrations/
│   └── seeders/CustomJobSeeder.php
├── routes/api.php
├── composer.json
└── start-backend.bat
```

---

## Setup & Running Locally

### Prerequisites
- PHP `>= 8.1` (tested on PHP 8.2)
- Composer
- MariaDB / MySQL (default local config: `127.0.0.1:3307`, database `internpulse`)

### Manual Setup
```bash
# 1. Install PHP dependencies
composer install

# 2. Configure environment
cp .env.example .env
php artisan key:generate
```

Update `.env` with your local database and Gemini API credentials:
```env
APP_URL=http://127.0.0.1:8000

DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3307
DB_DATABASE=internpulse
DB_USERNAME=root
DB_PASSWORD=

GEMINI_API_KEY=your_gemini_api_key_here
GEMINI_MODEL=gemini-3.8-flash
```

```bash
# 3. Run database migrations & seed realistic internship data
php artisan migrate
php artisan db:seed --class=CustomJobSeeder

# 4. Start the development server
php artisan serve --host=127.0.0.1 --port=8000
```

### Windows Quick Start (`WinNMP`)
On Windows with WinNMP installed, run `start-backend.bat`. The script automatically starts MariaDB on port `3307` if inactive, terminates any stale process holding port `8000`, runs `CustomJobSeeder`, and launches Laravel on `http://127.0.0.1:8000`.
