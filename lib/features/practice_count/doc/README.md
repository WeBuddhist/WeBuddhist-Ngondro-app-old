# Practice count

What the counted parts of the ngöndro share. [Refuge](../../refuge/doc/README.md), [Vajrasattva](../../vajrasattva/doc/README.md), the [mandala offering](../../mandala/doc/README.md) and [guru yoga](../../guru_yoga/doc/README.md) are built on it.

- **Count** (`PracticeCount`): the total, today's number, the goal and the latest additions, to take back. A mala is 108.
- **Kept** on the phone only (`practiceCountProvider`, one storage key for each practice), after every tap. The same for every account on the phone, and gone when the app is removed. Saving to the backend comes later; it needs counters set up there.
- **Look**: cards (`PracticeCard`) on the app's own ground, in light and dark. Every page is a `PracticePage`. Those with a text in two languages have the four thoughts' language button at the top right.
- **Home** (`PracticeCountSection`), a card: a picture in a ring for how far the practice has come, the total, today's number, "Begin" or "Continue", "Add manually" and "Edit". Folded, it is one line; Home opens one at a time.
- **Pages**: first time (`PracticeSetup`), counting (`PracticeCountingPage`, `PracticeTapAnywherePage`), add by hand (`PracticeAddByHand`), correct the numbers (`PracticeEdit`, from Home), and the end (`PracticeEndingPage`).
- **Hands-free** (`presentation/hands_free/`): rounds that count by themselves (`HandsFreePractice`). Each has two parts with a time of their own: reciting, which starts with a bell, and what follows it, which starts with a click. A practice can name both (`HandsFreeWords`) and put a picture in the ring, with the number below it. The ring shows them in gold and white. A round counts when its time is over; one left in the middle doesn't. It stops after 21 or 108, with three bells, or when the person stops it. Paused, the number and the times can be put right. The times and the end are kept on the phone (`handsFreeSettingsProvider`, one storage key for each practice).
  - *Mantras* (`HandsFreeSettings.mantras`): a single part to the second, a click at the start of each, a bell at the start of each mala, whole malas to stop after, and a ring of beads (`PracticeBeadsPainter`).
  - *Voice* (`PracticeVoiceSettings`): a practice can give a recording of what is recited once. A round then lasts as long as the recording at the speed people chose, and each round starts it again; the clicks stay away. Turned off, the seconds and the clicks are back. `PracticeVoiceControl` is its speaker and speed.
  - *Screen off*: on Android the app's audio service plays silence (`HandsFreeAudioBackground`), with a notification; pausing there pauses the practice. On iOS it holds the audio session as the timer does. Time during which the phone holds the app back isn't counted.
  - *Chanting* is shown but can't be chosen: it waits for a recording of the prayer, which will come with the app at first and from the backend later.
- **Screen** (`PracticeCounting`, a mixin): counting one, or a mala, with a small vibration and a bell when a mala is full, adding by hand with Undo, and closing.
- **Words**: the `refuge_*` keys that fit every practice are used by all of them.
