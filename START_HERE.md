# Newroz SC 2.3 · Player profiles and media

Back up and merge this ZIP into the full project. Include assets/news and assets/players/profiles.json, lib, both pubspec files, and existing bundled images. Run flutter pub get and restart.

Open Home → Squad and tap a player for age, nationality and position. Age is computed from the recorded birth date. Goals, assists and appearances have labels for the current season across all competitions but display unavailable. The accessible roster and athlete API did not supply those totals. They have not been fabricated. Nationality names are currently displayed in English.

News uses bundled supporter photography and catalog artwork. Images are illustrative for existing app announcements. In Admin → News, choose an image before publishing. It is saved with the article and restored after restart. Admin → Shop shows each product image. Add Item accepts a photo, previews it and saves it for the shop and cart. Uploaded images are stored locally in this installation. They do not synchronize across devices. The picker accepts valid images up to 4 MB. Use smaller images for a large catalog.

Three illustrative catalog variants were added with existing artwork and sample prices: junior training top, junior hoodie, and mini supporter flag. Confirm actual merchandise and prices before public sales.

# Newroz SC · League squads 2.2

Stop the app and make a backup. Merge this ZIP into your full project, replacing matching files. Copy all three folders under assets, including players and crests. Keep your native platform files and existing images. Run flutter pub get and flutter run. A hot reload alone will not register the new assets.

Open Home → Squad. Newroz appears first. Use the team picker to see all 20 Iraq Stars League squads. Tap a player for a larger portrait or a league table crest to open that squad. The match graphic uses an illustrative XI, not a confirmed starting lineup. The roster is a snapshot. The standings retain the app's sample scores and include the current league clubs. Clubs with no recorded scores start at zero.

This release includes 611 player portraits and 20 coach portraits. All 26 Newroz players in the roster have photos. Eight players without photos show their number or initial. Custom photos still take priority. Refer to CLUB_SOURCES.md for image and roster sources. Check rights before public distribution.

# Newroz SC · Shop and language update 2.1

Back up your project before merging. Include the two new images in assets/products/ along with lib, server, test and pubspec files. Keep your other assets. Run flutter pub get and restart the app. Open Store → Shop. The home page and cart share the same product images. The kids shirt uses the home design.

Select Kurdish (Sorani) or Arabic in the existing language selector. New match, ticket, attendance and shop controls use that setting. Team names, user content, staff event notes and some existing app strings may appear in their original language. Restart the updated Python server for localized push. If you previously enabled push, switch it off and on again after choosing your language. Firebase delivery still requires configuration.

## Artwork and references

Concept previews for the app. Prices and designs are illustrative. No stock or official endorsement is implied. Check rights and current merchandise with Newroz SC before public or commercial use.

- https://www.newrozsportsclub.com/en/branding — club crest, brand red #CB2127 and white
- https://www.instagram.com/newrozsportsclub/p/DhGXnBcyzOf/ — red jersey reference
- https://www.newrozsportsclub.com/ — supporters gallery and Kurdish scarf
- https://www.newrozsportsclub.com/en/shop — official store listed as coming soon at review

# Newroz Match Hub · Version 2.1

Back up the original project first. Extract this ZIP and copy its contents into the existing project root containing pubspec.yaml. Replace matching files. Keep your original assets and platform directories. Verify that lib/screens/club.dart now exists. Stop the old app and run these commands from that project in PowerShell.

    flutter pub get
    flutter run -d windows

Use a current stable Flutter SDK. The resolved lockfile uses Dart 3.13+ and Flutter 3.47+. If Windows requests Developer Mode, enable it for plugin symlinks. Firebase Core for Windows may require CMake and the Visual Studio Desktop development with C++ workload.

## What to look for

- Sign in as a supporter and open Home. The teal NEWROZ / MATCH HUB panel, bell, Match Day, Match center and Fan Passport are new. Choose English, Sorani Kurdish or Arabic in the language selector.
- Open Admin and the matches tab. Choose Update on a Newroz fixture. Add scores, phase and an optional event like “32′ Goal”. Save. In local mode return to Home on the same installation. In shared mode enter the server staff key first. Fans fetch the latest 100 staff updates every five seconds. This does not pull from a league provider.
- Match Day shows kickoff when confirmed, home ground directions and QR passes matching your account phone. The hub highlights today's fixture and prioritizes live games. Match times use device local time. Local mode adds a demo opponent on days without a fixture.
- Fan Passport counts one attendance per distinct checked-in match on this installation using the account phone. Use the same phone when booking. After a staff scan tap refresh in the passport. 100 points unlock Emerald and 300 unlock Champions. Tap an unlocked design to apply it. These are cosmetic rewards without cash value.
- The bell opens the club inbox on all platforms. Windows uses the inbox only. Mobile push is optional and requires the steps below.

## Optional Android and iOS push setup

1. Set up the shared service as described below. For real phones use HTTPS. Use a Firebase project you administer. Register the Android application ID and iOS bundle ID from your existing project. Run flutterfire configure for Android and iOS. Verify the Google Services Gradle plugin and android/app/google-services.json on Android. Add GoogleService-Info.plist to the Runner target on iOS. The code uses native default Firebase configuration. Enable Push Notifications and Background Modes for remote notifications on iOS and upload the APNs key in Firebase. Check Android 13+ notification permission.
2. On the server enable the Firebase Cloud Messaging API and provide a service account authorized to send messages. Keep credentials outside the project, never in Flutter or in a ZIP. Set these in the same terminal as the server before starting it.

       py -3 -m pip install firebase-admin
       $env:GOOGLE_APPLICATION_CREDENTIALS = "C:\secure\firebase-service-account.json"

3. Launch the phone app with NEWROZ_URL set to your server. In the bell screen turn on Match push notifications and grant permission. Staff score publications trigger a notification to the newroz_scores, newroz_scores_ku and newroz_scores_ar topics. Do not publish private details. To test, background the phone app and publish a score. Check the server console for push errors. The inbox works independently of Firebase. Device delivery is unverified.
4. This is a development setup. Test with fictional data. No hosted booking server or Firebase account is provided.

# Newroz Stadium · Flutter source update

## Windows setup

1. Stop Flutter. Copy your entire working project to a backup folder. Extract this ZIP separately.
2. Copy lib, pubspec.yaml, pubspec.lock, server and test from the extracted folder into your original project root, replacing matching files. Keep the original assets, Windows, Android and iOS folders. This package contains the source you shared plus new files. It is not a standalone installer.
3. In the project terminal run `flutter pub get`, then `flutter run -d windows`. This starts local mode using your original SQLite database. Local holds, scans and charts apply to one installation. Run `flutter test test/newroz_test.dart` for the seat flow.

## Shared mode for testing

Install Python 3.11 or later. From the project root in PowerShell run

    $env:NEWROZ_STAFF = [guid]::NewGuid().ToString('N')
    $env:NEWROZ_STAFF
    py -3 server/live.py

Keep that terminal open. Save the displayed key privately. In a second terminal run

    flutter run -d windows --dart-define=NEWROZ_URL=http://127.0.0.1:8787

The server writes newroz-live.sqlite in the working directory. Keep this private. It stores names and phone numbers. Existing local tickets remain in local mode. To switch back, stop the app and run without the define.

For separate phones use the same HTTPS URL without a trailing slash on each device, pointing a trusted HTTPS reverse proxy to the running server on localhost port 8787. No server has been deployed. Use native builds. The sample server does not implement web CORS. Android release builds need INTERNET and CAMERA permissions in android/app/src/main/AndroidManifest.xml. For iOS add NSCameraUsageDescription in ios/Runner/Info.plist. Grant camera permission when prompted. Windows supports manual code entry.

## Try the five features

- Open a future home match. Choose a package and zone. Tap seats or use Find together to add a group near the centre. The maximum is six. Amber seats are held by another session.
- The first selection starts a ten-minute hold. Adding seats keeps the deadline. Release clears it. Availability refreshes every two seconds in shared mode. The server resolves competing requests. Closing the app leaves holds until expiry.
- Continue to Review your seats. Tap a seat to open its simulated view. Drag through 360 degrees, zoom with the slider or pinch, and use the reset icon. This uses the existing approximate stadium geometry.
- Complete a test booking using fictional details. Open My Tickets. On the staff device open Admin and the scanner icon. Choose the same fixture, enter the staff key in shared mode, then scan the pass or enter its code. A repeat scan shows the previous entry time. Only admit a fan after a valid result.
- In Admin open the money tab. Enter the staff key in shared mode and press refresh. Charts update every five seconds. Revenue is face value of uncancelled bookings in IQD, not payment settlements. Attendance counts unique check-ins. Shop totals remain local.
- To run server tests, change directory to server and run `py -3 -m unittest -v`.

## Before public use

Use test data only. This is a development server. Ticket ownership is installation-based and shared across logins on the same device. Clearing preferences loses access. Staff share a key. Add individual authenticated accounts and server roles, rate limits, trusted fixture and kickoff records, payment verification, backups and privacy controls before issuing real tickets. Keep server/zones.json aligned with the Dart seat and price definitions. The server does not sync custom fixtures, so configure identical games on both devices. If confirmation times out, restart and check My Tickets before retrying. 

## Checks performed

The local Flutter widget test and shared Flutter integration test passed. Six Python tests cover expiry, release, simultaneous holds, gate checks and totals. Static analysis of lib reported information-level notices only. Physical cameras and native Windows/Android/iOS builds have not been tested here.

The optional test/shared_test.dart writes a synthetic booking. Only use it with an isolated test server and disposable SQLite database with NEWROZ_STAFF set to demo-test. Never use this test key on a real service.
