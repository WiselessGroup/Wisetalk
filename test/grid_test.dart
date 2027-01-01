import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/ui/grid.dart';

// The same cases as the web client's layout.spec.ts.
void main() {
  test('puts three tiles in one row on a wide, low stage', () {
    // 2000×600: one row gives 661 px tiles, a 2×2 grid only 526.
    expect(bestGrid(3, 2000, 600), (columns: 3, tileWidth: 661.0));
  });

  test('prefers a 2×2 grid for three tiles when that is larger', () {
    // 1700×1000: two columns give 846 px tiles, one row only 561.
    expect(bestGrid(3, 1700, 1000), (columns: 2, tileWidth: 846.0));
  });

  test('stacks tiles on a tall phone screen', () {
    expect(bestGrid(2, 375, 700).columns, 1);
  });

  test('fills the stage with a single tile', () {
    // Height-limited: 900 px tall at 16:9 is 1600 px wide.
    expect(bestGrid(1, 2000, 900), (columns: 1, tileWidth: 1600.0));
  });

  test('handles nothing to show', () {
    expect(bestGrid(0, 800, 600).tileWidth, 0);
  });

  test('a stage holds so many tiles of a width', () {
    // 1368×768: four columns of 280 px, four rows of 157.
    expect(tilesThatFit(1368, 768, least: 280), 16);
    expect(tilesThatFit(358, 500, least: 160), 10);
    expect(tilesThatFit(50, -20, least: 160), 1);
  });

  group('the order of a stage with pages', () {
    final people = [for (var i = 0; i < 9; i++) 'p$i'];

    test('stays as it is, newcomers at the end', () {
      final order = StageOrder();
      expect(order.arrange(people, {}, 3), people);
      // As when somebody turned the camera on, and somebody left.
      final changed = ['p8', ...people.take(7), 'new'];
      expect(order.arrange(changed, {}, 3), [...people.take(7), 'p8', 'new']);
    });

    test('whoever speaks trades places with the quietest in sight', () {
      final order = StageOrder()..arrange(people, {}, 3);
      expect(order.hear({'p1'}, 3), isFalse);
      expect(order.hear({'p2'}, 3), isFalse);
      expect(order.hear({'p5'}, 3), isTrue);
      expect(order.arrange(people, {'p5'}, 3).take(6), [
        'p5', 'p1', 'p2', 'p3', 'p4', 'p0', //
      ]);
      // Silent again: nobody moves back.
      expect(order.arrange(people, {}, 3).first, 'p5');
      expect(order.arrange(people, {'p7'}, 3).take(3), ['p5', 'p7', 'p2']);
    });

    test('more of the wanted than there is room for', () {
      final order = StageOrder();
      final places = order.arrange(people, {'p1', 'p4', 'p5', 'p6'}, 3);
      expect(places.take(3).toSet(), {'p1', 'p4', 'p5'});
      expect(places.toSet(), people.toSet());
      expect(order.arrange(people, {'p1', 'p4', 'p5', 'p6'}, 3), places);
    });
  });
}
