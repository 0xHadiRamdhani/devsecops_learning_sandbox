# DevSecOps Learning Sandbox - Arsitektur Aplikasi

## Gambaran Umum
Aplikasi ini adalah platform pembelajaran keamanan siber berbasis gamifikasi yang mengajarkan konsep keamanan dasar kepada developer pemula melalui kuis interaktif dan simulasi serangan.

## Arsitektur Sistem

```mermaid
graph TB
    subgraph "Frontend Flutter"
        A[Main App] --> B[Authentication]
        A --> C[Dashboard]
        A --> D[Quiz Module]
        A --> E[Challenge Simulation]
        A --> F[Leaderboard]
        A --> G[Security Visualization]
    end
    
    subgraph "Backend API"
        H[Express Server] --> I[Vulnerable Endpoints]
        H --> J[Security Challenges]
        H --> K[User Management]
        H --> L[Score Tracking]
    end
    
    subgraph "Database"
        M[SQLite/PostgreSQL] --> N[Users]
        M --> O[Quiz Results]
        M --> P[Challenges]
        M --> Q[Leaderboard]
    end
    
    C --> H
    D --> H
    E --> H
    F --> H
    G --> H
    H --> M
```

## Komponen Utama

### 1. Frontend (Flutter)
- **Framework**: Flutter 3.x dengan Dart
- **State Management**: Provider/Riverpod
- **Navigation**: GoRouter
- **UI Components**: Material Design 3
- **Charts**: fl_chart untuk visualisasi data

### 2. Backend (Node.js/Express)
- **Framework**: Express.js
- **Database**: SQLite untuk development, PostgreSQL untuk production
- **Authentication**: JWT
- **Vulnerabilities**: Sengaja dibuat dengan kerentanan untuk pembelajaran

### 3. Fitur Keamanan yang Diajarkan
- SQL Injection
- Cross-Site Scripting (XSS)
- Password Hashing
- Session Management
- Input Validation
- Authentication Bypass

## Struktur Proyek

```
devsecops_learning_sandbox/
├── lib/
│   ├── main.dart
│   ├── config/
│   │   ├── app_config.dart
│   │   └── theme.dart
│   ├── models/
│   │   ├── user.dart
│   │   ├── quiz.dart
│   │   ├── challenge.dart
│   │   └── leaderboard.dart
│   ├── providers/
│   │   ├── auth_provider.dart
│   │   ├── quiz_provider.dart
│   │   └── challenge_provider.dart
│   ├── screens/
│   │   ├── auth/
│   │   ├── dashboard/
│   │   ├── quiz/
│   │   ├── challenge/
│   │   └── leaderboard/
│   ├── widgets/
│   │   ├── common/
│   │   ├── charts/
│   │   └── gamification/
│   └── services/
│       ├── api_service.dart
│       ├── auth_service.dart
│       └── local_storage.dart
├── backend/
│   ├── server.js
│   ├── routes/
│   ├── models/
│   ├── vulnerabilities/
│   └── middleware/
├── docs/
└── test/
```

## Alur Pengguna

1. **Registrasi/Login**: User membuat akun atau login
2. **Dashboard**: Melihat progress, poin, dan lencana
3. **Modul Pembelajaran**: Memilih topik keamanan
4. **Kuis Interaktif**: Menjawab pertanyaan teori
5. **Challenge Simulation**: Mencoba mengeksploitasi kerentanan
6. **Perbaikan**: Memperbaiki kode yang rentan
7. **Leaderboard**: Melihat peringkat global

## Skema Database

### Users
- id, username, email, password_hash, points, badges, created_at

### Quizzes
- id, title, description, category, difficulty, questions_json

### QuizResults
- id, user_id, quiz_id, score, completed_at

### Challenges
- id, title, description, vulnerability_type, difficulty, points

### ChallengeAttempts
- id, user_id, challenge_id, status, attempts, completed_at

## Keamanan Aplikasi

### Kerentanan untuk Pembelajaran (Backend)
1. **SQL Injection**: Query langsung tanpa parameterization
2. **XSS**: Output rendering tanpa escaping
3. **Weak Authentication**: Password hashing yang lemah
4. **Session Fixation**: Session management yang buruk

### Proteksi (Frontend)
1. Input validation client-side
2. Output encoding untuk XSS prevention
3. Secure storage untuk data sensitif
4. HTTPS enforcement

## Teknologi Tambahan
- **Charts**: fl_chart untuk visualisasi
- **Gamification**: Animasi dan efek visual
- **Platform Channel**: Untuk integrasi native (opsional)
- **Push Notifications**: Untuk engagement