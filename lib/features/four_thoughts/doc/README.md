# Four thoughts

The first, uncounted part of the ngöndro: precious human life, impermanence, karma, the faults of samsara.

- **On** with `BRAND_FEATURE_FOUR_THOUGHTS`; the image is `BRAND_FOUR_THOUGHTS_IMAGE` (`brand/README.md`).
- **Card** (`FourThoughtsCard`): always leads Home. The image stays still while the Tibetan headings move on every 10 seconds, or by a swipe, round and round; it starts on a new thought each day (`fourThoughtOfDay`). It holds still while a finger is on it, while another screen covers it, and for people who use a screen reader or have animations off. A tap opens the practice.
- **Reflect today** (`FourThoughtsPracticeSection`), below the image on the same card: how far today's practice has come, with the button beside it that begins it, goes on with it, or starts another round.
- **Practice** (`FourThoughtsScreen`, `/home/four-thoughts`), open to guests:
  1. *Time* (`FourThoughtsTime`): 1, 3 or 5 minutes for each thought. The choice is remembered.
  2. *Reflection* (`FourThoughtsReflection`): one thought at a time, in Tibetan or in English: `PracticeLanguageButton`, at the top right, sets it for every practice, and it is kept on the phone (`practiceInEnglishProvider`). It fits a phone without scrolling: the image takes the room the words leave. A ring around it fills; when the time is up a bell sounds (also with the music off), the folded hands rise and "Next thought" appears. Nobody is moved on by themselves. The time stops with Pause and while the app is out of view, and the screen stays on while it runs.
  3. *Whole image* (`FourThoughtsWholeImage`): a tap on the circle opens it, with the Tibetan verse moving along below (not with animations off). The time runs on and the bell still sounds. A pinch or a double tap zooms up to 3 times inside the image's own frame (`FourThoughtsZoom`), so the verse and the buttons stay in view.
  4. *Dedication* and *end* (`four_thoughts_ending.dart`): "Dedicate and finish" reads the streak from the backend (`fourThoughtsStreakProvider`) and shows it. No numbers for guests without an account or without an answer.
- **Kept** on the phone only (`fourThoughtsPracticeProvider`): the time chosen, and until midnight the thoughts done. A thought counts as done once its bell has sounded; leaving before that starts it again.
- **Streak**: the backend counts a day whenever the streak is read, and Home reads it too, so for now opening the app already earns the day, not only the practice.
- **Music** (`BRAND_FOUR_THOUGHTS_AUDIO`; `fourThoughtsSoundProvider`, `FourThoughtsMusicPlayer`): off on Home until its speaker button is tapped, on when the screen opens unless it was turned off there before. It fades in and out, and stops when neither is in view or the app is in the background. The choice lasts until the app is closed. Ngondro's file is computer-made and stands in until there is a recording.
- **Text** (`domain/four_thoughts.dart`): placeholder, the dedication too. A practitioner has to approve or replace it before release. The Tibetan follows the prototype. It isn't translated, so it shows in Tibetan or English in every interface language.
