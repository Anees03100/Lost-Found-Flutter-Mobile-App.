# TraceIt – Verified Campus Lost & Found Ecosystem

As a university project, **TraceIt** (also referred to as Campus Clarity) is a secure, real-time cross-platform lost-and-found ecosystem engineered to streamline asset recovery within the Foundation University campus environment. 

Developed using **Flutter** for a high-performance, single-codebase deployment and backed by **Firebase's serverless architecture**, TraceIt bridges the gap between students and management. It delivers a native mobile application for students to report or claim missing items, and an expansive responsive web administration console for campus security and management oversight.

---

## 📱 Core Features

### Student Mobile App
* **Live Campus Feed:** Browse a real-time directory of lost and found items reported around campus buildings.
* **Verified Profiles:** Exclusive access using university credentials ensures a trusted, secure community space.
* **Location Tagging:** Pinpoint precision to identify exactly where items were lost or recovered.
* **Smart History Tracking:** Monitor your active listings, active searches, and your resolved items instantly.

### Responsive Admin Dashboard Web Hub
* **Real-time Metrics Tracking:** Instant structural view of total users, active listings, and successfully resolved cases.
* **Master Items Oversight Feed:** Monitor, track, or delete reported items violating campus policies.
* **Robust User Directory Grid:** Quick-search student listings by name or email with live profile status updates.
* **Administrative Moderation Tools:** Toggle account access or completely purge violative profiles and their metadata instantly.

---

## 🛠️ Technical Highlights

* **Dynamic Slivers Layout:** Engineered the mobile details view utilizing `CustomScrollView` and structural `Slivers` to cleanly handle asset media headers across varying viewport aspect ratios.
* **Defensive Data Parsing:** Implemented zero-assumption data mapping in real-time Firestore streams, completely eliminating client app crashes caused by missing or null database properties.
* **Transactional Operations:** Leveraged Firestore atomic batches to securely bundle data purification tasks, allowing administrators to suspend or entirely purge records in a single network call.
* **Multi-Target Routing Architecture:** Configured platform-conditional initialization paths ($kIsWeb$) to safely route web traffic into administrative workspaces while sandboxing students into standard native authentication channels.

---

## 🧰 Tech Stack

* **Frontend / Cross-Platform:** Flutter, Dart, Material 3 Widgets
* **Backend / Cloud Infrastructure:** Firebase Auth, Cloud Firestore (Security Rules & Atomic Batches)
* **State Management:** Provider Framework

---

## 🚀 Getting Started

### Prerequisites
* Flutter SDK (Latest Version)
* Dart SDK
* Firebase Account & CLI Tools
