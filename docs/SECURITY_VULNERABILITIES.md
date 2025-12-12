# DevSecOps Learning Sandbox - Kerentanan Keamanan untuk Pembelajaran

## ⚠️ PENTING: DISCLAIMER
Kerentanan yang dijelaskan dan diimplementasikan dalam aplikasi ini KHUSUS untuk tujuan EDUKASI dan PEMBELAJARAN. JANGAN pernah implementasikan kerentanan ini dalam aplikasi production. Semua kerentanan dilengkapi dengan penjelasan cara memperbaikinya.

## Daftar Kerentanan

### 1. SQL Injection (SQLi)

#### Penjelasan
SQL Injection terjadi ketika input pengguna dimasukkan langsung ke query SQL tanpa sanitasi atau parameterization.

#### Contoh Kerentanan (Backend)
```javascript
// VULNERABLE CODE - JANGAN DIGUNAKAN
app.get('/api/users', (req, res) => {
    const userId = req.query.id;
    const query = `SELECT * FROM users WHERE id = ${userId}`;
    
    db.query(query, (err, result) => {
        if (err) throw err;
        res.json(result);
    });
});

// Attack Payload: /api/users?id=1' OR '1'='1
// Result: Returns all users instead of specific user
```

#### Cara Serangan
1. Masukkan payload: `1' OR '1'='1`
2. Query menjadi: `SELECT * FROM users WHERE id = 1' OR '1'='1'`
3. Kondisi selalu true, mengembalikan semua data

#### Solusi (Fix)
```javascript
// SECURE CODE
app.get('/api/users', (req, res) => {
    const userId = req.query.id;
    const query = 'SELECT * FROM users WHERE id = ?';
    
    db.query(query, [userId], (err, result) => {
        if (err) throw err;
        res.json(result);
    });
});
```

### 2. Cross-Site Scripting (XSS)

#### Penjelasan
XSS terjadi ketika input pengguna dirender di browser tanpa proper escaping.

#### Contoh Kerentanan (Backend)
```javascript
// VULNERABLE CODE - JANGAN DIGUNAKAN
app.post('/api/comments', (req, res) => {
    const comment = req.body.comment;
    
    // Save directly without sanitization
    const query = `INSERT INTO comments (content) VALUES ('${comment}')`;
    db.query(query, (err, result) => {
        if (err) throw err;
        res.json({ success: true });
    });
});

app.get('/api/comments', (req, res) => {
    db.query('SELECT * FROM comments', (err, results) => {
        if (err) throw err;
        res.json(results); // Returns raw HTML/JS
    });
});
```

#### Cara Serangan
1. Kirim comment: `<script>alert('XSS')</script>`
2. Script dieksekusi di browser lain
3. Dapat mencuri cookies atau session data

#### Solusi (Fix)
```javascript
// SECURE CODE
const xss = require('xss');
app.post('/api/comments', (req, res) => {
    const comment = xss(req.body.comment); // Sanitize input
    const query = 'INSERT INTO comments (content) VALUES (?)';
    db.query(query, [comment], (err, result) => {
        if (err) throw err;
        res.json({ success: true });
    });
});
```

### 3. Weak Password Hashing

#### Penjelasan
Menggunakan hashing algorithm yang lemah atau tidak ada hashing sama sekali.

#### Contoh Kerentanan (Backend)
```javascript
// VULNERABLE CODE - JANGAN DIGUNAKAN
app.post('/api/register', (req, res) => {
    const { username, password } = req.body;
    
    // Store password directly (NO HASHING!)
    const query = `INSERT INTO users (username, password) VALUES ('${username}', '${password}')`;
    db.query(query, (err, result) => {
        if (err) throw err;
        res.json({ success: true });
    });
});
```

#### Cara Serangan
1. Jika database terkompromi, password langsung terlihat
2. Rainbow table attacks
3. Brute force dengan mudah

#### Solusi (Fix)
```javascript
// SECURE CODE
const bcrypt = require('bcrypt');
const saltRounds = 10;

app.post('/api/register', async (req, res) => {
    const { username, password } = req.body;
    const hashedPassword = await bcrypt.hash(password, saltRounds);
    
    const query = 'INSERT INTO users (username, password) VALUES (?, ?)';
    db.query(query, [username, hashedPassword], (err, result) => {
        if (err) throw err;
        res.json({ success: true });
    });
});
```

### 4. Authentication Bypass

#### Penjelasan
Cara untuk masuk tanpa kredensial yang valid.

#### Contoh Kerentanan (Backend)
```javascript
// VULNERABLE CODE - JANGAN DIGUNAKAN
app.post('/api/login', (req, res) => {
    const { username, password } = req.body;
    
    // Logic flaw: checking username OR password
    const query = `SELECT * FROM users WHERE username='${username}' OR password='${password}'`;
    
    db.query(query, (err, results) => {
        if (err) throw err;
        if (results.length > 0) {
            req.session.userId = results[0].id;
            res.json({ success: true });
        } else {
            res.json({ success: false });
        }
    });
});
```

#### Cara Serangan
1. Kirim username: `admin' --`
2. Query menjadi: `SELECT * FROM users WHERE username='admin' --' OR password='anything'`
3. Komentar bypass password check

#### Solusi (Fix)
```javascript
// SECURE CODE
app.post('/api/login', async (req, res) => {
    const { username, password } = req.body;
    
    const query = 'SELECT * FROM users WHERE username = ?';
    db.query(query, [username], async (err, results) => {
        if (err) throw err;
        if (results.length > 0) {
            const validPassword = await bcrypt.compare(password, results[0].password);
            if (validPassword) {
                req.session.userId = results[0].id;
                res.json({ success: true });
            } else {
                res.json({ success: false });
            }
        } else {
            res.json({ success: false });
        }
    });
});
```

### 5. Session Management Issues

#### Penjelasan
Masalah dengan cara session dihandle.

#### Contoh Kerentanan (Backend)
```javascript
// VULNERABLE CODE - JANGAN DIGUNAKAN
app.post('/api/session', (req, res) => {
    // Using predictable session ID
    const sessionId = Date.now().toString();
    
    // No session timeout
    // No session regeneration
    // No secure flags
    
    req.session.id = sessionId;
    res.json({ sessionId: sessionId });
});
```

#### Cara Serangan
1. Session hijacking melalui predictable IDs
2. Session fixation attacks
3. Session timeout exploitation

#### Solusi (Fix)
```javascript
// SECURE CODE
app.use(session({
    secret: process.env.SESSION_SECRET,
    resave: false,
    saveUninitialized: false,
    cookie: {
        secure: true, // HTTPS only
        httpOnly: true, // Prevent XSS
        maxAge: 3600000 // 1 hour timeout
    },
    genid: () => {
        return require('crypto').randomBytes(16).toString('hex');
    }
}));

app.post('/api/login', (req, res) => {
    // Regenerate session on login
    req.session.regenerate((err) => {
        if (err) throw err;
        req.session.userId = userId;
        req.session.save();
    });
});
```

## Challenge Structure

### Format Challenge
```json
{
    "id": 1,
    "title": "SQL Injection Basics",
    "description": "Find and exploit the SQL injection vulnerability",
    "vulnerability_type": "sql_injection",
    "difficulty": "beginner",
    "points": 100,
    "hints": [
        "Try adding quotes to break the SQL query",
        "Use OR condition to make query always true"
    ],
    "vulnerable_code": "SELECT * FROM users WHERE id = $_GET['id']",
    "expected_payload": "1' OR '1'='1",
    "fix_code": "SELECT * FROM users WHERE id = ?"
}
```

### Learning Flow
1. **Introduction**: Penjelasan teori tentang kerentanan
2. **Demonstration**: Contoh serangan yang berhasil
3. **Practice**: User mencoba sendiri
4. **Fix**: User belajar cara memperbaiki
5. **Test**: Verifikasi bahwa fix berhasil

## Security Considerations

### Isolasi Environment
- Backend vulnerable berjalan di environment terpisah
- Tidak ada data sensitif yang sebenarnya
- Sandbox environment dengan data dummy

### Monitoring
- Log semua aktivitas untuk analisis
- Alert untuk percobaan serangan yang tidak wajar
- Rate limiting untuk prevent abuse

### Pendidikan
- Setiap kerentanan harus dijelaskan secara detail
- Solusi harus diberikan setelah percobaan
- Context mengapa ini penting di dunia nyata

## Best Practices untuk Implementasi

### 1. Clear Labeling
```javascript
// Always comment vulnerable code
// VULNERABLE: This code is intentionally vulnerable for educational purposes
// DO NOT use in production
```

### 2. Safe Defaults
```javascript
// Provide secure alternatives
// SECURE: This is the recommended approach
```

### 3. Educational Context
```javascript
// Explain the vulnerability
// This demonstrates SQL injection where user input is directly concatenated
// to SQL queries without proper sanitization or parameterization
```

### 4. Progressive Difficulty
- Mulai dari kerentanan sederhana
- Tingkatkan kompleksitas secara bertahap
- Berikan hints yang helpful

## Tools untuk Testing

### Automated Scanners
- OWASP ZAP untuk web app testing
- SQLMap untuk SQL injection testing
- XSSStrike untuk XSS testing

### Manual Testing
- Burp Suite untuk intercept dan modify requests
- Browser dev tools untuk client-side testing
- Custom scripts untuk automation

## Resources Tambahan

### Documentation
- OWASP Top 10
- CWE (Common Weakness Enumeration)
- Security cheat sheets

### Training Platforms
- DVWA (Damn Vulnerable Web Application)
- WebGoat
- HackTheBox
- TryHackMe

### Communities
- OWASP local chapters
- Security conferences
- Online forums dan discord servers