# Qissora on iOS: what is done, what is left

Last updated: 11 December 2026.

## How the app makes money (same on Android and iOS)

- Every story is free for everyone. The app shows a child-safe AdMob banner.
- "Remove ads" is an optional **monthly or yearly subscription** (not a
  one-time purchase). It only hides the ads.

## Done in the code

| Area | What changed | Where |
| --- | --- | --- |
| Remove ads on iOS | Bought through the App Store (Apple In-App Purchase) with product IDs `qissora_monthly` and `qissora_annual`. No Google sign-in on iOS. | `lib/services/premium_service.dart` |
| Restore on iOS | Uses StoreKit 2, which only reports active subscriptions, so a lapsed subscriber gets ads back. | `premium_service.dart`, iOS minimum raised to 15.0 in `ios/Runner.xcodeproj/project.pbxproj` |
| Google sign-in | Hidden on iOS ("Sign in with Google", account email, Delete account). No iOS Google client ID is needed. | `lib/screens/parents_dashboard_screen.dart` |
| VIP / school codes | "Have a code?" hidden on iOS (needs Google sign-in, and Apple wants ad-free access sold through the App Store). | `parents_dashboard_screen.dart` |
| Ads on iOS | On, with Qissora's own AdMob iOS app `ca-app-pub-4677971083766223~9624844508` and banner unit "Home banner" `ca-app-pub-4677971083766223/5589909926`. Google's SKAdNetwork ID added. No tracking (ATT) prompt: ads are child-directed and non-personalised. | `lib/services/ad_service.dart`, `ios/Runner/Info.plist` |
| Photo permission | `NSPhotoLibraryUsageDescription` added for the child's picture. | `ios/Runner/Info.plist` |
| Paywall | Names the right store (App Store / Google Play), explains auto-renewal, and links Terms of Use (`https://qissora.app/terms/`) and Privacy Policy (`https://qissora.app/app-privacy/`). | `lib/widgets/paywall_sheet.dart` |
| Website terms | Subscriptions section now covers the App Store and "Remove ads". **Not deployed yet.** | `site/src/app/terms/page.tsx` |
| Donate | Hidden on iOS (Apple only allows approved nonprofits to ask for donations). Android unchanged. | `parents_dashboard_screen.dart` |
| Contact Us | On the About and FAQs tabs, WhatsApp only opens after the grown-up maths question (both platforms). | `lib/widgets/contact_card.dart` |
| Already there before | Bundle ID `com.imaanakhlaq.qissora`, background audio and lock-screen controls, app icons, portrait lock. | `ios/` |

Tests: `flutter analyze` clean, 167 tests passing. The iOS app has **never
been built on a Mac or run on an iPhone yet**.

## Still to do

### Accounts and websites (done by hand)

Done on 11 December 2026:

- Apple Developer account (team DQRJ5897QW), Paid Apps agreement, bank and
  tax forms: all active.
- App ID `com.imaanakhlaq.qissora` registered.
- App record "Qissora" created in App Store Connect (Apple ID 6846158890,
  SKU `qissora`, primary language English U.S.). Its first version is
  listed as 1.0; change it to match `pubspec.yaml` (1.4.0) before submitting.
- Subscription group "Remove ads" (ID 22693328) with `qissora_monthly`
  (1 month, US$0.99) and `qissora_annual` (1 year, US$9.99), all 175
  countries, English display names. They go to review with the first app
  version.
- App Store Connect API key: reuse the existing team key "GitHub iOS build"
  (Key ID PTUPJ7QRAL, Admin). Its `.p8` file is in `E:\Almas\keys`.

Left:

4. **Category: Education, not Kids.** Apple's Kids category does not allow
   third-party ads like AdMob. Age rating 4+.
5. **App Privacy form** in App Store Connect (AdMob collects some data).
6. **Small Business Program:** enrol so Apple takes 15% instead of 30%.
7. **AdMob:** after the app is live on the App Store, use "Add shop" on the
   iOS app to lift "Limited ad serving". Linked to App Store 6846158890
   later on 13 Dec 2026 (the search found it on the second try). Status is
   now "Verify app to lift limit": app-ads.txt verification failed with
   "details don't match" even after "Check for updates", though the file
   is correct (Android verifies against the same file). Likely crawler lag
   for the new listing; re-run the check in a day or two. app-ads.txt is already fine: qissora.app/app-ads.txt is live and
   the listing's seller URL is https://qissora.app/.
8. **Deploy the website** so the updated Terms page is live.

### Build (Codemagic, no Mac needed)

`codemagic.yaml` (workflow "iOS to TestFlight") and `ios/Podfile` (iOS 15)
are in the repo. The workflow runs the tests, builds the `.ipa` and uploads
it to TestFlight. It only runs when started by hand. The build number is
Codemagic's own counter, so nothing needs bumping; the version name
(e.g. 1.4.0) still comes from `pubspec.yaml`.

Done on 12 December 2026: Codemagic is set up (app `audio_portal`, branch
`main` since 13 December 2026 (was `feature/vip-codes`), API key "Qissora ASC key", certificate "Qissora
distribution", profile `qissora_app_store` valid until 11 December 2027).
Build 1.4.0 (3) is in TestFlight. Fixes needed on the way: Flutter pinned to
3.44.3 (3.50 breaks 19 tests), camera/microphone purpose strings (error
90683 from image_picker), and `ITSAppUsesNonExemptEncryption` = false.
Steps 9 to 11 below are done.

14 December 2026: 1.4.1 (build 6) built from `main` (new covers, poster
cards, Urdu fixes) and submitted for App Review. Approved and live on the App Store the same
day (released 14 Dec 2026, 04:57 UTC).
Android 1.4.1 (9) uploaded to Play Console production (100% rollout) and
sent for Google review the same day; managed publishing is off, so it goes
live once approved.

9. Sign up on Codemagic (500 free macOS minutes a month) and connect the
   GitHub repo `imaanakhlaq44-debug/audio_portal`.
10. In Codemagic Team settings: add the App Store Connect API key named
    exactly **"Qissora ASC key"** (Issuer ID
    `d52e442c-6cbd-4022-8a3d-0578fc67d1b3`, Key ID `PTUPJ7QRAL`, the `.p8`
    from `E:\Almas\keys`), generate an Apple Distribution
    certificate, and fetch an App Store profile for
    `com.imaanakhlaq.qissora`.
11. First build may need small fixes (CocoaPods, signing): the project has
    never been built on a Mac. `ios/Podfile.lock` should be committed after
    the first successful build.

### Store listing

Done on 12 December 2026 (text kept in `E:\Almas\Qissora\store\appstore-listing.md`):
name "Qissora: Islamic Stories", subtitle, Education + Books, version 1.4.0,
promotional text, description, keywords, URLs, copyright, review notes.
The app is iPhone-only (build 4 onwards), so no iPad screenshots are needed.
Apple forbids "for kids" / "for children" in the listing of an app outside
the Kids category: keep it out of text and screenshots.

Also done: Content Rights (no third-party content), Age Rating 4+, App
Privacy published (AdMob data, no tracking), review contact Usama Javed,
price Free, 174 countries (China mainland removed: it needs extra filings),
Mac and Vision Pro off. Website deployed with the App Store Terms.

Screenshots: the version uses the 6.3" set (1206x2622,
`E:\Almas\Qissora\store\appstore-iphone-6.3`), attached under the
version page's hidden "Header and Search Results" menu → "App Previews and
Screenshots" → Browse Assets. The 6.9" set is in the Asset Library but not
attached. Both subscriptions use `store/paywall-review.png` as their review
screenshot. Gotcha: an Asset Library image that is also in the draft on its
own blocks adding the version ("already included in another submission").

Submitted for review on 12 December 2026: version 1.4.0 (build 4), both
subscriptions and the "Remove ads" group, together.

Same day Apple answered "Guideline 2.1 - Information Needed" (status shown
as Rejected, 2.1.0 App Completeness). Apple asked for a screen recording on a
real iPhone and answers about purpose, setup, external services, regions,
rights and In-App Purchase. Answers are in `store/app-review-reply-2.1.md`,
also pasted into App Review Information > Notes. The recording (made by
Usama on an iPhone, compressed copy in `store/review-video/`) was attached to
the reply. To resubmit: on the version page click "Update Review" first; only
then does "Resubmit to App Review" become active. Resubmitted the same day;
all 4 items are Waiting for Review.

Approved on 12-13 December 2026 (version and both subscriptions). 1.4.0 is
live on the App Store: https://apps.apple.com/app/id6846158890 (US and PK
lookups both return it).

### Test

15. Install from TestFlight on a real iPhone: playback in the background,
    ads, buying and restoring "Remove ads" with a Sandbox account.

### Decide later

- iOS Donate: keep hidden, or add a "Support Qissora" tip through Apple
  In-App Purchase.
- Android Donate: replace WhatsApp with a bank-details popup? (The account
  number is to be typed in by the owner, not generated.)
