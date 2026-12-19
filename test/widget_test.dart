import 'dart:io';

import 'package:bathi_live/data/recording_store.dart';
import 'package:bathi_live/screens/home_shell.dart';
import 'package:bathi_live/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget buildTestApp() {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.dark,
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: const Directionality(
      textDirection: TextDirection.rtl,
      child: HomeShell(),
    ),
  );
}

Future<void> pumpAtSize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(buildTestApp());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('تظهر الواجهة الرئيسية بدون أخطاء على مقاس هاتف', (tester) async {
    await pumpAtSize(tester, const Size(390, 844));

    expect(find.text('بثّي'), findsOneWidget);
    expect(find.text('مباشر الآن'), findsOneWidget);
    expect(find.text('ابدأ بثاً'), findsOneWidget);
    expect(find.text('جلسة عود وأغاني هادئة 🎸'), findsOneWidget);
  });

  testWidgets('تعمل الواجهة على شاشة صغيرة 360×640', (tester) async {
    await pumpAtSize(tester, const Size(360, 640));

    expect(tester.takeException(), isNull);
    expect(find.text('مباشر الآن'), findsOneWidget);
  });

  testWidgets('تصفية التصنيف تعرض البثوث المطابقة فقط', (tester) async {
    await pumpAtSize(tester, const Size(390, 844));

    await tester.tap(find.text('ألعاب'));
    await tester.pumpAndSettle();

    expect(find.text('بث مباشر: رانك PUBG موبايل 🔥'), findsOneWidget);
    expect(find.text('جلسة عود وأغاني هادئة 🎸'), findsNothing);
  });

  testWidgets('زر ابدأ بثاً يفتح النافذة ثم يطلب المفاتيح', (tester) async {
    await pumpAtSize(tester, const Size(390, 844));

    await tester.tap(find.text('ابدأ بثاً'));
    await tester.pumpAndSettle();
    expect(find.text('ابدأ بثاً مباشراً'), findsOneWidget);
    expect(find.text('رقم الغرفة'), findsOneWidget);

    await tester.tap(find.text('بدء البث الآن'));
    await tester.pumpAndSettle();
    expect(find.text('أضف مفاتيح ZEGOCLOUD أولاً'), findsOneWidget);
    expect(find.text('lib/config/app_keys.dart'), findsOneWidget);
  });

  testWidgets('شاشة الإشعارات والحساب تعملان بدون أخطاء', (tester) async {
    await pumpAtSize(tester, const Size(390, 844));

    await tester.tap(find.text('الإشعارات'));
    await tester.pumpAndSettle();
    expect(find.text('قراءة الكل'), findsOneWidget);
    expect(find.text('مرحباً بك في بثّي'), findsOneWidget);

    await tester.tap(find.text('حسابي'));
    await tester.pumpAndSettle();
    expect(find.text('رصيد الهدايا'), findsOneWidget);
    expect(find.text('مفاتيح ZEGOCLOUD'), findsOneWidget);
    expect(find.text('غير مضافة — اضغط لعرض طريقة الإضافة'), findsOneWidget);
  });

  testWidgets('مركز الإدارة: المستخدمون والرصيد والهدايا والمطابقة والإدارة', (
    tester,
  ) async {
    await pumpAtSize(tester, const Size(390, 844));

    await tester.tap(find.text('حسابي'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('مركز الإدارة'), 200);
    await tester.tap(find.text('مركز الإدارة'));
    await tester.pumpAndSettle();

    expect(find.text('نور الشام'), findsWidgets);

    await tester.tap(find.widgetWithText(Tab, 'الرصيد'));
    await tester.pumpAndSettle();
    expect(find.text('إجمالي أرصدة المستخدمين'), findsOneWidget);
    await tester.tap(find.byTooltip('إضافة رصيد').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find
          .descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(TextField),
          )
          .first,
      '100',
    );
    await tester.tap(find.text('تأكيد الإضافة'));
    await tester.pumpAndSettle();
    expect(find.textContaining('أُضيف 100 عملة'), findsOneWidget);

    await tester.tap(find.widgetWithText(Tab, 'الهدايا'));
    await tester.pumpAndSettle();
    expect(find.text('كتالوج الهدايا'), findsOneWidget);
    await tester.tap(find.text('إرسال هدية'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('نور الشام').last);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('وردة').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('أُرسلت هدية'), findsOneWidget);

    await tester.tap(find.widgetWithText(Tab, 'المطابقة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ابحث عن منافس'));
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    expect(find.textContaining('تمت مطابقة'), findsOneWidget);
    expect(find.text('ابدأ البث'), findsOneWidget);

    await tester.tap(find.widgetWithText(Tab, 'الإدارة'));
    await tester.pumpAndSettle();
    expect(find.text('إعدادات المنصة'), findsOneWidget);
    expect(find.byType(Switch), findsNWidgets(4));

    await tester.tap(find.widgetWithText(Tab, 'التسجيلات'));
    await tester.pumpAndSettle();
    expect(find.text('أرشيف التسجيلات'), findsOneWidget);
    expect(find.text('الحجم الكلي'), findsOneWidget);
  });

  test('أرشيف التسجيلات يحفظ الملفات في مجلد خاص ويستعيدها ويحذفها', () async {
    final base = await Directory.systemTemp.createTemp('bathi_rec_test_');
    addTearDown(() async {
      RecordingStore.recordings.value = [];
      RecordingStore.directoryOverride = null;
      if (await base.exists()) await base.delete(recursive: true);
    });
    RecordingStore.directoryOverride = base;
    final folder = Directory('${base.path}/${RecordingStore.folderName}');
    await folder.create(recursive: true);
    final file = File('${folder.path}/live_room42_20261219_120000.mp4');
    await file.writeAsBytes(List<int>.filled(2048, 7));

    await RecordingStore.init(force: true);
    expect(RecordingStore.recordings.value.length, 1);
    final saved = RecordingStore.recordings.value.first;
    expect(saved.liveId, 'room42');
    expect(saved.sizeBytes, 2048);
    expect(saved.status.name, 'completed');
    expect(await File('${folder.path}/index.json').exists(), isTrue);

    await RecordingStore.deleteRecording(saved.id);
    expect(RecordingStore.recordings.value, isEmpty);
    expect(await file.exists(), isFalse);
  });

  testWidgets('الاستكشاف يدعم البحث والتصفية', (tester) async {
    await pumpAtSize(tester, const Size(390, 844));

    await tester.tap(find.text('استكشاف'));
    await tester.pumpAndSettle();
    expect(find.text('مبدعون مميزون'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'PUBG');
    await tester.pumpAndSettle();
    expect(find.text('بث مباشر: رانك PUBG موبايل 🔥'), findsWidgets);
    expect(find.text('دردشة المساء مع المتابعين ☕'), findsNothing);

    await tester.enterText(find.byType(TextField), 'لا يوجد');
    await tester.pumpAndSettle();
    expect(find.text('لا توجد نتائج مطابقة'), findsOneWidget);
  });
}
