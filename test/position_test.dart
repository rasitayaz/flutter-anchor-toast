import 'package:anchor_toast/anchor_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const anchorKey = Key('anchor');
  const toastKey = Key('toast');

  for (final (name, top, keyboard, bar, above) in [
    ('below when there is room', 300.0, 0.0, 0.0, false),
    ('below under the center of the screen', 600.0, 0.0, 0.0, false),
    ('below when the keyboard leaves room', 300.0, 300.0, 0.0, false),
    ('above right over the keyboard', 400.0, 300.0, 0.0, true),
    ('above when the keyboard covers the anchor', 600.0, 300.0, 0.0, true),
    ('above at the bottom of the screen', 720.0, 0.0, 0.0, true),
    ('above right over a navigation bar', 600.0, 0.0, 80.0, true),
    ('below when the keyboard covers the bar', 300.0, 300.0, 80.0, false),
  ]) {
    testWidgets('opens $name', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(400, 800);
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      addTearDown(tester.view.reset);

      final controller = AnchorToastController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Stack(
            children: [
              Positioned(
                top: top,
                left: 0,
                right: 0,
                child: AnchorToast(
                  controller: controller,
                  child: const SizedBox(key: anchorKey, height: 50),
                ),
              ),
            ],
          ),
        ),
      );

      controller.showToast(
        toast: const SizedBox(key: toastKey, width: 200, height: 44),
        duration: const Duration(seconds: 1),
        bottomInsetOf: (context) => bar,
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      final anchor = tester.getRect(find.byKey(anchorKey));
      final toast = tester.getRect(find.byKey(toastKey));
      if (above) {
        expect(toast.bottom, lessThanOrEqualTo(anchor.top));
      } else {
        expect(toast.top, greaterThanOrEqualTo(anchor.bottom));
      }
      expect(toast.bottom, lessThanOrEqualTo(800 - keyboard));

      controller.dismiss(animate: false);
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
