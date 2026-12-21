# -*- coding: utf-8 -*-
"""The Pet Records store set, frame by frame.

Every frame is a real capture from store/captures, rendered by the app's own
widget tests (test/store_shots_test.dart). Nothing here draws an app screen: if
a capture is missing the frame cannot be built, which is the point.

`offset` moves the capture up inside the card, in logical pixels. A tuple is
(en, ar) when the two languages lay out differently.
"""

APP = {
    "name_en": "Pet Records: Health & Costs",
    "name_ar": "سجل الحيوان: الصحة والتكاليف",
    "palette": dict(primary="#5B6B3F", paper="#F5F3EE", accent="#B26B45", ink="#1B1A17"),
    "motif": "paw",
    # Captures live here, not in test/goldens: they are store art, not
    # regression goldens.
    "captures_dir": "store/captures",
    "captures_commit": "2195470",
}

# capture, offset, caption en, caption ar
APPLE = [
    # offset scrolls the capture up inside the card so the app's own kicker
    # line does not repeat the app name printed above the headline.
    # Offset 0: at 48 the app's own section heading was clipped by the card's
    # top edge. The headline no longer repeats the app's section line either -
    # that line ("Weight over time, and what is due next") is the app's copy and
    # stays as it is; the frame's claim is what changes.
    # offsets are rows in the capture; each sits in the blank band above a
    # section heading so no glyph is ever cut by the card's top edge.
    ("tab_signature", (115, 118), "A chart a vet can read at a glance",
                         "رسم بياني يقرأه الطبيب بنظرة"),
    ("tab_records",   (239, 239), "Every visit and every bill, in one list",
                          "كل زيارة وكل فاتورة في قائمة واحدة"),
    ("tab_library",   (230, 230), "The questions a clinic asks, answered before you go",
                          "أسئلة العيادة، بأجوبتها قبل أن تذهب"),
    ("tab_settings",  (106, 106), "Your records leave as a file you own",
                          "سجلاتك تخرج ملفاً تملكه"),
]

PLAY = APPLE[:5]

SEARCH = {
    # home is not a shipped frame: its in-card header repeats the app name
    # printed above the headline. The search image still uses it, where the
    # phone is small and the repetition does not read.
    "capture": "home",
    "claim_en": "The vaccine, the dose and the bill in one page",
    "claim_ar": "التطعيم والجرعة والفاتورة في صفحة واحدة",
    "phone_top": 1080,
    "headline_size": 124,
}

FEATURE = {
    "capture": "home",
    "promise_en": "One page per pet: the last vaccine, the next due date, and what the year cost",
    "promise_ar": "صفحة لكل حيوان: آخر تطعيم، والموعد القادم، وتكلفة السنة",
}
