# Practice path

The Practice tab as a path: the counted practices ([refuge](../../refuge/doc/README.md), [bodhicitta](../../bodhicitta/doc/README.md), the [mandala offering](../../mandala/doc/README.md), [Vajrasattva](../../vajrasattva/doc/README.md), [guru yoga](../../guru_yoga/doc/README.md)) one after the other, each in steps. Only with `BRAND_FEATURE_PRACTICE_PATH` on, and at least one of them (`practicePathIsOn`).

**The tab as it was** is untouched in `features/practice` (`PracticeExploreScreen`: search, bookmarks, plans, chants, spaces), and so are Home's cards (`HomePracticeCounts`). Turn the switch off in `brand.json` and both are back.

- **Screen** (`PracticePathScreen`, the Practice tab and `/practice`): for each practice a header that stays at the top while its steps scroll, and the steps below it. No title.
- **Steps** (`practicePathSteps`): 1, 10, 25, 50, 75 and 100% of the person's own goal, 100,000 unless they chose another. Each is a butter lamp (`PracticePathLamp`): lit once it is reached, a flame that grows in a ring for the one under way, no flame for the rest, and a lock in its place while the practice is closed. A tap opens a bubble: how many to go, "Add manually" and "Continue".
- **Look** (`PracticePathGlass`, `PracticePathBackground`): the headers are frosted glass, and the steps pass behind them. Behind the page is the painting of `BRAND_FOUR_THOUGHTS_IMAGE`, read so small that only its colours are left; without one, the page is plain.
- **Header**: the total, and a plus with "Add manually" and "Edit" once the practice is begun.
- **Opening** (`practicePathLevels`): a practice opens when the one before it is done. One already begun is always open. A tap on a closed one asks, and people whose teacher has given it to them can open it; that is kept on the phone (`practicePathOpenedProvider`).
- **Done**: a practice folds to a line, and a tap shows its steps again.
- **Reaching a step** (`PracticePathReached`): the lit lamp and the number, on the page with the dedication, on the day it was reached.
- **Counts** are those of [practice_count](../../practice_count/doc/README.md); the path keeps none of its own.
