# 🥛 Milk Dairy Management System — Flutter App

A Flutter-based frontend application for a Milk Dairy Management System, connected to a production FastAPI backend.

The application provides an interface for managing farmers, milk collections, payments, reports, ledger information, and payment receipts.

## 🚀 Features

- 🔐 Admin Login
- 📊 Dashboard
- 👨‍🌾 Farmer Management
  - Add farmer
  - View farmers
  - Edit farmer
  - Delete farmer
- 🥛 Milk Collection Management
  - Morning / evening collection
  - Quantity tracking
  - Fat and SNF information
  - Rate and amount calculation
- 💰 Payment Management
  - Generate payments
  - Pending payments
  - Approve payments
  - Mark payments as paid
  - Payment history
- 📒 Farmer Ledger
- 📊 Reports
  - Daily reports
  - Farmer-wise reports
  - Date-range reports
  - Payment export
- 📄 Payment Receipt
  - View payment receipt
  - PDF receipt support
- 🌐 Production API integration

## 🛠️ Tech Stack

### Frontend

- Flutter
- Dart
- Material UI

### Backend

- Python
- FastAPI
- REST API
- PostgreSQL
- SQLAlchemy
- JWT Authentication

### Tools

- Git
- GitHub
- VS Code
- Docker
- Render

## 🏗️ Project Structure

```text
lib/
├── core/
│   └── constants/
├── models/
├── screens/
├── services/
├── utils/
└── widgets/

android/
ios/
linux/
macos/
web/
windows/

pubspec.yaml
```

## 🔗 Backend

The Flutter application connects to the production FastAPI backend deployed on Render.

**Backend Repository:**  
https://github.com/codewithlb/Milk-Dairy-Management-System

**Live API:**  
https://milk-dairy-backend-vatt.onrender.com

**API Documentation:**  
https://milk-dairy-backend-vatt.onrender.com/docs

## ⚙️ Installation

### 1. Clone the repository

```bash
git clone https://github.com/codewithlb/Milk-Dairy-Flutter-App.git
cd Milk-Dairy-Flutter-App
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Run the application

```bash
flutter run
```

## 🔑 API Configuration

The application is configured to communicate with the production backend through the API base URL.

```text
https://milk-dairy-backend-vatt.onrender.com
```

API configuration is maintained in the Flutter project under:

```text
lib/core/constants/api_constants.dart
```

## 📱 Application Modules

| Module | Status |
|---|---|
| Admin Login | ✅ |
| Dashboard | ✅ |
| Farmer Management | ✅ |
| Milk Collection | ✅ |
| Payment Management | ✅ |
| Ledger | ✅ |
| Reports | ✅ |
| PDF Receipt | ✅ |
| Production API Integration | ✅ |

## 🔗 Related Repository

This Flutter application is the frontend of the Milk Dairy Management System.

**Backend:**  
https://github.com/codewithlb/Milk-Dairy-Management-System

## 👨‍💻 Developer

**Laxman Bansode**

GitHub: https://github.com/codewithlb