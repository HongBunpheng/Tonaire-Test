# Tonaire – Flutter Product Management System

This project is a full-stack product management system developed as part of an internship technical evaluation.

It demonstrates backend API development, frontend state management, pagination, search, and CRUD operations using modern tools.

---

## Tech Stack

**Backend**
- Node.js
- Express.js
- SQL Server

**Frontend**
- Flutter
- Provider (state management)

---

## Project Structure
/backend - Node.js + Express REST API
/frontend - Flutter application
/sql - Database schema and sample data
/docs - Project documentation

---

## Backend Setup (Node.js + SQL Server)

### Prerequisites
- Node.js
- SQL Server (local instance)
- npm

### 1. Install dependencies
```bash
cd backend
npm install
```
### 2. Environment configuration
.env
```bash
PORT=3000

DB_SERVER=localhost
DB_USER=Bpheng
DB_PASSWORD=123
DB_NAME=ProductDB
DB_PORT=1433

JWT_SECRET=123456789abcdef
JWT_EXPIRES_IN=1d

EMAIL_USER=hongbunpheng89@gmail.com
EMAIL_PASS=nbkeflvlyeknmmuz
```
### 3. Run the server
```bash
node index.js
```
## Frontend Setup (Flutter)
### 1. Install dependencies
```bash
cd frontend/products_crud
flutter pub get
```
### 2.Run the application
```bash
flutter run
```


