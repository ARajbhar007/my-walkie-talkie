# Firebase Setup Guide for Walkie Talkie App

This guide will walk you through setting up Firebase for your iOS walkie-talkie application step by step.

## Table of Contents
1. [Create Firebase Account](#1-create-firebase-account)
2. [Create New Firebase Project](#2-create-new-firebase-project)
3. [Add iOS App to Project](#3-add-ios-app-to-project)
4. [Enable Firebase Services](#4-enable-firebase-services)
5. [Configure Security Rules](#5-configure-security-rules)
6. [Download Configuration Files](#6-download-configuration-files)
7. [Verify Setup](#7-verify-setup)
8. [Troubleshooting](#8-troubleshooting)

---

## 1. Create Firebase Account

### Step 1.1: Go to Firebase Console
- Open your web browser
- Navigate to: **https://firebase.google.com/**
- Click **"Get started"** button

### Step 1.2: Sign In with Google Account
- Click **"Sign in"** (top-right corner)
- Use your existing Google account or create a new one
- If you don't have a Google account:
  - Click "Create account"
  - Fill in your details
  - Verify your email address

### Step 1.3: Accept Terms
- Read and accept Firebase Terms of Service
- Click **"Go to console"**

---

## 2. Create New Firebase Project

### Step 2.1: Create Project
- In the Firebase Console, click **"Create a project"**
- You'll see a 3-step process:

#### Step 2.1.1: Project Name
```
Project name: walkie-talkie-app
```
- Enter: `walkie-talkie-app` (or any name you prefer)
- Note: This creates a unique Project ID like `walkie-talkie-app-12345`
- Click **"Continue"**

#### Step 2.1.2: Google Analytics (Optional)
```
Enable Google Analytics: [Toggle OFF for simplicity]
```
- **Recommended**: Turn OFF Google Analytics for now
- You can always enable it later
- Click **"Continue"**

#### Step 2.1.3: Create Project
- Click **"Create project"**
- Wait 30-60 seconds for project creation
- Click **"Continue"** when ready

### Step 2.2: Project Overview
You should now see the Firebase Console dashboard with:
- Project name: walkie-talkie-app
- Project ID: walkie-talkie-app-xxxxx
- Left sidebar with various Firebase services

---

## 3. Add iOS App to Project

### Step 3.1: Add iOS App
- In the project overview, click the **iOS icon** (looks like `</>`iOS)
- If you don't see it, click **"Add app"** → **iOS**

### Step 3.2: Register iOS App
Fill in the following information:

```
iOS bundle ID: com.yourcompany.walkietalkie
App nickname: Walkie Talkie
App Store ID: (leave blank for now)
```

**Important Bundle ID Notes:**
- Use reverse domain notation
- Replace `yourcompany` with your name/company
- Examples:
  - `com.johnsmith.walkietalkie`
  - `com.mycompany.walkietalkie`
  - `com.student.walkietalkie`
- **Remember this Bundle ID** - you'll need it in Xcode later

### Step 3.3: Continue Registration
- Click **"Register app"**

---

## 4. Enable Firebase Services

You need to enable two main Firebase services for the walkie-talkie app:

### Step 4.1: Enable Realtime Database

#### Navigate to Realtime Database:
- In the left sidebar, click **"Realtime Database"**
- Click **"Create database"**

#### Choose Database Location:
```
Database location: [Choose closest to your location]
- United States: us-central1
- Europe: europe-west1
- Asia: asia-southeast1
```

#### Set Security Rules:
- Select **"Start in test mode"** for now
- Click **"Enable"**

**What this does:**
- Creates a real-time JSON database
- Allows read/write access for 30 days (test mode)
- Stores message metadata and channel information

#### Verify Database Creation:
You should see:
```
https://walkie-talkie-app-xxxxx-default-rtdb.firebaseio.com/
```
- Note down this URL - it's your database URL

### Step 4.2: Enable Cloud Storage

#### Navigate to Storage:
- In the left sidebar, click **"Storage"**
- Click **"Get started"**

#### Set Security Rules:
- Select **"Start in test mode"**
- Click **"Next"**

#### Choose Storage Location:
```
Storage location: [Same as database location]
```
- Click **"Done"**

**What this does:**
- Creates cloud storage for audio files
- Allows upload/download for 30 days (test mode)
- Stores the actual voice recordings

#### Verify Storage Creation:
You should see:
```
gs://walkie-talkie-app-xxxxx.appspot.com
```

---

## 5. Configure Security Rules

For development and testing, we'll use permissive rules. **Change these for production!**

### Step 5.1: Configure Realtime Database Rules

#### Go to Database Rules:
- Click **"Realtime Database"** in sidebar
- Click **"Rules"** tab
- Replace the default rules with:

```json
{
  "rules": {
    "channels": {
      "$channelId": {
        "messages": {
          ".read": true,
          ".write": true,
          ".indexOn": ["timestamp"],
          "$messageId": {
            ".validate": "newData.hasChildren(['senderId', 'senderName', 'audioURL', 'timestamp', 'channelId'])"
          }
        },
        "participants": {
          ".read": true,
          ".write": true
        }
      }
    }
  }
}
```

#### Publish Rules:
- Click **"Publish"**
- Confirm by clicking **"Publish"** again

**What these rules do:**
- Allow anyone to read/write to channels
- Validate message structure
- Add indexing for better performance
- Allow participant tracking

### Step 5.2: Configure Storage Rules

#### Go to Storage Rules:
- Click **"Storage"** in sidebar
- Click **"Rules"** tab
- Replace the default rules with:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /audio/{audioId} {
      allow read, write: if true; // Allow all for testing
    }
    match /audio/{userId}/{audioId} {
      allow read, write: if true; // Allow all for testing
    }
  }
}
```

#### Publish Rules:
- Click **"Publish"**

**What these rules do:**
- Allow anyone to upload/download audio files
- Support both flat and user-organized file structure
- **Warning**: Very permissive - change for production!

---

## 6. Download Configuration Files

### Step 6.1: Download GoogleService-Info.plist

#### Method 1: From App Registration Flow
If you just added the iOS app:
- You should see **"Download GoogleService-Info.plist"**
- Click **"Download GoogleService-Info.plist"**
- Save the file to your computer

#### Method 2: From Project Settings
If you missed it:
- Click the **gear icon** ⚙️ next to "Project Overview"
- Select **"Project settings"**
- Scroll down to **"Your apps"** section
- Find your iOS app
- Click **"GoogleService-Info.plist"** download button

### Step 6.2: Verify Configuration File

Open the downloaded `GoogleService-Info.plist` file in a text editor and verify it contains:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>API_KEY</key>
    <string>AIzaSyC...</string>
    <key>GCM_SENDER_ID</key>
    <string>123456789</string>
    <key>PROJECT_ID</key>
    <string>walkie-talkie-app-xxxxx</string>
    <key>BUNDLE_ID</key>
    <string>com.yourcompany.walkietalkie</string>
    <key>DATABASE_URL</key>
    <string>https://walkie-talkie-app-xxxxx-default-rtdb.firebaseio.com/</string>
    <key>STORAGE_BUCKET</key>
    <string>walkie-talkie-app-xxxxx.appspot.com</string>
    <!-- More keys... -->
</dict>
</plist>
```

**Important Fields to Check:**
- `PROJECT_ID`: Should match your Firebase project
- `BUNDLE_ID`: Should match what you entered
- `DATABASE_URL`: Should point to your realtime database
- `STORAGE_BUCKET`: Should point to your storage bucket

### Step 6.3: Replace Placeholder File

Now replace the placeholder file in your project:

1. **Navigate to your project folder:**
   ```bash
   cd WalkieTalkie/Sources/WalkieTalkie/
   ```

2. **Backup original (optional):**
   ```bash
   mv GoogleService-Info.plist GoogleService-Info.plist.backup
   ```

3. **Copy your downloaded file:**
   - Copy your downloaded `GoogleService-Info.plist`
   - Paste it into `WalkieTalkie/Sources/WalkieTalkie/`
   - Replace the existing placeholder file

---

## 7. Verify Setup

### Step 7.1: Test Database Connection

#### Using Firebase Console:
1. Go to **Realtime Database** in Firebase Console
2. Click on **Data** tab
3. You should see the root node `{}`
4. Try adding test data:
   ```json
   {
     "test": "hello world"
   }
   ```

### Step 7.2: Test Storage Connection

#### Using Firebase Console:
1. Go to **Storage** in Firebase Console
2. Click on **Files** tab
3. Try uploading a test file
4. Verify it appears in the storage bucket

### Step 7.3: Check Service Status

In the Firebase Console, verify all services show as active:

```
✅ Realtime Database: Active
✅ Storage: Active
✅ iOS App: Registered
```

---

## 8. Troubleshooting

### Common Issues and Solutions:

#### Issue 1: "Project already exists"
**Symptoms:** Error when creating project
**Solution:**
- Try a different project name
- Add numbers or unique identifier
- Example: `walkie-talkie-app-2024`

#### Issue 2: "Bundle ID already in use"
**Symptoms:** Error when registering iOS app
**Solution:**
- Use a unique bundle ID
- Add your name: `com.yourname.walkietalkie`
- Check if you already have an app with this ID

#### Issue 3: "GoogleService-Info.plist not found"
**Symptoms:** Download button not working
**Solution:**
1. Go to Project Settings ⚙️
2. Scroll to "Your apps"
3. Click the iOS app
4. Download the config file again

#### Issue 4: "Permission denied" errors
**Symptoms:** Can't read/write to database or storage
**Solution:**
1. Check if services are enabled
2. Verify security rules are published
3. Make sure rules allow access (test mode)

#### Issue 5: "Invalid configuration"
**Symptoms:** App crashes or won't connect
**Solution:**
1. Verify GoogleService-Info.plist is correctly placed
2. Check bundle ID matches exactly
3. Ensure all required keys are present

### Getting Help:

#### Firebase Console URLs for Your Project:
```
Project Overview: https://console.firebase.google.com/project/YOUR_PROJECT_ID
Database: https://console.firebase.google.com/project/YOUR_PROJECT_ID/database
Storage: https://console.firebase.google.com/project/YOUR_PROJECT_ID/storage
```

#### Firebase Documentation:
- General Setup: https://firebase.google.com/docs/ios/setup
- Realtime Database: https://firebase.google.com/docs/database/ios/start
- Cloud Storage: https://firebase.google.com/docs/storage/ios/start

#### Debug Steps:
1. **Check Internet Connection**
2. **Verify Firebase Console Access**
3. **Confirm Project ID matches**
4. **Test with Firebase Console first**
5. **Check iOS Simulator vs Device**

---

## Next Steps

After completing this Firebase setup:

1. ✅ **Firebase Services**: Realtime Database and Storage enabled
2. ✅ **Configuration File**: GoogleService-Info.plist downloaded and placed
3. ✅ **Security Rules**: Basic permissive rules for testing
4. 📱 **Next**: Set up Xcode project and integrate Firebase SDK

Your Firebase backend is now ready to support real-time voice communication for your walkie-talkie app!

---

## Security Note for Production

**⚠️ Important:** The security rules we set up are very permissive and suitable only for development/testing. For a production app, implement:

1. **Authentication**: Use Firebase Auth to identify users
2. **User-based Rules**: Restrict access based on authenticated users
3. **Rate Limiting**: Prevent abuse and excessive usage
4. **Data Validation**: Stricter validation of message structure
5. **Monitoring**: Set up alerts for unusual activity

Example production rules will be covered in a separate production deployment guide.
