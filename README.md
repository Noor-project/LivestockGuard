# LivestockGuard 🐄

### Smart Livestock Management, Health Monitoring & Outbreak Early-Warning System

LivestockGuard is a mobile and web-based livestock management and health monitoring platform designed to help small and medium-sized livestock farmers in Pakistan manage their farms, maintain animal health records, monitor feed supplies, and identify potential health risks.

The project begins with essential farm management features and expands into an intelligent livestock health monitoring system through machine learning, symptom-based risk assessment, and geospatial outbreak detection.

The app is fully available in **English and Urdu** (right-to-left), with **light and dark** themes.

## 🎯 Project Objectives

- Digitize livestock farm and animal records.
- Simplify animal registration and profile management.
- Maintain vaccination, illness, treatment, and health histories.
- Track feed purchases, consumption, and remaining stock.
- Provide reminders for upcoming vaccinations and low feed supplies.
- Enable preliminary livestock health risk assessment through symptom checklists.
- Develop an image-based screening model using MobileNetV3 for selected visible livestock conditions.
- Identify potential disease outbreaks through geospatial analysis of nearby farm reports.
- Provide veterinary experts and administrators with tools for case review and regional alert management.

## 📌 Current Status

| Area | Status |
|---|---|
| Registration and login (email and password, Google sign-in) | ✅ Working |
| Email verification, forgot password | ✅ Working |
| Farm setup and farm profile (name, type, size, photo, GPS) | ✅ Working |
| Dashboard (counts, quick actions, needs attention) | ✅ Working |
| Edit profile (name, phone, email change with verification) | ✅ Working |
| Animals (add, edit, delete, search, filter by species) | ✅ Working |
| Vaccination records (due, overdue, completed, extra doses) | ✅ Working |
| Feed management (stock, daily need, low-stock alerts, cost) | 🚧 Working, being linked to the Animals module |
| Reminders screen | 🚧 In progress |
| Health and treatment records | 🚧 In progress |
| Symptom checklist and risk assessment | 🔜 Planned (FYP phase 2) |
| Image screening with MobileNetV3 | 🔜 Planned (FYP phase 2) |
| Outbreak early warning (geospatial) | 🔜 Planned (FYP phase 2) |
| Veterinary and admin web panel | 🔜 Planned (FYP phase 2) |
| Push notifications | 🔜 Planned (FYP phase 2) |

## ✨ Key Features

### Farm Management
- Farmer registration and login, with email verification and password reset.
- Farm profile with name, type, size, photograph, and location.
- Dashboard with farm information and activity summaries.

### Animal Management
- Register and manage livestock animals.
- Individual animal profiles and identification tags.
- Support for cattle, buffaloes, and goats.

### Vaccination & Health Records
- Record vaccination details and dates.
- Monitor upcoming, due, and overdue vaccinations.
- Track illness and treatment history (in progress).

### Feed Management
- Record feed purchases and daily consumption.
- Calculate remaining feed stock and estimated days left.
- Generate low-stock warnings.
- Designed for low-literacy farmers: photos, simple units (kg, mann, bag, bale, ton), and large buttons.

### Intelligent Health Monitoring (FYP Enhancement, planned)
- Guided symptom checklist and preliminary health risk assessment (Low, Medium, High).
- Image-based condition screening using MobileNetV3 with confidence score reporting.
- Veterinary review for uncertain or high-risk cases.

### Outbreak Early Warning (FYP Enhancement, planned)
- Analyze similar symptom reports from nearby farms.
- Apply geospatial clustering within defined time windows.
- Allow veterinary experts to review and approve regional alerts.

## 🛠️ Technologies

**Used now**

| Component | Technology |
|---|---|
| Mobile and web app | Flutter and Dart (Material 3) |
| Authentication | Firebase Authentication (email and password, Google) |
| Database | Cloud Firestore |
| Local storage | shared_preferences |
| Device features | image_picker, geolocator |
| Localization | Flutter `.arb` files (English, Urdu) |
| Version control | Git and GitHub |

**Planned for the FYP phase 2** (may change as development progresses)

| Component | Technology |
|---|---|
| Backend | Python and FastAPI |
| Geospatial database | PostgreSQL with PostGIS |
| Machine learning | TensorFlow, Keras, MobileNetV3, Grad-CAM |
| Background processing | Celery and Redis |
| Notifications | Firebase Cloud Messaging |
| Maps | OpenStreetMap |
| Testing | Flutter Test, PyTest, Postman |

## 🚀 Getting Started

### Requirements
- Flutter SDK (tested with Flutter 3.47.5 and Dart 3.13.4)
- Google Chrome (for web) or an Android phone or emulator
- Git

### Run the app
The Flutter project is inside the `livestock_guard` folder.

```bash
git clone https://github.com/Noor-project/LivestockGuard.git
cd LivestockGuard/livestock_guard

flutter pub get
flutter gen-l10n

# Web (the fixed port keeps your login and language saved)
flutter run -d chrome --web-port 5000

# Android phone or emulator
flutter run
```

### Check the code
```bash
flutter analyze
flutter test
```

### Firebase
The app uses the Firebase project `livestockguard-2a431` (Authentication and Cloud Firestore).
`firebase_options.dart` and `google-services.json` only hold public identifiers and are included in the repository.
No private keys or service-account files are stored in this repository, and none should ever be committed.

To run **Google sign-in on Android**, the SHA-1 and SHA-256 fingerprints of your computer's debug key must be added in
Firebase Console, Project settings, Your apps, Android app, Add fingerprint.

```bash
keytool -list -v -keystore "$env:USERPROFILE\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
```

## 📁 Project Structure

```
LivestockGuard/
├── README.md
└── livestock_guard/
    ├── lib/
    │   ├── main.dart            # app start, routes
    │   ├── screens/             # login, farm, dashboard, animals, vaccination
    │   ├── feed_module/         # feed management and alerts
    │   ├── l10n/                # English and Urdu text (.arb files)
    │   ├── theme/               # colours, text styles, light and dark theme
    │   └── widgets/             # shared widgets
    ├── assets/                  # logo, animal images, feed images and fonts
    └── test/
```

## 🗄️ Data (Cloud Firestore)

| Collection | Purpose |
|---|---|
| `users` | Farmer profile (name, phone, email, farm link) |
| `farms` | Farm details, owned by one farmer |
| `animals` | Animal records of a farm |
| `vaccinations` | Vaccination records of a farm |
| `feedItems`, `feedHerd`, `feedPurchases`, `feedUsage` | Feed stock, herd groups, purchases, daily usage |
| `reminders` | Feed and vaccination reminders |

Every farm-related record stores the `farmId` of the farm it belongs to.

## 🏗️ System Architecture

The system is planned around the following components:

1. **Mobile Application:** Provides farmers with access to farm management, animal records, health monitoring, and notifications.
2. **Backend Services:** Handles authentication, business logic, APIs, and data processing.
3. **Database:** Stores farm, animal, vaccination, feed, health, and geospatial information.
4. **Machine Learning Module:** Performs preliminary image-based screening of selected visible livestock conditions.
5. **Outbreak Detection Module:** Identifies potential regional disease patterns using location and symptom-report data.
6. **Admin & Veterinary Panel:** Supports expert case review, rule management, and approval of regional alerts.

## 📱 Target Users

- Small and medium-sized livestock farmers.
- Farm owners and livestock workers.
- Veterinary professionals.
- Livestock extension officers.
- System administrators.

## 👩‍💻 Development Team

| Team Member | Roll Number | Modules |
|---|---|---|
| Noor Fatima | 23-NTU-CS-1083 | Registration and login, farm profile, dashboard, Firebase setup, integration |
| Minahal Fatima | 23-NTU-CS-1050 | Animals, vaccination, health records |
| Khadija Seemab | 23-NTU-CS-1041 | Feed management, reminders |

**Department:** Computer Science
**University:** National Textile University, Faisalabad
**Program:** BS Computer Science (2023–2027)

### Team workflow
- Each member works on their own branch (`minahal-animals`, `khadija-feed`) and never edits another member's files.
- Shared files (theme, `main.dart`, Firebase files, language files) are changed only after asking Noor.
- Noor merges the branches into `main` one at a time, then runs `flutter pub get`, `flutter gen-l10n`, `flutter analyze` and the app.
- Before starting work, pull the latest `main` into your branch.

## ⚠️ Important Note

LivestockGuard is intended as a livestock management and preliminary health decision-support platform. Its machine learning and rule-based outputs are not veterinary diagnoses and do not replace professional veterinary examination.

Potential outbreak alerts require expert verification before being communicated as confirmed warnings.

## 📄 License

This project is developed for academic purposes at National Textile University, Faisalabad. A formal license may be added later.
