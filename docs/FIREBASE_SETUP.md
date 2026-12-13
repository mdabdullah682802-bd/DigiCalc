# Firebase Setup Guide for DigiCalc

DigiCalc works offline-first out of the box in **Local / Demo Mode**. Follow these steps to enable Firebase Authentication, Cloud Firestore sync, Storage, Messaging, Analytics, and Crashlytics:

1. Create a project in the [Firebase Console](https://console.firebase.google.com/).
2. Register an Android app with package name `com.digicalc.app`.
3. Download `google-services.json` and place it at:
   `android/app/google-services.json` (this file is git-ignored).
4. Enable **Email/Password** in Firebase Authentication.
5. Create a **Cloud Firestore** database and deploy `firebase/firestore.rules`:
   ```bash
   firebase deploy --only firestore:rules,storage:rules
   ```
6. Never commit `google-services.json`, `firebase_options.dart`, or service account keys to GitHub.
