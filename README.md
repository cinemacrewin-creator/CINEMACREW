# CinemaCinema — Interactive Demo

**Every Talent Deserves a Platform.**

CinemaCinema is a professional platform for the film industry where people can discover and showcase
professionals across 24 film crafts. Members can also post and apply for **auditions, crew calls and
industry events**. Each posting is delivered directly to the members who match it.

This is a **demo build**: a complete, interactive Flutter app for Android and iOS. It runs entirely on
local mock data, with no backend, no real authentication and no network calls.

---

## Quick start

```bash
flutter pub get
flutter run               # on a connected Android/iOS device or emulator
```

```bash
flutter build apk --release              # → build/app/outputs/flutter-apk/app-release.apk
flutter build apk --release --split-per-abi   # smaller per-CPU APKs
```

iOS (requires macOS + Xcode): `cd ios && pod install && cd .. && flutter build ios --release`

Tested with Flutter 3.38 / Dart 3.10. The only packages are Flutter's official `image_picker` and
`video_player`. Fonts and images are bundled with the app. **Sample reels stream from the internet**;
everything else works offline.

---

## Demo access

| What | How |
| --- | --- |
| **Demo user** | `demo@cinemacrew.app` / `demo1234`, or Login → **Continue as Demo User** |
| **Guest** | Welcome → **Get Started** |
| **Admin** | Welcome → **Admin login** (separate from member login): `admin@cinemacrew.app` / `admin1234` |
| **New account** | Register with any valid details. The account lasts until the app restarts. |

All data is fictional and held in memory. **Restarting the app resets the demo.**

---

## Suggested presentation flows

**1 · Discover professionals:** Discover → craft tile → listing (filter by craft, city,
experience or name) → profile → portfolio → full-screen viewer. Tap a showreel to open the Screening Room.

**2 · Your profile:** Register → Profile tab → **Create Profile** (now with gender, playing age and height
for audition matching) → add portfolio photos (max 10).

**3 · Admin (separate session):** Welcome → Admin login → approve or reject profiles → feature
profiles → manage categories → **approve casting calls**. Admins only see the dashboard. Approvals land
in the member's own notification inbox the next time they log in.

**Reels:**
1. Open the **Reels** tab: a full-screen vertical feed of every member's reels.
2. Tap a craft chip at the top (e.g. Actors) to see only that craft.
3. Use **Filters** for Male / Female / Children and city.
4. Interactions: double-tap to like, tap to pause, toggle sound, shortlist.
5. Tap **+** to record or pick a video on the phone and post it with a caption.

**Uploads from the phone:** profile photo, portfolio photos (up to 10), event posters and reels all
open the camera or gallery. "Use demo sample images" is still offered for presentations.

**4 · Auditions (new):**
1. Log in as the demo user (Aarav, a director in Hyderabad).
2. Open the **Auditions** tab. **For you** lists postings Aarav matches, such as "Director for a Telugu
   indie music video".
3. Open it. **Who can apply** checks each requirement against his profile (✓ / ✗).
4. Tap **Apply now**. His profile, portfolio and showreel are attached automatically.
5. About 12 seconds later the fictional organiser **shortlists** him and a notification arrives. Track it
   in **My applications**.

**5 · Post a casting call (new):**
1. Events → **Post** opens a 3-step wizard: **Role → Requirements → Details**.
2. The footer shows live how many members the posting will reach.
3. Submit. The posting goes to the admin review queue.
4. Log out, sign in via **Admin login → Casting calls & events**, and tap **Approve & publish**. It goes
   live and is delivered to every matching member's inbox.
5. Aarav's own seeded casting call ("Lead actress — Charminar at Dawn") already has 3 applicants. Open
   it and move them through Shortlist → Audition call → Select (each step has Undo).

---

## Design language: "CinemaCinema Utility"

Built on **Material Design 3** (light). It borrows patterns from high-utility consumer apps:

- **Top bar and banner:** a city selector, a search bar, a strip of category icons and an auto-scrolling
  banner of featured postings.
- **Poster rows:** horizontal rows of poster cards with an Apply pill.
- **Quick actions:** a 4-column grid of pastel icon containers.
- **Buttons:** one bright accent colour for primary actions, with black labels.
- **No hidden navigation:** five visible tabs.

| Token | Value |
| --- | --- |
| Canvas / cards / borders | `#FFFFFF` / `#F6F6F8` / `#E8E8EC` |
| Text | Charcoal `#1A1A1A`, muted `#6B6B73` |
| Brand: Marquee Gold | `#F2B705` (fills and buttons only, with black text); `#8A6500` for gold text on white |
| Status | Success `#1E9E5A` · Urgent / closing soon `#E5484D` · Warning `#C77700` |
| Pastel containers | Gold `#FFF6D6` · Blue `#E8F0FE` · Green `#E6F4EA` · Rose `#FCE8EC` · Violet `#EFE9FB` |
| Type | Plus Jakarta Sans (headings, −0.02em) · Inter (UI) · JetBrains Mono (timecodes, metadata) |
| Geometry | 8pt grid, 16px margins, 16px card radius, 8px tag radius, pill CTAs, 64px bottom bar |
| Motion | `cubic-bezier(0.22, 1, 0.36, 1)`, scale(0.98) on press, shimmer skeletons while loading |

The **Screening Room** (showreel player) is the one dark screen, to keep a theatre feel.

**Navigation:** **Discover** · **Reels** · **Events** · Profile (4 tabs; the app opens on Discover). The Profile tab also holds account,
settings, applications and logout.

**Discover** has a city selector, notifications, search and a Featured row, then BookMyShow-style poster tiles for the 24 crafts. Inside a craft, people appear as a 3-column poster
grid with an **All / Male / Female / Children** switch. Children = playing age under 18. The two child
sample profiles intentionally have no photos.

### Brand: icon, theme and splash

- **Name:** CinemaCinema (home-screen label, splash, wordmark).
- **App icon:** original artwork (no photography). A black-and-white clapperboard with its stick raised on
  poster yellow `#EB9A0A`, with a hand-lettered **cinema** below it. Shipped as Android legacy and
  adaptive icons (artwork kept inside the safe zone) and the full iOS set. Master:
  `assets/branding/app_icon_1024.png`.
- **Theme "Cinema Collage":** taken from the poster.
  - Colours (**Poster Yellow**): yellow `#EB9A0A` for buttons (charcoal text), the active nav pill,
    badges, and the splash and icon canvas. Charcoal `#1A1A1A` for text. Warm cream `#FBF6EC` for the app
    canvas, with white cards and inputs on top. A darker yellow (`brandText`) is used for yellow text on cream.
  - Type: Oswald condensed headings, Cormorant Garamond for the wide serif "CINEMA" wordmark, Inter for UI.
  - White **torn-paper** labels echo the poster's "CINEMA?" strip.
- **Splash:** on poster yellow, a black clapperboard claps **3 times**. Each clap (with a haptic hit) stamps
  a torn-paper **CINEMA** strip, building CINEMA · CINEMA · CINEMA. The tagline follows, then Welcome,
  which shows the poster as its hero image.

---

## Architecture

```
lib/
├── main.dart, app.dart           # wiring, theme, AppScope
├── core/                         # theme tokens, motion, routes, validators, formatting
├── data/
│   ├── models/                   # Professional, CraftCategory, Opportunity, Application,
│   │                             # AppUser, AppNotification, matching.dart (rules engine)
│   ├── mock/                     # sample professionals, categories, opportunities, notifications
│   └── repositories/             # interfaces + in-memory mock implementations
├── state/                        # AppState (ChangeNotifier) + AppScope (InheritedNotifier)
├── widgets/                      # design-system components
└── screens/                      # splash, welcome, auth, home, explore, auditions, listing,
                                  # profile, my_profile, account, admin, reel
```

**Matching engine** (`lib/data/models/matching.dart`): a single pure function decides:
- who is notified when a posting goes live,
- what appears in **For you**,
- who may apply,
- the ✓ / ✗ checklist on each posting.

The criteria are craft, gender, playing-age overlap, languages (any of) and minimum experience.

### Plugging in a real backend

Screens only talk to `AppState`. `AppState` only talks to the repository interfaces in
`lib/data/repositories/repositories.dart`:

- `ProfessionalRepository`
- `CategoryRepository`
- `OpportunityRepository`
- `AuthRepository`
- `NotificationRepository`

Implement them, for example with Firebase or a REST API, and swap them in `lib/main.dart`.

For production you would also:
- run matching server-side,
- deliver casting alerts as push notifications (FCM/APNs),
- replace `showMockMediaPicker` with `image_picker`.

---

## Scope

The original brief excluded event publishing and audition booking. Auditions, crew calls and events
were added later at the client's request, **free postings only**. Still out of scope:

- payments, paid events and subscriptions
- booking audition time slots
- in-app chat
- real authentication and a database
- cloud uploads
- real push notifications
- cloud storage: uploaded photos and videos stay on the phone for the session only

## Assets and credits

- Fonts (bundled, SIL Open Font License): Plus Jakarta Sans, Inter, JetBrains Mono.
- Photography: sample images from [Unsplash](https://unsplash.com) (Unsplash License), resized and
  bundled. All names, biographies, production houses, postings and contact details are **fictional**.
  Phone numbers use the invalid `+91 00000` range.
- Showreel playback on profiles is simulated over a poster frame. Sample reels stream short public test
  clips (samplelib.com, test-videos.co.uk, MDN CC0, filesamples.com). Replace them with real member reels
  before launch.

Replace the sample photography with licensed or client-supplied images before any public release.
