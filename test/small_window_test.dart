import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/data/app_window.dart';
import 'package:wisetalk/data/picture_in_picture.dart';
import 'package:wisetalk/data/voice.dart';
import 'package:wisetalk/ui/call_stage.dart';

class _Pip extends Fake with ChangeNotifier implements PictureInPicture {
  @override
  bool active = false;

  @override
  VideoTile? get tile => null;

  void set({required bool on}) {
    active = on;
    notifyListeners();
  }
}

void main() {
  testWidgets('the app behind the small window keeps its size and state', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1100, 720);
    final pip = _Pip();
    addTearDown(pip.dispose);
    late bool ticking;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            PictureInPictureFrame(pip: pip, child: child!),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              ticking = TickerMode.valuesOf(context).enabled;
              return const TextField();
            },
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'half a message');
    expect(ticking, isTrue);

    pip.set(on: true);
    await tester.pump();
    tester.view.physicalSize = const Size(480, 270);
    await tester.pump();
    expect(find.byType(TextField), findsNothing);
    expect(ticking, isFalse);
    final hidden = find.byType(Scaffold, skipOffstage: false);
    expect(tester.getSize(hidden), const Size(1100, 720));

    tester.view.physicalSize = const Size(1100, 720);
    await tester.pump();
    pip.set(on: false);
    await tester.pump();
    expect(find.text('half a message'), findsOneWidget);
    expect(ticking, isTrue);
  }, skip: !isDesktop);
}
