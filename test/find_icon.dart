import 'package:flutter_test/flutter_test.dart';
import 'package:wiseless_icons/wiseless_icons.dart';

Finder findIcon(WiselessIconData icon) =>
    find.byWidgetPredicate((w) => w is WiselessIcon && w.icon == icon);
