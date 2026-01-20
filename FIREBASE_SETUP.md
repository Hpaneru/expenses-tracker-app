# Firebase Setup Instructions

## Prerequisites
- Firebase project created (✓ Already done)
- FlutterFire CLI installed (✓ Already done)

## Steps to Complete Firebase Integration

### 1. Login to Firebase
```bash
firebase login
```

### 2. Configure FlutterFire
Run this command in your project root:
```bash
flutterfire configure
```

This will:
- Prompt you to select your Firebase project
- Automatically generate `firebase_options.dart`
- Register your iOS and Android apps
- Download configuration files

**Select your existing Firebase project when prompted.**

### 3. iOS Configuration (Additional Steps)

After running `flutterfire configure`, you need to update the iOS Runner:

1. Open `ios/Runner.xcodeproj` in Xcode
2. In Project Navigator, select "Runner"
3. Go to "Signing & Capabilities"
4. Set your **Bundle Identifier** (e.g., `com.yourname.expensestracker`)
5. Set your **Team**

### 4. Android Configuration (Additional Steps)

The configuration is mostly automatic, but verify:

1. Check `android/app/build.gradle.kts` has correct `applicationId`
2. Update if needed to match your package name

### 5. Build IPA for Firebase App Distribution

#### For iOS:

1. **Create ExportOptions.plist** (if not exists):
   Create `ios/Runner/ExportOptions.plist`:
   ```xml
   <?xml version="1.0" encoding="UTF-8"?>
   <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
   <plist version="1.0">
   <dict>
       <key>method</key>
       <string>ad-hoc</string>
       <key>teamID</key>
       <string>YOUR_TEAM_ID</string>
       <key>compileBitcode</key>
       <false/>
       <key>uploadBitcode</key>
       <false/>
       <key>uploadSymbols</key>
       <true/>
   </dict>
   </plist>
   ```
   
   Replace `YOUR_TEAM_ID` with your Apple Developer Team ID.

2. **Build IPA**:
   ```bash
   flutter build ipa --release --export-options-plist=ios/Runner/ExportOptions.plist
   ```

3. **Upload to Firebase App Distribution**:
   ```bash
   firebase appdistribution:distribute build/ios/ipa/*.ipa \
     --app YOUR_IOS_APP_ID \
     --groups testers \
     --release-notes "Initial release"
   ```

#### For Android:

1. **Build APK/AAB**:
   ```bash
   # For APK
   flutter build apk --release
   
   # For App Bundle (recommended)
   flutter build appbundle --release
   ```

2. **Upload to Firebase App Distribution**:
   ```bash
   # For APK
   firebase appdistribution:distribute build/app/outputs/flutter-apk/app-release.apk \
     --app YOUR_ANDROID_APP_ID \
     --groups testers \
     --release-notes "Initial release"
   
   # For AAB
   firebase appdistribution:distribute build/app/outputs/bundle/release/app-release.aab \
     --app YOUR_ANDROID_APP_ID \
     --groups testers \
     --release-notes "Initial release"
   ```

### 6. Get Firebase App IDs

After running `flutterfire configure`, you can find your app IDs in:
- Firebase Console → Project Settings → Your apps
- Or in `firebase_options.dart` (look for `appId`)

### 7. Create Tester Groups (Optional)

In Firebase Console:
1. Go to App Distribution
2. Click "Testers & Groups"
3. Create a group called "testers"
4. Add tester emails

## Quick Commands Reference

```bash
# Configure Firebase (run this first)
flutterfire configure

# Build iOS IPA
flutter build ipa --release --export-options-plist=ios/Runner/ExportOptions.plist

# Build Android APK
flutter build apk --release

# Build Android App Bundle
flutter build appbundle --release

# Distribute iOS to Firebase
firebase appdistribution:distribute build/ios/ipa/*.ipa --app YOUR_IOS_APP_ID --groups testers

# Distribute Android APK to Firebase
firebase appdistribution:distribute build/app/outputs/flutter-apk/app-release.apk --app YOUR_ANDROID_APP_ID --groups testers
```

## Notes

- For iOS, you'll need a valid provisioning profile and certificate
- For ad-hoc distribution, add tester device UDIDs to your provisioning profile
- Firebase App Distribution requires Firebase CLI: `npm install -g firebase-tools`
- Run `firebase login` before distribution commands

## Troubleshooting

### iOS Signing Issues
- Ensure you have a valid Apple Developer account
- Check that your provisioning profile includes all tester devices
- Verify Bundle ID matches in Xcode and provisioning profile

### Android Issues
- If build fails, run `flutter clean` and rebuild
- Check that `applicationId` in `build.gradle.kts` is unique

### Firebase CLI Not Found
```bash
npm install -g firebase-tools
firebase login
```
