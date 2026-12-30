# NUmer 2.0 design language

Binding for every task that touches UI, in NUmer and in every module. It is written so that
an executor needs no taste judgment: if a value or a pattern is not in this document, do not
invent one. Stop and ask.

It keeps the look NUmer has today (Material 3 generated from the user's accent colour, the
system font, flat surfaces) and fixes the scale that today varies from screen to screen.
The decisions behind it are in [DECISIONS.md](numer2/DECISIONS.md), D-20 and D-28 to D-32.

Sections:

1. Rules of use
2. Tokens
3. Navigation and information architecture
4. Screen layouts: Home, News, Study, Campus, Settings
5. Components
6. States: loading, empty, error, offline
7. Motion, sounds and vibration
8. Copy
9. Modules: how `app_ui` maps onto this
10. Performance budgets
11. Banned patterns and the mechanical checks
12. What a UI task must deliver

---

## 1. Rules of use

1. New and changed UI uses only the tokens in section 2 and the components in section 5,
   imported from `package:numer_ui/numer_ui.dart`.
2. Existing screens are not restyled unless the task says so. When a task edits a widget, it
   brings that widget (not the whole file) to the tokens.
3. One accent: the user's seed colour, through `Theme.of(context).colorScheme`. No other hue
   is introduced by the interface.
4. Hierarchy comes from type and spacing. A screen has exactly one primary element: one
   filled button, or one large number, never both competing.
5. Lists of real content come first. No grids of decorative tiles, no rows of equal cards.
   Home is the exception: its grid holds the user's own widgets (section 2.8).
6. A container holds one self-contained item. No container inside a container.
7. Dark mode is designed, not derived by accident: every UI task shows both.
8. If this document and a module's own styling disagree, this document wins.

---

## 2. Tokens

All tokens live in `packages/numer_ui/lib/src/tokens/`. Names below are the Dart names.

### 2.1 Colour roles

The scheme is `ColorScheme.fromSeed(seedColor: accent, brightness: brightness)`, built once
by `NumerTheme.build({required Color seed, required Brightness brightness})`. Use roles,
never literals. A grey or black accent has no hue and takes the `neutral` variant.

| Use | Role |
|---|---|
| Page background, app bars, tab bars | `surface` |
| Block (a grouped set of rows), filled text field, image placeholder, skeleton base | `surfaceContainerHighest` |
| Bottom sheet and menu background | `surfaceContainerLow` |
| Primary text, icons that act | `onSurface` |
| Secondary text, meta, inactive icons, chevrons | `onSurfaceVariant` |
| Disabled text and icons | `onSurface` at alpha 0.38 |
| Divider, hairline border | `outlineVariant` |
| Screen title, the one primary action, selected state, links, progress fill | `primary` |
| Text and icon on a primary fill | `onPrimary` |
| Tonal button, selected row background | `primaryContainer` with `onPrimaryContainer` |
| Error text, destructive action | `error` |
| Error banner background | `errorContainer` with `onErrorContainer` |
| Scrim over an image (text on a photo) | `scrim` at alpha 0.5 |

The semantic colours the scheme lacks come from the theme extension `NumerColors`
(`Theme.of(context).extension<NumerColors>()!`):

| Token | Light | Dark | Use |
|---|---|---|---|
| `success` | `0xFF0F6B2E` | `0xFF81C995` | a positive status label, a completed check |
| `warning` | `0xFF8A4B00` | `0xFFFDD663` | a caution status label |
| `gold` | `0xFFE2A72E` | `0xFFD6AC4C` | the first place of a leaderboard and its cup |
| `silver` | `0xFFA9AEB8` | `0xFF9BA0AA` | the second place |
| `bronze` | `0xFFC48350` | `0xFFB57C50` | the third place |
| `onMedal` | `0xFF1A1B20` | `0xFF1A1B20` | the number on a medal |
| `live` | `0xFF4CAF50` | `0xFF4CAF50` | the light of somebody who studies now, never text |

Rules:
- `info` does not exist; use `primary`.
- Data colours (a course colour, a habit colour, a category colour chosen by the user) are
  content. They appear only as a 10 pt dot, a 40 pt avatar fill, a chart series, or a
  calendar cell. They never colour text, borders, backgrounds of rows, or buttons.
- Alpha is applied with `withValues(alpha: x)`. Allowed alpha values: 0.08 (skeleton), 0.12
  (pressed or selected overlay), 0.38 (disabled), 0.5 (scrim).
- `Colors.transparent` is allowed. Every other `Colors.*` and every `Color(0x...)` is banned
  outside `packages/numer_ui/lib/src/tokens/`, the avatar catalogue, and user colour presets.
- The two splash backgrounds shown before the theme exists (`0xFF121212`, `0xFFFFFFFF`) stay.

Contrast is tested, not assumed: `packages/numer_ui/test/contrast_test.dart` builds the light
and dark scheme for the twelve accent presets, and for 192 more over the whole picker, and asserts `onSurface` and `onSurfaceVariant`
on `surface` and on `surfaceContainerHighest` at 4.5:1 or more, `primary` on `surface` at
3:1 or more, and `success`, `warning`, `error` on both surfaces at 4.5:1 or more.

### 2.2 Type scale

System font. Never set `fontFamily`. Text styles come from `context.text` (the `NumerText`
extension), which reads the Material text theme and applies the weight and colour below.

| Name | Material base | Size / line | Weight | Colour | Use |
|---|---|---|---|---|---|
| `display` | `displayMedium` | 45 / 52 | 400, tabular figures | `onSurface` | a running clock, a GPA value. At most one per screen |
| `screenTitle` | `titleLarge` | 22 / 28 | 700 | `primary` | the title of a tab root or a pushed screen |
| `sectionTitle` | `titleMedium` | 16 / 24 | 700 | `onSurface` | the heading of a section |
| `rowTitle` | `bodyLarge` | 16 / 24 | 400 | `onSurface` | the main line of a list row, form text |
| `body` | `bodyMedium` | 14 / 20 | 400 | `onSurface` | paragraphs, sheet text |
| `meta` | `bodySmall` | 12 / 16 | 400 | `onSurfaceVariant` | secondary line, time, source, helper text |
| `status` | `labelMedium` | 12 / 16 | 500 | by state | the single status label of a row |
| button text | from the theme | 16 / 22 for `FilledButton`, 15 / 20 for `TextButton` | 600 | from the button | never styled by hand |

Rules:
- Allowed weights: 400, 500, 700. The tile scale (section 2.8) also uses 600.
- No `TextStyle(` and no `fontSize:` outside `packages/numer_ui/lib/src/tokens/`.
- At most five of these styles on one screen.
- Never shrink text for a language. A label that does not fit wraps to two lines, then
  ellipsizes. Rows grow in height; no fixed-height text containers.
- Layouts hold at a system text scale of 1.3.
- Numbers that change in place (clocks, counters) use tabular figures:
  `FontFeature.tabularFigures()`.

### 2.3 Spacing

A 4 pt grid. Only these values, from `NumerSpace`:

| Token | Value | Typical use |
|---|---|---|
| `xs` | 4 | icon to its label, title to its meta line |
| `sm` | 8 | between related controls |
| `md` | 12 | leading element to text in a row; between blocks in a section |
| `lg` | 16 | screen side padding; inner padding of blocks and sheets |
| `xl` | 24 | between sections |
| `xxl` | 32 | top padding of an empty or error state |
| `xxxl` | 48 | bottom clearance above a floating action |

- Screen side padding is always `lg` (16).
- Space between two sections is `xl` (24). Space between a section title and its content is
  `sm` (8).
- Use `SizedBox` and `EdgeInsets` with these constants only. No literal numbers.

### 2.4 Radii

From `NumerRadius`. Each value has one job.

| Token | Value | Used for |
|---|---|---|
| `sm` | 8 | thumbnails up to 56 pt, skeleton lines, small tags inside data views |
| `md` | 12 | images in rows, the boxes of a code |
| `lg` | 16 | blocks, toasts, hero images |
| `xl` | 20 | the top corners of bottom sheets |
| `tile` | 24 | Home widgets and the cards of the redesigned tabs |
| `field` | 28 | text fields and number boxes, as round as the buttons beside them |
| `full` | 999 | avatars, dots, the floating action |

Material's own defaults stay for system dialogs. The floating tab bar is a pill: its radius is
half its height (32).

### 2.5 Elevation, borders, shadows

- Elevation is 0 everywhere, including the floating action. Separation comes from a surface
  role or a 1 px `outlineVariant` divider.
- No `BoxShadow` in new UI. Two shadows remain: the toast's default and `NumerShadow.lift`,
  under a Home tile that is held and the bar that belongs to it. `NumerShadow.halo` is not a
  shadow but the green light around somebody who studies ([Groups](#46-groups)).
- Blur exists in one component, `NumerTabBar`: `surface` at 70% (64% in dark) over a blur of
  22, with a 1 px `onSurface` line at 8%. `check_design` exempts that one file.
- An element gets at most one of: a fill, a border. Never both, and never a fill plus a
  border plus a tint. Two exceptions: a filled input shows an error with a
  2 px `error` border on top of its fill, and the tab bar has its line.
- No coloured stripe on the side of a container.

### 2.6 Icons

- One family: Material `Icons`. Outlined variant by default (`Icons.event_outlined`); the
  filled variant only for a selected state (the active tab, a set favourite).
- Sizes: 24 in rows, app bars and tab bars; 20 for a trailing chevron; 16 inline with `meta`
  text.
- Colour: `onSurfaceVariant`, or `onSurface` when the icon is itself the action, or
  `primary` when selected.
- An icon appears only where it helps scanning. Rows in a list of the same kind either all
  have a leading icon or none do. No icon inside a coloured circle.
- Every icon-only control has a `tooltip`.
- No emoji anywhere. No sparkle, wand or star icon for AI features.
- Outside this rule, as content: the avatar catalogue and habit icons chosen by users
  (`DECISIONS.md` D-30).

### 2.7 Touch targets

Every interactive element is at least 48 by 48 pt, even when its visual is smaller.

### 2.8 Tiles, press and springs

Home and the redesigned tabs are built from tiles: `surfaceContainerLow`, radius `tile`, 16
inner padding, no border, no shadow. Side padding is 18 and the gap between tiles is 14.

- Text on tiles uses the tile scale in `NumerTileText` (`micro`, `label`, `labelStrong`,
  `item`, `itemStrong`, `heading`, `figureSmall`, `pageTitle`, `figure`, `figureLarge`,
  `clock`). One figure per tile, the accent at most once.
- Home widgets are drawn at 170 by 170 (small), 354 by 170 (medium) or 354 by 354 (large)
  and scaled to the screen. Text inside them grows with the system setting up to 1.15.
- No icons in Home widgets. Copy is short enough to need no ellipsis.
- A tile or a control reacts to a press through `NumerPressable`: a small scale down and a
  spring back. The background never changes colour and there is no ripple.
- Movement uses the springs in `NumerSpring`, never a hand-made curve. With reduce motion on,
  things fade instead of moving.
- A sheet covers at most 80% of the screen height. Only pushed screens are full height.
- An empty tab shows one plain sentence on the background: no panel, icon or button.

---

## 3. Navigation and information architecture

### 3.1 Tabs

Five destinations, in this order. The Campus tab is shown only when at least one campus
module is visible to the user; otherwise the bar has four items.

| # | Label EN / RU / KK | Icon (inactive / active) | Root screen |
|---|---|---|---|
| 1 | Home / Главная / Басты | `home_outlined` / `home` | Home |
| 2 | Habits / Привычки / Әдеттер | `check_circle_outline` / `check_circle` | Habits |
| 3 | Study / Учёба / Оқу | `school_outlined` / `school` | Study |
| 4 | Groups / Группы / Топтар | `group_outlined` / `group` | Groups |
| 5 | Campus / Кампус / Кампус | `apartment_outlined` / `apartment` | Campus |

Reuse the existing ARB keys for Home, Habits and Groups. Add `navStudy` and `navCampus`.

Events, Marketplace, Piano room, Classrooms and Schedule can be tabs too, once their module is visible. They wait in the
Hidden bucket of the settings until they are chosen (`ModuleTab`), under a short name where the full
one is too long (`tabLabel`). In the bar a module starts when its tab is first
opened, has the avatar at the end of its header instead of a way back (`NumerTabScope`), and
starts again after ten minutes away.

This is the order until another one is chosen in the settings. A tab without a place in the bar opens
as a page over the others when something leads to it, with a back arrow in its header.

Both platforms use one floating bar, `NumerTabBar`:

- 64 high, 16 from the sides. From the bottom: 24 over a gesture strip (an inset up to 34),
  8 above a taller row of system buttons, 16 when there is no inset.
- An icon (24) over a `micro` label. The current tab is `primary` with the filled icon, the
  others `onSurfaceVariant`; the change fades over `base`. A press scales the slot, no ripple,
  and it answers like any press. Labels grow up to 1.15 and shrink rather than being cut.
- The page scrolls under the bar and ends at `tabBarClearance(context)`
  (`lib/shared/widgets/tab_bar_clearance.dart`), the only source of that number.
- The keyboard covers the bar. A toast appears above the bar, or above the keyboard.
- A tap opens its tab at once: the page changes in place and fades in over `fast`. Tabs neither
  slide nor turn with a swipe, sideways drags belong to what is on the page.

### 3.2 Tab root header

Every tab root uses `NumerShellHeader`, a sliver on `surface` with 18 side padding:

- Title: the name of the tab in `pageTitle` (24, bold, `primary`), which the header applies
  itself. A long title shrinks first. Home has its own header (section 4.1).
- Scrolling: 68 high below the safe area. It leaves with the page and fades over the first 40;
  only a plain strip stays under the status bar. Below a tall status bar the row starts up to
  11 higher, so a 47 inset gives 104 in all.
- Actions, right to left: the avatar button (the user's avatar at 32 pt inside a 48 pt
  target, tooltip "Settings", opens Settings), then at most two `NumerIconAction` for that tab.
- While a tab edits its list, `editing` replaces the actions and the avatar, and the header
  slides back and stays, 56 high with a 1 px `outlineVariant` line, so "Done" is in reach.

### 3.3 Pushed screens and modules

- A pushed screen is a `NumerScrollPage`: back arrow, title, at most two icon actions, and all of it
  scrolls away with the page. Only a module keeps a fixed bar, over its own sections. With
  `isOverHeader` what reaches out of the page is drawn above the header, as the stars in Settings.
- Search in such a header is `NumerSearch`: the field grows out of the search icon over the title
  and the other actions, the content fades to the results, and the back arrow alone closes it.
  There is no cross.
- Every pushed screen covers the tab bar (it is pushed on the root navigator). There is never
  a second bottom bar.
- A module opens as a pushed screen wrapped in `NumerModuleScaffold`. A feature with its own header
  that scrolls away and its own back arrow uses `NumerModuleScaffold.bare`, which adds no bar
  (Marketplace). Otherwise:
  - app bar as above, title = the module name;
  - optional sections as a text-only Material `TabBar` under the app bar (at most four tabs,
    indicator `primary`, labels in sentence case). This replaces any bottom bar the module
    had on its own;
  - at most one floating action (section 5.6).
- Short tasks (add, edit one item, confirm, pick) are bottom sheets, not screens.
- Navigation depth: tab root, then one screen, then at most one more. Deeper flows are
  sheets.

### 3.4 Module registry

A module is one `ModuleDescriptor` in `lib/app/modules/module_registry.dart`:
`id`, `title`, `subtitle` (both read from the localizations), `icon`, `section` (`study` or
`campus`), `flagId` and a lazy `builder`. The Study root renders the visible
descriptors as rows, the Campus root as panels. A module never enters the tab bar on its own, only
when it is chosen in the settings.

### 3.5 Where everything goes

| Existing screen or element | NUmer 2.0 location |
|---|---|
| Home: streak title | Home streak header (section 4.1) |
| Home: sync status pill | `meta` text under the Home header, only when offline or failing |
| Home: active session bar | Home and Study, top; opens the course sheet |
| Home: course list, reorder, swipe to delete | Study root (section 4.3) |
| Home: course time sheet (timer, stopwatch, pomodoro) | the course sheet |
| Home: add course (pill or FAB) | Study header action (`add`) |
| Home: AI analysis (pill or FAB) | no entry point while it is paused |
| Home: goals popup from the credits badge | a row of the Edit course sheet |
| Habits tab and its sub-screens | Habits tab, one screen with sheets (section 4.7) |
| Statistics tab | screen pushed from the header of Study |
| History | the other side of the Statistics screen |
| Habit report download | removed with the habit statistics |
| Groups tab, leaderboard, member sheet, manage screen | Groups tab (section 4.6) |
| Account tab ("Settings") | Settings screen, opened from the avatar |
| Calendar export | Settings, its own pop-up |
| Reflection sheet after a session | removed with the notes |
| Profile setup | a page after sign-in with one question at a time in the middle of the screen: the character and the name, the major, then the contact with a round tick for the terms and one for the privacy policy. The dots of the tour say which step it is, an arrow at the bottom goes on, one in the upper left corner goes back, sign out stands in the upper right corner |
| `/timer` screen, `/alarms` screen | no entry point (none exists today); removed as dead code in the shell task |
| Connections feature | stays hidden |
| GPA (Gradus) | inside the course sheet; its GPA stands on Study and Home |
| Events, Marketplace (Muto), Piano room (Clavis), Classrooms, Schedule | Campus root panels, or tabs when chosen |
| News | hidden for now, the "News" screen has no entry point |

---

## 4. Screen layouts

Vertical order is exact. Paddings follow section 2.3.

### 4.1 Home

```
Streak header      date, weekday, streak            action: avatar with the stars
[sync line]        meta text, only when offline or sync failed
[ActiveSessionBar] only while a session runs
Widget grid        two columns of small, medium and large tiles
"Edit Home"        text button under the grid, hidden while editing
```

Streak header (`lib/features/home/header/`):

- In the place of the header of the other tabs: the date in `pageTitle`, below it the weekday in
  `label` and the streak in words in `labelStrong` and the accent. The avatar on the right has the
  streak's ring, stars and badge ([5.12](#512-streak)). A screen reader hears the date and the
  streak as one heading.
- Without a streak only the date and the weekday are there. A streak that starts or ends fades.
- It leaves with the page like the header of the other tabs.
- While editing, a plus button and "Done" take the place of the streak and the avatar and stay on screen.

Grid (`lib/features/home/grid/`):

- Tiles keep the order of the user and fill the first free slot. The column is the screen less
  18 on each side, at most 460 wide and centred.
- A tap opens what the widget shows. Holding a tile opens a bar with the three sizes and
  "Remove". Moving the finger, or holding on, picks the tile up. The page and the tab bar are
  dimmed around the open bar, and a tap anywhere else, the tile included, only closes it.
- While editing, tiles sway and carry a minus badge, a tap opens the same bar, and a tile can be
  dragged at once. A dragged tile casts `NumerShadow.lift`; the others move aside, and the page
  scrolls near its edges. "Done", back or a tap on empty space ends editing.
- "Remove" asks in a confirm sheet.
- With reduce motion tiles have an outline instead of swaying, and fade instead of moving.
- Moving, resizing and removing are also accessibility actions of each tile. With a keyboard the
  arrows move a tile and Enter opens its bar.

First-run tour ([implementation](../lib/app/tour/)), once per new account and again from
Settings:

- Use the real app screens, the real tab bar and the account’s accent. The tour brings its
  own sample data. The launch mark releases its dot, which opens into an uneven accent rim
  around the current target. The dimming is a scrim with a hard-edged cutout.
- It arrives in 800 ms: the own page darkens, then the sample one fades in under the dark, and
  only then the dot moves. At the end the sample one fades back the same way.
- Keep the Calm pace. The rim stretches on takeoff, settles after opening and stops moving
  after a brief idle period. Modules open and close as ordinary pages. The rim
  waits until a screen has come to rest, and moves with what it frames. Where the tour presses
  something, the drop is a plain, slightly uneven cursor in the accent that points at it and dips. At the end the drop returns to the centre mark,
  holds briefly and gives way to Home.
- The screen fills the phone exactly as in the app and is never pushed together to make room
  for the words. They stand at its lower end, in the dark it sinks into: the progress dots, the
  title and one short line, centred, then the back arrow, Finish and the forward arrow, without
  a panel. The tab bar keeps its place under them, dimmed; on a small phone or with large text
  the words cover it.
- Where the words would hide what is shown they fade out and return at the upper end. They keep
  their side within a stop while it is free, and each stop starts at the lower end.
- A step that says nothing new follows after 900 ms, one with new words after 1400 ms.
- Arrows and swipes move the tour; the example can be advanced by tapping the highlighted area.
- With reduced motion, fade the highlight and the pushed screens. Screen readers hear the
  step and its copy together, followed by the three controls.

"Add widget" sheet (`lib/features/home/gallery/`), on `surface`:

- A wall of previews at the size they have on Home. A widget that is there already says
  "On Home" and can be added again.
- A tap opens the widget in its three sizes, changed by a swipe or the switch, with one button
  that adds it. Holding a preview carries it onto Home while the sheet leaves.

Rules:

- The GPA and Marketplace widgets are neither offered nor drawn while their module is hidden, their
  place is kept. Upcoming follows Events and Piano room the same way, but stays while it holds something.
- Marketplace cards (`faces/market/`): the price in `figure`, the first one in the accent, the name
  under it, in the large one the photo of the listing fills the right side. Up to two more edges lie beneath, moved by up to 4 and
  tilted by 1.5° to 5°, always the same for one listing. A swipe past 35% of the width or a flick
  answers: the card tilts by up to 6° over the word of the answer and leaves in 220 ms, the next
  ones settle in 420 ms. With reduce motion they change places at once. Screen readers get both
  answers as actions. Without cards there is only "All caught up".
- Pull to refresh runs a sync pull.
- Home makes no module network call and creates no module object, except for the Marketplace
  widget: `MarketDeck` reads offers only while such a widget is on Home, at most every two
  minutes and when Home is pulled down.

### 4.2 News row and News screen

Hidden for now, kept for when News returns.

A news row:

```
title            rowTitle, at most 2 lines
meta line        meta: source, then date
```

- Meta for an announcement: `NUmer, Nov 27`. For an event: `Event, Dec 12, 18:00, Block C3`
  (kind, date, time, place; parts joined by a comma and a space; missing parts dropped).
- A pinned announcement shows the status label "Pinned" in `primary` at the start of the
  meta line. No other label.
- No images in feed rows.
- Tap: an announcement opens the announcement screen (title as `screenTitle` in the app bar,
  date as `meta`, body as `body`, text only). An event opens the Events module at that event
  when the module is visible; otherwise an event detail built from the feed item.
- The "News" screen is the same rows in one list, newest first, pinned on top, at most 30,
  no pagination, scroll position restored on return.
- When a refresh fails and a cached feed exists, show the cache and one `meta` line above
  the first row: "Updated 10 min ago".

### 4.3 Study

Plain rows on the background, no panels and no dividers between them. Side padding is 18, as on
Home.

```
NumerShellHeader   title: the semester as a NumerTitleButton, "Study" before there is one
                   actions: Statistics (Icons.bar_chart_rounded), add course, avatar
[ActiveSessionBar]                   a tap opens the course sheet

GPA                                  centred: figure and letter, credits beneath
Courses                              the course rows
Row per other study module           bottom of the list, text at 18 like the rest
```

- **Sections** stand on the background without panels and dividers. GPA is a
  figure, not a button. A section without data is not there: GPA needs a course with a
  grade record.
- **Title that opens something** (`NumerTitleButton`): a small accent arrow down beside the words, turned
  up while open, or one to the right (`leadsAway`) that moves a little under the finger when the title
  leads to a page. No line and no background. The semester turns, the group in Groups leads away.
- **Semester chooser**: a tap on the title dims the page and unfolds a line with the GPA of every
  semester, the oldest first, also when there is only one. A tap picks one, or the finger pulls the
  dot along the line and it lands on the nearest one. More than fit scroll sideways, and a dot held
  at the edge carries the line on. The page changes at once and the line folds by itself. While
  it is open the statistics turn into a red bin, and the plus goes around once and adds a semester;
  it goes back around as the line folds. A tap on it turns the panel
  into a season, a year between two arrows and a check on the right that adds it, and both icons
  leave. The bin removes the chosen
  semester after a question that counts its courses. Without a semester the
  title opens that form. A semester without courses shows
  only "Nothing yet" in the middle until one is added. Another semester is only
  looked at, the current one stays the same.
- **Course row:** a dot of 44, the name on up to two lines with the credits under it, and on the
  right the letter with its points under it. A course without a letter says "In progress", in an
  earlier semester "No grade". The dot of a completed course carries a check. A tap opens the
  course sheet, holding lifts the row to reorder it, a swipe to either side asks before it deletes.
- Courses of another semester than the current one are left out, unless that would leave the list
  empty.
- **No courses:** only "Nothing yet", centred on the background. The header adds one.

**Course sheet**: the name in the centre between the icon of the other half and edit and delete, which are disabled while the course is
running, and one of its two halves, the timer or the grades. A new course begins
with its timer. The last half is remembered and the icon at the left leads to the
other half: "A+", or the letter so far in `primary`, from the timer, a clock from the grades.
Every step below turns the sheet in place and has an arrow back. The timer's chooser has its line in the colour of the course. Timer, stopwatch
and pomodoro have one height, centred in it, so the sheet never moves between them; a break puts
"Skip break" where the rounds were counted. Both halves, and the letter of a completed course, are as
high as the timer, a longer list scrolls inside. The grades start with three buttons,
and the sheet shrinks to them: "Choose syllabus", "Add assignment" and "Final grade". With assignments they show the letter so far, how much is marked, one row per
assignment with its weight and score, and "Add assignment" with the weight that is left. A row
opens its score, two round fields with one "Done"; the pencil there changes the name and weight.
"Final grade" turns the sheet into the letters, one tap saves. The syllabus step says who reads the
file before one is chosen, then lists what was found; the check stays off while the weights add up
to more than 100%, shown in red. Assignments that weigh 100% together and all have a score are the final
grade by themselves, and taking a score back opens the course again. The letter, its points and "Completed, 85%"
then stand above "Assignments" with every row, without the way to the timer: the pencil takes its place
at the left, only the bin stays at the right. A course with a final grade is completed. Without assignments it shows the letter, the points, "Change"
and "Remove grade" in place of the timer, and takes no sessions until the grade is removed. I and IP leave a
course open. Marked work decides the letter with points, so the other ones are
dimmed. Edit course holds the name, the colours, a stepper for
the credits, up to 24, the weekly goal, which turns the sheet into its slider and back, and a switch that hides it from leaderboards. A
course with a grade record keeps at least one credit. Add course has the name, the
colours and the credits, from 6 and at least 1. A check adds it.
The colours are one row to swipe that ends with the circle of every hue.

**Statistics** (pushed, turns into History and back): week, month or year on the `NumerModeSwitch`
of the timer card, with its dates ("21 - 27 Dec", "December 2026", "2026") and steps back and forward; the total, one line that compares it with the
period before and stays empty for the first one, bars and the courses as bars in their colour. Touching a column, or sliding over
them, shows its day or month in place of the period: its name and time above, its courses below,
which fold and grow in place. A second tap returns to the period. A running
period is compared with the same moment of the one before. Without sessions it is one line.
The semester chosen in Study stands under the title in `label`, here and in History; both hold only
its courses. An earlier semester opens on the period it was studied last.

**History** (the other side of Statistics, `page_turn.dart`): the figures fade, then the sessions
rise under the same bar, where the title changes and the clock turns into a plus that adds time.
The arrow, back and a swipe from the edge turn it back, to the period that was open. Sessions stand
under their day with its total. A row opens a sheet with its length, course and time, and one button
that deletes it.

**Add time** (sheet): date, start and end as value rows, then the courses of the semester as
one row of cards to swipe sideways, without completed ones: the chosen one in the middle in its own
colour, the paler edges of its neighbours beside it. A tap brings a neighbour in, the row has no end.
A tapped row stays alone:
its name moves to the middle, the calendar or the time wheels open under it and a small "Done" or
back brings the rest back. An end before the start or ahead of now turns red and cannot be saved.

The title of a pushed page stands right after the arrow (`titleSpacing` 0). Study time above zero
and under a minute reads "< 1 min", never "0 min".

### 4.4 Campus

```
NumerShellHeader   title: "Campus"    actions: avatar

Panel per visible campus module:  name at the left, its screen peeking out at the right
Panel  "Coming soon"
```

- A panel (`CampusPanel`) is 146 high, `surfaceContainerLow` with radius `field`, 12 apart. The
  screen starts at 47% of the width, 38 from the top, turned by -9 degrees, and runs out of the panel.
- The screen is the one this account last saw (`ModuleCamera`, `ModuleShots`), without its header, in
  the current theme, accent and language. It is kept in the cache of the device and goes with the
  account. Before the first opening the module's `preview`
  stands there, a drawing without data (Marketplace), else a picture from `assets/campus/`:
  the real screen with the data of the tour and a plain tone for every photo, one for each language
  and theme, in the hue of the accent. `scripts/take_campus_looks.sh` takes them again when a module
  looks different.
- The page opens and closes like any other pushed page.
- Panel order is the registry order: Events, Marketplace, Piano room, Classrooms, Schedule.
- A module with `isAnnounced` whose flag is off stands last instead of the "Coming soon" panel: its name
  with "Coming soon" under it, the screen washed out, not pressable. Piano room is one until the club agrees.
- When there are more than eight panels, add a search field above them. Not before. "Coming soon" is
  hidden while something is typed.

### 4.5 Settings

A pushed screen opened from the avatar.

```
Title                                       actions: sign out, an icon
Avatar 104 with the streak, name, email     opens the profile

Panel  Streak levels, Marketplace, Telegram
Panel  Appearance, Tabs, Language, Notifications, Sounds and vibration
Panel  Week starts on, Progress bar, Export to calendar
Panel  App tour, Contact support

Privacy policy   Terms of use               words in `label`, side by side where they fit
Delete account
Version
```

- A panel is `surfaceContainerLow` with radius `tile` and no lines inside. A row (`SettingsRow`) is
  48 high: an outlined icon, the title in `item` and its value in the same style and
  `onSurfaceVariant` (`RollingText`: a new value rolls in over the old one). A press shrinks it.
- Each row opens one pop-up. Everything further happens inside it: a step takes the place of the
  one before and has a back arrow, no second pop-up opens over it.
- **Profile**: the avatar with "Generate" ([5.11](#511-avatar)), then the four fields
  (`NumerFormField` without a label, [5.5](#55-inputs-and-choices)). The check in the header saves
  and is there only while something differs from what is saved.
- **Appearance**: the theme as underlined words, then twelve accent colours in one line that runs
  past the edge and ends with any colour (`ColorSwatches`). The accent changes the app at once. Under them one switch
  gives the icon on the home screen the nearest of its colours, once Appearance is left, and another
  stops every avatar. Any colour opens the palette (`ColorMixer`), here and in a course: only the pad,
  the hue bar and Done are left.
- **Tabs** (`TabBoard`): the bar itself, its tabs sway like the widgets of an edited Home. A tab is
  dragged along the bar, or down into the bucket under it, which hides it; dragged back it returns.
  The others make room at once. Three tabs always stay and five are the most: a tab that would break
  this goes back to its place. Every drag has a semantics action.
- **Marketplace** (`MarketplaceStep`), only while the module is shown: the fields of a form
  ([5.5](#55-inputs-and-choices)) for Telegram and phone, the switches, then rows for blocked sellers
  and the community rules, each a step with a back arrow that keeps what was typed. The value names
  the first open contact and counts the rest ("Telegram +1"), or says "Add contacts". It is the last
  one this device saw; Settings asks the server nothing until the row is opened.
- **Telegram** (`TelegramStep`), while Events is visible, shows the last known name or "Link".
  It leaves the value blank until the first answer. The pop-up shows one line and "Link Telegram",
  or the name and "Unlink". Unlinking asks in place. A link from the bot puts the name in the
  question above a reminder to confirm only a link you opened yourself.
- **Contact support** opens a mail to the address. A phone without a mail app shows the address in a
  pop-up instead, a tap copies it. A link that does not open says nothing.
- **Language, week start, progress bar** (`ChoiceStep`): the choices under each other with a check
  on the chosen one. A tap chooses and closes.
- **Notifications**: a `Switch` in each row, and the whole row flips it. While the phone blocks
  notifications and one is on, a text button under them says so and opens the phone's settings.
- Signing out asks first. Deleting takes a hold of five seconds (one action for a screen
  reader) and a typed phrase, then Google asks for the account. A session of an older version types
  its password instead.
  Nothing closes the pop-up meanwhile.
- No row for sync: it runs by itself, and Home says when it could not.

### 4.6 Groups

```
NumerShellHeader   title: the group as a NumerTitleButton, opens Manage group
                   actions: invite, avatar

Today, Week, Month with the dates under it
Podium             second, first, third
Row per member     place, avatar, name, time, finger
```

- The columns and gaps are those of the redesigned tabs: 18 on each side, 14 between tiles.
- The first place has a gold cup above a circle of 100, the other two have circles of 80. A ring
  and a number in the metal of the place go around each. Name and time stand under it.
- **Studying now** is a green light outside the ring on the podium and a green dot on the avatar
  in a row. The light breathes; with reduce motion it stays still. The row says "studying now"
  to a screen reader, so the colour is never alone.
- A new ranking walks members to their places. Another period keeps the board, faded, until its
  times are read, then they count to the new ones and the board grows or shrinks.
- The period switch and the board stay at the top of the page, however small the group is.
- A second group stands below with its own name and board.
- Your own row is tinted and your name reads "You".
- The finger pokes while its tab is shown. It rests on members who studied, are studying or
  cannot be nudged, and a tap then says why. A group whose owner switched nudges off has none.
- Without a group: three random characters on the places of the leaderboard, each doing
  something and others after each start of the app, no sentence, "Create group" and
  "Find a group" under it, centred in the page. Finding is a sheet with one field for a name or an
  invite link and the public groups as rows without a background. It is as high as its groups, at
  most half the screen, and scrolls past that. Groups you are in are not listed. A join that fails says why there.
- A join turns the button into a check for 650 ms, then the sheet leaves. The page before fades
  away, and the name, the periods and the places of the group grow in one after another (`PopIn`).
  No message appears. With reduced motion everything is there at once.
- The member sheet has the avatar, name, major, goal and contact, then the total and a bar per
  course, or a retry when they cannot be read.
- Manage group is a pushed page with its labels in `primary`. A check in the bar saves and is only there while something changed. The counters of the name
  and description stand beside their labels, visibility is a `NumerModeSwitch` under "Settings", and an icon beside
  "Members" invites. The owner has three switches under the visibility: "Admins can edit the group",
  "Members can invite" while it is private, and "Nudges". Members are rows without a background, with
  the role and a small down arrow at the end of those you may change. Holding or tapping one
  opens a small column under the role: "Make admin" or "Remove admin" and "Make owner" for the
  owner, and "Remove member". The row and the page behind it stay as
  they are, only the arrow turns up and takes `primary` with the role while the column is open. The page
  has "Leave group" and, well below it at the very end, "Find a group" and "Create a group", words in
  `primary` for every member. These two open the same sheets as a tab without a group, and the page
  closes once there is a new group. An owner deletes the group with the red bin at the right end of the
  bar; one who is alone has no bin and "Delete group" takes the place of "Leave group".
- Create group is a sheet with the same name, description and visibility fields. The check in its bar
  is dim without a name and a spinner while it saves, then the sheet turns into the invite.
- **Invite sheet:** the link in a tile that a tap copies, with a small
  spinner in place of "Copy" while it loads, for a private group the time switch with
  its end under it, then "Share link" with an icon beside it that replaces the link. The switch
  moves at once and goes back when the change fails.
- **Join sheet:** centred, the group's name in `figure`, kind and members, description, "Join
  group", and under it what members will see. A link that ended says so and how to get a new one.

### 4.7 Habits

One scrolling page under the tab header, with add and the calendar as actions.

- Day strip: 30 days back and ahead, items 52 wide, the chosen day a `primary` pill 46 x 68.
- Rows: `surfaceContainerLow`, `tile` radius, 80 high and 12 apart, taller with larger text. An
  icon disc in a tint of the habit colour, the name, the amount, and a 36 ring in a 56 target.
  A limit and an exact goal say so before their number, "1, at most 2".
- Hold opens the menu under the lifted row. Holding on or moving it edits the list: the rows
  sway (section 2.8), carry a remove badge and open their edit sheet. The header shows add and
  Done; an empty tap, back and Escape leave too. With reduced motion a line replaces the sway.
- Habits archived by an older version follow the live ones under a `labelStrong` "Archived", only while editing or
  when there is no live habit.
- No habits, and nothing due on a day, are one short text in the middle of the free space.
- Details, calendar, logging, edit and the create steps are sheets of at most 80% of the screen
  with a small handle. Steps slide sideways inside one sheet. Back returns to the step before.
- The calendar shows one habit at a time: a swipable line of names underlined in their colours, the
  month as the title between arrows, how many days were done, and the days joined in the habit
  colour where they follow each other. Months are swiped. A tap marks an empty day as done or
  clears a yes or no day and a met exact one; a limit and a day with an amount open the logging sheet. The height stays the same.
- The details have only the name, a pen, the day and the week. The pen turns the sheet into the edit
  form in place: contents fade, the height follows. Back returns the same way.
- The edit form has the name, the categories, the goal and the courses in place. Tracking,
  frequency and the dates are rows with an accent value that open their step in the same sheet;
  a changed step has its own Save.
- Between the create steps next and back are plain `primary` arrows (28), as in the first-run tour.
  Words stay for what closes, saves or creates.
- Categories, colours and icons are each one row, swiped sideways to the edges of the sheet, with
  the chosen one brought into view. The categories end with a plain plus. The colours end with a circle of every hue. It unfolds the
  sheet into the palette alone: a pad, a hue bar, back and Done.
- Tracking is three full-width rows with an example each. The goal opens under the chosen one.

### 4.8 Sign in

One page on `surface` without a card, side padding 24: the app icon (84) and "NUmer" in the middle,
at the bottom one button "Continue with Google" with the logo of Google and under it, in `meta`,
that it takes only an @nu.edu.kz email. Theme and language stand in the top corners. The
theme starts as the phone's and switches between light and dark only, "System" is a choice of the
settings.

The required update looks the same: the icon, "Update NUmer" and one sentence in the middle, the
button to the store at the bottom, no way past it.

On profile setup the field one types in and "Done" stand right over the keyboard.

---

## 5. Components

All in `packages/numer_ui/lib/src/components/`. Use these; do not build look-alikes.

### 5.1 `NumerSection`

A `sectionTitle` at the left and at most one text action at the right (`TextButton`, one
word, for example "All"). 8 below the title. 24 above the next section.

### 5.2 `NumerBlock`

A container for a group of rows: fill `surfaceContainerHighest`, radius `lg`, no border, no
shadow, no inner padding (rows carry their own). Rows inside are separated by a 1 px
`outlineVariant` divider inset 16 from the left. A block never contains another block, a
card, or a text field.

### 5.3 `NumerRow`

| Part | Spec |
|---|---|
| Height | at least 56 with one line, at least 72 with two; grows with text |
| Padding | 16 left and right |
| Leading (optional) | an icon (24, `onSurfaceVariant`), or an avatar (40), or a data dot (10). 12 to the text |
| Title | `rowTitle`, at most 2 lines |
| Subtitle (optional) | `meta`, 1 line |
| Trailing (at most one) | a value (`body` in `onSurfaceVariant`), a chevron (`chevron_right`, 20) only when the row navigates, a `Switch`, or a status label |

A value and a chevron may appear together only on a navigating row that also shows its
current value. The whole row is the tap target.

### 5.4 Buttons

Two kinds only.

| Kind | Widget | Use |
|---|---|---|
| Primary | `FilledButton` | the one main action of a screen or sheet |
| Text | `TextButton` | an alternative, dismiss, minor actions, the action of an empty state |

- Soft: the main action is a pill of `primaryContainer` with `onPrimaryContainer`, 52 high; a
  text button is words in `onSurfaceVariant`, 48 high. Disabled fades both to 38%. A press
  shrinks the whole button and springs back. An answer that stays given fills with `primary`
  (`NumerTheme.chosen`).
- The label is in sentence case and starts with a verb.
- Full width at the bottom of sheets and forms; intrinsic width inline.
- Destructive: `NumerTheme.destructive`, `error` words on `error` at 12%, only inside a
  confirm sheet.
- Loading (owner rule): the label disappears and only a spinner shows, centred, about the
  label's height (20 pt, stroke 2, in the label colour); the button keeps its size because the
  label stays in the layout invisibly, and it is disabled. Screen readers still hear the label
  plus "loading". This is the only place a spinner is allowed. The button's child is
  `NumerButtonChild(label: ..., loading: ...)`, which draws that.
- No `OutlinedButton`, no `ElevatedButton` in new UI.

### 5.5 Inputs and choices

- Text field: Material's filled style, fill `surfaceContainerHighest`, radius `field`, height 56,
  the floating label inside the fill (never across its top edge). No border at rest or when
  focused, the caret and the label in `primary` say where one types; a 2 pt `error` border in the
  error state. Only number boxes side by side (time, mark) keep a 2 pt `primary` border on focus. Helper
  and error text below in `meta` (`error` colour for errors).
- Text field of a form (Create group, Manage group, Profile): `NumerFormField`.
  The label in `primary` over the field with the used and allowed length beside it, a short hint
  inside, fill `surface` on a sheet. In Profile the hint alone names the field. A step with one field (find a group, delete account) takes the
  same fill and text without the label, its title says what to enter.
- A choice among 2 to 4 modes: `NumerModeSwitch`. Words with equal gaps, 48 high, the chosen one in
  `primary` with a short line (24 by 3) that slides under it. No background, border or icon, and
  never Material's `SegmentedButton`.
- Choices that wrap or allow several (habit days, courses, categories): `HabitChoice`, the same
  words with a line under each chosen one, for a course in its colour and without a dot. A
  course not chosen yet shows a stub of its line, and the stubs stretch once, one after
  another, when the row appears. Courses sit in one swipable row, right of their title.
- A second choice under a `NumerModeSwitch`: one word between two `primary` arrows that turn it
  (`HabitPeriodTurner`), without a background or line. Two rows of underlined modes never stack.
- A choice among more options: a row showing the current value that opens a sheet with a
  list.
- Never `ChoiceChip`, `FilterChip`, `InputChip`, `ActionChip` or `Chip`.
- On and off: `Switch` as the trailing of a row. A reminder is a `NumerBell` instead: outlined
  in `onSurface` while off, filled in `primary` while on, and it rings once when turned on.
- Something was sent or booked: the pop-up turns into one word under a `NumerDrawnCheck`, a check
  that draws itself, and closes by itself.
- `NumerOtpField`: six boxes (48 wide, 56 high, radius `md`, fill
  `surfaceContainerHighest`, digit in `sectionTitle`) drawn over one hidden `TextField`
  with `AutofillHints.oneTimeCode`, a digits-only formatter capped at 6, numeric keyboard.
  The focused box has a 2 px `primary` border; in the error state all boxes have a 2 px
  `error` border, the field clears and refocuses. It accepts a pasted code. Semantics label
  from the caller. Calls `onCompleted` at six digits.

### 5.6 Floating action

At most one per screen: `FloatingActionButton.extended`, elevation 0, fill
`primaryContainer`, an icon and a verb label ("New event"). Bottom right. It hides on
scroll down and returns on scroll up. Identical on iOS and Android. It replaces the glass
action pills.

### 5.7 Sheets

`showNumerSheet`: background `surfaceContainerLow`, top radius `xl`, a drag handle, a centred title
in `sectionTitle`, content padding 16, then the primary button. It opens on the root navigator.
Only the drag handle stays in place: title, content and buttons are one scroll
(`NumerSheetScroll`), and a pull down past its top closes the sheet.

A sheet covers at most 80% of the screen height, handle and keyboard included, and its content
scrolls inside. On a short screen it may rise while the keyboard is up, to keep 280 above the
keyboard. A sheet with its own layout opens with `showNumerCappedSheet`, which applies the same
cap; pass `scrolls: true` when its content is a plain column. Never call
`showModalBottomSheet` directly.

A sheet or bubble has no close cross. A swipe down or a tap outside closes it, from any
step (`NumerSheetStepsScope`), while back goes one step back. A cross stays only
where it clears or removes something, such as search text or a photo.

`showNumerConfirm`: a centred one-sentence title, at most one sentence of `body`, a primary or
destructive button, and a text button "Cancel". Use it for every confirmation. On a page it is
a sheet of its own. Asked inside an open sheet it is never a second one: that sheet turns into
the question in place, its height follows and the content cross-fades. "Cancel" and back turn it
back with everything typed still there; a swipe down or a tap outside closes it. Pass
`closesSheet: true` when a yes also closes the sheet, so its form does not show again.
`AlertDialog` is reserved for operating-system permission rationales.

**Focus mode (owner rule, every sheet, dialog and page with a text field).** While the keyboard is up,
the sheet keeps only the active field: its label and the field. Everything else (title,
helper text, other fields, gaps, secondary actions) folds away, and the sheet's actions are
replaced by one compact centred button, "Done" (or the form's own submit when only one field
exists). Done dismisses the keyboard and the whole form returns. Folding and the button swap
share one 240 ms ease-out animation; with reduce-motion they switch instantly. The keyboard
signal is `MediaQuery.viewInsets.bottom > 0`, not focus alone. "Next" on the keyboard moves to
the next field and opens its fold. Built from `NumerSheetFocusMode`, `NumerFocusFold`,
`NumerFocusGap` and `NumerFocusActions` (ported from Gradus `focus_mode.dart`, which took
it from Muto, so all of the owner's apps behave alike). The form's `State` creates the mode
in `initState` and disposes it in `dispose`, builds a `NumerSheetBody` with it, and is opened
with `showNumerFormSheet`. A sheet or dialog that keeps an older layout wraps it in
`SheetFocusBuilder` and ends with `SheetDoneActions` (`lib/shared/widgets/sheet_focus.dart`).
Manage group keeps its members offstage, so they do not load again. The score and the maximum of an
assignment stay together with their title, whose pencil has no other place.
A form with one field keeps its own submit button, with its loading and disabled states, and
folds the rest. An error under the active field, and text the user has to copy into it, stay.

### 5.8 Status label

Plain text in `status` style. No pill, no background, no border. Colours: neutral
`onSurfaceVariant`, positive `success`, caution `warning`, negative `error`, highlighted
`primary`. At most one per item. No clusters of labels, tags or badges anywhere.

### 5.9 Toast

`showNumerMessage(context, text, {isError, action})`: the existing floating message
(4 seconds, radius `lg`), moved into `numer_ui`. Used for a short confirmation or a
recoverable error. One sentence. No raw `SnackBar`.

### 5.10 Images

- In a row: 56 by 56, radius `sm`. In a detail header: full width, radius `lg`.
- Always decoded at display size (`cacheWidth`).
- Placeholder and error: a `surfaceContainerHighest` box with no icon.
- A two-column photo grid is allowed only for marketplace listings, because the photo is the
  content.

### 5.11 Avatar

`UniversalAvatar`, sizes 32 (header), 40 (rows), 48 (member lists), 104 (settings). It shows a
saved photo, else a character, else the icon chosen in an older version. Without any it is a
`primaryContainer` circle with the initials of the first two words of the name in
`onPrimaryContainer`, or a person icon when there is no name.

Characters (`lib/features/account/monster/`):

- One number draws one character: body, clothes, item, face and colours. It is saved
  as `avatarIndex` from 1000 up, so older versions show the initials for it. A change to the parts
  or their order redraws every saved avatar; `monster_traits_test.dart` fails on it.
- "Generate" (`MonsterGenerator`) is the only choice. The next one has another colour, body and
  type, and takes the place of the last in one of five ways (`swapWays`), all inside the circle.
  Seven in ten are happy, three have not slept.
- How often a thing, a hat, a sign or a scene comes up is in `data/monster_chances.dart`, out of a
  hundred. Most just stand there. The rest is rare: signs, police photos, showers, a bed, a desk
  at night, subcultures, legends and the new year.
- A figure is one idea and a few details, never a pile. A simple one gets two of hat, clothes and
  thing at most. One with wings, a mane or a shell (`MonsterKind.isBusy`), food and objects get
  one. A scene brings its own and nothing is added. Stripes, dots and small events are only for
  those with nothing on.
- A streak of 7, 30, 100 and 365 days gives a character nobody can generate (`data/monster_rewards.dart`):
  Comet, Planet, Galaxy and Sun. The earned ones stand above "Generate" and stay after a missed day.
  They have the numbers after all the generated ones.
- A hat is as wide as the head at its brim (`MonsterHat.brim`), and the head stops under it, so
  nothing shows above or beside it on any body.
- A hand is one soft round shape with two short lines for the fingers, the same for everything it
  holds (`monster_hand.dart`). Words on a sign or a placard
  shrink until they fit it.
- A legend is a hairstyle and an outfit on an animal. It never has a real name, photo or lyric.
- They move only where `isLive` is set: settings, the profile, the podium, the places of a tab
  without a group and the member sheet.
  Everywhere else they are still, and with reduced motion or the switch in Appearance off they
  are still everywhere.
- Their colours are drawing content, not roles, and are the same in both themes.

### 5.12 Streak

`StreakAvatar` (`lib/features/account/widgets/streak/`) stands around the user's own avatar in the
header of every tab and in Settings: a thin ring, stars that fly and twinkle, and the count on a
badge (`StreakBadge`) at the ring's foot. Without a streak it is the plain avatar.

- The streak uses the filled ring and the accent badge.
- Each level adds a piece to the stars and one to the badge and keeps the ones before:

| From day | Stars | Badge |
|---|---|---|
| 1 | a star with a tail, a few specks | a pill |
| 3 | a second star | pointed ends |
| 7 | shooting stars | a light rim |
| 14 | an orbit that passes behind and in front of the avatar | wings |
| 30 | a second orbit | a gem at the foot |
| 50 | star dust | a second pair of wings |
| 100 | the arms of a galaxy | golden rim, gem and wings |
| 200 | a golden star | a third pair of wings |
| 365 | the first star turns to gold | all of it gold |

- Settings, Streak levels: the levels on the user's own avatar, one to a page, with the name of the
  new piece and "Reached" or the days left. A level that gives a character shows that one instead. The ring is filled as far as the streak has come.
- The first start of a day, or a new day in an open app, plays the streak over the page: the
  user's avatar in large, the ring fills and the number turns from yesterday's count to today's,
  then all of it flies to its place in the header. It takes
  about 2.2 s, and 2.9 s with sparks on a new level. A tap sends it on its way at once.
- It does not play without a streak, on the first run, with reduce motion or with "Avatar
  animations" off. The last two also hold the stars still.

---

## 6. States

Every screen that loads data ships all four states. A widget test covers each.

| State | Rule |
|---|---|
| Loading | Show cached content if any exists. Otherwise show nothing for the first 300 ms, then a skeleton with the shape of the content. Never a full-screen or centred spinner. The start of the app is the exception, [section 7.3](#73-launch) |
| Empty | One plain sentence in `body`, `onSurfaceVariant`, centred, 32 below the header, plus one action (a text or primary button). No illustration, no large icon |
| Error | One sentence that names what failed, and "Retry". Same layout as empty |
| Offline | Keep showing what is cached and keep local actions working. Say it once, in `meta` text, not in a banner that pushes content |

A skeleton stands exactly where the content will: the same paddings, row heights, number of
lines, circles, photo ratio, radii and grid columns, so nothing moves when the content takes its
place. Static boxes in `onSurface` at alpha 0.08. No shimmer, no pulse, no gradient.

| Part | Use |
|---|---|
| `NumerSkeletonShape` | Around the whole shape. It takes its full room from the first frame, shows its boxes after 300 ms with one short fade, and hides them from screen readers. When a wait has several steps on one page, the next step goes on without a blink |
| `NumerSkeletonLine` | One line of text. It takes the style of that text, so it is as high as the text at every text size |
| `NumerSkeletonBox` | A picture, a button or, with `.circle`, an avatar |
| `NumerSkeletonField`, `NumerSkeletonSwitch` | A filled field of a form, as high as its lines, and a `NumerSwitchRow` |
| `NumerSkeleton` | Plain rows of a title line (16 high, 60% width) and a meta line (12 high, 35% width), for a list of `NumerRow` only |

- The shape is a widget beside the content it stands for, and takes its sizes from the same constants.
- Words that are known before the load, such as a title, a period switch or a label, are shown and not
  drawn as boxes.
- The content fades in over the shape: `NumerStepMorph` in a box or a sheet, `NumerSliverSwap` in a
  list. Reduced motion swaps them at once.
- A list whose length is known draws that many rows. Otherwise it draws what fills a screen, never more
  than eight.
- Data that is read from the phone needs no skeleton.

Do not show an empty state while loading. Do not show a skeleton for a load that finishes
within 300 ms.

Optimistic updates: a simple local action (check a habit, save a favourite, reorder) changes
the screen at once and reverts with a toast if it fails. Bookings, payments and anything
irreversible wait for the server and show the button's loading state.

---

## 7. Motion, sounds and vibration

### 7.1 Motion

From `NumerMotion`:

| Token | Duration | Use |
|---|---|---|
| `fast` | 150 ms | press feedback, fades, small state changes |
| `base` | 200 ms | switching content in place, expanding and collapsing |
| `slow` | 250 ms | a large element moving, the theme change |

- Curves: `Curves.easeOutCubic` for entering and moving, `Curves.easeInCubic` for leaving.
- Page transitions are the platform defaults. Do not write custom route transitions.
- Motion exists only to show a change of state. No entrance animation on load, no staggered
  lists, no looping animation, no parallax. The exceptions are the [launch](#73-launch), and
  on [Home](#41-home) the sway of tiles while editing, and in
  [Groups](#46-groups) the breathing light and the finger that pokes.
- Reduce motion: get durations through `NumerMotion.of(context, token)`, which returns
  `Duration.zero` when `MediaQuery.disableAnimationsOf(context)` is true.
- Lists use `ListView.builder` or slivers. An animating element sits in a `RepaintBoundary`.
  No `Opacity` widget around large subtrees; use `AnimatedOpacity` or `FadeTransition`.

### 7.2 Sounds and vibration

A touch is reported with `NumerFeedback.play(NumerTouch.…)` and never with `HapticFeedback`. The app
answers with a vibration and a short quiet sound (`assets/sounds/`), each with its own switch in
Settings.

| Touch | When | Vibration |
|---|---|---|
| `tap` | a word or a plain row was pressed | light |
| `icon` | an icon button | light |
| `button` | a filled button | light |
| `card` | a widget, a panel or a card, `NumerPressStyle.tile` | light |
| `tab` | a tab of the bar | light |
| `nudge` | the nudge finger | light |
| `close`, `open` | a pop-up was swiped or tapped away, a pop-up came | selection, light |
| `pick` | another value, day or place, also while dragging | selection |
| `on`, `off` | a switch, something taken back | light |
| `lift`, `drop` | held until it came off, let go in its place | medium, light |
| `remove` | something was taken away | medium |
| `done` | what the user worked for: session saved, habit checked, booking made, code accepted, listing published | medium |

- One touch gives one answer: of all that is played in the same moment only the strongest is heard,
  and the table goes from weak to strong. An answer of the server may follow with its own `done`.
- `NumerPressable`, the Material buttons and the pop-ups play the first seven kinds themselves. A
  `NumerPressable` that looks like another kind names it with `touch`.
- Errors, scrolling and pages that open by themselves are silent.
- The ring switch and the system volume silence the sounds, they never stop music.
- A sound is a dry click, barely heard, like those of iOS. The kinds differ in shade, not in melody, and
  none is louder than the others.

### 7.3 Launch

One picture (`lib/app/launch/`) lies above every page from the first Flutter frame until Home:
the icon's liquid N stands on the page, a tide in the accent rises through it, lifts it a little and
dips its dot, then the water leaves upwards, carries the letter off in one piece, and Home comes in
below it. Under water the letter is white, on very pale accents dark, by the same cutoff as the app
icon, so its colour changes where the water passes.

| Case | What plays |
|---|---|
| The first page is ready at once, whichever it is: Home, sign-in, terms, profile setup, required update, a load error, a page a notification opened over Home | the whole tide; the page starts to appear about 0.8 s after the first frame |
| It needs longer | the letter breathes in the water until the page is ready, which then appears within 0.8 s |
| Loading after a sign-in or a sign-out | only the letter in the accent on `surface`, its dot sinks into it and lets go again (`LoadingScreen`); no words, a screen reader hears them |
| The account finished its profile setup just now | the same picture slower, 2.4 s until Home appears |
| Reduce motion | no tide: the splash colour fades to the page in 200 ms; a wait over 1 s shows the plain loading message |

- The tide is never cut short. Its rise takes as long as the first page took in earlier launches
  (`LaunchMemory`) and a third more, between 0.7 and 2.4 s, and speeds up smoothly when the page
  is ready sooner. The leaving water takes no touches.
- The native splash already shows the letter (`LaunchMark`, from Android 12 `splash_icon`), and the
  first frame repeats it in the same place. It has the default accent there and takes the account's
  before the water comes.
- It starts from the native splash colours and has no text. Screen readers hear the loading
  label of the page under it.
- Pieces of Home come in with `EntranceReveal` (`lib/shared/launch/entrance_reveal.dart`):
  the header, each tile in order, the tab bar. Nothing else uses it.
- The first start of a day goes on with the streak ([5.12](#512-streak)).
- Signing out and loading after a sign-in show the plain message, never the tide.

---

## 8. Copy

Applies to EN, RU and KK equally. Strings live in ARB files; nothing user-facing is written
in Dart.

### 8.1 Rules

1. Sentence case everywhere. Only the first word and proper names are capitalised.
2. A button is a verb, or a verb and its object. At most three words.
3. Say the specific thing: the object, the number, the time. No vague praise.
4. No exclamation marks. The one exception is a streak or goal celebration that exists
   today.
5. Banned characters in UI strings: the em dash (U+2014), the en dash (U+2013), the middle
   dot (U+00B7), the bullet (U+2022), the hash sign used as a tag. Join parts with a comma
   and a space, or put them on separate lines. Ranges are written with "to" in the language
   of the string.
6. No trailing ellipsis on labels or progress text. The ellipsis exists only where the
   system truncates.
7. Banned words (EN, and their equivalents in RU and KK): unlock, supercharge, seamless,
   elevate, dive in, journey, effortless, magic, powerful, smart, awesome, oops, whoops.
8. No hashtags, no tag lists, no emoji.
9. AI output is labelled "Generated by AI", as plain text next to the output.
10. Errors say what failed and what to do. They never blame the user and never show a code
    or a server message.
11. Time is written in 24-hour form in all three languages. Dates use the locale's short
    form through `intl` (`DateFormat.MMMd(locale)`), never a hand-built string.
12. Durations: "1 h 20 min", "45 s". Units are localised in the ARB string.
13. RU and KK are written for a native reader, not translated word for word. Reuse the terms
    already in `lib/l10n/app_ru.arb` and `app_kk.arb` for existing concepts (session, course,
    habit, group); do not coin a second word for the same thing.
14. Plurals use ICU plural syntax in the ARB file.

### 8.2 Examples

Use these as the model. If an existing ARB term differs, the existing term wins.

| Where | EN | RU | KK |
|---|---|---|---|
| Empty feed | No news yet. | Новостей пока нет. | Әзірге жаңалық жоқ. |
| Empty feed action | Refresh | Обновить | Жаңарту |
| Empty courses | Nothing yet | Пока ничего нет | Әзірге ештеңе жоқ |
| Habits summary | 3 of 5 done | 3 из 5 выполнено | 5-тен 3 орындалды |
| Stale feed | Updated 10 min ago | Обновлено 10 мин назад | 10 мин бұрын жаңартылды |
| Offline | No connection. Your changes are saved on this device. | Нет соединения. Изменения сохранены на устройстве. | Байланыс жоқ. Өзгерістер құрылғыда сақталды. |
| Load error | Could not load events. | Не удалось загрузить события. | Іс-шараларды жүктеу мүмкін болмады. |
| Retry | Retry | Повторить | Қайталау |
| Booking confirmed | Booked for 18:00 | Забронировано на 18:00 | 18:00-ге брондалды |
| Confirm delete title | Delete this course? | Удалить этот курс? | Бұл курсты жою керек пе? |
| Confirm delete body | Its sessions stay in your history. | Занятия останутся в истории. | Сабақтар тарихта қалады. |
| AI label | Generated by AI | Создано ИИ | ЖИ жасаған |
| Event meta | Event, Dec 12, 18:00, Block C3 | Событие, 12 дек., 18:00, блок C3 | Іс-шара, 12 жел., 18:00, C3 блогы |

Wrong, and why:

| Wrong | Why | Right |
|---|---|---|
| Oops, something went wrong | says nothing, banned word | Could not load events. |
| Unlock your study journey | filler | (no such string) |
| Great job | vague praise | Session saved, 45 min |
| OK | not a verb for the action | Delete course |
| Loading | a label where a skeleton belongs | (no string) |

### 8.3 Mechanical check

`scripts/check_copy.sh` (part of `./scripts/verify.sh`) fails when any value in
`lib/l10n/app_*.arb` or a module's ARB files contains a banned character from rule 5, an
exclamation mark not listed in `scripts/copy_allow.txt`, or a banned EN word from rule 7.
It also fails when the three ARB files of a package do not have the same keys.

---

## 9. Modules: how `app_ui` maps onto this

Modules import `numer_ui`, which keeps their familiar names as a compatibility layer and
resolves them to the tokens above. Module code may keep using the compatibility names; new
module code uses the `Numer*` names.

### 9.1 Colours

| `app_ui` name | Resolves to |
|---|---|
| `AppColors.primary`, `primaryDark`, `primaryAccentDark` | `colorScheme.primary` |
| `primaryLight`, `primaryLightDark` | `colorScheme.primaryContainer` |
| `background` | `colorScheme.surface` |
| `surface`, `surfaceDark`, `fieldBackground`, `serviceBackground`, `balanceCardBackground` | `colorScheme.surfaceContainerHighest` |
| `textPrimary`, `textPrimaryDark`, `textColor`, `textColorDark` | `colorScheme.onSurface` |
| `textSecondary`, `iconGrey` | `colorScheme.onSurfaceVariant` |
| `textDisabled` | `onSurface` at alpha 0.38 |
| `borderGrey`, `borderDark`, `divider`, `dividerColor` | `colorScheme.outlineVariant` |
| `success`, `lightGreen` | `NumerColors.success` |
| `warning` | `NumerColors.warning` |
| `error`, `errorText`, `errorTextDark` | `colorScheme.error` |
| `info`, `lightBlue`, `socialTelegram` | `colorScheme.primary` for text and links; `onSurfaceVariant` for a brand icon |
| `primaryGradient`, `goldGradient`, `gold` | removed; use the flat role of the element |
| `grey`, `iconSecondary` | `colorScheme.onSurfaceVariant` |
| `iconPrimary`, `black` | `colorScheme.onSurface` |
| `iconDisabled` | `onSurface` at alpha 0.38 |
| `white` | `colorScheme.onPrimary` |
| `lightGrey` | `colorScheme.outlineVariant` |
| `transparent` | `Colors.transparent` |
| `orange` | `NumerColors.warning` |
| `green` | `NumerColors.success` |
| `blue` | `colorScheme.primary` |
| `blueLight`, `infoLight` | `colorScheme.primaryContainer` |
| `errorLight` | `colorScheme.errorContainer` |
| `successLight`, `warningLight` | `colorScheme.surfaceContainerHighest` |
| `socialWhatsapp` | `colorScheme.onSurfaceVariant` |

Because scheme colours need a `BuildContext`, the compatibility layer exposes them as
`AppColors.of(context).primary`. Static brand constants are deleted; the call sites change.
Code that branched on `isLight ? X : XDark` reads the single role instead.

### 9.2 Spacing, radii, shadows, type

| `app_ui` name | Resolves to |
|---|---|
| `AppSpacing` values on the 4 pt grid | the equal `NumerSpace` value |
| `AppSpacing.df`, `screenPadding`, `screenHorizontal`, `cardPadding` | `NumerSpace.lg` (16) |
| any `AppSpacing` value off the grid | the nearest lower grid value |
| `radiusSm`, `radiusMd`, `radiusDf`, `radiusLg` | `NumerRadius.sm`, `md`, `lg`, `xl` |
| `HomeRadius.card`, `cardBR`, `cardLg` | `NumerRadius.lg` |
| `HomeRadius.button` | `NumerRadius.md` |
| `HomeRadius.pill` | `NumerRadius.full` |
| `HomeSpacing.*` | the nearest `NumerSpace` value; the class is deleted |
| `AppShadows.*`, `HomeShadows.*` | no shadow |
| `AppSpacing.appBarHeight` | `kToolbarHeight` |
| `AppTextStyles` at 22 and above | `screenTitle` |
| `AppTextStyles` at 16 to 20, semibold or bold | `sectionTitle` |
| `AppTextStyles` at 15 or 16, regular or medium | `rowTitle` |
| `AppTextStyles` at 14 | `body` |
| `AppTextStyles` at 13 and below | `meta` |
| button and label styles | the button's own theme |
| `fontFamily: 'Geist'` | removed |
| the no-splash ripple override | removed; Material's default ripple |

### 9.3 Icons

`AppIcons` keeps its names and returns Material glyphs. The mapping is by meaning, outlined
variant. Names known to be in use:

| `AppIcons` | Material |
|---|---|
| `add` | `Icons.add` |
| `back` | `Icons.arrow_back` |
| `check` | `Icons.check` |
| `close` | `Icons.close` |
| `chevronLeft`, `chevronRight`, `chevronDown` | `chevron_left`, `chevron_right`, `expand_more` |
| `edit` | `Icons.edit_outlined` |
| `warning` | `Icons.warning_amber_outlined` |
| `clockHours` | `Icons.schedule_outlined` |
| `flag` | `Icons.flag_outlined` |
| `heartBroken` | `Icons.heart_broken_outlined` |
| `layoutGrid`, `layoutRows` | `Icons.grid_view_outlined`, `Icons.view_agenda_outlined` |
| `visibilityClosing` | `Icons.visibility_off_outlined` |
| `telegram` | `Icons.send_outlined`, always next to the word "Telegram" |
| `whatsapp` | `Icons.chat_outlined`, always next to the word "WhatsApp" |
| `logo`, `token`, `bonus`, `points` | deleted (they pointed at files that do not exist) |

Every other `AppIcons` entry is mapped the same way in the `numer_ui` task; an entry with no
Material equivalent and no call site is deleted.

### 9.4 Widgets

| `app_ui` widget | Becomes |
|---|---|
| `AppPrimaryButton`, `AppSecondaryButton`, `AppTextButton` | the buttons of 5.4, the last two are both text buttons; the custom colour parameters are removed, except `error` for destructive actions |
| `AppIconButton` | `IconButton` with a required tooltip |
| `AppCard` | `NumerBlock` |
| `AppListTile` | `NumerRow` |
| `AppTextField`, `AppSearchBar` | the text field of 5.5; the search bar keeps its clear and filter tooltips |
| `AppBottomSheet` | `showNumerSheet`, with the safe-area padding of the Gradus line and the root navigator of the Muto line |
| `AppToast`, `ToastManager` | `showNumerMessage` |
| `AppLoader` | a skeleton for pages and lists; the button's own loading state for actions |
| `AppProgressBar`, `AppStepProgress` | `LinearProgressIndicator` with `primary` on `surfaceContainerHighest`, radius `full` |
| `AppAppBar`, `AppSimpleAppBar`, `AppSliverAppBar` | the app bars of section 3, keeping `toolbarHeight` |
| `AppMenu` | Material `MenuAnchor` with the sheet background role |
| `AppOtpField` | `NumerOtpField` |
| bank, user and job cards, premium dialog, level ring, reward toasts, password and phone fields | deleted |

### 9.5 Per module

| Module | Specific changes |
|---|---|
| Gradus | only its grade scale and syllabus reader are used; the screens are NUmer's own (section 4) |
| Clavis | opens in `NumerModuleScaffold.bare` with its own scrolling header; "This week" and "Next week" are a mode switch, a sideways swipe turns them too; the whole week is one grid of 13 hours by 7 days with cells 39 high, below the 48 pt target so that it fits one screen: free `primaryContainer`, yours `primary`, picked `primary` with a check, taken a short dash, closed `surfaceContainerLow`; what is booked of the weekly limit, or when booking opens, stands in one line under the grid; picked hours raise one button at the bottom ("Book Thu, 14:00", "Book 2 hours") where the tab bar stands; a tap on your hour opens a pop-up with "Release", which turns into "Released" and closes; a `NumerBell` in the upper right corner turns the weekly reminder on; a made booking gives a light haptic and writes an "Upcoming" item |
| Events | opens in `NumerModuleScaffold.bare` with its own scrolling header; the title opens a menu over the dimmed page: Upcoming, Past, My events, and for coordinators Requests and Analytics; a strip of 14 days filters the list, a second tap on the chosen day shows all; a calendar with a check leaves only the events you go to, the past ones under "Past"; events stand under their day with the time on the left and the picture on the right, nothing in its place without one; search grows over the header and brings the categories as an underline chooser; an event opens as a pop-up with its month and day on the left and the rest in one column beside it, its button "I'm going" fills with `primary` as "Going" and a second tap takes it back; a new event is one pop-up of three steps whose date and time are picked in place; Requests and Analytics keep their earlier screens |
| Muto | opens in `NumerModuleScaffold.bare` with its own scrolling header; sections "Browse", "Saved", "Mine", which fade one into the next while search and filter fade out of the header, and for operators "Reports"; listings are a two-column photo grid; a new listing is one pop-up; the seller's contacts, blocked sellers and the community rules are in Settings (section 4.5); report and block are behind a tap on the seller |
| Classrooms | the app's own screen in `NumerModuleScaffold.bare` with a scrolling header; the blocks are an underline chooser that scrolls sideways; all rooms are plain rows with a status label on the right, `success` without a class and `error` with one, neutral while the timetable is old; the calendar in the header turns the list into bars of the day, filled `primaryContainer` where there are no classes, with a line at the current time; a room opens as a pop-up of one step with its hours without classes and the link to the portal |
| Schedule | the app's own screen in `NumerModuleScaffold.bare`; the whole week as blocks in a tint of the course colour from `courseColorChoices`; the semesters stand above the week in one line to swipe, further schedules of a semester follow it by their name or a number; the plus at its end opens a pop-up with the name and the semester and copies the week, a long press opens the same pop-up for a schedule with a bin on the left of its title; past terms are edited like the others; the pencil turns the same grid into the builder without a new page, so the classes glide to their places while the header, the dates and the foot change around them; the line of semesters goes, the title is the name of the schedule and opens its pop-up, and nothing else stands above the grid; the foot holds only the courses in one line, an opened one adds the time and section of its class and its parts as an underline chooser with a cross at the right end that takes the course out; the one best week is shown; a tapped class keeps its colour while the rest fades, its other times are dashed blocks; a class without seats fades and says "Full" across it, a free place without them too, neither is hidden; a course opens as a pop-up of rows, what it is on the left and the short answer on the right; a line in the accent names changed classes and opens the old hours struck through above the new ones |

---

## 10. Performance budgets

| Budget | Value | How it is checked |
|---|---|---|
| Cold start to first frame of the shell | at most 10% above the baseline recorded in P0-14 | `startup_metrics.dart`, profile build, the reference Android device |
| Effect of enabling a module on cold start | none | the same measurement with the module flag on and off |
| Frame time while scrolling Home, a module list | 99th percentile of build plus raster at most 16 ms | `addTimingsCallback`, profile build |
| Work at startup per module | zero network calls, zero storage reads, no controller created | a widget test with counting fakes |
| Download size per module | at most 1.0 MB added to the arm64 release | `flutter build apk --analyze-size` before and after |
| Reaction to a tap | visible within 100 ms | review; optimistic update or the button's loading state |
| A wait longer than 1 s | shows a skeleton or cached content | section 6 |

---

## 11. Banned patterns and the mechanical checks

`scripts/check_design.sh` (part of `./scripts/verify.sh`) counts each pattern below per file
under `lib/` and `packages/`, and compares the counts with `scripts/design_baseline.txt`.
It fails when a count rises or a new file contains a pattern. The baseline may only shrink.

| Pattern | Banned because | Allowed where |
|---|---|---|
| `LinearGradient`, `RadialGradient`, `SweepGradient` | decorative gradients | the colour picker's hue control; the dark end of the screen under the words of the first-run tour |
| `BackdropFilter`, `ImageFilter.blur` | glass | `NumerTabBar` in `numer_ui` |
| `BoxShadow`, `elevation:` above 0 | flat surfaces | the toast |
| `Chip(`, `ChoiceChip`, `FilterChip`, `InputChip`, `ActionChip`, `Badge(` | no chips or badge clusters | nowhere |
| `Colors.` other than `Colors.transparent`; `Color(0x` | colours come from roles | `numer_ui` tokens, the avatar catalogue, user colour presets |
| `TextStyle(`, `fontSize:`, `fontFamily:`, `GoogleFonts` | one type scale, system font | `numer_ui` tokens; icon data `fontFamily` for stored habit icons |
| `FontWeight.w600`, `w800`, `w900` | three weights | nowhere in new code |
| `CircularProgressIndicator` | skeletons and cached content instead | inside the button loading state in `numer_ui` |
| `SnackBar(` | one toast | `numer_ui` |
| `AlertDialog(` | confirm sheets | permission rationales |
| `OutlinedButton`, `ElevatedButton` | two button kinds | nowhere in new code |
| `MdiIcons`, `PhosphorIcons`, `FontAwesomeIcons`, `LucideIcons`, `SimpleIcons` | one icon family | the avatar catalogue |
| `withOpacity(` | one alpha API | nowhere |
| `Opacity(` | repaint cost | nowhere in new code |
| `debugPrint(`, `print(` | no leftovers | nowhere in new code |

Things a script cannot count, checked in review against the screenshots:

- more than one filled button or one `display` text on a screen;
- a container inside a container;
- three equal tiles in a row; a decorative illustration; an icon in a coloured circle;
- a row with more than one status label;
- an entrance animation;
- a coloured side stripe.

---

## 12. What a UI task must deliver

1. Screenshots of every screen and sheet it adds or changes: light and dark, in EN and RU.
   Add KK for any screen whose labels are long. Add one screenshot at text scale 1.3.
2. For a screen that loads data: screenshots of loading (skeleton), empty and error.
3. A widget test per state from section 6.
4. `./scripts/verify.sh` passing, which includes `check_design.sh` and `check_copy.sh`.
5. A line in its report for each item of the review list in section 11, answered yes or no.
6. No new token, component, colour, radius, icon package or font. If the task seems to need
   one, stop and ask.
