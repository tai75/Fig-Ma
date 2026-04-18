# Node.js Auth Backend (MySQL)

## 1) Setup

1. Copy `.env.example` to `.env` and update MySQL credentials.
2. Install dependencies:
   - `npm install`
3. Start server:
   - `npm run dev` (or `npm start`)

Server runs on `http://localhost:3000` by default.

## 2) API

### POST /register
Body JSON:

```json
{
  "full_name": "Nguyen Van A",
  "email": "a@example.com",
  "password": "123456"
}
```

### POST /login
Body JSON:

```json
{
  "email": "a@example.com",
  "password": "123456"
}
```

## 3) SQL create table

```sql
CREATE TABLE IF NOT EXISTS users (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  full_name VARCHAR(120) NOT NULL,
  email VARCHAR(191) NOT NULL,
  password VARCHAR(255) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_users_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

## 4) Notes

- This sample stores plaintext passwords to keep flow simple.
- For production, use `bcrypt` to hash passwords.
