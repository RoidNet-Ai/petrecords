// Store-art capture: one care chapter, opened from the app's own library.
// Not a regression golden.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:petrecords/app.dart';
import 'package:petrecords/core/theme.dart';
import 'package:petrecords/data/store.dart';
import 'package:petrecords/ui/library_page.dart';

const _recordsAr = [
  {'item': 'تطعيم سنوي', 'pet': 'مومو', 'kind': 'vaccine', 'amount': 900, 'date': '2026-11-02', 'nextdue': '2027-11-02', 'done': true, 'note': 'السعار والتطعيم المركب.'},
];

const _recordsEn = [
  {'item': 'Annual booster', 'pet': 'Momo', 'kind': 'vaccine', 'amount': 900, 'date': '2026-11-02', 'nextdue': '2027-11-02', 'done': true, 'note': 'Rabies and combo.'},
];

const _tasks = <String, bool>{
  'a1t1': true, 'a1t2': true, 'a1t3': true, 'a2t1': true, 'a2t2': true,
};


/// Where the frames go, found from wherever the test runner starts: the first
/// ancestor that holds a store/ directory. Keeps the captures out of test/.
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
  setUpAll(() async {
    Directory(captureDir()).createSync(recursive: true);
    await _loadFonts();
  });

  for (final arabic in [false, true]) {
    testWidgets('capture ${arabic ? 'ar' : 'en'} chapter', (tester) async {
      debugDisableShadows = false; // real soft shadows, not solid shapes
      addTearDown(() => debugDisableShadows = true);
      final name = arabic ? 'chapter_ar' : 'chapter';
      final path = '${captureDir()}/$name.png';
      // Always write: a helper that returns early when the PNG exists makes a
  // capture run a no-op, and a no-op is indistinguishable from success in the
  // log. The set cannot go stale if it cannot be refreshed.
      SharedPreferences.setMockInitialValues({
        'records': jsonEncode(arabic ? _recordsAr : _recordsEn),
        'example_active': false,
        'intro_seen': true,
        'tasks': jsonEncode(_tasks),
        if (arabic) 'language': 'ar',
      });
      final controller = await AppController.load();
      tester.view.physicalSize = const Size(1170, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: AppScope(
            controller: controller,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.build(controller.spec, Brightness.light, arabic: arabic),
              locale: arabic ? const Locale('ar') : const Locale('en'),
              supportedLocales: const [Locale('en'), Locale('ar')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              home: ChapterPage(chapter: controller.content.chapters.first),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 3.0);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
        image.dispose();
      });
      await tester.pumpWidget(const SizedBox.shrink());
    }, timeout: const Timeout(Duration(seconds: 60)));
  }
}
