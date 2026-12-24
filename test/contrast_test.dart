import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/l10n/app_localizations.dart';
import 'package:wisetalk/theme.dart';
import 'package:wisetalk/ui/common.dart';

double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance() + 0.05, b.computeLuminance() + 0.05);
  return x > y ? x / y : y / x;
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('words on filled buttons can be read, ${brightness.name}', (
      tester,
    ) async {
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          theme: themeFor(brightness),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (inner) {
              context = inner;
              return Scaffold(
                body: Column(
                  children: [
                    FilledButton(onPressed: () {}, child: const Text('Join')),
                    OutlinedButton(onPressed: () {}, child: const Text('Skip')),
                  ],
                ),
              );
            },
          ),
        ),
      );
      double of(String label) {
        final text = find.text(label);
        final material = tester.widget<Material>(
          find.ancestor(of: text, matching: find.byType(Material)).first,
        );
        final words = DefaultTextStyle.of(tester.element(text)).style.color!;
        final under = Theme.of(context).scaffoldBackgroundColor;
        return _contrast(words, Color.alphaBlend(material.color!, under));
      }

      expect(of('Join'), greaterThanOrEqualTo(4.5));
      expect(of('Skip'), greaterThanOrEqualTo(4.5));

      confirm(context, title: 'Kick', message: 'Sure?', action: 'Kick them');
      await tester.pumpAndSettle();
      expect(of('Kick them'), greaterThanOrEqualTo(4.5));
    });
  }
}
