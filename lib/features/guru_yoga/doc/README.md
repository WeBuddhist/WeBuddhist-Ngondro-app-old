# Guru yoga

The last counted part of the ngöndro: the mantra of the master, after his presence is pictured, invited and prayed to. Built on [practice_count](../../practice_count/doc/README.md).

- **On** with `BRAND_FEATURE_GURU_YOGA`. The buttons, the bell and the picture (`Brand.fourThoughtsImage`, close up on its main figure) are the four thoughts'.
- **Home** (`GuruYogaSection`), below the mandala offering.
- **Screen** (`GuruYogaScreen`, `/home/guru-yoga`), open to guests:
  1. *First time* (`PracticeSetup`): the mantras said before the app, and how many there will be in all.
  2. *Before the mantra* (`GuruYogaRecitation`), four pages in the order of the text: see, invite, offer and pray, receive. "Go to the mantra" on the first skips the others.
  3. *Counting* (`GuruYogaCounting`): one tap for each mantra, or for each mala said on beads of one's own; the choice is kept. A ring of 108 beads shows the mala under way. The voice repeats the mantra meanwhile and doesn't count; it stops while the app is out of view.
  4. *Hands-free* (`HandsFreePractice`, with `HandsFreeSettings.mantras`): a click for each mantra and a bell for each mala, 3 seconds and one mala at first. With the voice on, a mantra counts each time the voice ends, and there are no clicks.
  5. *Add manually*, by malas, and *Edit*, as in the other practices.
  6. *End* (`PracticeEndingPage`): the closing wish on the app's own ground, and the numbers. "Finish" without a mantra today just closes.
- **Voice** (`BRAND_GURU_YOGA_AUDIO`, `guruYogaVoice`): the mantra said once. A speaker below the mantra turns it off, and beside it is the speed, 0.75 to 1.5; both are kept on the phone. Without a recording there is no speaker, and hands-free has the bell only.
- **Not a practice day yet**: it doesn't touch the streak.
- **Text** (`domain/guru_yoga_text.dart`): placeholder, from the prototype. The English is ours. Before release a practitioner has to approve or replace all of it, and to confirm: the empowerments before the mantra, as the text has them; how many mantras there are in all; whether a mala counts as 108 or 100; and the picture.
