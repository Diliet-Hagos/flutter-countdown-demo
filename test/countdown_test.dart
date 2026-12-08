import 'package:flutter/material.dart';
import 'package:flutter_countdown_demo/countdown_controller.dart';
import 'package:flutter_countdown_demo/resend_demo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('starts ready and expires at its deadline', (tester) async {
    var now = DateTime.utc(2026);
    final controller = CountdownController(
      duration: const Duration(seconds: 30),
      now: () => now,
    );
    expect(controller.canResend, isTrue);
    controller.start();
    expect(controller.remainingSeconds, 30);
    now = now.add(const Duration(seconds: 30));
    await tester.pump(const Duration(seconds: 1));
    expect(controller.canResend, isTrue);
    controller.dispose();
  });

  testWidgets('refresh catches up after a long pause', (tester) async {
    var now = DateTime.utc(2026);
    final controller = CountdownController(
      duration: const Duration(seconds: 30),
      now: () => now,
    );
    controller.start();
    now = now.add(const Duration(minutes: 5));
    controller.refresh();
    expect(controller.remainingSeconds, 0);
    controller.dispose();
  });

  testWidgets('rounds partial seconds up', (tester) async {
    var now = DateTime.utc(2026);
    final controller = CountdownController(
      duration: const Duration(seconds: 3),
      now: () => now,
    );
    controller.start();
    now = now.add(const Duration(milliseconds: 2500));
    controller.refresh();
    expect(controller.remainingSeconds, 1);
    controller.dispose();
  });

  testWidgets('button disables during cooldown and works again after expiry',
      (tester) async {
    var now = DateTime.utc(2026);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
          body:
              ResendDemo(cooldown: const Duration(seconds: 3), now: () => now)),
    ));
    await tester.tap(find.text('Send demo code'));
    await tester.pump();
    expect(find.text('Please wait'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull);
    now = now.add(const Duration(seconds: 4));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Send demo code'), findsOneWidget);
    await tester.tap(find.text('Send demo code'));
    await tester.pump();
    expect(find.text('Demo requests: 2. No SMS is sent.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('disposing an active widget cancels its timer', (tester) async {
    await tester
        .pumpWidget(const MaterialApp(home: Scaffold(body: ResendDemo())));
    await tester.tap(find.text('Send demo code'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(minutes: 1));
    expect(tester.takeException(), isNull);
  });

  test('rejects nonpositive durations', () {
    expect(() => CountdownController(duration: Duration.zero),
        throwsArgumentError);
  });
}
