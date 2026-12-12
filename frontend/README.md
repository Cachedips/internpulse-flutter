# InternPulse — Mobile & Cross-Platform Client

<p align="left">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-%5E3.13.2-0175C2?logo=dart&logoColor=white" alt="Dart SDK" />
  <img src="https://img.shields.io/badge/State_Management-Provider-blueviolet" alt="Provider" />
  <img src="https://img.shields.io/badge/Architecture-REST_API_%2B_Sanctum-success" alt="REST API" />
</p>

**InternPulse** is a cross-platform Flutter application designed to help university students and fresh graduates discover relevant internships, extract skills from their CV using Generative AI, analyze skill gaps against job requirements, track applications in a Kanban workflow, and explore real-time market skill trends.

---

## Key Features

### 1. Internship Discovery Feed (`JobFeedScreen`)
- **Multi-criteria Filtering:** Filter internships by location (`Semua`, `Jakarta`, `Surabaya`, `Remote / Luar Negeri`), academic major (`Informatika/SI`, `DKV`, `Manajemen/Pemasaran`, `Akuntansi/Keuangan`, `Teknik Elektro`, etc.), and keyword search.
- **Stipend Transparency:** Clear visual indicators (`StipendBadge`) distinguishing paid, allowance, and unpaid opportunities.
- **One-Tap AI Match & Save:** Inspect job details (`JobDetailScreen`), run an AI skill-gap check (`AiMatchModal`), or save/apply directly to the Kanban tracker.

### 2. Universal AI CV Analyzer (`_ProfileTab`)
- **PDF & TXT Upload + Plain-Text Input:** Pick `.pdf` or `.txt` files via `file_picker` or paste CV text directly.
- **Structured Career Profile Output:** Displays AI-generated executive summary, detected academic major, extracted skill chips, top 3 strengths, actionable CV improvements, and recommended internship roles.
- **Persistent Local Sync:** Automatically updates `AuthService` user state and caches the latest analysis in `SharedPreferences` so Analytics and Job Match scores stay synchronized.

### 3. Kanban Application Tracker & AI Career Coach (`KanbanTrackerScreen`)
- **5-Stage Pipeline:** Track applications across `Tersimpan` (`saved`), `Dilamar` (`applied`), `Interview` (`interview`), `Diterima` (`accepted`), and `Ditolak` (`rejected`).
- **AI Career Strategy Card (`AiCareerStrategyCard`):** Summarizes application conversion metrics and generates personalized next-step recommendations via `/api/trackers/insights`.
- **AI Follow-Up Generator (`FollowupEmailModal`):** Drafts tailored follow-up messages for Email or LinkedIn.
- **Interactive Interview Simulator (`InteractiveInterviewScreen`):** Conducts role-specific behavioral and technical mock interviews with instant scoring (0–100) and structured feedback.

### 4. Market & Skill Scarcity Analytics (`AnalyticsScreen`)
- **Market Trends:** Visualizes total active internships, paid vs. unpaid distribution, remote vs. onsite/hybrid breakdown, and top 8 in-demand skills.
- **Skill Scarcity Index:** Compares industry demand rate against candidate supply rate (`High Opportunity`, `Competitive`, `Niche`) and highlights skills the user already possesses.
- **Personalized Job Recommendations:** Ranks top matching internships with percentage scores, matched skills, missing skills, and tailored reasoning.

---

## Application Flow

```mermaid
flowchart LR
    A[Login / Register] --> B[MainNavigation]
    B --> C[Lowongan Magang]
    B --> D[Tracker Lamaran]
    B --> E[Market & Skill Analytics]
    B --> F[Profil & AI CV Analyzer]
    C -->|Skill Gap / Save| D
    F -->|Extract CV Skills & Major| E
    D -->|Career Insight / Interview Sim| D
```

---

## Tech Stack & Dependencies

| Layer | Package / Tool | Purpose |
| :--- | :--- | :--- |
| **Framework** | Flutter (`sdk: flutter`) | Cross-platform UI (Android, iOS, Web, Desktop) |
| **Language** | Dart (`^3.13.2`) | Null-safe client logic |
| **State Management** | `provider` (`^6.1.2`) | Reactive state (`AuthService`, `JobProvider`, `TrackerProvider`) |
| **Networking** | `http` (`^1.2.2`), `http_parser` (`^4.0.2`) | REST JSON & `MultipartRequest` PDF upload |
| **Local Storage** | `shared_preferences` (`^2.3.3`) | Sanctum Bearer token & cached CV analysis persistence |
| **File & Media** | `file_picker` (`^13.4.0`), `url_launcher` (`^6.3.1`) | Cross-platform PDF/TXT selection & external job links |
| **UI & Typography** | `google_fonts` (`^6.2.1`), `percent_indicator` (`^4.2.3`) | Typography and match-score progress indicators |

---

## Architecture & Networking Highlights

- **Platform-Aware Base URL (`ApiService.defaultBaseUrl`):**
  - **Android Emulator:** `http://10.0.2.2:8000/api`
  - **Web / Windows / macOS / Linux:** `http://127.0.0.1:8000/api`
  - **Physical Device:** Configurable at runtime via the **Server URL Settings** dialog on `LoginScreen` (e.g., `http://<LAN_IP>:8000/api`).
- **Adaptive Timeouts & Clear Error Diagnostics (`ApiService`):**
  - Standard API requests use a `30s` timeout; AI endpoints and multipart CV uploads use a `45s` timeout.
  - Distinguishes unreachable backend (`SocketException` / `ClientException`) from `TimeoutException` with actionable messages.

---

## Project Structure

```text
frontend/
├── lib/
│   ├── main.dart                                # App entry point, MultiProvider & auth gate
│   ├── theme/
│   │   └── app_theme.dart                       # Color palette & Material theme tokens
│   ├── models/
│   │   ├── user_model.dart                      # User profile, major & skills model
│   │   ├── job_model.dart                       # Internship listing & tracker payload mapper
│   │   └── tracker_model.dart                   # Kanban item, status labels & interview logs
│   ├── services/
│   │   ├── api_service.dart                     # Singleton HTTP client, token & timeout handling
│   │   └── auth_service.dart                    # Auth state & profile synchronization
│   ├── providers/
│   │   ├── job_provider.dart                    # Job feed filtering & search state
│   │   └── tracker_provider.dart                # Kanban CRUD & AI Career Insight state
│   └── screens/
│       ├── main_navigation.dart                 # 4-tab shell + Universal AI CV Analyzer
│       ├── auth/
│       │   ├── login_screen.dart                # Login form + runtime Server IP config
│       │   └── register_screen.dart             # Student registration with major & skills
│       ├── home/
│       │   ├── job_feed_screen.dart             # Searchable internship feed
│       │   └── job_detail_screen.dart           # Job details, AI match & apply actions
│       ├── tracker/
│       │   ├── kanban_tracker_screen.dart       # 5-tab Kanban tracker & AI strategy card
│       │   └── interactive_interview_screen.dart# Mock interview chat & scoring
│       ├── analytics/
│       │   └── analytics_screen.dart            # Market trends, scarcity & recommendations
│       └── widgets/
│           ├── ai_career_strategy_card.dart     # Career insight dashboard card
│           ├── ai_match_modal.dart              # Skill-gap comparison modal
│           ├── followup_email_modal.dart        # Email/LinkedIn follow-up generator
│           └── stipend_badge.dart               # Paid/unpaid indicator badge
└── pubspec.yaml
```

---

## Getting Started

### Prerequisites
- Flutter SDK (Dart `^3.13.2`)
- Running **InternPulse Backend** (`http://127.0.0.1:8000`) — see [`../backend/README.md`](../backend/README.md)

### Installation & Run
```bash
# 1. Install dependencies
flutter pub get

# 2. Run on Android Emulator (auto-routes to 10.0.2.2:8000)
flutter run

# 3. Run on Chrome / Web
flutter run -d chrome --web-port=5000

# 4. Run on Windows Desktop
flutter run -d windows
```

> **Physical Device Testing:** Ensure your phone and development machine are on the same Wi-Fi/LAN, start Laravel with `--host=0.0.0.0 --port=8000`, tap the settings icon on the Login screen, and set the API Base URL to `http://<YOUR_LAPTOP_IP>:8000/api`.
