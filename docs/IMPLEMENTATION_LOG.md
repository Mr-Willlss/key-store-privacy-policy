# Keystore implementation log

Updated: 2026-11-26 (Africa/Lagos)

## Goals

- Keep the encrypted local clipboard archive usable offline, and offer opt-in cloud synchronization through Supabase.
- Make saved text available on Android and a signed-in web archive.
- Preserve edited formatting where formats support it and export PDF, DOCX, and TXT.
- Improve keyboard hit accuracy and keep changes traceable.

## Decisions

- Room remains the local archive. Clipboard content is encrypted with Android Keystore before it is saved.
- Sync requires Google sign-in, explicit user opt-in, and a network connection. WorkManager retries transient errors.
- Cloud content is sent over HTTPS and protected with per-user Supabase RLS and provider encryption at rest. It is not end-to-end encrypted.
- Password-like and otherwise sensitive entries are excluded from cloud sync.
- Local records remember their cloud account owner to avoid sending pending edits between accounts on a shared device.
- The static web archive uses the Supabase publishable key and user JWT; it never uses a service-role key.

## Progress — 2026-11-26

- Created Supabase project `Keystore Cloud` in `eu-west-1` (ref `ggrohhhnmcakcrmojrjs`) after approval of the $0/month quote.
- Added `clipboard_entries` with owner-scoped RLS, rich text metadata, sync IDs, and authenticated CRUD grants only. Security advisor reports no lints.
- Added Android Google Credential Manager token exchange, encrypted Supabase session storage, opt-in sync, connected-network background jobs, account ownership, last-write-wins conflict checks, and deletion tombstones.
- Added web archive sign-in, search, edit, favorite, trash/restore, copy, rich HTML copy when available, TXT export, and print-to-PDF.
- Added Android PDF, DOCX, and TXT exports from the existing rich text editor.
- Improved keyboard hit testing so the small gaps between character keys resolve to the nearest character key.
- Updated local privacy disclosures, README, website, and Google OAuth setup instructions.
- Published the Keystore home page, Google sign-in web archive entry point, and updated privacy policy to the existing public GitHub Pages site: `https://mr-willlss.github.io/key-store-privacy-policy/`.
- Raised the Android minimum from API 23 to API 24 because the supported Google Credential Manager identity library requires API 24.

## Remaining

1. Configure Google web and Android OAuth clients, package/SHA-1 fingerprints, Supabase Google provider secret, and allowed web redirects.
2. Finish a clean Android build, fix compile issues, and install the APK on a physical device.
3. Verify account isolation, login, opt-in sync, offline retry, edits/conflicts, deletes, and sensitive-entry exclusion.
4. Configure `https://mr-willlss.github.io/key-store-privacy-policy/web/` and its origin in Supabase Auth and Google OAuth redirect allow-lists.
5. Validate PDF/DOCX in common readers; web-side DOCX export still needs implementation.
6. Review keyboard comfort across device sizes and orientations.
7. Complete release privacy/data-safety details, including developer contact information.

## Verification so far

- Supabase project is healthy; migrations, schema, policies, and grants were inspected live.
- Live table check confirms `public.clipboard_entries` exists with RLS enabled (0 rows before the first signed-in sync).
- GitHub Pages responds 200 for the home page and `/web/` archive; account sign-in will work after Google OAuth is configured.
- No Android build, Google OAuth login, or physical-device validation has completed.
- The first SDK archive transfer failed its published SHA-256 check and showed a decompression error. It is not being used; a clean download is underway.

## Progress — 2026-11-27

- Corrected this checkout's local Android SDK path to `E:/ksdk`.
- Built the debug APK successfully with Gradle outputs redirected to the Windows user temp directory because Kapt writes under the E: project build directory fail with a Windows cyclic-redundancy error.
- Copied the installable debug APK to `release-artifacts/testers/Keystore-v0.3.8-cloud-sync-debug.apk` and installed it on the connected Android device. Android package manager confirms `com.keystore.clipboard` is installed.
- Ran `signingReport`; the debug SHA-1 is available for the Google Android OAuth client.
- Google sign-in is not yet ready: `GOOGLE_WEB_CLIENT_ID` is absent from local.properties, and the Web provider secret needs to be rotated and configured in Supabase. The APK therefore builds but cannot complete Google login yet.

## Remaining

1. Rotate the Web OAuth client secret exposed in the earlier screenshot; set the replacement secret in Supabase Google provider settings, with Web and Android client IDs listed (Web first).
2. Add the current Web client ID to local.properties as `GOOGLE_WEB_CLIENT_ID`, then rebuild the APK.
3. Verify Google login, cloud sync, account isolation, offline retry, edit conflicts, delete propagation, and sensitive-entry exclusion on device and web.
4. Finish Google/Supabase redirect and test-user settings; then validate the web archive login.
5. Validate PDF/DOCX exports and keyboard comfort across device sizes; finish release privacy/data-safety details.

## Verification — 2026-11-27

- `:app:assembleDebug` completed successfully using the temp-output Gradle init script.
- The debug APK is installed on a connected Android device; only installation is verified, not interactive sign-in or sync.
- Supabase table/policies and public website status were verified in the earlier setup pass.

## Progress — 2026-11-27 (Android sign-in configuration fix)

- The on-device sign-in message was caused by an empty `GOOGLE_WEB_CLIENT_ID` in local.properties. Added the Web client ID supplied in the earlier Google Cloud screenshot; the value remains only in the ignored local configuration file.
- Redirected both Gradle output and Kotlin persistent state to the Windows user temp directory to avoid E: cyclic-redundancy errors.
- Rebuilt and reinstalled `release-artifacts/testers/Keystore-v0.3.8-cloud-sync-debug.apk` (version 0.3.8, debug package `com.keystore.clipboard`). Device package manager confirms the updated version and the app launches.
- Added the APK SHA-256 to `release-artifacts/SHA256SUMS.txt`.
- Google sign-in has not yet been completed end-to-end. Supabase Google provider enablement/client IDs, the rotated provider secret, and user login remain to be confirmed.

## Remaining

1. Rotate the Web OAuth client secret exposed in the earlier screenshot and save the replacement only in Supabase. Confirm the Google provider has the Web client ID first and Android client ID second.
2. Try Google sign-in in the updated APK. If it fails after the configuration message is gone, capture the exact new error; do not share any secret.
3. Verify cloud sync, account isolation, offline retry, edits/conflicts, delete propagation, and sensitive-entry exclusion on Android and web.
4. Validate PDF/DOCX output and keyboard comfort, then finish release privacy/data-safety details.

## Progress � 2026-11-27 (web editor and export feedback)

- Updated the signed-in web archive to show a �Choose a saved clip� prompt by default. The editor opens only when the user chooses a saved entry or taps **New text**; sign-out, trash-mode changes, and deleting/restoring an item close and clear it.
- Web TXT export is guarded against empty content. Print/PDF hides interface labels, editor heading, actions, placeholder text, and empty fields, leaving the user-entered title (when present) and body text.
- Android PDF and DOCX exporters no longer insert a generic �Keystore document� heading when the user has not entered a title. A provided title remains included; TXT remains body-only.
- `:app:assembleDebug` succeeded. Installed the refreshed debug APK on the connected device and launched the app. The APK is at `release-artifacts/testers/Keystore-v0.3.8-cloud-sync-debug.apk`; SHA-256 is recorded in `release-artifacts/SHA256SUMS.txt`.
- Google sign-in still needs an Android OAuth client in the same Google Cloud project as the Web client: package `com.keystore.clipboard` and debug signing SHA-1 `29:FC:D6:02:DB:0E:B5:22:37:8F:E5:05:50:6F:88:05:8F:7B:84:E9`. Error `[28444]` is consistent with that Android OAuth client being absent or registered against a different package/fingerprint. Interactive sign-in was not verified on-device in this build session.

## Remaining

1. Create/verify the Android OAuth client with the package and SHA-1 above in the same Google Cloud project as the Web client, and ensure its OAuth consent screen permits the signing-in account.
2. Re-test Android Google sign-in and verify cloud sync between the phone and web archive.
3. Validate web print/PDF and Android PDF/DOCX/TXT files in readers; confirm only user-provided title and body appear.
4. Continue sync/conflict/offline and keyboard comfort verification before release.

## Progress � 2026-11-27 (clip actions and shared editor expansion)

### Goal
Make home-screen clip actions usable, open a clip directly into its editor, and add document-scoped rich formatting, presets, and document import on Android and web.

### Plan
- Wire home-row star and overflow actions to favorite, copy, editor, and trash operations; route a row tap straight to that clip�s editor.
- Extend the existing rich-text range format (already synced in `rich_text_spans`) for text color and paragraph alignment/spacing so formatting is tied to one clip and round-trips between Android and web.
- Add practical system font choices, size/color/alignment/spacing controls, plus explicit per-document preset application and supported TXT/DOCX import.
- Add equivalent web controls and import/export behavior; preserve plain text and current data fields for backwards compatibility.

### Progress
- Confirmed the home clip row�s star and overflow icons were not buttons. Archive list cards already opened their editor and favorite had a working handler.
- Android editor already supported selected-range bold/italic/underline, font family/size, and TXT/PDF/DOCX export. It did not yet persist alignment/color/spacing or offer presets/import.
- Implemented home recent-row tap to open the corresponding clip editor; star toggles favorite; overflow menu exposes open, copy-with-formatting, favorite, and trash actions.

### Remaining
- Implement and persist cross-platform text color and paragraph alignment/spacing.
- Add per-platform saved formatting presets and explicit apply-to-current-document behavior.
- Add TXT/DOCX import in Android and web, then verify supported files and formatting round-trip.
- Build/install and update the public web archive and project log.

## Progress — 2026-11-28 (clip actions and editor)

### Goal
Make clip actions work from the Android home screen and web archive, open clips directly in a rich text editor, and support document-scoped formatting and import/export.

### Plan
- Connect Android home row tap, favorite, and overflow actions to the archive/editor functions.
- Extend the existing synced rich text range format for inline style and paragraph alignment/spacing.
- Add editor controls and saved presets that apply only to a document when explicitly selected.
- Support TXT and DOCX import where text can be edited, and keep web controls aligned with Android.

### Progress
- Android recent clip tap opens its editor; star toggles favorite; overflow menu provides open, formatted copy, favorite, and trash.
- Android editor has font family/size/color, bold/italic/underline, left/center/right/justify, line spacing, local named presets, and TXT/DOCX import. DOCX import extracts editable text and does not preserve imported document formatting.
- Web archive now includes a rich editor with matching font/size/color/emphasis/alignment/spacing controls, per-browser named presets, TXT/DOCX import, selection-only text formatting, favorite and overflow clip actions, formatted copy, TXT export, and print/PDF.
- Per-document formatting is serialized in `rich_text_spans` and syncs with each clip. Preset definitions remain local to the device/browser and are not synced.
- Android DOCX export now includes inline text color and paragraph alignment/spacing. Web print styling now removes editor borders and padding.
- Node syntax check passed for the web module.
- Published the updated web archive and public project progress page to `https://mr-willlss.github.io/key-store-privacy-policy/`.

### Remaining
- Rebuild and install the updated Android APK. Gradle currently fails before compilation with `java.io.IOException: Unable to establish loopback connection`, even with offline and single-worker flags; no updated APK was produced in this pass.
- Verify Android OAuth sign-in and cross-device sync after the Android OAuth client is configured in Google Cloud and the Google provider credentials are set in Supabase.
- Verify editor round-trip, actions, import, and exports on a physical Android device and the published web archive. PDF and legacy DOC are not editable imports; DOCX imports plain text only.
- User-requested application of presets is per document; preset libraries do not yet synchronize across platforms.

- Follow-up diagnosis: direct Java and PowerShell loopback sockets work, but Gradle fails in Java 17's Windows WEPollSelector/PipeImpl loopback connector with java.net.SocketException: Invalid argument: connect; changing selector provider did not resolve it. ADB reports no connected Android devices, so installation was unavailable. The published web archive returned HTTP 200 after deployment.


## Progress — 2026-11-28 (hosted OAuth callback and mobile home)

- Added Android home sorting (recent, oldest, title), clipboard quick capture, and Saved/Starred/Settings navigation tied to the existing screens.
- Web Google sign-in now uses PKCE and a fixed hosted GitHub Pages callback; localhost preview redirects to the hosted site before sign-in.
- Supabase public Auth settings report Google enabled, but the redirect allow-list is empty. Add https://mr-willlss.github.io/key-store-privacy-policy/web/ under Authentication → URL Configuration → Redirect URLs.
- The Android build is still blocked before compilation by Java 17 Windows WEPollSelector/PipeImpl loopback connection failure. No Android device is connected for installation verification.


- GitHub Pages deployment verified with cache-busting URL; hosted page contains PKCE and the GitHub Pages callback. Published log records commit aa22b00.
- ADB detected the connected SM-S721B and installed/launched the latest existing local APK, v0.3.8 (built 2026-11-27). It predates the current Android source edits because Gradle still fails before compilation with the Java 17 Windows loopback selector error.


## Progress — 2026-11-28 (latest Android source installed and callback diagnosis)

- Fixed Kotlin compilation errors in MainActivity (withContext import, color sentinel check, and unspecified paragraph alignment).
- Built the current Android source through a temporary private GitHub Actions build repo because local Windows Gradle still fails during daemon startup. Downloaded the APK, re-signed it with the same local debug certificate as the existing install, and installed it in-place on the connected SM-S721B. Package version remains 0.3.8 (versionCode 20); the app activity launched. APK SHA-256: F17CEE215207B89FA760E5E03A39B33551A0A2E7DF52F7DFFE4BE3784C8ACEA2.
- Saved a copy at C:\Users\Samuel Williams\Downloads\Keystore-0.3.8-latest-source-debug.apk.
- The web archive is published and the deployed source specifies a hosted PKCE callback. The screenshot landing at localhost:3000 matches Supabase Site URL fallback; Auth settings report no redirect allow-list. Set Site URL and allow-list entry to https://mr-willlss.github.io/key-store-privacy-policy/web/.
- Remaining: complete Supabase dashboard URL change and retest sign-in; visually check the installed home/editor after the user unlocks the phone.


## Progress — 2026-11-28 (0.3.9 installed)

- Built the current Android source as version 0.3.9 (versionCode 21), re-signed with the existing debug certificate, and installed over the prior app on SM-S721B. Existing app data was preserved; MainActivity is running.
- APK: C:\Users\Samuel Williams\Downloads\Keystore-0.3.9-debug.apk. SHA-256: 836D86B7C80F8634978AEBEC51E79C3C643716824AC15776FF70E9DF05BF3970.
- After the user updated Supabase URL configuration, a fresh Google authorization request carried the hosted archive URL as its redirect target. Start a fresh sign-in at the hosted archive.
- Visual home-screen inspection remains after the user unlocks the phone; prior ADB screenshot showed the lock screen.


## Progress — 2026-11-28 (liquid glass Android navigation revision)

- Reworked the Android home to follow the supplied `keystore_liquid_glass_ui_redesign.html`: emerald gradient header, app icon and vault subtitle, New Clip and search controls, and rounded light content sheet. Removed the rotating promo carousel, Ready status pill, top Saved/Starred cards, and top settings gear.
- Redesigned the bottom dock as a pale translucent glass surface with a dark selected pill. Saved, Starred, and Settings route to their actual screens. Added the same dock to Saved and Starred archives so navigation remains usable there. Clip rows continue to open the existing text editor on tap.
- Bumped Android to version 0.4.0 / versionCode 22. The Windows Gradle invocation still fails before compilation with `Unable to establish loopback connection`, so the source was pushed to the configured private GitHub Actions build runner. The latest workflow run is pending; ADB currently sees the connected SM-S721B.
- Reference boundary: the Google Sites `/edit` link requires Google sign-in and could not be inspected in this session, so the implementation is based on the earlier supplied HTML preview. Validate the installed screen against that preview after install.
- Latest build succeeded in GitHub Actions run 46171673232 from source commit `ea81202270fd78dae620b8e8f71038dba8be4e0c`. Re-signed with the existing Android debug certificate and installed via ADB over the prior install. Package confirmed at version 0.4.0 / versionCode 22, preserving app data.
- APK saved at `C:\Users\Samuel Williams\Downloads\Keystore-0.4.0-debug.apk`. ADB launch command succeeded. The captured device display remained on the lock screen, so visual inspection of the redesigned screen is still pending device unlock.

## Progress — 2026-11-30 (app icon, glass navigation, OAuth diagnosis)

- Updated the main Keystore landing page and hosted web archive to use the same Keystore app icon as Android. Published Pages source commit `cbeae8b`; the hosted web archive returned HTTP 200 and contains the shared icon.
- Added Home to the Android bottom navigation. The four-tab dock now uses a translucent layered shell, a moving glossy selected pill, bright edge highlight, and shadow. Replaced the settings cards with translucent gradient glass cards and styled toggle rows to match. Saved, Starred, Settings, and Home route to their existing screens.
- Improved the Android sign-in error so Google developer-console error 28444 names the test app package and signing fingerprint. The app correctly uses the Web OAuth client as the Google ID-token audience. The supplied JSON identifies Google project `keystore-516011` and includes a client ID, but does not include package/certificate registration fields, so the file alone cannot prove the Android client is registered for this test build.
- Built version 0.4.1 / versionCode 23 from private build repo commit `6297c68`, signed with the existing debug certificate, and installed on SM-S721B with ADB. App data was preserved. APK: `C:\Users\Samuel Williams\Downloads\Keystore-0.4.1-debug.apk`. SHA-256: `37F2B22D75BF29C2FFA5BE13DB06132F64BCA5C3BC04610C1D10D376D1DE7639`.
- The Google Sites `/edit` preview still requires a signed-in Google browser and could not be inspected by the browser integration. Android screenshot capture after install remained on the lock screen, so a visual on-device check is still pending.
- Remaining sign-in setup: verify the Android OAuth client in Google Cloud uses package `com.keystore.clipboard` and SHA-1 `29:FC:D6:02:DB:0E:B5:22:37:8F:E5:05:50:6F:88:05:8F:7B:84:E9`; then in Supabase Google provider list the Web client ID first and the Android client ID after it. Web and Android remain separate OAuth clients in the same Google project and resolve to the same Supabase account.

## Progress — 2026-11-30 (Android sign-in diagnostics and sync controls)

### Goal
Fix the Android sign-in feedback, preserve local-only use, improve sync privacy controls, and keep the navigation accessible.

### Implemented in source
- Android sign-in failures now emit debug-build-only diagnostics with the exception category/message, while redacting email and bearer/JWT-shaped values. Account-picker cancellation is quiet. The app shows a short friendly error and no setup instructions or signing fingerprint.
- Added an item-level “Keep on this device only” menu action. Room database version 6 adds `isLocalOnly` through migration 5→6; turning local-only on removes a previously synced cloud copy, and turning it off queues that clip for upload.
- Added a “Pause sync” control; scheduled workers stop while paused. Existing local save/copy/editor behavior remains enabled.
- Concurrent updates retain a conflict copy of the older local version before the newer cloud version wins.
- Bottom navigation now displays icons only, keeps 58dp touch targets, and exposes tab names/selection to accessibility services.
- Bumped Android source version to 0.4.2 (versionCode 24).

### Account checks
- The supplied Google JSON is an Android OAuth client in project `keystore-516011`; its client ID is `341678088676-hcs6dqnkemgtp9ub7lmo5df1etevgl3m.apps.googleusercontent.com`. It does not encode the Android package or SHA-1, so those must be verified in Google Cloud.
- The app uses the separate Web client ID as Credential Manager's server client ID, as required by Supabase's Android guide. Supabase's public Auth settings endpoint confirms Google is enabled. The signed-in dashboard provider client-ID list could not be inspected from this environment.
- No Android device was connected, so there is no live Logcat entry to report; the next failed attempt on the new build will write a safe diagnostic to Logcat (`KeystoreAuth`).

### Verification and remaining work
- Existing unit tests were requested and attempted with Gradle 8.11.1. Gradle exits before compilation with `java.io.IOException: Unable to establish loopback connection`; no test result is available.
- The browser automation helper failed to start twice, so Google Cloud's package/SHA registration and Supabase's configured Google client-ID list are not verified here.
- E2E encryption is not implemented. The current cloud schema stores plaintext content behind HTTPS/RLS/provider encryption at rest. Cross-device E2EE needs an account recovery key or user-provided passphrase shared between devices; silently deriving a key from an account ID would not protect the content. Current copy remains explicit that cloud data is not E2E encrypted.
- The additional bundled font library and full glass treatment across all screens are not included in this incremental fix.
- Android source was not built or installed because local Gradle cannot start and there is no connected device.

### Follow-up — 2026-11-30 verification
- Corrected the Credential Manager exception type based on AndroidX API and changed the suspend DAO call to compile correctly.
- Remote GitHub Actions run `46430902538` passed `:app:testDebugUnitTest` and `:app:assembleDebug` from source commit `8319a54a29c86c26dbf39f836465cab4a367f453`.
- Signed the resulting 0.4.2 APK with the existing debug keystore (SHA-1 `29:FC:D6:02:DB:0E:B5:22:37:8F:E5:05:8F:7B:84:E9`) and installed over 0.4.1 with `adb install -r`, preserving app data. Device package reports versionCode 24 / versionName 0.4.2. APK: `C:\Users\Samuel Williams\Downloads\Keystore-0.4.2-debug.apk`; SHA-256 `913DCF3C45EDBCBF3B48E58B9EBF4E8B83F3FCFFA5B7E38C1866E3997564CCE0`.
- The specific Google 28444 cause still cannot be confirmed until a sign-in attempt is made on this build and the resulting `KeystoreAuth` diagnostic is read. Google Cloud Android package/SHA registration and the Supabase provider's client ID list remain dashboard checks.

### Follow-up — Android Google sign-in client-ID fix (2026-11-30)
- Compared the Android build's `GOOGLE_WEB_CLIENT_ID` with the Web OAuth client shown in Google Cloud and Supabase. The Android configuration and CI workflow each contained a malformed Web client ID; Google Cloud's Android client, package (`com.keystore.clipboard`), SHA-1 certificate, and Supabase provider client-ID list were already correct.
- Corrected the ID in `local.properties` and the private build workflow, preserving Supabase's nonce validation. Bumped to version 0.4.3 / versionCode 25.
- GitHub Actions run `46436189923` passed unit tests and APK assembly. Signed with the existing debug certificate (SHA-1 `29:FC:D6:02:DB:0E:B5:22:37:8F:7B:84:E9`) and installed with `adb install -r`; device now reports versionCode 25 / versionName 0.4.3. Existing app data was preserved. APK: `C:\Users\Samuel Williams\Downloads\Keystore-0.4.3-debug.apk`.
- Remaining verification: the updated APK is installed and launched. A user must complete Google account selection on the phone to exercise the interactive Credential Manager flow; then the `KeystoreAuth` Logcat entry can confirm the result.
- User confirmed on-device Google sign-in works in version 0.4.3 after selecting their account; the corrected Android Web client ID resolves the sign-in failure.

## Follow-up plan — 2026-12-01

### Phase 1 — baseline
Plan: verify the Android, web, Supabase-client, and test stacks; record every baseline available before new edits. Risk: the USB device and a local Gradle wrapper are currently unavailable, so interactive device metrics cannot be honestly measured.
Baseline: Android Kotlin/Jetpack Compose + Room + WorkManager, using a custom Supabase Auth/Data REST client; web is static HTML/CSS/JavaScript using `@supabase/supabase-js` and inline module code; 9 existing Kotlin unit-test files. The latest verified 0.4.3 APK is 30,251,596 bytes (28.85 MiB). GitHub Actions run `46436189923` passed unit tests and APK assembly before this follow-up. No phone is connected now; cold start, list frame drops, editor latency, keyboard appearance, and physical APK install checks are unavailable. The static web page has no bundled JS; it loads Supabase JS and Mammoth from esm.sh, so bundle size is not applicable. Lighthouse is not installed, so no baseline score is available.
Plan: make follow-up edits in the named feature branch and split Android and web commits where their repositories differ. Risk: the shared E: workspace returns Windows CRC errors when creating nested directories, and the site repository cannot create the requested nested branch ref; changes will be staged in healthy C: checkouts and copied back where possible.

### Phase 2 — Google sign-in (already completed)
Status: done before this follow-up. Root cause was a malformed Web OAuth client ID in Android local/CI configuration; Google Cloud package/SHA and Supabase client registrations were correct. Android 0.4.3 uses the corrected ID and the user confirmed Google sign-in succeeds on device. Exact earlier error: `[28444] Developer console is not set up correctly.` The debug APK signer SHA-1 is `29:FC:D6:02:DB:0E:B5:22:37:8F:E5:05:8F:7B:84:E9`.
## Progress — 2026-12-04 (navigation and web archive)

### Goal
Remove the floating dock’s square shadow and excessive bottom scroll space, and make the web archive easier to navigate with a visual language familiar from the Android app.

### Implemented
- Android dock outer elevation is now zero so its rounded surface does not cast a rectangular shadow. Home, Saved/Archive, Vault, and Settings scroll tails were reduced while retaining padding for the floating navigation.
- The web archive now has distinct Home, Saved, Starred, Vault, Settings, Recently deleted, and document editor views. The bottom navigation uses a compact floating pill, and the editor has a back action. Search and favorite filtering remain attached to the current archive view. Vault locking returns to Home.
- Web pages use white backgrounds, green accents, rounded panels, and mobile-style archive cards. The footer is hidden for signed-in views to avoid adding unnecessary scroll space.

### Verification
- Web module passes Node syntax checking and the page has unique element IDs.
- Android beta APK built successfully with Gradle 8.13 as version 0.5.7 / versionCode 39 and installed over the connected tester build. Existing local app data was preserved.
- The phone was locked during the last visual capture, so the latest dock appearance and scroll spacing still need an on-screen check after unlock. A headless browser screenshot did not produce an image, so the web layout has not had a visual rendering pass yet.

### Remaining
- Visually check the updated Android dock after unlocking the phone.
- Visually review the web archive in a browser before treating its presentation as fully verified.

## Progress — 2026-12-04 (mobile editor color and spacing)

### Goal
Show selected colors as colors instead of hexadecimal text, and lay out line-spacing choices horizontally on mobile.

### Implemented
- Replaced hexadecimal palette labels with named color swatches and changed the editor's Color control to show its selected color as a circular swatch.
- Replaced the vertical line-spacing dropdown with horizontal, swipe-scrollable choices. Alignment controls also scroll horizontally on narrow screens.
- Bumped the beta app to version 0.5.8 / versionCode 40.

### Verification
- Gradle `:app:assembleBeta` succeeded.
- Installed over the existing tester app with ADB; device reports versionCode 40 and versionName 0.5.8-tester.
- Captured the editor and color menu on the connected phone. The four spacing choices display side by side, and the palette shows colored circles with names rather than color codes.
## Follow-up plan — 2026-12-04 (brand, menus, web editor)

### Goal
Use the Keystore app logo on the web home card, prevent per-clip overflow menus from clipping or misfiring near the bottom of lists, and simplify the web editor controls while matching Android.

### Plan
- Replace the decorative web “K” tile with the existing app logo asset.
- Make Android clip menus open toward the available screen space and keep their final action reachable above system navigation; make web clip menus viewport-positioned so their last action is not clipped by archive panels or the bottom dock.
- Put web text alignment and line spacing behind clearly bordered controls, with alignment and spacing options grouped in their own popovers.
- Group TXT and PDF export actions under a bordered Export control; preserve the existing file/print actions.
- Build Android and inspect both UIs; publish the web changes after browser verification.

### Progress
- Located the “K” as a hero-card placeholder while the header already uses the Keystore image logo.
- Android menu is a Compose `DropdownMenu` anchored inside each row. The web menu is absolutely positioned inside overflow-clipped scroll cards, explaining why its bottom action can disappear.

### Remaining
- Implement the logo, robust menu positioning/dismissal, and compact web editor menus.
- Verify web interactions at the bottom of a long list and at mobile width; build/install Android and verify the overflow menu near the bottom of a list.
- Record results and any remaining limitations in the implementation log.
### Progress — implementation complete; verification in progress
- Replaced the web hero’s placeholder “K” with the same embedded Keystore logo image used in the header.
- Replaced per-card web menus with one fixed, viewport-positioned action menu outside the clipped list container. It opens above or below the three-dot trigger based on available space, stays above the bottom dock, and closes on outside click, Escape, list scroll, page scroll, resize, or data refresh.
- Bounded and slightly offset the Android row action dropdown so the final menu action stays within the available popup area.
- Grouped web alignment and line-spacing controls under bordered disclosures placed next to each other; grouped TXT/PDF actions under a bordered Export disclosure and gave the export actions their own borders.
- Bumped Android beta to 0.5.9 / versionCode 41.
### Verification — 2026-12-04
- Web inline JavaScript passed `node --check`; `git diff --check` passed in the publishing checkout.
- Android `:app:assembleBeta` completed successfully for version 0.5.9 / versionCode 41. The APK was installed over the tester app; ADB reported the new version.
- The web preview loaded in a browser and showed the Keystore image branding in the header. The preview was signed out, so the authenticated editor and overflow actions were not exercised end to end.
- ADB was connected, but the screen during the attempted menu check was a third-party browser page rather than Keystore. Android overflow-menu behavior therefore still needs direct in-app verification.

### Remaining
- Open a saved clip on the web and confirm the Alignment, Line spacing, and Export disclosures, including PDF/print and TXT download.
- Open the three-dot menu for the last visible clip on web and Android, and verify every action is visible and responds correctly.
- If an issue appears, capture it in this log and adjust the relevant web menu or Compose dropdown before the next release build.
- Published web update on GitHub Pages via commit `985c50b` (`Polish web editor controls and clip menus`). The hosted `/web/` page returned HTTP 200 and served the logo replacement plus the Alignment, Line spacing, and Export controls.

### Follow-up — web menu and Vault action
- Fixed the web overflow menu stacking by making the shared menu fixed-position with a high z-index; it is no longer clipped by the archive panel.
- Added Move to Vault. The browser validates the existing Vault passphrase verifier, encrypts the payload with the app's PBKDF2/AES-GCM v1 format, inserts an encrypted Vault record, then soft-deletes the source. If source removal fails, it reports that the original remains.
- Existing alignment, line spacing, and export disclosures remain in place.
- JavaScript syntax check and git diff whitespace check passed. Full signed-in click-through remains to be confirmed.

### Follow-up — 2026-12-05 web overflow menu
- Done: menu handler now guards non-element click targets, and menu stacking uses fixed viewport positioning outside the clipped list. Added a Move to Vault action that validates the existing passphrase verifier and encrypts with the compatible PBKDF2/AES-GCM format before soft-deleting the source.
- Checked: inline module passes Node syntax checking; git diff --check passes.
- Still to verify: signed-in click-through for open/copy/trash/Vault; menu visual positioning at the last row; live deployment refresh.
- Broader requests still open: keyboard tuning and safe area spacing; Android source-aware multi-select/merge; improve source categorization/icons across platforms; Vault credential change UI; Play Store signed release.


## Progress — 2026-12-05
### Done
- Raised keyboard bottom-row clearance from 16–18dp to 30dp above the system navigation inset to reduce the cramped bottom edge.
- Built beta APK successfully and saved it to Downloads as Keystore-keyboard-spacing-beta.apk for manual installation.
- Hardened web three-dot menu click target handling and previously published Move to Vault; menu Vault action encrypts with the existing PBKDF2/AES-GCM format after validating the verifier.
### Not done / next steps
- On-device keyboard comfort and autocorrect accuracy still require user typing feedback. Do not add an AI model; user explicitly deferred AI.
- Implement Android source-aware multi-select and merge, add source app branding in Android and web data, add Vault PIN/password change controls, and test the web menu in a signed-in session.
- Add app icons/favicon to both privacy site and archive if the root site's asset references are identified.
- Prepare Play Store release only after obtaining/confirming the upload signing key and Play Console application details; beta APK is not a Play upload bundle.


## Android follow-up — 2026-12-05
- Done: archive cards now show a human-readable source label from the captured source package (WhatsApp, Facebook, Instagram, Web, Messages, or app name). The Vault's Protect-a-saved-clip list now includes ordinary saved clips, not only clips detected as sensitive, so users can add non-sensitive text to Vault after unlock.
- Done: beta build 0.6.0 / versionCode 42 completed and was copied to Downloads as Keystore-0.6.0-source-label-beta.apk.
- Not done: app-specific logo image assets, multi-select/merge for same-source clips, direct row-menu Move to Vault, Vault credential-change settings, web-site favicon/logo update, and live browser interaction verification. Clipboard Android only exposes source app package when source apps populate clip metadata; package labeling cannot infer every app's origin.
- Keyboard bottom clearance remains at 30dp as previously changed; this build includes that existing adjustment.

### Connected-device check — 0.6.2
- Found the phone had previously been on `0.3.8-tester` (versionCode 20), which explains why its screen did not match the newer work. Installed build `0.6.2-tester` (versionCode 44) from `C:\Users\Samuel Williams\Downloads\Keystore-0.6.2-keyboard-resize.apk`.
- Live ADB screenshot confirms the app now opens the liquid-glass Keystore home with the current logo, search pill, clip list panel, privacy card, and centered three-action floating dock. No separate legacy XML layout is present under `app/src/main/res`; the main activity is Compose.
- Opened the search field and used the Keystore keyboard. The complete number row, alphabet rows, punctuation, space, and action keys were visible above the system gesture area. The bottom navigation dock hides while the keyboard is open, so it does not overlap the keyboard. Typing `teh` produced suggestions including `the`; this was a visual smoke check, not a full autocorrect quality assessment.
- Removed the unreachable legacy key-layout implementation earlier; `layoutKeys()` now routes to `layoutModernKeys()` only. `MainActivity` uses `adjustResize` and each floating dock is suppressed while the IME is visible.
- Still open: same-source multi-select/merge on Android, source-app icon rendering (Android API source metadata is not guaranteed by every source app), and remaining menu/Vault actions listed above. These were not represented as complete by this device check.


## Follow-up — 2026-12-05 keyboard clearance, source metadata, and web actions

### Goal
Keep the custom keyboard clear of Android's keyboard-switch/dismiss controls, make the archive source-aware on web, keep deletes synchronized, and repair the web clip action popup.

### Done
- Changed the keyboard's default height to be based on the installed device's screen height and captured that value once so it remains available in the preference getter. Existing user-selected height settings remain respected.
- Increased bottom-row clearance from 68dp to 88dp above Android's navigation controls.
- Added the idempotent migration `supabase/migrations/202612050001_source_app.sql` and applied it in the Keystore Cloud Supabase project. The SQL editor returned “Success. No rows returned.”
- Moved the shared web clip menu to `document.body` when opening it. The menu can now use viewport coordinates outside the blurred archive card and won't be clipped by a glass/backdrop-filter ancestor.
- Reviewed cross-device deletion flow: web “Move to trash” updates `is_deleted` and `updated_at`; Android imports newer cloud rows, including that flag, and hides them from Saved. Android hard-delete tombstones delete the matching cloud row. These paths are present; end-to-end deletion between two signed-in devices still needs a live network test.
- Built beta `0.6.4` / versionCode 46 and installed it over `com.keystore.clipboard.tester` without clearing local app data. ADB reports `0.6.4-tester`, versionCode 46. The phone is on the home screen with the custom keyboard displayed; all keys are visible and the bottom row is lifted above the system keyboard controls.

### Verification
- Gradle `:app:assembleBeta` succeeded. The first attempt exposed an invalid captured-context reference in the copied responsive-height code and Kotlin cache entries from the E: checkout; both were corrected by capturing the default height once and using a fresh, non-incremental C: build cache.
- Inline web module passed `node --check` after the menu adjustment.
- Installed APK: `C:\Users\Samuel Williams\Downloads\Keystore-0.6.4-beta.apk`.

### Still open
- Publish the web popup adjustment and verify its visible position and actions in the authenticated hosted archive.
- Test web trash -> Android and Android delete -> web on a second online signed-in device; current code implements the data paths, but this has not been exercised end to end here.
- Detecting source remains limited to package metadata supplied by the Android source app. Some apps omit it; those clips stay “Unknown source” and cannot be merged as same-source clips.
- Large-screen/tablet layout needs a second-device visual check. Responsive defaults use screen metrics and key rows are width-based, but only the connected phone was available for visual verification.
- No AI model was added. Before implementation, compare (1) on-device Gemini Nano/AICore on supported devices only, which limits availability and may require model readiness/download, and (2) the current offline dictionary/personalization route, which works broadly but has weaker context prediction. A cloud model would send typing context off device. Get the user's preference before adding an AI model.
- A Google Play upload build is not part of this beta APK; a signed Play AAB needs the release signing credentials and Play Console setup.

### Follow-up — hosted archive and test build retention — 2026-12-05
- Confirmed the hosted archive at `https://mr-willlss.github.io/key-store-privacy-policy/web/` returns HTTP 200 and now serves commit `a1211ec`, including source badges, same-source multi-select/merge, the body-level overflow menu, and Move to Vault.
- Confirmed the authenticated page renders Home and the Saved navigation entry. A live click-through of Saved could not be completed because the Windows UI automation tool detected concurrent user input before accepting the click; no archive data was changed by this check.
- Copied the pre-redesign tester artifact `Keystore-v0.3.7-tester.apk` to Downloads as `Keystore-0.3.7-stable-pre-redesign.apk`, next to `Keystore-0.6.4-beta.apk`.
- Could not remove the older Keystore APKs from Downloads: the local command policy rejected `Remove-Item` even when restricted to explicitly named APK files. The two intended builds are present, but older APKs still remain until that policy permits cleanup.
- The 0.6.4 beta remains the latest successful beta build and was installed previously over the tester app without clearing local data. No new install was run in this follow-up.
- Still not verified end to end: delete propagation across two separate signed-in devices, live web menu action execution, larger tablet layout, and linguistic quality of autocorrection/prediction. Source package labels also depend on Android clipboard metadata supplied by the originating app.
- AI remains a discussion-only decision. No model was added. The current offline dictionary and prediction path should be evaluated on-device first; discuss model support, download size, supported-device coverage, and privacy before selecting an AI approach.

## Follow-up — 2026-12-05 web archive action failure

### User report
The hosted archive's three-dot action menu and other controls did not respond; user requested delete/action sync fixes and asked to begin adding an AI keyboard model.

### Finding and fix
- Root cause reproduced in the hosted archive: the module called `say(...)` during initial archive loading, but no `say` helper existed. The uncaught `ReferenceError` stopped module execution before event handlers were registered, leaving navigation, the menu, and other controls inert.
- Added a small `say` helper that writes notices with `textContent`. This addresses the initialization failure without changing auth, data operations, or secrets.
- The existing menu implements open/edit, copy, move-to-vault, and soft-delete actions. Soft delete updates Supabase fields (`is_deleted`, `deleted_at`, `updated_at`) and reloads entries. Web refresh checks currently run on focus/online/visibility and every 30 seconds; Android background sync is periodic (15 minutes) plus a one-shot job. This is eventual polling sync, not instant realtime sync. Cross-device delete propagation still needs a two-device check.

### AI keyboard assessment
- The current keyboard already has a local prediction/personalization path; it should remain the baseline and must not upload typed text.
- No AI runtime or model was added in this fix. The proposed Android on-device Gemini Nano APIs depend on AICore availability and supported hardware, and proofreading is not an inline next-word keyboard model. Runtime feature detection and a supported-device fallback are required before enabling this safely. See `docs/AI_KEYBOARD_PLAN.md` for the implementation gate and privacy requirements.

### Verification status
- Web JavaScript syntax and `git diff --check` are checked before publish.
- Live hosted navigation and action-menu interactions are checked after publish.
- No destructive user data action is used for verification.

### Live hosted verification — 2026-12-05
- Published as commit `96cd404` to `main` and verified from the hosted archive after a cache-busting reload.
- Confirmed sign-in session remained active, Saved navigation selects the Saved page, four clip menus are available, the three-dot menu opens with Open/Copy/Move to Vault/Move to trash, Open enters the editor, and Back returns to the saved list.
- Did not execute Move to trash against the user's saved content. The action's soft-delete implementation remains recoverable and its cross-device update is eventual via the documented polling schedule; a second signed-in device was not available for propagation testing.

## Follow-up — 2026-12-07 Vault setup, cross-device refresh, and keyboard spacing

### Requested work
- Make the web Vault offer a real first-time PIN/password setup and unlock flow compatible with Android encrypted Vault records.
- Refresh signed-in cloud changes while the app is open so deletes and other actions appear across devices sooner.
- Reduce the keyboard's lower blank gap above Android navigation controls.
- Build a new APK and save it without installing it.

### Changes made
- Fixed the web Vault setup form so PIN/password selection works for both first setup and unlock. New web Vault configuration uses the same `vault-config-<user id>` ID and PBKDF2/AES-GCM `v1` verifier/payload format as Android. PIN creation checks for at least six digits; password creation requires at least eight characters. The user sets their own credential; it is never sent as clear text. Browser biometric unlock is not configured and remains clearly described as PIN/password access.
- Corrected URL-safe Base64 encoding in the web Vault crypto helper so verifier and encrypted record payloads are compatible with Android's URL-safe Base64 decoder.
- Added an Android foreground refresh loop that checks for cloud updates every 60 seconds while the signed-in app is active, and stops when the activity pauses. It respects the existing sync-enabled and pause-sync settings. Existing WorkManager synchronization remains responsible for background sync.
- Reduced the keyboard's bottom padding allowance from 88dp to 32dp above the system navigation inset.
- Bumped tester build version to 0.6.5 (version code 47) for an identifiable new APK.

### Verification and artifact
- Web inline JavaScript syntax check: pending final confirmation below.
- Android `assembleBeta` build: pending.
- ADB device list currently reports no connected device, despite the phone being connected on the user's side. No installation will be attempted.
- APK copy to Downloads and signature verification: pending.

### Limits
- Cross-device sync is polling-based, not instant realtime; active foreground refresh is up to about 60 seconds, while background timing follows WorkManager constraints.
- The keyboard spacing change is based on the previously captured device screenshot; ADB did not provide a new screenshot in this run.
### Final build attempt — 2026-12-07
- Extracted the inline web scripts and ran `node --check`: passed.
- Ran `git diff --check`: passed (only line-ending conversion warnings were reported).
- Downloaded the project-pinned Gradle 8.11.1 distribution and launched `assembleBeta`. Gradle failed before project configuration/compilation with `java.io.IOException: Unable to establish loopback connection`, caused by `java.net.SocketException: Invalid argument` in the JDK 17 WEPoll selector initialization. Retried with no-daemon and selector-provider JVM flags; the same host-level error occurred.
- No fresh APK was produced, so there is no new APK to save or offer for installation. No installation was attempted.
- Tried ADB again; `devices -l` still returned an empty device list. This did not affect the no-install decision.
- Files changed in the working project: `web/index.html`, `app/src/main/java/com/keystore/clipboard/MainActivity.kt`, `app/src/main/java/com/keystore/clipboard/keyboard/ModernKeystoreKeyboardView.kt`, `app/build.gradle.kts`, and this log. The tester build is version 0.6.5/code 47 when Gradle is able to build it.
- The requested downloadable APK remains not done. To finish it, rerun `gradlew.bat assembleBeta` (or Gradle 8.11.1 `assembleBeta`) in a normal Windows session where Java can create loopback IPC; then copy `app/build/outputs/apk/beta/app-beta.apk` to Downloads. Do not install until the user asks.- Published the web archive changes to GitHub Pages in commit `9a58f2c` (`Add web vault setup and foreground sync fixes`). A cache-busted request to the hosted `/web/` page returned HTTP 200 and contained the new Vault setup form, credential selector logic, and six-digit PIN validation.
## Follow-up — 2026-12-07 bidirectional archive updates

### User goal
- Keep the Android archive stored locally and synchronize eligible changes to the signed-in account so the web archive and other signed-in Keystore devices reflect copies, edits, and deletes automatically.
- Produce a new APK for manual testing. Do not install it.

### Work completed
- Android clip copy actions now update the local copy count and last-copied time, mark the row pending, and enqueue cloud sync. Captured clipboard changes continue to be stored locally first and enqueue sync when cloud sync is enabled.
- The web Copy text action now updates the same cloud row's copy count, last-copied time, and update time. Android's automatic refresh then receives that change.
- Existing edits, favorites, moves to trash, restores, and Vault moves update Supabase timestamps; Android pulls these changes, and Android changes upload from its local database.
- Permanent deletion now uses a content-free `sync_tombstone` row rather than removing the cloud row immediately. Android uploads its local deletion marker and consumes cloud markers. Stale pending Android edits are discarded when a cloud deletion marker exists, so they cannot restore a deleted row.
- One-time sync work uses `APPEND_OR_REPLACE`, preventing a change made while a sync worker is running from being silently dropped.
- Sync is automatic but polling-based: web checks about every 30 seconds, Android while open about every 60 seconds, and Android background work follows WorkManager's network-constrained 15-minute schedule. A paused sync setting still pauses cloud updates. Data remains in the local Android database.

### Verification
- Web inline JavaScript module syntax check: passed.
- `git diff --check` for the web archive: passed.
- Android `assembleBeta`: not completed. Gradle 8.11.1 still fails before configuration with `java.io.IOException: Unable to establish loopback connection` under the installed Windows JDK 17, including with IPv4 preference. No APK was produced.
- No ADB install was attempted.
- Cross-account/two-device data propagation was not exercised against live user data; it needs a second signed-in device for end-to-end confirmation.

### Remaining
- Fresh APK artifact: not done because the Gradle runtime cannot open its required loopback connection in this session. Run `gradle.bat --no-daemon assembleBeta` in a normal Windows terminal where Java loopback sockets work, then copy `app/build/outputs/apk/beta/app-beta.apk` to Downloads. Install only when requested.
- Once installed, verify copy from Android appears on web, web copy activity appears on Android, edit/favorite/trash/restore changes travel both ways, and permanent delete removes the clip from both sides. Permanent-delete propagation requires this newer Android build.
- Published the web archive and log in commit `ece1587` (`Sync web archive actions across devices`). Hosted page returned HTTP 200 and was confirmed to contain `sync_tombstone`, `recordWebCopy`, and the permanent-delete action.
- Copied the web page, sync service, scheduler, database DAO, repository, and implementation log into the user workspace at `E:\Backup\important\documents\keystore-Backup-main`; the key Android sync source hash matches between checkouts.

## Follow-up — 2026-12-07 alphabet key size and APK retry

### User request
- Increase alphabet key size to match the numeric keypad and build a fresh installable APK containing the cross-device changes.

### Change
- Changed the default for the optional number row to off. The alphabet layout then uses four rows, matching the numeric keypad's row count and giving letter keys the same calculated height. Users can still turn the number row on in keyboard settings.

### Build result
- Retried `assembleBeta` with Gradle 8.11.1 on the installed JDK 17, including a direct `cmd.exe` launch, IPv4 preference, matching Gradle JVM arguments, and temporarily removing the project JVM-args setting (restored immediately after each run).
- Each attempt still stopped before project configuration with `java.io.IOException: Unable to establish loopback connection`. No APK artifact exists. No install was attempted.
- The workspace's existing APK output folder contains no new APK. A new artifact still needs a Windows Java/Gradle environment where Gradle can bind its local loopback socket.

## Follow-up — 2026-12-07 beta APK completed

### Build fix
- Reproduced the startup failure with a minimal Java `Pipe.open()` check: Java 17's AF_UNIX socket failed under the desktop runner because its default temp directory is redirected. Setting `-Djdk.net.unixdomain.tmpdir=C:\\Windows\\Temp` made the same probe pass.
- The original SDK's `platforms/android-36/source.properties` reports `AndroidVersion.ApiLevel=36.1`, which Android lint failed to parse. Left `E:\\ksdk` untouched and made a separate build SDK at `C:\\t\\keystore-sdk`, using the valid API 36 metadata from `android-36-2` at the standard `platforms/android-36` path. Gradle installed the needed Build-Tools 35 and Platform-Tools into this separate copy.

### Result
- `assembleBeta`: **BUILD SUCCESSFUL**, including `lintVitalAnalyzeBeta` and `lintVitalBeta`.
- Tester APK: `C:\\Users\\Samuel Williams\\Downloads\\Keystore-0.6.5-tester-latest.apk` (21,970,374 bytes).
- APK package `com.keystore.clipboard.tester`, version name `0.6.5-tester`, version code 47. It is signed and `apksigner verify` passed with APK Signature Scheme v2 and v3.
- APK signer SHA-1: `88:9B:22:2F:A9:91:38:C2:EF:A2:A3:2C:1B:CE:87:54:D7:C7:02:F6`. The tester package is distinct from the Play package. If Google Sign-In rejects this tester APK, its Android OAuth client must allow package `com.keystore.clipboard.tester` with this signing SHA-1 (keep the existing Web client ID unchanged).
- APK is saved for manual installation. It was not installed on the phone.

## Follow-up — 2026-12-07 sync consistency and stale clipboard

### Findings
- Android foreground refresh and WorkManager could call the same `CloudSyncService` concurrently. The sync operation had no serialization, so concurrent reads and writes could apply stale snapshots in an unexpected order.
- When a locally pending row was older than its cloud row, the conflict branch inserted a new `(conflict copy)` but left the original pending. Every retry could create another copy; metadata-only cloud changes such as a copy count could trigger this path too.
- The pull path skipped a cloud row whenever its timestamp was less than or equal to the local timestamp. That left cloud updates, including Recently Deleted state and copy metadata, unapplied when device clocks differed or timestamps tied.
- The keyboard service, background capture service, and foreground clipboard monitor reread the current Android clipboard when they started/resumed. A stale OS clipboard item could therefore be processed as a new copy and revive a locally deleted clip.
- The web poller stopped checking for changes whenever the user had a search term, and its 30-second interval made delete and restore updates feel delayed.

### Changes
- Serialized Android sync with a coroutine mutex shared by all callers of the app's singleton sync service.
- Fetch pending rows' cloud state before upload. Preserve one local conflict copy only when the actual document content/title/format changed; settle the original row before pulling the newer cloud version. Metadata-only updates no longer create conflict copies.
- Compare pulled rows by their meaningful stored fields rather than timestamps alone, so cloud edits, copy activity, favorites, trash, and restore state can refresh even with clock skew or equal timestamps.
- Removed startup/resume rereads of the current clipboard from the keyboard, background capture service, and app foreground monitor. New clipboard-change events still capture normally.
- Kept Android foreground refresh active at 15 seconds; reduced the web polling interval to 10 seconds and allow the remote-change probe to use the active search filter.
- Bumped the tester build to 0.6.6 (version code 48).

### Verification
- Final source checks and the tester build are recorded below.
- No live two-device sync run was performed in this edit; the fix needs install on the user's Android device and the signed-in web archive to confirm account-specific cloud behavior.
- No APK install was attempted.
- Final verification: extracted all inline JavaScript from `web/index.html` and ran `node --check`; passed. `git diff --check` passed (only Windows line-ending notices for the user's separate privacy-page edit).
- Android `assembleBeta`: **BUILD SUCCESSFUL** in 5m 57s. Kotlin compilation and beta lint completed; only the existing Room schema export and deprecated system-bar color warnings were emitted.
- Saved APK: `C:\Users\Samuel Williams\Downloads\Keystore-0.6.6-tester-sync-fix.apk` (21,970,394 bytes), package `com.keystore.clipboard.tester`, version `0.6.6-tester`, code 48. APK Signature Scheme v2 and v3 verification passed. Not installed.
- Copied the changed Android sources, web archive, Gradle version file, and implementation log to the user's E: project folder.
- Live cross-device propagation still needs confirmation using the user's signed-in phone and hosted site. Expected polling while online: up to about 15 seconds on an open Android app and about 10 seconds on the web page. Background Android updates remain subject to Android WorkManager scheduling and network constraints.
- Published web poller fix: commit `d51141d` was pushed to `main`; GitHub Pages returned HTTP 200 and the live `/web/` page now contains the 10-second poll with search-aware change checks.

## Follow-up — 2026-12-07 missing Android uploads and dictionary downloads

### Findings
- Android clipboard edits were only enqueued through WorkManager after a copy. The foreground refresh ran every 15 seconds, but the worker can still be delayed by Android scheduling/network conditions. Errors from the foreground call were ignored and the sync worker did not show a result in Settings, making a failed upload look like success.
- The English downloader expected a ZIP response from SourceForge. The tested `downloads.sourceforge.net` URL responded with an HTML page here, so the ZIP parser could not find a wordlist. The UI also offered no other language packs, and the word filter rejected non-ASCII letters.

### Changes
- New eligible copy changes now request one immediate, coalesced cloud sync from the application scope and still enqueue WorkManager as the offline/retry path. Multiple rapid copy events share the active request; writes made during the sync are checked again after it completes.
- The Cloud sync settings card now shows the last sync result. Debug builds log only upload/update/delete counts or the exception class, never clip content, credentials, or server response bodies.
- Replaced the broken ZIP source with direct Hunspell `.dic` wordlist downloads from `wooorm/dictionaries`. Added a language picker for English, Spanish, French, German, Portuguese, Italian, and Dutch. The downloader strips Hunspell affix flags, validates the response, limits downloads to 12 MB, and saves the normalized UTF-8 wordlist for offline use. Word filtering now supports Unicode letters, and the keyboard loads up to 8,000 entries per installed pack for suggestions. Source: https://github.com/wooorm/dictionaries (individual dictionaries retain their source licenses).
- Tester version is 0.6.8 (version code 50).

### Verification and limits
- Android `assembleBeta`: **BUILD SUCCESSFUL**; beta lint and packaging completed. Only the existing deprecated system-bar API warnings and Room schema export warning were reported.
- The direct English and six additional raw dictionary endpoints returned HTTP 200; the English and Spanish `.dic` files were confirmed as UTF-8 wordlists with a numeric count header and Hunspell entries.
- APK saved to `C:\Users\Samuel Williams\Downloads\Keystore-0.6.8-sync-dictionary-fix.apk`, package `com.keystore.clipboard.tester`, version `0.6.8-tester`, code 50. APK signature verification using v2 and v3 passed. It was not installed.
- ADB reported no attached device, so a live copy-to-web sync and in-keyboard suggestion test could not be run here. The new Settings sync status will show whether the next installed build uploads successfully or reports a connection/sign-in/settings failure.
- Changed Android source and build version were copied to `E:\Backup\important\documents\keystore-Backup-main`.

## 2026-12-07 — Faster web archive refresh

- Reduced the signed-in web archive's background Supabase refresh interval from 10 seconds to 5 seconds so phone updates appear sooner. Existing visibility, online, and change-detection checks remain in place.
- Verification: JavaScript syntax check, whitespace check, and hosted page check after publishing.
