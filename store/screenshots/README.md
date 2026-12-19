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
| 04 | home | This month's cost, and the one dose that is late | مصروف الشهر، والجرعة التي تأخرت |

## Rules the set follows

- One language per image. The Arabic frames carry Arabic record titles; no frame
  mixes Arabic and English prose.
- Each caption states the app's promise and does not repeat a phrase printed on
  the card below it.
- The numbers on every card come from the seeded records in the capture test,
  not from invented figures.
- The phone card bleeds off the bottom of the frame; nothing is cut at the top.
- Frames not shipped: the calculators tab (three cards and then empty space), the
  setup tab (its language row prints English and Arabic on one screen, and the
  purchase block is cut at the fold), the record editor (it calls AppScope.of in
  initState and throws before it draws - reported to the engine owner).

## Palette

paper `#F5F3EE`, primary `#5B6B3F`, accent `#B26B45`, ink `#1B1A17`.
