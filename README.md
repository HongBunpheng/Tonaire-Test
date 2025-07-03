# Flutter-Product-CRUD

A full-stack product management system built for internship evaluation.

- **Frontend:** Flutter (with Provider state management)
- **Backend:** Node.js + Express.js + SQL Server
- **Features:** CRUD operations, PDF export, pagination, sorting, search

---

## Project Structure

- /backend - Express.js API
- /frontend - Flutter app
- init_products.sql - SQL script for DB login/user and table creation

---

## Backend Setup (Node.js + Express + SQL Server)

### Prerequisites

- Node.js
- SQL Server running (localhost)
- npm

### Step 1: Install Dependencies

- cd backend
- npm install

### Step 2: Setup .env File

- //Create a .env file based on the .env.example:
- DB_USER=Bpheng
- DB_PASSWORD=123
- DB_SERVER=localhost
- DB_DATABASE=ProductDB
- DB_PORT=1433

### Step 3: Start the Server

- node index js

---

## Frontend Setup (Flutter + Provider)

### Step 1: Install Dependencies

- cd frontend/products_crud
- flutter pub get

### Step 2: Run the App

- flutter run

### API Base URL

- final String baseUrl = 'http://10.0.2.2:3000/products'; // For Android emulator // or use 'http://<your-ip>:3000/products' for physical device

--- 

## Screenshot app

- Product List with pagination

- ![image](https://github.com/user-attachments/assets/20e4c457-8014-4831-b9cb-c9bbdb8a332c)
- ![image](https://github.com/user-attachments/assets/02717b35-7760-4509-8851-e15e466c308f)

- Sorting By

- ![image](https://github.com/user-attachments/assets/8e84314c-d538-4a3d-ba73-a5102d725cf9)

- Search

- ![image](https://github.com/user-attachments/assets/9c7fe62a-164c-4997-bbd3-d8aefbff5457)

- Add product

- ![image](https://github.com/user-attachments/assets/e2150447-f7c3-428d-a0fb-4f05e4de1d50)

- Edit product

- ![image](https://github.com/user-attachments/assets/0e88d4e4-84e4-463c-9af5-61fc822680ec)

-Export Pdf

- ![image](https://github.com/user-attachments/assets/b48ee96d-b4c4-4cc8-b791-2b8e6fb067b9)

- Alert delete

- ![image](https://github.com/user-attachments/assets/7d093b30-e1ec-421d-bf53-9f32e1566e0d)
