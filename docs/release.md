# Release builds

## One-time: upload key

Create the upload keystore outside the repo and never commit it:

```
keytool -genkey -v -keystore ~/keys/bug_colony_upload.jks -keyalg RSA \
  -keysize 2048 -validity 10000 -alias upload
```

Create `android/key.properties` (gitignored):

```
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=C:/Users/<you>/keys/bug_colony_upload.jks
```

Keep a backup of the keystore and passwords somewhere safe. Play App
Signing holds the app signing key; this upload key can be reset through
Play Console if lost, but that takes days.

## Each release

1. Bump `version:` in `pubspec.yaml` (`1.2.0+12`: name + build number;
   the build number must grow every upload).
2. Create `config/prod.json` from `config/dev.json` (gitignored). Dev
   builds use Google test ad ids only; real ids live only in prod.json.
3. `bash scripts/build_release.sh` runs all checks and builds
   `build/app/outputs/bundle/release/app-release.aab` (obfuscated, debug
   symbols in `build/symbols`; keep them for crash stack traces).

Without `android/key.properties`, release builds are signed with the debug
key: fine for sideloading tests, rejected by Play.
