# Mandala offering

A counted part of the ngöndro: heaps placed on a plate while the verse is recited, and wiped off again. Built on [practice_count](../../practice_count/doc/README.md).

- **On** with `BRAND_FEATURE_MANDALA`. The buttons and the bell are the four thoughts'.
- **Home** (`MandalaSection`), below Vajrasattva.
- **Screen** (`MandalaScreen`, `/home/mandala`), open to guests:
  1. *First time* (`PracticeSetup`): the offerings done before the app, and how many there will be in all.
  2. *See the offering* (`MandalaOfferingPage`), at the start of every session: the plate with its heaps numbered in order, and the verse.
  3. *Counting* (`MandalaCounting`): one tap for each offering.
  4. *Hands-free* (`HandsFreePractice`): a bell to offer, a click to clear the plate, 25 and 5 seconds and 21 rounds at first, apart from refuge's. The heaps appear one by one on the plate in the ring, and fade while it is cleared (`MandalaPlate.live`).
  5. *Add manually* and *Edit*, as in the other practices.
  6. *End* (`PracticeEndingPage`): the dedication and the numbers. "Finish" without an offering today just closes.
- **Not a practice day yet**: it doesn't touch the streak.
- **Plate** (`MandalaPlate`): drawn. The text only says to place heaps; the seven of them, their order, shapes and colours, and east at the bottom are our suggestion. A practitioner has to approve or replace them before release.
- **Text** (`domain/mandala_text.dart`): placeholder, from the prototype, with the long "a" below a letter written U+0F71 so that fonts can join it. `རིག་ལྔའི` may have to be `རིགས་ལྔའི`. The English is ours. A practitioner has to approve or replace all of it before release.
