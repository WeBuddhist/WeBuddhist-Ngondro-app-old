# Refuge

The first counted part of the ngöndro: the refuge prayer, each one said with a prostration. One tap counts both.

- **On** with `BRAND_FEATURE_REFUGE`. The image is the four thoughts' (`BRAND_FOUR_THOUGHTS_IMAGE`), and so are the colours, buttons, page and bell.
- **Home** (`RefugeSection`), below the four thoughts: the total, today's rounds, "Begin" or "Continue", and "Add by hand".
- **Screen** (`RefugeScreen`, `/home/refuge`), open to guests:
  1. *First time* (`RefugeSetup`): the rounds done before the app, and how many there will be in all (100,000 unless a teacher gave another number).
  2. *Counting* (`RefugeCounting`): a large place to tap after each round, with a small vibration. The ring around the image fills once every 108 rounds of the day; then a bell sounds. "Undo" takes back the latest addition, up to 50 of them, until midnight. The screen stays on.
  3. *Whole image*: a tap on the circle opens it, and a tap anywhere on it counts. No zoom here: waiting for a second tap would miss quick counts.
  4. *Add by hand* (`RefugeAddByHand`): rounds counted on a mala. Opened from Home, it goes back there.
  5. *End* (`RefugeEnding`): the dedication, today's rounds and the total. "Finish" without a round today just closes.
- **Kept** on the phone only (`refugeCountProvider`, `RefugeCount`), after every tap: the total, today's rounds and the goal. The same for every account on the phone, and gone when the app is removed. Saving to the backend comes later; it needs a counter set up there.
- **Not a practice day yet**: refuge doesn't touch the streak.
- **Text** (`domain/refuge_count.dart`): placeholder, from the prototype. A practitioner has to approve or replace it before release.
