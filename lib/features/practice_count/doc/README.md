# Practice count

What the counted parts of the ngöndro share. [Refuge](../../refuge/doc/README.md) and [Vajrasattva](../../vajrasattva/doc/README.md) are built on it.

- **Count** (`PracticeCount`): the total, today's number, the goal and the latest additions, to take back. A mala is 108.
- **Kept** on the phone only (`practiceCountProvider`, one storage key for each practice), after every tap. The same for every account on the phone, and gone when the app is removed. Saving to the backend comes later; it needs counters set up there.
- **Look**: cards (`PracticeCard`) on the app's own ground, in light and dark. Every page is a `PracticePage`. Those with a text in two languages have the four thoughts' language button at the top right.
- **Home** (`PracticeCountSection`), a card: a picture in a ring for how far the practice has come, the total, today's number, "Begin" or "Continue", "Add manually" and "Edit".
- **Pages**: first time (`PracticeSetup`), counting (`PracticeCountingPage`, `PracticeTapAnywherePage`), add by hand (`PracticeAddByHand`), correct the numbers (`PracticeEdit`, from Home), and the end (`PracticeEndingPage`).
- **Screen** (`PracticeCounting`, a mixin): counting one with a small vibration and a bell on every 108th, adding by hand with Undo, and closing.
- **Words**: the `refuge_*` keys that fit every practice are used by all of them.
