import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the app's real Poppins font so text is measured as on a device
/// (the test default font draws every glyph as a full square).
Future<void> loadPoppins() async {
  final loader = FontLoader('Poppins');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    loader.addFont(rootBundle.load('fonts/Poppins-$weight.ttf'));
  }
  await loader.load();
}

/// Sizes the test view like the app's design size (375 x 812 at 3x).
void usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(375, 812) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// Wraps [child] in ScreenUtil and a Material scaffold, like the app.
Widget wrapWidget(Widget child) => ScreenUtilInit(
  designSize: const Size(375, 812),
  builder: (_, _) => MaterialApp(
    theme: ThemeData(fontFamily: 'Poppins'),
    home: Scaffold(body: child),
  ),
);
