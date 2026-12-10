# LivestockGuard 🐄

### Smart Livestock Management, Health Monitoring & Outbreak Early-Warning System

LivestockGuard is a mobile and web-based livestock management and health monitoring platform designed to help small and medium-sized livestock farmers in Pakistan manage their farms, maintain animal health records, monitor feed supplies, and identify potential health risks.

The project begins with essential farm management features and expands into an intelligent livestock health monitoring system through machine learning, symptom-based risk assessment, and geospatial outbreak detection.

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

## ✨ Key Features

### Farm Management
- Farmer registration and login.
- Farm profile with name, photograph, and location.
- Dashboard with farm information and activity summaries.

### Animal Management
- Register and manage livestock animals.
- Individual animal profiles and identification tags.
- Support for goats, cattle, and buffalo.
- Maintain animal health histories.

### Vaccination & Health Records
- Record vaccination details and dates.
- Track illness and treatment history.
- Monitor upcoming, due, and overdue vaccinations.
- Maintain animal weight and follow-up records.

### Feed Management
- Record feed purchases and daily consumption.
- Calculate remaining feed stock.
- Generate low-stock warnings.
- Monitor estimated days of feed remaining.

### Intelligent Health Monitoring (FYP Enhancement)
- Guided symptom checklist.
- Preliminary health risk assessment (Low, Medium, High).
- Image-based condition screening using MobileNetV3.
- Confidence score reporting.
- Veterinary review for uncertain or high-risk cases.

### Outbreak Early Warning (FYP Enhancement)
- Analyze similar symptom reports from nearby farms.
- Apply geospatial clustering within defined time windows.
- Identify potential regional disease patterns.
- Allow veterinary experts to review and approve regional alerts.

### Notifications & Administration
- Vaccination and feed reminders.
- Health risk notifications.
- Regional outbreak warnings.
- Veterinary and administrative web panel.

## 🛠️ Technologies

| Component | Technology |
|---|---|
| Mobile Application | Flutter & Dart |
| Web Application | Flutter Web / React |
| Backend | Python & FastAPI |
| Database | Firebase / PostgreSQL with PostGIS |
| Machine Learning | TensorFlow, Keras, MobileNetV3 |
| Image Explainability | Grad-CAM |
| Background Processing | Celery & Redis |
| Notifications | Firebase Cloud Messaging |
| Maps | OpenStreetMap |
| Version Control | Git & GitHub |
| Testing | Flutter Test, PyTest, Postman |

*Technologies are proposed and may be finalized as development progresses.*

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

## 🔬 Project Development

LivestockGuard is being developed as one continuous project.

- **Initial Development:** Farm registration, animal management, vaccination and health records, feed management, and reminders.
- **Advanced Development:** Machine-learning-based image screening, symptom-based health triage, geospatial outbreak detection, and veterinary review functionality.

## ⚠️ Important Note

LivestockGuard is intended as a livestock management and preliminary health decision-support platform. Its machine learning and rule-based outputs are not veterinary diagnoses and do not replace professional veterinary examination.

Potential outbreak alerts require expert verification before being communicated as confirmed warnings.

## 👩‍💻 Development Team

| Team Member | Roll Number |
|---|---|
| Noor Fatima | 23-NTU-CS-1083 |
| Minahal Fatima | 23-NTU-CS-1050 |
| Khadija Seemab | 23-NTU-CS-1041 |

**Department:** Computer Science  
**University:** National Textile University, Faisalabad  
**Program:** BS Computer Science (2023–2027)

## 📌 Project Status

🚧 Under Development

Features and technologies will be added and refined throughout the development process.

## 📄 License

This project is developed for academic purposes at National Textile University, Faisalabad. A formal license may be added later.
