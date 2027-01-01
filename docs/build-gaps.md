# Build gaps against issue #100

Checked against `main` at `16624ad` on 1 Jan 2027. Status is what the files show, not what the issue asks for.

| Issue #100 requirement | Status | Evidence | Next |
| --- | --- | --- | --- |
| Package `com.roidnet.ccnaprep` | done | `AppConfig.packageName`, both platform projects | verify `applicationId` == `PRODUCT_BUNDLE_IDENTIFIER` before the first release build |
| Simple step-by-step UI, Latin digits, double-press exit on home | done | `lib/app.dart` PopScope: branch 0 first, notice, 2 s window, then exit | add the guard test that fails CI if it is removed |
| Simple Fusha Arabic, written as Arabic | partial | `lib/core/l10n/strings.dart` (779 lines, en/ar/es) | read every Arabic string against the copy rule before any APK; Spanish is an extra locale, decide whether it ships |
| Five ad formats, shown, Pro removes them | **missing** | only `BannerAdBar`, used in `home_page.dart` and `practice_page.dart`; `ad_config.dart` says "Only the Banner format is used" | port the house `ad_service.dart` (app open, interstitial, rewarded, consent, backoff) and `native_ad_widget.dart`, then place each format |
| Paywall, then a real discount on close | partial | `paywall_page.dart` `_close()` shows the `welcome` offering when the first paywall is closed | the discount product does not exist yet in either store or in RevenueCat, so the sheet stays hidden; create products after owner go-ahead |
| Content deeper than competitors, their negative-review gaps documented here | partial | 600 original questions in `assets/questions` (fundamentals 145, subnetting 152, routing 159, security and automation 144) with a weighted category manifest | add the competitor review-gap study to this repo; the questions are original, not real exam items, which the issue requires |
| Icon from an image model, not code | unknown | `assets/icon` present | check the icon source and that it reads as the app at a glance |
| Real screenshots, no template copy | partial | 57 frames: apple 10 per locale (en/ar/es), google 9 per locale | Apple needs a separate 10-frame iPad set per locale; Play takes 8 phone screenshots per language; header and search assets are absent |
| Rich description 2500-3900 characters with keywords and a competitor study | **missing** | `fastlane/metadata/android/en-US/full_description.txt` and the iOS description are 341 characters | write both languages to the full length with the keyword study that already exists in `store/play_listing.md` |
| Official source link, disclaimer, non-affiliation | unknown | `lib/features/about/disclaimer_page.dart` exists | confirm the Cisco source URL and the non-affiliation wording are on the page in both languages |
| Products matched Google, Apple, RevenueCat | **missing** | ids exist in `lib/core/billing/billing.dart` (`pro_weekly`, `pro_monthly`, `pro_yearly`, `pro_lifetime`), no store product and no RevenueCat product yet | create the four products in both stores and RevenueCat with the same ids after owner go-ahead |
| Prices from a competitor study at standard conversion | missing | none | competitor price study, then the price table |
| Free tier 35% with a cap of 100 per lesson | **mismatch** | `AppConfig.freeMocksPerDay = 1` and per-day mock limits | change to the 35% rule with the 100 cap and make the limit visible in the UI |
| Emulator proof, release build, Arabic and English, before any APK | missing | no emulator workflow in `.github/workflows` | add the proof workflow that runs the release build in both languages |
| APK to Telegram signed by the sender after Muse review | partial | `android_release.yml` exists | confirm the Telegram step and the sender signature; delivery is on Muse's route |
| Owner-rule guards in CI | **missing** | `test/` has 11 tests, none of them `owner_rules_guard_test.dart`, `label_doubling_test.dart` or `glyph_coverage_test.dart` | copy the three house templates and keep them green |
| Store dashboard page | missing | no `apps/data/ccnaprep.json` in `roidnet-dashboard` | create the page after the products exist |
| No browser, no approvals, API and CI only | followed | work is done through the API and CI | |

## Order of work

1. Ads: the four missing formats plus consent and the Pro exemption.
2. Free tier: 35 percent with the 100 cap, replacing the per-day mock limit.
3. The three owner-rule guard tests.
4. Store text at full length in both languages, then the art sets (iPad set, Play 8, header and search).
5. Products and prices once the owner says go.
6. Emulator proof, then the APK on the release route.
