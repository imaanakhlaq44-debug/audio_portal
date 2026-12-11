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

1. **Apple Developer account** ($99 a year).
2. **App Store Connect:** create the app record with bundle ID
   `com.imaanakhlaq.qissora`.
3. **Subscriptions in App Store Connect:** one subscription group with two
   auto-renewable subscriptions, IDs exactly `qissora_monthly` and
   `qissora_annual`.
4. **Category: Education, not Kids.** Apple's Kids category does not allow
   third-party ads like AdMob. Age rating 4+.
5. **App Privacy form** in App Store Connect (AdMob collects some data).
6. **Small Business Program:** enrol so Apple takes 15% instead of 30%.
7. **AdMob:** after the app is live on the App Store, use "Add shop" on the
   iOS app to lift "Limited ad serving".
8. **Deploy the website** so the updated Terms page is live.

### Build (Codemagic, no Mac needed)

`codemagic.yaml` (workflow "iOS to TestFlight") and `ios/Podfile` (iOS 15)
are in the repo. The workflow runs the tests, builds the `.ipa` and uploads
it to TestFlight. It only runs when started by hand. The build number is
Codemagic's own counter, so nothing needs bumping; the version name
(e.g. 1.4.0) still comes from `pubspec.yaml`.

9. Sign up on Codemagic (500 free macOS minutes a month) and connect the
   GitHub repo `imaanakhlaq44-debug/audio_portal`.
10. In Codemagic Team settings: add the App Store Connect API key named
    exactly **"Qissora ASC key"**, generate an Apple Distribution
    certificate, and fetch an App Store profile for
    `com.imaanakhlaq.qissora`.
11. First build may need small fixes (CocoaPods, signing): the project has
    never been built on a Mac. `ios/Podfile.lock` should be committed after
    the first successful build.

### Store listing

13. iPhone screenshots in App Store sizes (e.g. 1320x2868). The Play Store
    set in `E:\Almas\Qissora\store\screenshots-2026-11` (1080x1920) cannot be
    reused as is.
14. Description, keywords, review notes.

### Test

15. Install from TestFlight on a real iPhone: playback in the background,
    ads, buying and restoring "Remove ads" with a Sandbox account.

### Decide later

- iOS Donate: keep hidden, or add a "Support Qissora" tip through Apple
  In-App Purchase.
- Android Donate: replace WhatsApp with a bank-details popup? (The account
  number is to be typed in by the owner, not generated.)
