# Warehouse Bank Application

A full-stack, mobile-centric warehouse portfolio and bank registry application designed with the **Vistar Corporate Design System** featuring real-time analytics, zone distribution, multi-step facility registration, and infrastructure specifications.

---

## 🏗️ Architecture

- **Frontend**: Flutter Web & Mobile App
  - **Theme**: Vistar Dark/Light/System Theme
  - **State Management**: Provider architecture
  - **UI/UX**: 5-step registration wizard, live occupancy analytics, interactive zone pie chart, filter sheets
- **Backend**: Node.js, Express, TypeScript, Prisma ORM
  - **Database**: PostgreSQL (Prisma Client)
  - **Validation**: Zod schema validators
  - **APIs**: REST endpoints for warehouse CRUD, statistics, geo-lookups, and photo uploads

---

## 🚀 Quick Start

### 1. Backend Setup
```bash
cd Backend
npm install
npx prisma generate
npx prisma db push
npm run dev
```

### 2. Frontend Setup
```bash
cd Frontend
flutter pub get
flutter run -d chrome
```
