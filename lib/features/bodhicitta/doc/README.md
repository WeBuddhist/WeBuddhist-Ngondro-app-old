# Bodhicitta

A counted part of the ngöndro, between refuge and the mandala offering: the verse for giving rise to bodhicitta, with the four immeasurables before it and a closing verse after it. Built on [practice_count](../../practice_count/doc/README.md).

- **On** with `BRAND_FEATURE_BODHICITTA`. The buttons and the bell are the four thoughts'.
- **Home** (`BodhicittaSection`), below refuge.
- **Screen** (`BodhicittaScreen`, `/home/bodhicitta`), open to guests:
  1. *First time* (`PracticeSetup`): the verses done before the app, and how many there will be in all.
  2. *The four immeasurables* (`BodhicittaImmeasurables`), at the start of every session. Not counted.
  3. *Counting* (`BodhicittaCounting`): one tap for each verse. The text asks for 100,000.
  4. *Hands-free* (`HandsFreePractice`, with `HandsFreeSettings.verses`): a bell for each verse and nothing to do after it, 20 seconds and 108 verses at first, apart from the others'.
  5. *Add manually* and *Edit*, as in the other practices.
  6. *Closing verse* (`BodhicittaClosing`): after "Finish". Not counted.
  7. *End* (`PracticeEndingPage`): the dedication and the numbers. "Finish" without a verse today just closes.
- **Not a practice day yet**: it doesn't touch the streak.
- **Image**: refuge's (`RefugePicture`): the text has bodhicitta arise before the same field of refuge.
- **Text** (`domain/bodhicitta_text.dart`): placeholder, from the prototype. The English is ours. A practitioner has to approve or replace all of it before release.
