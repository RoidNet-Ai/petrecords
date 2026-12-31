// Store-art captures, not regression goldens.
//
// These frames feed store/screenshots/tools/render.py. Every frame is the app's
// own widget tree drawn at phone size and written straight to PNG: no painted
// screens, nothing compared by the suite.
//
//   flutter test test/store_shots_test.dart
//
// Records are seeded through the same prefs key the app reads, so the screens
// show filled, believable entries.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:clock/clock.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:petrecords/app.dart';
import 'package:petrecords/core/theme.dart';
import 'package:petrecords/data/store.dart';
import 'package:petrecords/ui/signature_page.dart';
import 'package:petrecords/ui/library_page.dart';
import 'package:petrecords/ui/record_editor.dart';

/// The instant every frame is drawn at: the day the set was shot. These screens
/// print dates and countdowns, so a capture taken on the wall clock asserts that
/// day - a countdown moves a day per day and the frame goes red with no commit
/// to blame. The harness pins the clock here; lib/ reads it through clock.now().
final DateTime kShotAt = DateTime.utc(2026, 12, 21, 9, 30);

/// A capture test with the clock frozen at [kShotAt] for the whole body, so
/// every date on every frame comes from the pin and not from the runner.
void shotTest(
  String description,
  Future<void> Function(WidgetTester tester) body, {
  Timeout? timeout,
}) {
  testWidgets(
    description,
    (tester) => withClock(Clock.fixed(kShotAt), () => body(tester)),
    timeout: timeout,
  );
}

const _records = [
  {
    'item': 'Annual booster',
    'pet': 'Momo',
    'kind': 'vaccine',
    'amount': 900,
    'date': '2026-11-02',
    'nextdue': '2027-11-02',
    'done': true,
    'note': 'Rabies and combo.',
  },
  {
    'item': 'Annual check',
    'pet': 'Momo',
    'kind': 'vet',
    'amount': 700,
    'date': '2026-12-01',
    'nextdue': '2027-12-01',
    'done': true,
    'note': 'Heart and teeth clear.',
  },
  {
    'item': 'Ear drops',
    'pet': 'Momo',
    'kind': 'medicine',
    'amount': 450,
    'date': '2026-12-08',
    'nextdue': '2027-01-08',
    'done': true,
    'note': 'Ten days, twice a day.',
  },
  {
    'item': 'Dental scaling',
    'pet': 'Momo',
    'kind': 'vet',
    'amount': 1600,
    'date': '2026-12-12',
    'nextdue': '2027-12-12',
    'done': true,
    'note': 'Under sedation.',
  },
  {
    'item': 'Flea treatment',
    'pet': 'Lulu',
    'kind': 'medicine',
    'amount': 320,
    'date': '2026-12-05',
    'nextdue': '2027-01-05',
    'done': true,
    'note': 'Monthly pipette.',
  },
  {
    'item': 'Spay',
    'pet': 'Lulu',
    'kind': 'vet',
    'amount': 2400,
    'date': '2026-11-20',
    'nextdue': '',
    'done': true,
    'note': 'Recovered in four days.',
  },
  {
    'item': 'Weight check',
    'pet': 'Lulu',
    'kind': 'weight',
    'amount': null,
    'weight': 2.9,
    'date': '2026-09-14',
    'nextdue': '',
    'done': true,
    'note': 'First weighing at home.',
  },
  {
    'item': 'Weight check',
    'pet': 'Lulu',
    'kind': 'weight',
    'amount': null,
    'weight': 3.0,
    'date': '2026-10-14',
    'nextdue': '',
    'done': true,
    'note': 'Steady.',
  },
  {
    'item': 'Weight check',
    'pet': 'Lulu',
    'kind': 'weight',
    'amount': null,
    'weight': 3.0,
    'date': '2026-11-14',
    'nextdue': '',
    'done': true,
    'note': 'After the spay.',
  },
  {
    'item': 'Weight check',
    'pet': 'Lulu',
    'kind': 'weight',
    'amount': null,
    'weight': 3.1,
    'date': '2026-12-05',
    'nextdue': '',
    'done': true,
    'note': 'Starting to climb.',
  },
  {
    'item': 'Weight check',
    'pet': 'Lulu',
    'kind': 'weight',
    'amount': null,
    'weight': 3.2,
    'date': '2026-12-14',
    'nextdue': '',
    'done': true,
    'note': 'Two hundred grams up.',
  },
  {
    'item': 'Grooming',
    'pet': 'Lulu',
    'kind': 'grooming',
    'amount': 260,
    'date': '2026-12-16',
    'nextdue': '2027-02-16',
    'done': true,
    'note': 'Coat trimmed.',
  },
  {
    'item': 'Food 3kg',
    'pet': 'Momo',
    'kind': 'food',
    'amount': 540,
    'date': '2026-12-10',
    'nextdue': '2027-01-10',
    'done': true,
    'note': 'Same brand.',
  },
  {
    'item': 'Microchip update',
    'pet': 'Momo',
    'kind': 'vet',
    'amount': 120,
    'date': '2026-12-02',
    'nextdue': '',
    'done': false,
    'note': 'Owner phone changed.',
  },
  {
    'item': 'Nail trim',
    'pet': 'Lulu',
    'kind': 'grooming',
    'amount': 90,
    'date': '2026-12-03',
    'nextdue': '2027-01-19',
    'done': false,
    'note': '',
  },
];

// Checklist progress a household would have after a few weeks of use.
const _tasks = <String, bool>{
  'a1t1': true,
  'a1t2': true,
  'a1t3': true,
  'a2t1': true,
  'a2t2': true,
  'a3t1': true,
  'a3t2': true,
  'b1t1': true,
  'b1t2': true,
  'b2t1': true,
  'b3t1': true,
  'c1t1': true,
  'c1t2': true,
  'c2t1': true,
  'c2t2': true,
  'c3t1': true,
  'c3t2': true,
  'c4t1': true,
  'd1t1': true,
  'd1t2': true,
  'd2t1': true,
  'd2t2': true,
  'd3t1': true,
  'e1t1': true,
  'e1t2': true,
  'e2t1': true,
  'e3t1': true,
  'dg1-1': true,
  'dg1-2': true,
  'dg1-3': true,
  'dg2-1': true,
  'ct1-1': true,
  'ct2-1': true,
  'sy1-1': true,
  'sy2-1': true,
  'sy3-1': true,
  'sy4-1': true,
  'tp1-1': true,
  'tp2-1': true,
  'tp3-1': true,
};

// The same household, entered in Arabic: an Arabic screen carries Arabic record
// titles, never Latin ones.
const _recordsAr = [
  {
    'item': 'تطعيم سنوي',
    'pet': 'مومو',
    'kind': 'vaccine',
    'amount': 900,
    'date': '2026-11-02',
    'nextdue': '2027-11-02',
    'done': true,
    'note': 'السعار والتطعيم المركب.',
  },
  {
    'item': 'فحص سنوي',
    'pet': 'مومو',
    'kind': 'vet',
    'amount': 700,
    'date': '2026-12-01',
    'nextdue': '2027-12-01',
    'done': true,
    'note': 'القلب والأسنان سليمة.',
  },
  {
    'item': 'قطرة الأذن',
    'pet': 'مومو',
    'kind': 'medicine',
    'amount': 450,
    'date': '2026-12-08',
    'nextdue': '2027-01-08',
    'done': true,
    'note': 'عشرة أيام، مرتين يوميا.',
  },
  {
    'item': 'تنظيف الأسنان',
    'pet': 'مومو',
    'kind': 'vet',
    'amount': 1600,
    'date': '2026-12-12',
    'nextdue': '2027-12-12',
    'done': true,
    'note': 'تحت التهدئة.',
  },
  {
    'item': 'علاج البراغيث',
    'pet': 'لولو',
    'kind': 'medicine',
    'amount': 320,
    'date': '2026-12-05',
    'nextdue': '2027-01-05',
    'done': true,
    'note': 'قطرة شهرية.',
  },
  {
    'item': 'تعقيم',
    'pet': 'لولو',
    'kind': 'vet',
    'amount': 2400,
    'date': '2026-11-20',
    'nextdue': '',
    'done': true,
    'note': 'تعافت في أربعة أيام.',
  },
  {
    'item': 'قياس الوزن',
    'pet': 'لولو',
    'kind': 'weight',
    'amount': null,
    'weight': 2.9,
    'date': '2026-09-14',
    'nextdue': '',
    'done': true,
    'note': 'أول وزن في البيت.',
  },
  {
    'item': 'قياس الوزن',
    'pet': 'لولو',
    'kind': 'weight',
    'amount': null,
    'weight': 3.0,
    'date': '2026-10-14',
    'nextdue': '',
    'done': true,
    'note': 'ثابت.',
  },
  {
    'item': 'قياس الوزن',
    'pet': 'لولو',
    'kind': 'weight',
    'amount': null,
    'weight': 3.0,
    'date': '2026-11-14',
    'nextdue': '',
    'done': true,
    'note': 'بعد التعقيم.',
  },
  {
    'item': 'قياس الوزن',
    'pet': 'لولو',
    'kind': 'weight',
    'amount': null,
    'weight': 3.1,
    'date': '2026-12-05',
    'nextdue': '',
    'done': true,
    'note': 'بدأ يزيد.',
  },
  {
    'item': 'قياس الوزن',
    'pet': 'لولو',
    'kind': 'weight',
    'amount': null,
    'weight': 3.2,
    'date': '2026-12-14',
    'nextdue': '',
    'done': true,
    'note': 'مئتا غرام زيادة.',
  },
  {
    'item': 'تنظيف الشعر',
    'pet': 'لولو',
    'kind': 'grooming',
    'amount': 260,
    'date': '2026-12-16',
    'nextdue': '2027-02-16',
    'done': true,
    'note': 'تقليم الفرو.',
  },
  {
    'item': 'طعام 3 كجم',
    'pet': 'مومو',
    'kind': 'food',
    'amount': 540,
    'date': '2026-12-10',
    'nextdue': '2027-01-10',
    'done': true,
    'note': 'نفس النوع.',
  },
  {
    'item': 'تحديث الشريحة',
    'pet': 'مومو',
    'kind': 'vet',
    'amount': 120,
    'date': '2026-12-02',
    'nextdue': '',
    'done': false,
    'note': 'تغيّر رقم الهاتف.',
  },
  {
    'item': 'تقليم الأظافر',
    'pet': 'لولو',
    'kind': 'grooming',
    'amount': 90,
    'date': '2026-12-03',
    'nextdue': '2027-01-19',
    'done': false,
    'note': '',
  },
];

/// Where the frames go, found from wherever the test runner starts: the first
/// ancestor that holds a store/ directory. Keeps the captures out of test/.
String captureDir() {
  var d = Directory.current;
  for (var i = 0; i < 4; i++) {
    if (Directory('${d.path}/store').existsSync())
      return '${d.path}/store/captures';
    d = d.parent;
  }
  return 'store/captures';
}

Future<void> _loadFonts() async {
  final noto = FontLoader('Noto Sans')
    ..addFont(rootBundle.load('assets/fonts/noto/NotoSans-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/noto/NotoSans-Bold.ttf'));
  await noto.load();
  final almarai = FontLoader('Almarai')
    ..addFont(rootBundle.load('assets/fonts/almarai/Almarai-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/almarai/Almarai-Bold.ttf'))
    ..addFont(rootBundle.load('assets/fonts/almarai/Almarai-ExtraBold.ttf'));
  await almarai.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
}

Future<AppController> _boot({required bool arabic}) async {
  // Each capture is its own test, and every one boots the app again. Without
  // this the second boot hangs on a getInstance() whose completer the previous
  // test already completed, and the capture test dies on a one-minute timeout.
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues({
    'records': jsonEncode(arabic ? _recordsAr : _records),
    'example_active': false,
    'tasks': jsonEncode(_tasks),
    'intro_seen': true,
    if (arabic) 'language': 'ar',
  });
  return AppController.load();
}

Future<void> _shoot(WidgetTester tester, GlobalKey key, String name) async {
  final path = '${captureDir()}/$name.png';
  // Always write: a helper that returns early when the PNG exists makes a
  // capture run a no-op, and a no-op is indistinguishable from success in the
  // log. The set cannot go stale if it cannot be refreshed.
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 3.0);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

Future<void> _pumpPage(
  WidgetTester tester,
  AppController controller,
  GlobalKey key,
  Widget page,
) async {
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: AppScope(
        controller: controller,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(controller.spec, Brightness.light,
              arabic: controller.arabic),
          locale: controller.arabic ? const Locale('ar') : const Locale('en'),
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: page,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  // The test renderer draws shadows as solid shapes by default, which turns a
  // soft button shadow into a black ring. Draw the real shadow.
  debugDisableShadows = false;

  setUpAll(() async {
    Directory(captureDir()).createSync(recursive: true);
    await _loadFonts();
  });

  // Both languages in one test. A second test in the same file hangs: the
  // prefs instance the first test completed never resolves again, so the run
  // sits until its timeout with nothing captured for the second language.
  // Verified: `--plain-name 'capture ar frames'` on its own passed in 1s, the
  // same code as the second test in the file hung for the full minute.
  shotTest('capture en and ar frames', (tester) async {
    debugDisableShadows = false; // real soft shadows, not solid shapes
    addTearDown(() => debugDisableShadows = true);
    // Taller than a phone: the lists have room to end above the floating
    // button, and the card bleeds off the bottom of the frame anyway.
    tester.view.physicalSize = const Size(1170, 2900);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final arabic in [false, true]) {
      final suffix = arabic ? '_ar' : '';
      final controller = await _boot(arabic: arabic);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: RoidApp(controller: controller),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));

      final nav = controller.spec.nav.isEmpty
          ? const ['home', 'records', 'library', 'tools', 'settings']
          : controller.spec.nav;
      for (var i = 0; i < nav.length; i++) {
        if (i > 0) {
          await tester.tap(find.byType(NavigationDestination).at(i));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 600));
        }
        await _shoot(tester, key, 'tab_${nav[i]}$suffix');
      }


        final vaccinesKey = GlobalKey();
        await _pumpPage(
          tester,
          controller,
          vaccinesKey,
          ChapterPage(
            chapter: controller.content.chapters.firstWhere((c) => c.id == 'vaccines'),
          ),
        );
        final vaccinesTile = find.byType(ExpansionTile).first;
        if (vaccinesTile.evaluate().isNotEmpty) {
          await tester.tap(vaccinesTile);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
        }
        await _shoot(tester, vaccinesKey, 'chapter_vaccines$suffix');

        final medicineKey = GlobalKey();
        await _pumpPage(
          tester,
          controller,
          medicineKey,
          ChapterPage(
            chapter: controller.content.chapters.firstWhere((c) => c.id == 'medicine'),
          ),
        );
        final medicineTile = find.byType(ExpansionTile).first;
        if (medicineTile.evaluate().isNotEmpty) {
          await tester.tap(medicineTile);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
        }
        await _shoot(tester, medicineKey, 'chapter_medicine$suffix');

        final vetKey = GlobalKey();
        await _pumpPage(
          tester,
          controller,
          vetKey,
          ChapterPage(
            chapter: controller.content.chapters.firstWhere((c) => c.id == 'vet'),
          ),
        );
        final vetTile = find.byType(ExpansionTile).first;
        if (vetTile.evaluate().isNotEmpty) {
          await tester.tap(vetTile);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
        }
        await _shoot(tester, vetKey, 'chapter_vet$suffix');

        final dailyKey = GlobalKey();
        await _pumpPage(
          tester,
          controller,
          dailyKey,
          ChapterPage(
            chapter: controller.content.chapters.firstWhere((c) => c.id == 'daily'),
          ),
        );
        final dailyTile = find.byType(ExpansionTile).first;
        if (dailyTile.evaluate().isNotEmpty) {
          await tester.tap(dailyTile);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
        }
        await _shoot(tester, dailyKey, 'chapter_daily$suffix');

      final editorKey = GlobalKey();
      await _pumpPage(
        tester,
        controller,
        editorKey,
        RecordEditorPage(record: controller.records.first),
      );
      await _shoot(tester, editorKey, 'editor$suffix');

      // The home page on its own, so the frame carries no navigation bar.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      final homeKey = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: homeKey,
          child: AppScope(
            controller: controller,
            child: Builder(
              builder: (context) => MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: AppTheme.build(
                  controller.spec,
                  Brightness.light,
                  arabic: arabic,
                ),
                locale: arabic ? const Locale('ar') : const Locale('en'),
                supportedLocales: const [Locale('en'), Locale('ar')],
                localizationsDelegates: GlobalMaterialLocalizations.delegates,
                home: const SignaturePage(),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await _shoot(tester, homeKey, 'home$suffix');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }
  }, timeout: const Timeout(Duration(seconds: 180)));
}
