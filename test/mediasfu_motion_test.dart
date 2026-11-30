import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mediasfu_sdk/components_modern/core/theme/mediasfu_motion.dart';
import 'package:mediasfu_sdk/components_modern/core/widgets/modern_pressable.dart';

/// The shared motion layer: entrances, the toast timer, dialog keys, and
/// keyboard focus on pressables. Each stands still under reduced motion.
Widget _host(Widget child, {bool reduce = false}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(800, 600),
          disableAnimations: reduce,
        ),
        child: Scaffold(body: Center(child: child)),
      ),
    );

void main() {
  test('tokens match the React motion tokens', () {
    expect(MsMotion.press.inMilliseconds, 120);
    expect(MsMotion.quick.inMilliseconds, 160);
    expect(MsMotion.base.inMilliseconds, 240);
    expect(MsMotion.emphasis.inMilliseconds, 380);
    expect(MsMotion.morph.inMilliseconds, 480);
    expect(MsMotion.exit.inMilliseconds, 180);
    expect(MsMotion.elevation(9, true), hasLength(2));
  });

  test('the focus ring is teal, not purple', () {
    final hsv = HSVColor.fromColor(MsMotion.ring);
    expect(hsv.hue, inInclusiveRange(160, 190));
  });

  testWidgets('MsSurfaceIn rises in, then holds still', (tester) async {
    await tester.pumpWidget(_host(const MsSurfaceIn(child: Text('Hi'))));
    expect(find.byType(Opacity), findsWidgets);
    await tester.pump(const Duration(milliseconds: 200));
    final midOpacity = tester.widget<Opacity>(
      find.ancestor(of: find.text('Hi'), matching: find.byType(Opacity)).first,
    );
    expect(midOpacity.opacity, inExclusiveRange(0.0, 1.0));
    await tester.pumpAndSettle();
    expect(
      find.ancestor(of: find.text('Hi'), matching: find.byType(Opacity)),
      findsNothing,
    );
  });

  testWidgets('MsSurfaceIn shows at once under reduced motion', (tester) async {
    await tester.pumpWidget(
      _host(const MsSurfaceIn(child: Text('Hi')), reduce: true),
    );
    expect(
      find.ancestor(of: find.text('Hi'), matching: find.byType(Opacity)),
      findsNothing,
    );
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('MsTimerBar runs down, and is hidden under reduced motion',
      (tester) async {
    const bar = SizedBox(
      width: 200,
      child: MsTimerBar(duration: Duration(seconds: 2)),
    );
    await tester.pumpWidget(_host(bar));
    await tester.pump(const Duration(seconds: 1));
    final half = tester.widget<FractionallySizedBox>(
      find.byType(FractionallySizedBox),
    );
    expect(half.widthFactor, closeTo(0.5, 0.05));
    await tester.pumpAndSettle();

    await tester.pumpWidget(_host(bar, reduce: true));
    expect(find.byType(FractionallySizedBox), findsNothing);
  });

  testWidgets('MsDialogScope takes focus and closes on Escape', (tester) async {
    var dismissed = 0;
    await tester.pumpWidget(
      _host(
        MsDialogScope(
          label: 'Settings',
          onDismiss: () => dismissed++,
          child: TextButton(onPressed: () {}, child: const Text('Save')),
        ),
      ),
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(dismissed, 1);
    expect(find.bySemanticsLabel('Settings'), findsOneWidget);
  });

  testWidgets('MsModalSurface scales in, lights its edge, and closes on '
      'Escape; no scale under reduced motion', (tester) async {
    var closed = 0;
    Widget modal() => MsModalSurface(
          scale: const AlwaysStoppedAnimation(1),
          onDismiss: () => closed++,
          child: const SizedBox(width: 300, height: 200),
        );
    await tester.pumpWidget(_host(modal()));
    await tester.pump();
    expect(find.byType(ScaleTransition), findsWidgets);
    expect(find.byType(MsEdgeLight), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(closed, 1);

    await tester.pumpWidget(_host(modal(), reduce: true));
    expect(
      find.ancestor(
        of: find.byType(MsEdgeLight),
        matching: find.byType(ScaleTransition),
      ),
      findsNothing,
    );
  });

  testWidgets('a pressable that wraps others shows no ring when a child has '
      'focus', (tester) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    await tester.pumpWidget(
      _host(
        ModernPressable(
          key: const ValueKey('outer'),
          onTap: () {},
          haptic: false,
          child: SizedBox(
            width: 300,
            height: 200,
            child: Center(
              child: ModernPressable(
                key: const ValueKey('inner'),
                onTap: () {},
                haptic: false,
                child: const SizedBox(width: 80, height: 30),
              ),
            ),
          ),
        ),
      ),
    );
    MsFocusRing ringOf(String key) => tester.widget<MsFocusRing>(
          find
              .descendant(
                of: find.byKey(ValueKey(key)),
                matching: find.byType(MsFocusRing),
              )
              .first,
        );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(ringOf('outer').visible, isFalse);
    expect(ringOf('inner').visible, isTrue);
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
  });

  testWidgets('ModernPressable shows a ring on keyboard focus and activates '
      'with Enter', (tester) async {
    var taps = 0;
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    await tester.pumpWidget(
      _host(
        ModernPressable(
          onTap: () => taps++,
          haptic: false,
          semanticLabel: 'Join',
          child: const SizedBox(width: 120, height: 40, child: Text('Join')),
        ),
      ),
    );
    MsFocusRing ring() => tester.widget<MsFocusRing>(find.byType(MsFocusRing));
    expect(ring().visible, isFalse);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(ring().visible, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(taps, 1);
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
  });
}
