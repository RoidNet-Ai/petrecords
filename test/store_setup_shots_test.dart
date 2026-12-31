// Store-art capture: the setup screen at a taller viewport, so the page ends
// inside the frame instead of being cut at the fold. Not a regression golden.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:petrecords/app.dart';
import 'package:petrecords/data/store.dart';

const _records = [
  {'item': 'Annual booster', 'pet': 'Momo', 'kind': 'vaccine', 'amount': 900, 'date': '2026-11-02', 'nextdue': '2027-11-02', 'done': true, 'note': 'Rabies and combo.'},
  {'item': 'Annual check', 'pet': 'Momo', 'kind': 'vet', 'amount': 700, 'date': '2026-12-01', 'nextdue': '2027-12-01', 'done': true, 'note': 'Heart and teeth clear.'},
  {'item': 'Ear drops', 'pet': 'Momo', 'kind': 'medicine', 'amount': 450, 'date': '2026-12-08', 'nextdue': '2027-01-08', 'done': true, 'note': 'Ten days, twice a day.'},
  {'item': 'Dental scaling', 'pet': 'Momo', 'kind': 'vet', 'amount': 1600, 'date': '2026-12-12', 'nextdue': '2027-12-12', 'done': true, 'note': 'Under sedation.'},
  {'item': 'Flea treatment', 'pet': 'Lulu', 'kind': 'medicine', 'amount': 320, 'date': '2026-12-05', 'nextdue': '2027-01-05', 'done': true, 'note': 'Monthly pipette.'},
  {'item': 'Spay', 'pet': 'Lulu', 'kind': 'vet', 'amount': 2400, 'date': '2026-11-20', 'nextdue': '', 'done': true, 'note': 'Recovered in four days.'},
  {'item': 'Weight check', 'pet': 'Lulu', 'kind': 'weight', 'amount': null, 'weight': 2.9, 'date': '2026-09-14', 'nextdue': '', 'done': true, 'note': 'First weighing at home.'},
  {'item': 'Weight check', 'pet': 'Lulu', 'kind': 'weight', 'amount': null, 'weight': 3.0, 'date': '2026-10-14', 'nextdue': '', 'done': true, 'note': 'Steady.'},
  {'item': 'Weight check', 'pet': 'Lulu', 'kind': 'weight', 'amount': null, 'weight': 3.0, 'date': '2026-11-14', 'nextdue': '', 'done': true, 'note': 'After the spay.'},
  {'item': 'Weight check', 'pet': 'Lulu', 'kind': 'weight', 'amount': null, 'weight': 3.1, 'date': '2026-12-05', 'nextdue': '', 'done': true, 'note': 'Starting to climb.'},
  {'item': 'Weight check', 'pet': 'Lulu', 'kind': 'weight', 'amount': null, 'weight': 3.2, 'date': '2026-12-14', 'nextdue': '', 'done': true, 'note': 'Two hundred grams up.'},
  {'item': 'Grooming', 'pet': 'Lulu', 'kind': 'grooming', 'amount': 260, 'date': '2026-12-16', 'nextdue': '2027-02-16', 'done': true, 'note': 'Coat trimmed.'},
  {'item': 'Food 3kg', 'pet': 'Momo', 'kind': 'food', 'amount': 540, 'date': '2026-12-10', 'nextdue': '2027-01-10', 'done': true, 'note': 'Same brand.'},
  {'item': 'Microchip update', 'pet': 'Momo', 'kind': 'vet', 'amount': 120, 'date': '2026-12-02', 'nextdue': '', 'done': false, 'note': 'Owner phone changed.'},
  {'item': 'Nail trim', 'pet': 'Lulu', 'kind': 'grooming', 'amount': 90, 'date': '2026-12-03', 'nextdue': '2027-01-19', 'done': false, 'note': ''},
];

const _recordsAr = [
  {'item': 'تطعيم سنوي', 'pet': 'مومو', 'kind': 'vaccine', 'amount': 900, 'date': '2026-11-02', 'nextdue': '2027-11-02', 'done': true, 'note': 'السعار والتطعيم المركب.'},
  {'item': 'فحص سنوي', 'pet': 'مومو', 'kind': 'vet', 'amount': 700, 'date': '2026-12-01', 'nextdue': '2027-12-01', 'done': true, 'note': 'القلب والأسنان سليمة.'},
  {'item': 'قطرة الأذن', 'pet': 'مومو', 'kind': 'medicine', 'amount': 450, 'date': '2026-12-08', 'nextdue': '2027-01-08', 'done': true, 'note': 'عشرة أيام، مرتين يوميا.'},
  {'item': 'تنظيف الأسنان', 'pet': 'مومو', 'kind': 'vet', 'amount': 1600, 'date': '2026-12-12', 'nextdue': '2027-12-12', 'done': true, 'note': 'تحت التهدئة.'},
  {'item': 'علاج البراغيث', 'pet': 'لولو', 'kind': 'medicine', 'amount': 320, 'date': '2026-12-05', 'nextdue': '2027-01-05', 'done': true, 'note': 'قطرة شهرية.'},
  {'item': 'تعقيم', 'pet': 'لولو', 'kind': 'vet', 'amount': 2400, 'date': '2026-11-20', 'nextdue': '', 'done': true, 'note': 'تعافت في أربعة أيام.'},
  {'item': 'قياس الوزن', 'pet': 'لولو', 'kind': 'weight', 'amount': null, 'weight': 2.9, 'date': '2026-09-14', 'nextdue': '', 'done': true, 'note': 'أول وزن في البيت.'},
  {'item': 'قياس الوزن', 'pet': 'لولو', 'kind': 'weight', 'amount': null, 'weight': 3.0, 'date': '2026-10-14', 'nextdue': '', 'done': true, 'note': 'ثابت.'},
  {'item': 'قياس الوزن', 'pet': 'لولو', 'kind': 'weight', 'amount': null, 'weight': 3.0, 'date': '2026-11-14', 'nextdue': '', 'done': true, 'note': 'بعد التعقيم.'},
  {'item': 'قياس الوزن', 'pet': 'لولو', 'kind': 'weight', 'amount': null, 'weight': 3.1, 'date': '2026-12-05', 'nextdue': '', 'done': true, 'note': 'بدأ يزيد.'},
  {'item': 'قياس الوزن', 'pet': 'لولو', 'kind': 'weight', 'amount': null, 'weight': 3.2, 'date': '2026-12-14', 'nextdue': '', 'done': true, 'note': 'مئتا غرام زيادة.'},
  {'item': 'تنظيف الشعر', 'pet': 'لولو', 'kind': 'grooming', 'amount': 260, 'date': '2026-12-16', 'nextdue': '2027-02-16', 'done': true, 'note': 'تقليم الفرو.'},
  {'item': 'طعام 3 كجم', 'pet': 'مومو', 'kind': 'food', 'amount': 540, 'date': '2026-12-10', 'nextdue': '2027-01-10', 'done': true, 'note': 'نفس النوع.'},
  {'item': 'تحديث الشريحة', 'pet': 'مومو', 'kind': 'vet', 'amount': 120, 'date': '2026-12-02', 'nextdue': '', 'done': false, 'note': 'تغيّر رقم الهاتف.'},
  {'item': 'تقليم الأظافر', 'pet': 'لولو', 'kind': 'grooming', 'amount': 90, 'date': '2026-12-03', 'nextdue': '2027-01-19', 'done': false, 'note': ''},
];

const _tasks = <String, bool>{
  'a1t1': true, 'a1t2': true, 'a1t3': true, 'a2t1': true, 'a2t2': true,
  'a3t1': true, 'a3t2': true, 'a4t1': true, 'a4t2': true, 'a5t1': true,
};

/// Where the frames go: the first ancestor holding a store/ directory.
String captureDir() {
  var d = Directory.current;
  for (var i = 0; i < 4; i++) {
    if (Directory('${d.path}/store').existsSync()) return '${d.path}/store/captures';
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
  // sits until its timeout with nothing captured for the second language. The
  // sibling harness (store_shots_test.dart) boots both languages the same way
  // for the same reason. Verified here too: `--plain-name 'capture ar setup'`
  // on its own passed in 1s; as the second test in the file it hung for the
  // full minute.
  testWidgets('capture en and ar setup', (tester) async {
    debugDisableShadows = false; // real soft shadows, not solid shapes
    addTearDown(() => debugDisableShadows = true);
    // Taller than a phone: the page has to end inside the frame, not at the fold.
    tester.view.physicalSize = const Size(1170, 2900);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final arabic in [false, true]) {
      SharedPreferences.setMockInitialValues({
        'records': jsonEncode(arabic ? _recordsAr : _records),
        'example_active': false,
        'intro_seen': true,
        'tasks': jsonEncode(_tasks),
        if (arabic) 'language': 'ar',
      });
      final controller = await AppController.load();
      final key = GlobalKey();
      await tester.pumpWidget(RepaintBoundary(key: key, child: RoidApp(controller: controller)));
      await tester.pump(const Duration(milliseconds: 600));
      final nav = controller.spec.nav;
      final index = nav.indexOf('settings');
      await tester.tap(find.byType(NavigationDestination).at(index));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 3.0);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File('${captureDir()}/tab_settings${arabic ? '_ar' : ''}.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
        image.dispose();
      });
      _writeTreeEvidence(
        tester,
        '${captureDir()}/tab_settings${arabic ? '_ar' : ''}.png',
      );
      // Flush the dispose frame before the next boot: without this pump the
      // next language starts on top of the previous tree.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }
  }, timeout: const Timeout(Duration(seconds: 180)));
}


/// The tree the frame was shot from, written beside it as `tree-<stem>.txt`, so
/// the store-capture lane's guard can prove the picture is this app on a real
/// screen rather than a blank or an error widget. Same shape as the sibling
/// harness writes: frame, root, route, error-widget, then the visible strings.
void _writeTreeEvidence(WidgetTester tester, String pngPath) {
  final root = tester.binding.rootElement;
  final texts = <String>[];
  var error = false;
  void walk(Element element) {
    final widget = element.widget;
    if (widget is ErrorWidget) error = true;
    if (widget is Text) {
      final data = widget.data ?? widget.textSpan?.toPlainText();
      if (data != null && data.trim().isNotEmpty) texts.add(data.trim());
    }
    element.visitChildren(walk);
  }

  if (root != null) walk(root);
  final frame = pngPath.split('/').last;
  final stem = frame.endsWith('.png')
      ? frame.substring(0, frame.length - 4)
      : frame;
  final dir = pngPath.substring(0, pngPath.length - frame.length);
  final lines = <String>[
    'frame: $frame',
    'root: ${root?.widget.runtimeType.toString() ?? ''}',
    'route: /',
    'error-widget: ${error ? 'present' : 'absent'}',
    for (final text in texts.toSet()) 'text: $text',
  ];
  File('${dir}tree-$stem.txt').writeAsStringSync('${lines.join('\n')}\n');
}
