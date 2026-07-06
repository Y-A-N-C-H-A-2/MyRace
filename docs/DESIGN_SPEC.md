# MyRace — Design Spec (derived from project/MyRace.dc.html)

This condenses the Claude Design prototype (`project/MyRace.dc.html`, `project/ios-frame.jsx`)
into an implementation spec. The prototype file uses a custom templating DSL (`sc-if`,
`sc-for`, `{{ }}`) — don't copy its structure, just its visual output and content.

Source of truth for exact values (colors, copy, layout) is the HTML file itself; read it
if anything here is underspecified. Line numbers below refer to `project/MyRace.dc.html`.

## Brand

- App name: **MyRace** 🏁
- Tone: playful, warm, social fitness/habit competition (Duolingo x BeReal x Strava)
- Fonts: **Baloo 2** (weights 500/600/700/800) for headings/numbers/buttons, **Nunito**
  (400/600/700/800/900) for body text. Both on Google Fonts.

## Color tokens

| Token | Hex | Use |
|---|---|---|
| `bg` | `#FFF7ED` | screen background |
| `text` | `#3B2313` | primary text |
| `textMuted` | `#A2846A` | secondary text |
| `textMuted2` | `#B49A80` | tertiary text (timestamps, meta) |
| `textMuted3` | `#C9B49C` / `#C9A97E` | disabled/quiet text, chevrons |
| `primary` | `#FF6B35` | brand orange, active states, primary buttons |
| `primaryGradientStart` | `#FFB627` | XP bar / streak gradient start |
| `primaryLight` | `#FFF1E0` | orange tile/pill background |
| `primaryLightText` | `#E0641F` | text on `primaryLight` |
| `purple` | `#7C3AED` | secondary accent (hats, badges, podium bg) |
| `purpleDark` | `#5B21B6` | podium gradient end |
| `purpleLight` | `#F1E8FF` | purple tile/pill background |
| `purpleLightText` | `#6B5590` | text on `purpleLight` |
| `success` | `#2FB78E` | positive movement, connected state |
| `successLight` | `#EAF7EF` | success pill background |
| `danger` | `#E8506B` | negative rank movement |
| `card` | `#FFFFFF` | card background |
| `border` | `#F4E7D7` | hairline borders/dividers |
| `borderStrong` | `#FFD9AE` / `#FFB627` | input focus / "you" row highlight border |
| `rowYouBg` | `#FFF1E0` | "you" row background in leaderboards |

Shadows are soft: `0 6px 18px rgba(59,35,19,.06)` for cards, `0 6px 16px rgba(255,107,53,.35)`
for primary buttons (colored glow). Corner radii are large and consistent: 999px (pills/avatars
outer), 22-26px (cards), 14-20px (tiles/inputs).

## Avatar ("blob mascot")

Every user has a round blob-creature avatar, not a photo:
- Shape: a circle-ish blob using asymmetric corner radii (CSS `46% 54% 52% 48% / 58% 52% 48% 42%`)
  — in Flutter, approximate with a custom rounded shape or a slightly irregular `BorderRadius`
  per corner (e.g. topLeft 46%, topRight 54%, bottomRight 52%, bottomLeft 48% of size), or simplest:
  a `Container` with an asymmetric `BorderRadius.only(...)` computed from size.
- Fill: two-stop radial gradient, center at ~32% from left / 28% from top, e.g.
  `radial-gradient(circle at 32% 28%, colorA, colorB)`.
- Face: two small vertical oval "eyes" and a bottom-arc "mouth" (a half-circle border), all in
  `#3B2313`, positioned proportionally to the blob size (see HTML lines 64-68, 110-112, 246-248,
  278-280 for proportions at different sizes).
- Eye height changes with mood: normal/fired = tall oval (~13px at 92px avatar size), sleepy =
  short oval (~4px) to read as closed/squinting eyes.
- Optional accessory: a small rounded rectangle "hat/hair" band across the top in `#7C3AED`,
  shown on the hero/profile avatar only.
- A small circular mood-badge (⭐ happy / 🔥 fired / 💤 sleepy) floats at bottom-right of the
  hero avatar on Home/Profile.

Named avatar color pairs (used consistently for the same person across every screen — store as
two hex colors per user):

| Person | Color A | Color B |
|---|---|---|
| Maya (the current user) | `#FFC98A` | `#FF6B35` |
| Sarah | `#C4A5FF` | `#7C3AED` |
| Leo | `#FFE29A` | `#FFB627` |
| Dev | `#FFA8C5` | `#F43F72` |
| Priya | `#B9E8D8` | `#2FB78E` |
| Tariq | `#FFB49A` | `#F04E23` |
| Emma | `#E4C9FF` | `#A855F7` |
| Jonas | `#FFD9A0` | `#F59E0B` |
| Zoe | `#FFC3B0` | `#FB7185` |
| Ana | `#C9E4FF` | `#5B8DEF` |
| Omar | `#D8F0B2` | `#84CC16` |

## Navigation structure

Bottom tab bar (mobile) with 5 tabs, each a filled/grayscale emoji icon + label, active tab
tinted `primary` / inactive `textMuted2` + grayscale filter:

1. 🏠 Home
2. 🏁 Races (Tournaments)
3. 🏆 Ranks (Leaderboards)
4. 👥 Friends
5. 🙂 Profile

Screens reached by pushing on top of a tab (not a 6th tab), which should still highlight the
parent tab as active:
- **Create race** (pushed from Races, back → Races)
- **Race detail / live leaderboard** (pushed from Races, back → Races)
- **Podium / results** (pushed from Race detail, back → Race detail)
- **Connected apps** (pushed from Profile, back → Profile)

On tablet / wide layout (see "Wide layout" below), the bottom tab bar becomes a persistent left
nav rail instead.

## Screens

### 1. Home / Dashboard (lines 46-123)
- Header: greeting "Hey {name}! 👋" (Baloo 2, 26px, 800) + a mood line under it (small, muted,
  changes with mood — e.g. "You're on a roll — 2 goals left today"). Top-right: a white pill
  showing 🔥 + streak day count + "day streak" label, flame pulses gently.
- Hero card: soft peach gradient background, contains the hero avatar (floating idle animation)
  with mood badge, next to Level + title ("Level 12 · Trailblazer"), an XP progress bar
  (orange→yellow gradient fill) with "340 / 500 XP" label, and a line teasing the next unlock
  ("160 XP to Level 13 — new scarf unlocks 🧣").
- "Today" section header with "+132 pts so far" on the right.
- Row of 3 stat rings (steps 👟, pages 📖, gym 💪): each a circular progress ring (SVG-style,
  colored per category: orange/purple/green) with the icon centered, a bold value below
  ("6,842", "22", "1 / 1"), and a small caption ("of 8,000 steps").
- "Friends right now" activity feed: list of cards, each with a small friend avatar, a line
  "**Name** did X" with name colored `primary`, a timestamp + points/context line below, and a
  trailing emoji reacting to the activity.

### 2. Tournaments / Races (lines 126-182)
- Header "Races 🏁" + primary pill button "+ Create a race" (top right).
- Two pill tabs: "My races" / "Browse open" (active = dark filled `#3B2313`/cream text,
  inactive = white/muted text).
- **My races** tab: list of race cards — icon tile (color varies per category), race name,
  meta line ("Steps · Dorm Floor 3"), the user's rank on the right ("#2" + "your rank" caption),
  a row of overlapping participant avatar previews (4 shown, overlapping -6px, white border) +
  "N racers" label, and a time-left pill ("⏱ 2d 14h") top-right of that row. Tapping opens
  Race detail.
- **Browse open** tab: list of open/public race cards — icon tile, name, meta ("Steps · CS 301 ·
  1 week · 14 in"), and a trailing Join button that becomes "Joined ✓" (green) once tapped.

### 3. Create race (lines 185-222)
- Back chevron + "New race" title.
- "NAME YOUR RACE" labeled text input (placeholder-style default text shown, editable).
- "CATEGORY" — 2x2 grid of selectable chips: 👟 Steps / 📖 Pages / 💪 Gym / 🌀 Mixed. Selected =
  light-orange bg + orange border + dark-orange text; unselected = white bg + peach border +
  muted text.
- "DURATION" — row of 3 pill chips: 3 days / 1 week / 2 weeks, same selected/unselected styling.
- "WHO CAN JOIN" — 2x2 grid of chips with icon + label: 👯 Friends / 🎓 Class / 💼 Team /
  🌍 Public, same styling.
- Primary gradient CTA button "Create race 🏁" full width, plus a small caption below: "Friends
  get an invite the moment you hit create."
- Submitting creates the race (via API) and navigates to the new race's detail screen.

### 4. Race detail / live leaderboard (lines 225-262)
- Colored header (orange gradient) with back chevron, race name + "Steps · Dorm Floor 3 ·
  8 racers" meta, and a time-left badge ("2d 14h" / "left"). Below: a white pill button
  "🏆 Last week's results ›" opening the Podium screen.
- Ranked list of every racer: rank number (top 3 tinted orange, rest muted), avatar, name +
  subtext (today's activity, streak note, or "so close — N behind!" for the user), score, and a
  rank-movement indicator (▲N green / ▼N red / — muted). The user's own row is highlighted
  (light orange bg + orange border).

### 5. Podium / results (lines 265-306)
- Full-bleed purple gradient background (`#7C3AED` → `#5B21B6`), confetti animation falling
  (toggleable via a prop/setting — treat as always-on celebratory effect, can be a Lottie/particle
  effect or simple animated shapes).
- Back chevron, small caption "DORM DASH · WEEK 3", big title "Race finished! 🎉".
- Podium: 3 columns (silver, gold, bronze order left→right), each with a medal emoji, avatar
  (gold is largest), name, and a colored block "podium riser" (gold tallest/yellow, silver
  mid/gray, bronze shortest/bronze-brown) showing place number and score.
- Below, a white/cream sheet (rounded top corners) with "Bonus medals" — 2x2 grid of bonus medal
  cards (icon + title + who-earned-it line): 📈 Most Improved, 🔥 Longest Streak, 🎯 Comeback,
  👑 Consistency King.
- A purple pill banner summarizing the current user's result: "You took silver — +250 pts & a
  new trophy 🥈".

### 6. Leaderboards (lines 309-335)
- Header "Leaderboards 🏆" + pill tabs to switch category: ⭐ Overall / 👟 Steps / 📖 Pages /
  💪 Gym (same dark-pill active styling as Races tabs).
- Ranked list (same row style as Race detail): rank, avatar, name, score, movement indicator.
  The user's row highlighted.

### 7. Friends & Groups (lines 338-373)
- Header "Friends 👥" + a search bar ("🔍 Search people or groups…").
- "Your groups" — list of group cards: icon tile, group name, meta ("14 members · Bookworm
  Battle live"), trailing purple badge text (e.g. "you're #2", "2 races", "new 🏁").
- "Suggested" — list of suggested-people cards: avatar, name, meta ("In CS 301 with you · Lv 9"),
  trailing "+ Add" button that becomes "Added ✓" (green) once tapped.

### 8. Profile (lines 376-437)
- Header row: avatar (accessory band), name "Maya 🏁", "Level 12 · Trailblazer · 2,391 pts",
  and a thin XP progress bar underneath.
- "Dress up your blob" — horizontally scrollable row of outfit chips (emoji + label): 🧢 Cap,
  🎀 Bow, 🕶️ Shades unlocked (full opacity, colored border); 🧣 Scarf "Lv 13", 👑 Crown "3× gold"
  locked (dimmed opacity, plain border) — i.e. unlock requirements shown as captions.
- "Trophy case" section header + compact summary "🥇 2 · 🥈 3 · 🥉 1" on the right. Below: a
  4-column grid of trophy tiles (icon + small label), locked ones dimmed with a 🔒 icon and
  caption like "Win 3 in a row".
- 2x2 grid of personal stat tiles: avg daily steps, pages this month, gym sessions, best streak
  (days) — bold orange number + muted label.
- "Connected apps" row (tappable, opens Connected apps screen): icon, "Connected apps" title,
  "Apple Health & Google Fit syncing" subtitle, chevron.

### 9. Connected apps (lines 440-464)
- Back chevron + "Connected apps" title.
- Explainer line: "Your activity syncs automatically — no manual logging. Steps, workouts and
  more flow straight into your races."
- List of integrations: Apple Health (❤️, connected), Google Fit (🩵, connected), Strava (🚴,
  togglable Connect/Connected ✓ — this one is interactive in the prototype, the other two are
  presented as already connected).
- A purple info card: "How syncing works" — "👟 Steps → Apple Health / Google Fit · 💪 Gym
  sessions → Strava & workouts · 📖 Pages → quick-log in one tap".

## Wide layout (tablet / desktop-class window) — lines 481-553

Only the **Home** screen needs a distinct wide layout (annotated in the prototype); other
screens can reflow with more horizontal padding / wider cards but don't need a bespoke layout.

- Left nav rail (persistent, ~210-240px wide): logo/wordmark, then Home/Races/Ranks/Friends/
  Profile as a vertical list (active = light-orange pill + orange text + icon), a small
  "current user" card pinned to the bottom (avatar + name + "Lv 12 · 🔥 14").
- Main column: greeting header + "+N pts today" ; a 3-up row of stat cards (steps/pages/gym,
  simple icon + value + caption, no rings needed at this width); "Your races" section as a 2-up
  grid of race summary cards (icon, name, meta, rank) plus a dashed "+ Create a race" tile.
- Right column (only if width comfortably allows a 3rd column, e.g. ≥ ~900-1000px): "Friends
  right now" feed, same content as the mobile feed but in a persistent column instead of a
  scrolling list on the Home screen.
- Breakpoint guidance: treat width < ~600 as phone (bottom tab bar), ≥ ~600 as the nav-rail
  layout; show the right-hand friends column only when width is generously large (e.g. ≥ 1000)
  since a real tablet in portrait won't fit 3 columns — a 2-column (rail + main) layout is the
  primary "wide" target given this only ships to iOS/Android.

## Copy / sample content

Use the exact sample names, numbers and copy from the HTML as seed/demo content (Maya, Sarah,
Leo, Dev, Priya, Tariq, Emma, Jonas, Zoe, Ana, Omar; races "Dorm Dash", "Bookworm Battle",
"Office Olympics", "Finals Week Step-Off", "5AM Club", "Page Turners United", "Marketing
Move-More"; groups "CS 301 Study Group", "Dorm Floor 3", "Acme Marketing") — see
`docs/API_CONTRACT.md` for how this maps to seeded backend rows.
