# Pet Records: Health & Costs

The record your vet clinic cannot hand you: one page per pet with the last vaccine and the next due date, the medicine in use, weight and the date it was taken, every visit, and what the year actually cost. Works offline, in Arabic and English. Booking and refills stay with your clinic's app; this is the copy you keep.

سجل الحيوان: الصحة والتكاليف

## What it is

The vet asks when the last vaccine was and you are not sure. This keeps it: each vaccine with its next due date, each medicine with its dose, the weight over time, and every bill, so the yearly cost of a pet is a number rather than a surprise.

## Build

```
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

## Store identity

- Package: `com.roidnet.petrecords`
- Repo: `petrecords`
- Ads and purchases are wired but inert until their ids exist: an empty id means
  no ad is requested and billing stays unconfigured.
