# Build gaps against issue #100

Checked against `main` at `c5d082a` on 2 Jan 2027. Status is what the files show, not what the issue asks for.

| Issue #100 requirement | Status | Evidence | Next |
| --- | --- | --- | --- |
| Package `com.roidnet.ccnaprep` | done | `namespace` and `applicationId` in `android/app/build.gradle.kts`, both platform projects | — |
| Simple step-by-step UI, Latin digits, double-press exit on home | done | `lib/app.dart` PopScope: branch 0 first, notice, 2 s window, then exit | — |
| Simple Fusha Arabic, written as Arabic | done | `lib/core/l10n/strings.dart` (en/ar/es) | Spanish is an extra locale; decide whether it ships |
| Five ad formats, shown, Pro removes them | done, but see the crash note | app open, interstitial, native, rewarded and banner wired (`lib/core/ads/*`), all non-personalized by literal `true` | verify each format actually renders on the emulator, not only compiles |
| **Release build launches at all** | **fixed 2 Jan** | `android/app/build.gradle.kts` filled the `admobAppId` placeholder with an empty string, so `MobileAdsInitProvider` threw "Invalid application ID" and the process died before Flutter started. Now falls back to Google's sample app id; the real id still arrives from the environment. Commit `473c92c` | confirm with the emulator proof |
| Proguard keeps for the release build | fixed 2 Jan | `android/app/proguard-rules.pro` had no keep for `androidx.work.impl.WorkDatabase_Impl`; added in `c452101` | — |
| Paywall, then a real discount on close | partial | `paywall_page.dart` shows the `welcome` offering when the first paywall is closed | the discount product does not exist in either store or RevenueCat, so the sheet stays hidden; create products after owner go-ahead |
| Content deeper than competitors, their negative-review gaps documented here | partial | 600 original questions in `assets/questions` (fundamentals 145, subnetting 152, routing 159, security and automation 144) with a weighted category manifest | add the competitor review-gap study to this repo |
| Icon from an image model, not code | done | `assets/icon` present | check it reads as the app at a glance |
| Real screenshots, no template copy | partial | 57 frames: apple 10 per locale (en/ar/es), google 9 per locale | Apple needs a separate 10-frame iPad set per locale; Play takes 8 phone screenshots per language; header and search assets are absent |
| Rich description 2500-3900 characters with keywords and a competitor study | done | `fastlane/metadata/android/ar/full_description.txt` 2900 chars, `en-US` 3542 chars | the earlier note that these were 341 characters was wrong; it counted a stale file |
| Official source link, disclaimer, non-affiliation | done | `lib/features/about/disclaimer_page.dart` | confirm the wording in both languages before the APK |
| Products matched Google, Apple, RevenueCat | missing | ids exist in `lib/core/billing/billing.dart` (`pro_weekly`, `pro_monthly`, `pro_yearly`, `pro_lifetime`), no store product and no RevenueCat product yet | create the four products in both stores and RevenueCat after owner go-ahead |
| Prices from a competitor study at standard conversion | missing | none | competitor price study, then the price table |
| Free tier 35% with a cap of 100 per lesson | done | `lib/core/monetization/free_tier.dart` with the 35 percent rule and the 100 cap (#4), rewarded unlock opens ten questions in the section (#5) | make the limit visible in the UI copy |
| Emulator proof, release build, Arabic and English, before any APK | in progress | `tool/emulator_proof.sh` and `.github/workflows/emulator_proof.yml`; the guard now requires the app process, the focused window and the UI dump to be the app itself, not the launcher | green run with both screenshots showing the app |
| APK to Telegram signed by the sender after Muse review | partial | `android_release.yml` exists | confirm the Telegram step and the sender signature; delivery is on Muse's route |
| Owner-rule guards in CI | done | `owner_rules_guard_test.dart`, `label_doubling_test.dart`, `glyph_coverage_test.dart` (#7, #8) | — |
| Golden screenshots match what CI renders | **failing** | `Check` fails 10 golden tests. Regenerating them from `screenshots.yml` made the diffs worse (0.26-0.5% to 1.6-2.9%) because that workflow downloads Roboto before rendering and `Check` does not | regenerate in a workflow that mirrors the `Check` environment, then commit |
| Store dashboard page | missing | no `apps/data/ccnaprep.json` in `roidnet-dashboard` | create the page after the products exist |
| No browser, no approvals, API and CI only | followed | work is done through the API and CI | — |

## Order of work

1. A green emulator proof: the release build launching in Arabic and English with the app on screen.
2. Goldens regenerated in the `Check` environment, then `Check` green.
3. Competitor review-gap study and the price study, both in this repo.
4. The art sets (iPad set, Play 8, header and search).
5. Products and prices once the owner says go.
6. Emulator proof again on the final build, then the APK on the release route.
