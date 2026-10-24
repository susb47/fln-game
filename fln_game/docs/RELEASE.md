# Releasing to Google Play

Step by step, on Windows 11 in VS Code's terminal. Do steps 1 to 3 once.

## 1. Choose the final app ID (once, before the first upload)
The app ID can never change after the first upload. It is now `bd.fln.fln_game`.
Pick the final one from the company's web domain, written backwards, e.g. `com.dhaap.shongkhardwip`.
Change it in `android/app/build.gradle.kts` (`applicationId = "..."`). Leave `namespace` as it is.

## 2. Make your upload key (once)
In a terminal (Android Studio ships `keytool`; if it isn't found, use the full path
`"C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe"`):

```
keytool -genkey -v -keystore C:\dev\keys\fln-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

It asks for a password and your name/organisation. **Back up `fln-upload.jks` and the password in two safe
places** (for example a USB stick and a password manager). Never put it inside the project folder,
never email it, never upload it to GitHub.

## 3. Tell the build where the key is (once)
Create `android/key.properties` (it is ignored by git):

```
storePassword=YOUR_PASSWORD
keyPassword=YOUR_PASSWORD
keyAlias=upload
storeFile=C:/dev/keys/fln-upload.jks
```

Without this file, release builds are signed with the debug key and Play will refuse them.

## 4. Each release
1. Raise the version in `pubspec.yaml`: `version: 1.0.1+2` (the number after `+` must go up every upload).
   Also update `Brand.version` in `lib/brand.dart`.
2. Run the checks: `flutter test`
3. Build: `flutter build appbundle --release`
4. The file to upload: `build\app\outputs\bundle\release\app-release.aab`
5. In Play Console: Testing > Closed testing (first time) or Production > Create new release > upload the `.aab`.
   Turn on **Play App Signing** when asked (Google keeps the final signing key; you keep the upload key).

## 5. Before the first production release
- Personal developer account: a closed test with **at least 12 testers for 14 days in a row** is required
  before you can apply for production. Start it as early as possible.
- Fill in App content: privacy policy URL, ads (no), target audience (6–8, 9–12), content rating,
  data safety. Answers are in `docs/store/LISTING.md`.
- Store listing text, icon, feature graphic and screenshots are in `docs/store/`.
- Fill in `lib/brand.dart`: company name, contact email, privacy policy address.

## Testing on a phone without Play
`flutter build apk --release --split-per-abi`, then install
`build\app\outputs\flutter-apk\app-arm64-v8a-release.apk`.
