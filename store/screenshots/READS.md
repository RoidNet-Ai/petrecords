# Frame reads

One line per committed frame: path, who read it, the date, a one-word verdict, and the reason
where the verdict is not clean. A frame with no line here is UNREAD, not passed.

Verdicts: **clean** (both bands whole: the card's first row of text is whole and its
last row is whole with the surface closing), **continuing** (both bands whole, the
surface running past the bottom edge - a legitimate end, rule 15), **sliced** (a row,
glyph or control with its bottom taken off - a defect), **unread**.

Coverage: the two bands named in the `read` column, cut from the committed png and shown as a
crop scaled to 860px wide (0.65x for a phone frame, 0.42x for iPad) - enough to see a glyph or a
control with its edge taken off, not a 1:1 pixel read. The
band between them was not read frame by frame; it is app content between the composer's
headline and the card's last row, and the gate measures its size. A frame is clean *of
the bands read*, which is what the column is for, so a later reader can audit the claim
rather than trust it.

The iPad band is 420px, not 200px: at scale 1.55 a 200px crop is ~129 logical px and cut
the app's own title, which would have been read as a frame defect when it was the crop.

| frame | reader | date | read | verdict | note |
|---|---|---|---|---|---|
| app-store/ar/01.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | continuing | date row whole, card continues past the edge |
| app-store/ar/02.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | continuing | 'قياس الوزن' row whole, card continues |
| app-store/ar/03.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | continuing | summary row and progress bar whole, card continues |
| app-store/ar/04.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | continuing | button whole, card continues |
| app-store/en/01.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | continuing | 'Grooming' row whole, card continues |
| app-store/en/02.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | continuing | row whole, card continues; row shows a cost figure ($320), see note below |
| app-store/en/03.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | '5 of 8 steps' whole, panel closes, paper under it |
| app-store/en/04.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | last text row whole, paper to the edge |
| google-play/ar/01.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | paper to the edge, no cut row |
| google-play/ar/02.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | continuing | row whole, card continues; row shows a cost figure ($540) |
| google-play/ar/03.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | continuing | title and subtitle whole, card continues |
| google-play/ar/04.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | continuing | restore button whole, card continues |
| google-play/en/01.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | paper to the edge, no cut row |
| google-play/en/02.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | continuing | date row whole, card continues |
| google-play/en/03.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | '7 of 12 steps' whole, panel closes, paper under it |
| google-play/en/04.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | continuing | 'Save a backup' button whole, card continues |
| ipad/ar/01.png | Instinct Agent | 2026-12-26 | card top 420px + card bottom 200px | continuing | cost rows whole, card continues; rows show cost figures and a yearly total |
| ipad/ar/02.png | Instinct Agent | 2026-12-26 | card top 420px + card bottom 200px | continuing | list rows whole, card continues; a row shows a cost figure ($900) |
| ipad/ar/03.png | Instinct Agent | 2026-12-26 | card top 420px + card bottom 200px | continuing | guidance rows whole, card continues |
| ipad/ar/04.png | Instinct Agent | 2026-12-26 | card top 420px + card bottom 200px | clean | paper to the edge, no cut row |
| ipad/en/01.png | Instinct Agent | 2026-12-26 | card top 420px + card bottom 200px | continuing | cost rows whole, card continues; a yearly total row is visible ($7,380) |
| ipad/en/02.png | Instinct Agent | 2026-12-26 | card top 420px + card bottom 200px | continuing | list rows whole, card continues; a row shows a cost figure ($900) |
| ipad/en/03.png | Instinct Agent | 2026-12-26 | card top 420px + card bottom 200px | continuing | guidance row whole, card continues |
| ipad/en/04.png | Instinct Agent | 2026-12-26 | card top 420px + card bottom 200px | clean | package row whole, paper to the edge |

Counts: 24 frames, 24 read, 7 clean, 17 continuing, 0 sliced, 0 unread.

## Open question for the owner of the store rule

Seven frames show a cost figure inside the app's own content (app-store/en/02, google-play/ar/02,
ipad/ar/01, ipad/ar/02, ipad/en/01, ipad/en/02, and the cost rows of the two iPad list frames).
This app's subject is health and costs, so its data is money by design. If the store rule that
forbids a price in a frame covers app data as well as a claimed store price, these frames cannot be
made compliant by any crop or composer change: the figures come from the app's own records. Named
here rather than passed, for the rule's owner to decide.
