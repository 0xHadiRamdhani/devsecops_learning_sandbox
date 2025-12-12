# DevSecOps Learning Sandbox 🛡️

Aplikasi pembelajaran keamanan siber berbasis Flutter yang mengajarkan konsep keamanan dasar melalui gamifikasi dan simulasi kerentanan nyata.

## 🎯 Fitur Utama

### 1. **Gamifikasi Pembelajaran**
- Sistem poin dan lencana
- Leaderboard kompetitif
- Progress tracking
- Achievement system

### 2. **Kuis Interaktif**
- Kuis keamanan dengan berbagai level
- Penjelasan mendetail untuk setiap jawaban
- Timer dan scoring system
- Kategori: SQL Injection, XSS, Cryptography, dll.

### 3. **Challenge Simulation**
- Backend dengan kerentanan sengaja untuk dipelajari
- Simulasi serangan dan pertahanan
- Code editor untuk memperbaiki kerentanan
- Visualisasi dampak keamanan

### 4. **Visualisasi Data**
- Grafik kecepatan pencurian data
- Gauge meter untuk tingkat keamanan
- Chart progress pembelajaran
- Dashboard interaktif

## 🏗️ Arsitektur

### Frontend (Flutter)
- **State Management**: Provider Pattern
- **Navigation**: GoRouter
- **Theming**: Material Design 3
- **HTTP Client**: Dio
- **Local Storage**: SharedPreferences

### Backend (Node.js/Express)
- **Database**: SQLite
- **Authentication**: JWT
- **API**: RESTful dengan kerentanan sengaja
- **Port**: 3000

## 🚀 Instalasi & Menjalankan

### Prasyarat
- Flutter SDK (3.0+)
- Node.js (16+)
- npm atau yarn

### Langkah-langkah

1. **Clone Repository**
```bash
git clone https://github.com/yourusername/devsecops-learning-sandbox.git
cd devsecops-learning-sandbox
```

2. **Setup Backend**
```bash
cd backend
npm install
npm run init-db
npm start
```

3. **Setup Flutter**
```bash
flutter pub get
flutter run
```

## 📁 Struktur Proyek

```
devsecops-learning-sandbox/
├── lib/
│   ├── config/          # Konfigurasi aplikasi
│   ├── models/          # Data models
│   ├── providers/       # State management
│   ├── screens/         # UI screens
│   ├── services/        # API & local storage
│   ├── utils/           # Utilities
│   └── widgets/         # Reusable widgets
├── backend/
│   ├── scripts/         # Database scripts
│   ├── server.js        # Main server
│   └── package.json     # Dependencies
├── docs/                # Dokumentasi
└── README.md           # This file
```

## 🔐 Kerentanan yang Diajarkan

### 1. **SQL Injection**
- Endpoint: `GET /api/users/:id` (vulnerable)
- Cara exploit: `GET /api/users/1 OR 1=1`
- Solusi: Prepared statements

### 2. **Cross-Site Scripting (XSS)**
- Endpoint: `POST /api/comments` (vulnerable)
- Cara exploit: `<script>alert('XSS')</script>`
- Solusi: Input sanitization & output encoding

### 3. **Authentication Bypass**
- Endpoint: `POST /api/auth/login` (vulnerable)
- Cara exploit: SQL injection di login form
- Solusi: Proper authentication logic

### 4. **Weak Hashing**
- Endpoint: `POST /api/auth/register` (vulnerable)
- Masalah: MD5 hashing (mudah di-crack)
- Solusi: bcrypt atau Argon2

## 🎮 Cara Bermain

### 1. **Mode Pemula**
- Mulai dengan kuis dasar
- Pelajari konsep keamanan
- Ikuti petunjuk step-by-step

### 2. **Mode Challenge**
- Identifikasi kerentanan di backend
- Coba exploit dengan payload
- Pelajari cara memperbaiki

### 3. **Mode Kompetitif**
- Selesaikan challenge secepat mungkin
- Naikkan peringkat di leaderboard
- Dapatkan lencana spesial

## 📊 API Endpoints

### Vulnerable Endpoints (For Learning)
- `GET /api/users/:id` - SQL Injection
- `POST /api/comments` - XSS
- `POST /api/auth/login-vulnerable` - Auth Bypass
- `POST /api/auth/register-vulnerable` - Weak Hashing

### Secure Endpoints (Reference)
- `GET /api/users/:id/secure` - SQL Injection Fixed
- `POST /api/comments/secure` - XSS Fixed
- `POST /api/auth/login` - Secure Authentication
- `POST /api/auth/register` - Secure Registration

## 🛠️ Teknologi yang Digunakan

### Frontend
- Flutter 3.24+
- Dart 3.0+
- Provider State Management
- GoRouter Navigation
- Material Design 3

### Backend
- Node.js 16+
- Express.js
- SQLite Database
- JWT Authentication
- bcrypt Hashing

### Development Tools
- VS Code
- Flutter DevTools
- Postman/API Testing

## 🤝 Kontribusi

1. Fork repository
2. Buat branch fitur (`git checkout -b feature/AmazingFeature`)
3. Commit perubahan (`git commit -m 'Add some AmazingFeature'`)
4. Push ke branch (`git push origin feature/AmazingFeature`)
5. Buat Pull Request

## 📄 Lisensi

Proyek ini dilisensikan di bawah MIT License - lihat file [LICENSE](LICENSE) untuk detail.

## 👥 Tim

- **Lead Developer**: [Your Name]
- **UI/UX Designer**: [Designer Name]
- **Security Expert**: [Security Name]

## 📞 Kontak

- Email: your.email@example.com
- LinkedIn: [Your LinkedIn]
- Twitter: [@YourTwitter]

---

**⭐ Jika proyek ini bermanfaat, berikan bintang di GitHub! ⭐**
