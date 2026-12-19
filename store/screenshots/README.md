# Pet Records: store screenshots

App: Pet Records: Health & Costs (`com.roidnet.petrecords`, repo `RoidNet-Ai/petrecords`).
Every card in every frame is a real capture of the app's own widgets, written by
`test/store_shots_test.dart` into `store/captures`. Nothing here is a redrawn screen.

Paths are relative to the app repo root.

```
store/captures/             the raw captures (1170x2400), store art only
  home.png, home_ar.png
  tab_signature.png, tab_records.png, tab_library.png, tab_tools.png,
  tab_settings.png (+ _ar for each)
store/screenshots/
  app-store/en/01-04.png    1290x2796   App Store 6.7in
  app-store/ar/01-04.png    1290x2796
  google-play/en/01-04.png  1080x1920   9:16
  google-play/ar/01-04.png  1080x1920
  graphics/en/feature.png   1024x500    Play feature graphic
  graphics/ar/feature.png   1024x500
  graphics/en/search.png    1290x2796   first image, composed to read at search size
  graphics/ar/search.png    1290x2796
  tools/                    the renderer (copy of the one attendance carries)
```

## Rebuilding

```
# captures (needs a Flutter SDK; no CI, no macOS runner)
flutter test test/store_shots_test.dart          # EN and AR tabs + home
flutter test test/store_setup_shots_test.dart    # setup, at a taller viewport
flutter test test/store_chapter_shots_test.dart  # one care chapter
# frames
cd store/screenshots/tools && python3 render.py --out ../..
```

The captures are written straight to PNG, not compared by the suite, so they are
store art and not regression goldens. A capture that already exists is left
alone; delete it to re-shoot.

## Frames

| # | Screen captured | English caption | Arabic caption |
|---|-----------------|-----------------|----------------|
| 01 | health line (weight trend, due next) | Weight over time, and what is due next | الوزن عبر الوقت، وما يحين موعده |
| 02 | records list with the running total | Every visit and every bill, in one list | كل زيارة وكل فاتورة في قائمة واحدة |
| 03 | care chapters with progress | The questions a clinic asks, answered before you go | أسئلة العيادة، بأجوبتها قبل أن تذهب |
| 04 | setup (export, backup, language) | Your records leave as a file you own | سجلاتك تخرج ملفاً تملكه |

## Rules the set follows

- One language per image. The Arabic frames carry Arabic record titles; no frame
  mixes Arabic and English prose.
- Each caption states the app's promise and does not repeat a phrase printed on
  the card below it.
- The numbers on every card come from the seeded records in the capture test,
  not from invented figures.
- The phone card bleeds off the bottom of the frame; nothing is cut at the top.
- Each capture is scrolled up inside its card by 36-50 logical px so the app's own
  kicker line does not repeat the app name printed above the headline.
- Frames not shipped: home (its in-card header is the app name itself, so the
  repeat cannot be scrolled away), the calculators tab (three cards and then
  empty space), the record editor (it calls AppScope.of in initState and throws
  before it draws - reported to the engine owner).
- Known, still visible in the shipped frames, both app code: the filter chip row
  is a horizontal scroll with no trailing space, so its last visible chip is cut
  at the screen edge in English (lib/ui/records_page.dart:106); the care rows put
  "6 items" beside "7 of 12" because one counts topics and the other counts
  checklist steps (lib/ui/library_page.dart:80 and :84); and the Arabic weight
  change renders as "10.3%+" because a leading "+" is neutral in an RTL
  paragraph (lib/ui/signature_page.dart:108).

## Palette

paper `#F5F3EE`, primary `#5B6B3F`, accent `#B26B45`, ink `#1B1A17`.
