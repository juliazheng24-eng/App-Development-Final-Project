import 'package:cookly/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<Size> pageSizeAt(WidgetTester tester, Size screen) async {
    tester.view.physicalSize = screen;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => ResponsiveFrame(child: child!),
        home: const Scaffold(body: SizedBox.expand(key: Key('page'))),
      ),
    );
    return tester.getSize(find.byKey(const Key('page')));
  }

  testWidgets('phones use the full screen width', (tester) async {
    final size = await pageSizeAt(tester, const Size(390, 844));
    expect(size.width, 390);
  });

  testWidgets('tablets use the full screen width', (tester) async {
    final size = await pageSizeAt(tester, const Size(820, 1180));
    expect(size.width, 820);
  });

  testWidgets('desktops get a centered column', (tester) async {
    final size = await pageSizeAt(tester, const Size(1440, 900));
    expect(size.width, ResponsiveFrame.maxWidth);
    final left = tester.getTopLeft(find.byKey(const Key('page'))).dx;
    expect(left, (1440 - ResponsiveFrame.maxWidth) / 2);
  });
}
