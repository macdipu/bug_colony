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
2. Create `config/prod.json` from `config/dev.json` (gitignored), with
   `FLAVOR` set to `prod`. The MVP has no ads (owner, 2026-12-19); if ads
   come later, real ad ids live only in prod.json and dev keeps Google
   test ids.
3. `bash scripts/build_release.sh` runs all checks and builds
   `build/app/outputs/bundle/release/app-release.aab` (obfuscated, debug
   symbols in `build/symbols`; keep them for crash stack traces).

Without `android/key.properties`, release builds are signed with the debug
key: fine for sideloading tests, rejected by Play.

## Closed testing (M8.4)

1. Play Console, create the app: name Bug Colony, game, free.
2. Store listing: copy the text, contact and privacy URL from
   `docs/store/listing.md`; graphics from the checklist there. The privacy
   URL works once GitHub Pages serves `/docs` from `main`.
3. App content:
   - Privacy policy: the URL above.
   - Ads: no.
   - Data safety: no data collected, no data shared (the play log and
     saves stay on the device; the APK asks for no permissions).
   - Target audience: 13 and over, as the privacy policy says.
   - Content rating questionnaire: mild cartoon conflict between insects,
     no blood, no user interaction, no purchases.
4. Testing, Closed testing: create a track, add testers by email list,
   upload `app-release.aab`, roll out.
5. Read the pre-launch report (device crashes, screenshots, accessibility)
   and Android vitals (crash-free users, ANRs) after testers play; fix and
   upload a new build number.
6. Before production, retake the store screenshots on a real phone:
   `bash scripts/store_shots.sh <device>`.
