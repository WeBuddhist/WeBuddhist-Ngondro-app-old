# Vajrasattva

A counted part of the ngöndro: the mantra of a hundred syllables, with the visualisation before it and the confession after it. Built on [practice_count](../../practice_count/doc/README.md).

- **On** with `BRAND_FEATURE_VAJRASATTVA`. The buttons and the bell are the four thoughts'.
- **Home** (`VajrasattvaSection`), below the mandala offering.
- **Screen** (`VajrasattvaScreen`, `/home/vajrasattva`), open to guests:
  1. *First time*: the mantras done before the app, and how many there will be in all.
  2. *Visualise* (`VajrasattvaVisualisation`), at the start of every session.
  3. *Counting* (`VajrasattvaCounting`): one tap for each long mantra, shown in Tibetan or, with English chosen at the top right, as it is pronounced. "Larger text" puts it on one large card, where a tap anywhere counts.
  4. *Confess* and *Purified*: after "Finish". The short mantra is recited here and isn't counted.
  5. *End* (`VajrasattvaEnding`): the dedication and the numbers. "Finish" without a mantra today just closes.
- **Image**: a drawn moon with the letter Hum (`VajrasattvaMoon`), until there is a painting.
- **Not a practice day yet**: it doesn't touch the streak.
- **Text** (`domain/vajrasattva_text.dart`): placeholder, from the prototype. A practitioner has to approve or replace it before release. The prototype writes the long "a" below a letter as U+0FB0, which fonts can't join to it; here it is U+0F71.
