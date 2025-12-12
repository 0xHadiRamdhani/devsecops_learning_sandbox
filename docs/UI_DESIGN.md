# DevSecOps Learning Sandbox - Desain UI/UX

## Prinsip Desain
- **Modern & Clean**: Material Design 3 dengan sentuhan futuristik
- **Gamified**: Elemen-elemen game seperti poin, badge, dan animasi
- **Educational**: Interface yang intuitif untuk pembelajaran
- **Responsive**: Works on mobile & tablet

## Color Palette
```dart
// Primary Colors
primary: Color(0xFF1976D2) // Blue - Security & Trust
primaryVariant: Color(0xFF0D47A1) // Dark Blue
secondary: Color(0xFF4CAF50) // Green - Success
secondaryVariant: Color(0xFF388E3C) // Dark Green
error: Color(0xFFD32F2F) // Red - Vulnerabilities

// Accent Colors
accent1: Color(0xFFFF9800) // Orange - Warnings
accent2: Color(0xFF9C27B0) // Purple - Achievements
background: Color(0xFFF5F5F5) // Light Gray
surface: Color(0xFFFFFFFF) // White
```

## Screen Designs

### 1. Splash Screen
- Logo animasi DevSecOps
- Loading indicator
- Tagline: "Learn Security Through Practice"

### 2. Login/Register Screen
```
┌─────────────────────────────┐
│         [Logo]              │
│                             │
│  ┌───────────────────────┐  │
│  │ Username              │  │
│  └───────────────────────┘  │
│  ┌───────────────────────┐  │
│  │ Password              │  │
│  └───────────────────────┘  │
│  [Login] [Register]         │
│                             │
│  Forgot Password?           │
└─────────────────────────────┘
```

### 3. Dashboard Screen
```
┌─────────────────────────────┐
│ Hi, Username!    [Avatar] │
│ Level 5 | 2,450 pts         │
├─────────────────────────────┤
│                             │
│  [Quiz Card]  [Challenge]   │
│                             │
│  [Progress]   [Leaderboard] │
│                             │
├─────────────────────────────┤
│ Recent Activity:            │
│ • SQL Injection Quiz ✓      │
│ • XSS Challenge 🔄          │
│ • Password Hashing ✓        │
└─────────────────────────────┘
```

### 4. Quiz Screen
```
┌─────────────────────────────┐
│ SQL Injection Quiz    3/10  │
│ [Progress Bar]              │
├─────────────────────────────┤
│                             │
│ What is SQL Injection?      │
│                             │
│  A) Malicious SQL code      │
│  B) Database optimization   │
│  C) Query performance       │
│                             │
│  [Hint]         [Submit]    │
└─────────────────────────────┘
```

### 5. Challenge Screen
```
┌─────────────────────────────┐
│ Challenge: SQL Injection    │
│ Difficulty: ⭐⭐⭐            │
│ Points: 100                 │
├─────────────────────────────┤
│                             │
│ Vulnerable Code:            │
│ ┌───────────────────────┐  │
│ │ SELECT * FROM users  │  │
│ │ WHERE id = $_GET['id']│  │
│ └───────────────────────┘  │
│                             │
│ Your Payload:               │
│ ┌───────────────────────┐  │
│ │ 1' OR '1'='1        │  │
│ └───────────────────────┘  │
│                             │
│ [Test Payload] [Fix Code]   │
└─────────────────────────────┘
```

### 6. Leaderboard Screen
```
┌─────────────────────────────┐
│ 🏆 Leaderboard              │
│ [Global] [Friends] [Weekly] │
├─────────────────────────────┤
│ 1. 🥇 HackerPro  5,200    │
│ 2. 🥈 CodeMaster 4,800    │
│ 3. 🥉 BugHunter  4,500    │
│ 4. You            2,450    │
│ 5. Newbie         1,200    │
│                             │
│ Your Rank: #4               │
│ Points to next: 350        │
└─────────────────────────────┘
```

## Animations & Transitions

### Page Transitions
- Slide from right (iOS style)
- Fade transitions for modals
- Custom animations for achievements

### Micro-interactions
- Button press effects
- Card hover effects
- Progress bar animations
- Confetti for achievements

### Loading States
- Skeleton screens
- Pulsing effects
- Spinner variations

## Icons & Illustrations

### Icon Set
- Material Icons for consistency
- Custom icons for security concepts
- Achievement badges with unique designs

### Illustrations
- Security-themed illustrations
- Character mascots
- Progress visualization

## Typography

### Font Hierarchy
```dart
// Headings
headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)
headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w600)
headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w600)

// Body
bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.normal)
bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.normal)
bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.normal)

// Buttons
labelLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)
```

## Responsive Design

### Breakpoints
- Mobile: < 600dp
- Tablet: 600-900dp
- Desktop: > 900dp

### Adaptive Layouts
- Grid layouts for tablets
- Expanded cards on desktop
- Collapsible navigation

## Accessibility

### Features
- Screen reader support
- High contrast mode
- Large text scaling
- Keyboard navigation
- Focus indicators

## Dark Mode Support

### Dark Theme Colors
```dart
darkPrimary: Color(0xFF90CAF9) // Light Blue
darkSurface: Color(0xFF121212) // Dark Gray
darkBackground: Color(0xFF000000) // Black
darkOnSurface: Color(0xFFFFFFFF) // White
```

## Gamification Elements

### Progress Indicators
- Circular progress for overall progress
- Linear progress for individual tasks
- Level-up animations
- Streak counters

### Achievement System
- Badge collection view
- Achievement notifications
- Share functionality
- Rarity indicators

### Point System
- Real-time point updates
- Point history
- Redemption store (future)
- Leaderboard updates

## Error Handling UI

### Error States
- Network error illustrations
- Empty state designs
- Retry mechanisms
- Helpful error messages

### Validation Feedback
- Real-time form validation
- Success checkmarks
- Error highlights
- Helper text

## Navigation Patterns

### Bottom Navigation (Mobile)
- Home/Dashboard
- Quizzes
- Challenges
- Leaderboard
- Profile

### Navigation Drawer (Tablet/Desktop)
- Expanded menu options
- Quick stats display
- Settings access

## Component Library

### Reusable Components
- Custom buttons
- Card layouts
- Input fields
- Progress indicators
- Badge displays
- Chart components

### Theme Consistency
- Color consistency
- Spacing system
- Elevation shadows
- Border radius
- Animation timing