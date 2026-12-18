# Pet Records: Health & Costs

One health record per pet: vaccinations with their next due date, medicines, weight, vet visits and what each one cost. Offline, Arabic and English.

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
