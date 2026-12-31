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
    "captures_commit": "03d7832481da617a15bc305c8f9d540c96185dfc",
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
                          "سجلاتك تخرج في ملف خاص بك"),
    ("home", (115, 118), "Your pet health and costs on one page", "صحة حيوانك وتكاليفه في صفحة واحدة"),
    ("tab_tools", (230, 230), "Calculators for food, weight and costs", "حاسبات للطعام والوزن والتكاليف"),
    ("chapter_vaccines", (230, 230), "Vaccines and dates, kept in order", "التطعيمات والمواعيد مرتبة دائما"),
    ("chapter_medicine", (230, 230), "Medicine doses without confusion", "جرعات الدواء دون حيرة"),
    ("chapter_vet", (230, 230), "Vet visits and bills in one place", "زيارات الطبيب والفواتير في مكان واحد"),
    ("editor", (115, 118), "Add a record in simple steps", "أضف سجلا بخطوات بسيطة"),
]

PLAY = APPLE[:8]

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

# Derived crop offsets, one per frame per store per language.
#
# The card's top and bottom edges must both land in a blank band of that
# language's capture: an offset that ends English cleanly can end Arabic
# inside a row, because the rows are a different height. Each value below
# was computed from the capture's own ink profile, and a frame with no
# blank band to land in is refused rather than nudged to the least-bad row.
OFFSETS = {
    ("apple", "tab_library", "ar"): 246,
    ("apple", "tab_records", "ar"): 232,
    ("apple", "tab_records", "en"): 245,
    ("apple", "tab_signature", "ar"): 122,
    ("apple", "tab_signature", "en"): 122,
    ("play", "tab_library", "ar"): 241,
    ("play", "tab_records", "ar"): 241,
    ("play", "tab_settings", "en"): 121,
    ("play", "tab_signature", "ar"): 122,
    ("play", "tab_signature", "en"): 122,
    # Tablet: the capture is 3096 px wide rather than 1170, so the same crop row is
    # a different place in the layout. These land the last visible row on a whole
    # row instead of cutting it through its text.
    ("ipad", "tab_signature", "en"): 108,
    ("ipad", "tab_signature", "ar"): 108,
    # Measured on the 3096 x 4128 tablet captures, per language: each sits in the
    # blank band above the first section heading, so the card opens on the page's
    # content rather than through a line of it. English and Arabic differ because
    # the two languages wrap their headings to different heights.
    # The records page opens on a search field, and the field's own fill is close
    # enough to the page that the blank-band test reads the band through the middle
    # of it: 253 landed inside the box and cut its top edge. The band under the app
    # bar is the safe one here - the field is whole below it.
    ("ipad", "tab_records", "en"): 26,
    ("ipad", "tab_records", "ar"): 26,
    ("ipad", "tab_library", "en"): 219,
    ("ipad", "tab_library", "ar"): 228,
    ("ipad", "tab_settings", "en"): 169,
    ("ipad", "tab_settings", "ar"): 170,
    ("apple", "home", "en"): 230,
    ("apple", "home", "ar"): 230,
    ("play", "home", "en"): 230,
    ("play", "home", "ar"): 230,
    ("ipad", "home", "en"): 220,
    ("ipad", "home", "ar"): 220,
    ("apple", "tab_tools", "en"): 230,
    ("apple", "tab_tools", "ar"): 230,
    ("play", "tab_tools", "en"): 230,
    ("play", "tab_tools", "ar"): 230,
    ("ipad", "tab_tools", "en"): 220,
    ("ipad", "tab_tools", "ar"): 220,
    ("apple", "chapter_vaccines", "en"): 230,
    ("apple", "chapter_vaccines", "ar"): 230,
    ("play", "chapter_vaccines", "en"): 230,
    ("play", "chapter_vaccines", "ar"): 230,
    ("ipad", "chapter_vaccines", "en"): 220,
    ("ipad", "chapter_vaccines", "ar"): 220,
    ("apple", "chapter_medicine", "en"): 230,
    ("apple", "chapter_medicine", "ar"): 230,
    ("play", "chapter_medicine", "en"): 230,
    ("play", "chapter_medicine", "ar"): 230,
    ("ipad", "chapter_medicine", "en"): 220,
    ("ipad", "chapter_medicine", "ar"): 220,
    ("apple", "chapter_vet", "en"): 230,
    ("apple", "chapter_vet", "ar"): 230,
    ("play", "chapter_vet", "en"): 230,
    ("play", "chapter_vet", "ar"): 230,
    ("ipad", "chapter_vet", "en"): 220,
    ("ipad", "chapter_vet", "ar"): 220,
    ("apple", "editor", "en"): 230,
    ("apple", "editor", "ar"): 230,
    ("play", "editor", "en"): 230,
    ("play", "editor", "ar"): 230,
    ("ipad", "editor", "en"): 220,
    ("ipad", "editor", "ar"): 220,

}

# The unit every offset above is measured in. Two apps, two units, one name:
#
#   capture_row  the frame crops the capture with PIL, so the number is a row of
#                the capture as it was written (2064 rows wide on a tablet), and
#                it is used as measured.
#   logical_px   the card shifts the screen in CSS inside a scaled layout, so the
#                number is a logical pixel of the profile's screen width and is
#                half a capture row at ratio 2.0.
#
# This is not a style question. kneerehab's offsets were written as logical px
# from the ibsdiary habit, and a tablet frame opened 45 rows above its band, so
# the crop sliced the app bar in one language and sat in the gap in the other.
# render.py applies the offset the way this says; checks/shot_units.py in
# roidnet-workflows fails an app whose declaration and mechanism disagree.
OFFSET_UNIT = "capture_row"









# tab_settings and iPad tab_signature ar: the offset cut through the screen's own
# title, so the card's first row was a half-glyph ("Setup", "الإعدادات", "خط الصحة").
# The title is the topmost ink in those captures, so the only band above it is the
# screen's own top margin: these start at row 0 and show the title whole.
OFFSETS.update({
    ('apple', 'tab_settings', 'en'): 0, ('apple', 'tab_settings', 'ar'): 0,
    ('play', 'tab_settings', 'en'): 0, ('play', 'tab_settings', 'ar'): 0,
    ('ipad', 'tab_settings', 'en'): 0, ('ipad', 'tab_settings', 'ar'): 0,
    ('ipad', 'tab_signature', 'ar'): 0,
})

# Per-frame bottom crop (row in the capture) and the row the pad reaches.
BOTTOMS = {
    ('apple', 'tab_signature', 'en'): (2262, 2437),
    ('apple', 'tab_records', 'en'): (2376, 2560),
    ('apple', 'tab_library', 'en'): (2370, 2545),
    ('apple', 'tab_settings', 'en'): (2115, 2315),
    ('apple', 'tab_signature', 'ar'): (2262, 2437),
    ('apple', 'tab_records', 'ar'): (2372, 2547),
    ('apple', 'tab_library', 'ar'): (2385, 2561),
    ('apple', 'tab_settings', 'ar'): (2140, 2315),
    ('play', 'tab_signature', 'en'): (1632, 1912),
    ('play', 'tab_records', 'en'): (1809, 2029),
    ('play', 'tab_library', 'en'): (1817, 2020),
    ('play', 'tab_settings', 'en'): (1615, 1790),
    ('play', 'tab_signature', 'ar'): (1632, 1912),
    ('play', 'tab_records', 'ar'): (1855, 2031),
    ('play', 'tab_library', 'ar'): (1856, 2031),
    ('play', 'tab_settings', 'ar'): (1615, 1790),
    ('ipad', 'tab_signature', 'en'): (3416, 3686),
    ('ipad', 'tab_records', 'en'): (3429, 3604),
    ('ipad', 'tab_library', 'en'): (3622, 3797),
    ('ipad', 'tab_settings', 'en'): (3161, 3578),
    ('ipad', 'tab_signature', 'ar'): (3403, 3578),
    ('ipad', 'tab_records', 'ar'): (3429, 3604),
    ('ipad', 'tab_library', 'ar'): (3629, 3806),
    ('ipad', 'tab_settings', 'ar'): (3092, 3578),
    ("apple", "home", "en"): (2370, 2545),
    ("apple", "home", "ar"): (2370, 2545),
    ("play", "home", "en"): (1817, 2020),
    ("play", "home", "ar"): (1817, 2020),
    ("ipad", "home", "en"): (3622, 3797),
    ("ipad", "home", "ar"): (3622, 3797),
    ("apple", "tab_tools", "en"): (2370, 2545),
    ("apple", "tab_tools", "ar"): (2370, 2545),
    ("play", "tab_tools", "en"): (1817, 2020),
    ("play", "tab_tools", "ar"): (1817, 2020),
    ("ipad", "tab_tools", "en"): (3622, 3797),
    ("ipad", "tab_tools", "ar"): (3622, 3797),
    ("apple", "chapter_vaccines", "en"): (2370, 2545),
    ("apple", "chapter_vaccines", "ar"): (2370, 2545),
    ("play", "chapter_vaccines", "en"): (1817, 2020),
    ("play", "chapter_vaccines", "ar"): (1817, 2020),
    ("ipad", "chapter_vaccines", "en"): (3622, 3797),
    ("ipad", "chapter_vaccines", "ar"): (3622, 3797),
    ("apple", "chapter_medicine", "en"): (2370, 2545),
    ("apple", "chapter_medicine", "ar"): (2370, 2545),
    ("play", "chapter_medicine", "en"): (1817, 2020),
    ("play", "chapter_medicine", "ar"): (1817, 2020),
    ("ipad", "chapter_medicine", "en"): (3622, 3797),
    ("ipad", "chapter_medicine", "ar"): (3622, 3797),
    ("apple", "chapter_vet", "en"): (2370, 2545),
    ("apple", "chapter_vet", "ar"): (2370, 2545),
    ("play", "chapter_vet", "en"): (1817, 2020),
    ("play", "chapter_vet", "ar"): (1817, 2020),
    ("ipad", "chapter_vet", "en"): (3622, 3797),
    ("ipad", "chapter_vet", "ar"): (3622, 3797),
    ("apple", "editor", "en"): (2370, 2545),
    ("apple", "editor", "ar"): (2370, 2545),
    ("play", "editor", "en"): (1817, 2020),
    ("play", "editor", "ar"): (1817, 2020),
    ("ipad", "editor", "en"): (3622, 3797),
    ("ipad", "editor", "ar"): (3622, 3797),

}
