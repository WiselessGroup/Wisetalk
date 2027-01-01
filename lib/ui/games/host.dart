// Howly at the head of the table: she looks at whoever has the turn and says
// what comes next. The web client's lib/games/howly/Host.svelte.

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../data/game_table.dart';
import '../../data/games.dart';
import '../../data/howly/howly.dart';
import '../../data/language.dart';
import '../../data/speakers.dart';
import '../../l10n/app_localizations.dart';
import '../menus.dart';
import 'art.dart';
import 'look.dart';
import 'pins.dart';

/// How wide she is, how much of her is over the edge of the table, and the
/// letters of what she says.
enum HostSize {
  large(68, 28, 16),
  small(48, 8, 13),
  low(40, 6, 13);

  const HostSize(this.width, this.peek, this.letters);

  final double width;
  final double peek;
  final double letters;

  double get height => width * _tall / _wide;
}

// The box her drawing is in, and where her beak is in it.
const _wide = 900.0;
const _tall = 940.0;
const _beak = Offset(450, 545);

/// Whether she speaks aloud, how loud and in what tongue.
Future<void> _showMenu(BuildContext context, Offset at, Howly howly) {
  final texts = AppLocalizations.of(context);
  final preferences = howly.preferences;
  void change(VoidCallback then, {bool sliding = false}) {
    then();
    preferences.changed(sliding: sliding);
  }

  return showActions(context, at, [
    MenuHeader(title: texts.gamesHowlyName),
    PopupMenuItem(
      value: howly.repeat,
      enabled: howly.repeats,
      child: Text(texts.gamesHowlyRepeat),
    ),
    const PopupMenuDivider(),
    TickedItem(
      value: () => change(() => preferences.howly = !preferences.howly),
      ticked: preferences.howly,
      child: Text(texts.gamesHowlyVoice),
    ),
    if (preferences.howly) ...[
      VolumeEntry(
        value: preferences.howlyVolume,
        onChanged: (volume) =>
            change(() => preferences.howlyVolume = volume, sliding: true),
      ),
      const PopupMenuDivider(),
      for (final tongue in tongues)
        TickedItem(
          value: () => change(() => preferences.howlyLanguage = tongue),
          ticked: howly.tongue == tongue,
          child: Text(languages[tongue]!, locale: localeOf(tongue)),
        ),
    ],
  ]);
}

class Host extends StatefulWidget {
  const Host({
    super.key,
    required this.table,
    required this.game,
    required this.size,
    required this.child,
  });

  final GameTable table;
  final GameView game;
  final HostSize size;

  /// The name of the game, which gives way to her words.
  final Widget child;

  @override
  State<Host> createState() => _HostState();
}

class _HostState extends State<Host> with TickerProviderStateMixin {
  final _owl = GlobalKey();
  final _open = ValueNotifier(0.0);
  late final Ticker _speech = createTicker((_) {
    _open.value += (_howly.loudness - _open.value) * 0.45;
  });
  late final _ruffle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  final _random = Random();
  Timer? _blink;
  bool _blinks = false;
  Offset _look = Offset.zero;

  Howly get _howly => widget.table.howly;
  Speakers get _speakers => widget.table.voice.speakers;
  bool get _over => !widget.game.running && widget.game.stage is! Lobby;

  @override
  void initState() {
    super.initState();
    _howly.addListener(_heard);
    _speakers.addListener(_watch);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _blink?.cancel();
    _blinks = false;
    if (!holdsStill(context)) _blinkLater();
    _speak();
  }

  @override
  void didUpdateWidget(Host old) {
    super.didUpdateWidget(old);
    if (old.table != widget.table) {
      old.table.howly.removeListener(_heard);
      old.table.voice.speakers.removeListener(_watch);
      _howly.addListener(_heard);
      _speakers.addListener(_watch);
    }
    if (_over && old.game.running && !holdsStill(context)) {
      _ruffle.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _howly.removeListener(_heard);
    _speakers.removeListener(_watch);
    _blink?.cancel();
    _speech.dispose();
    _ruffle.dispose();
    _open.dispose();
    super.dispose();
  }

  void _heard() {
    setState(() {});
    _speak();
  }

  void _speak() {
    final moves = _howly.speaking && !holdsStill(context);
    if (moves && !_speech.isActive) _speech.start();
    if (!moves) {
      _speech.stop();
      _open.value = _howly.speaking ? 0.6 : 0;
    }
  }

  void _blinkLater() => _blink = Timer(
    Duration(milliseconds: _blinks ? 130 : 2500 + _random.nextInt(5000)),
    () {
      setState(() => _blinks = !_blinks);
      _blinkLater();
    },
  );

  /// At whoever has the turn, or speaks while nobody has it.
  void _watch() {
    if (!mounted) return;
    final turn = turnOf(widget.game.stage);
    final session = turn == null
        ? _speakers.now.firstOrNull
        : widget.table.player(turn)?.session;
    final to = session == null ? null : SeatPin.placeOf(session);
    final box = _owl.currentContext?.findRenderObject() as RenderBox?;
    var look = Offset.zero;
    if (to != null && box != null) {
      final way = to - box.localToGlobal(box.size.center(Offset.zero));
      look = Offset((way.dx / 240).clamp(-1, 1), (-way.dy / 240).clamp(-1, 1));
    }
    if ((look - _look).distance > 0.02) setState(() => _look = look);
  }

  void _menu(Offset at) => unawaited(_showMenu(context, at, _howly));

  void _menuBelow() {
    final box = _owl.currentContext!.findRenderObject()! as RenderBox;
    _menu(box.localToGlobal(box.size.bottomLeft(const Offset(0, 4))));
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final size = widget.size;
    final caption = _howly.caption;
    final stage = widget.game.stage;
    final night = switch (stage) {
      MafiaView(phase: MafiaNight()) => true,
      MafiaView(phase: MafiaFinished(winner: Winner.hidden)) => true,
      _ => false,
    };
    WidgetsBinding.instance.addPostFrameCallback((_) => _watch());
    return Row(
      spacing: size == HostSize.large ? 12 : 10,
      children: [
        Tooltip(
          message: texts.gamesHowlyName,
          excludeFromSemantics: true,
          child: Semantics(
            button: true,
            label: texts.gamesHowlyOpen,
            child: MenuArea(
              onMenu: _menu,
              child: InkWell(
                onTap: _menuBelow,
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  key: _owl,
                  width: size.width,
                  height: size.height - size.peek,
                  child: OverflowBox(
                    alignment: Alignment.bottomCenter,
                    maxHeight: size.height,
                    // The beak moves with every frame, and nothing around it.
                    child: RepaintBoundary(
                      child: TweenAnimationBuilder(
                        tween: Tween(end: _look),
                        duration: motion(
                          context,
                          const Duration(milliseconds: 260),
                        ),
                        curve: Curves.easeOut,
                        builder: (context, look, _) => CustomPaint(
                          size: Size(size.width, size.height),
                          painter: _Owl(
                            eyes: _blinks
                                ? Eyes.closed
                                : night
                                ? Eyes.half
                                : Eyes.open,
                            look: look,
                            hat: widget.game.setup.kind == GameKind.spy,
                            beak: _open,
                            ruffle: _ruffle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Stack(
            alignment: Alignment.centerLeft,
            clipBehavior: Clip.none,
            children: [
              AnimatedOpacity(
                opacity: caption.isEmpty ? 1 : 0,
                duration: motion(context, const Duration(milliseconds: 160)),
                alwaysIncludeSemantics: true,
                child: widget.child,
              ),
              if (caption.isNotEmpty)
                // Three lines on a phone lean over the edges, and nothing
                // moves.
                Positioned.fill(
                  child: OverflowBox(
                    alignment: Alignment.centerLeft,
                    minHeight: 0,
                    minWidth: 0,
                    maxHeight: double.infinity,
                    child: Enter.settle(
                      key: ValueKey(caption),
                      child: _Words(caption, letters: size.letters),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// On a strip of paper. The banner of the phase tells a screen reader the
/// same, with names.
class _Words extends StatelessWidget {
  const _Words(this.text, {required this.letters});

  final String text;
  final double letters;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: CustomPaint(
        painter: _Strip(GameLook.of(context)),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 576),
          padding: EdgeInsets.symmetric(
            horizontal: letters * 0.8,
            vertical: letters * 0.4,
          ),
          child: Text(
            text,
            textWidthBasis: TextWidthBasis.longestLine,
            style: GameLook.print.copyWith(
              fontSize: letters,
              fontWeight: FontWeight.w400,
              height: 1.3,
            ),
          ),
        ),
      ),
    ),
  );
}

class _Strip extends CustomPainter {
  const _Strip(this.look);

  final GameLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.height / 2;
    final strip = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)),
      )
      ..addPolygon([
        Offset(1, middle - 6),
        Offset(-7, middle),
        Offset(1, middle + 6),
      ], true);
    canvas
      ..drawPath(
        strip.shift(const Offset(0, 2)),
        Paint()
          ..color = look.shadow
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      )
      ..drawPath(strip, Paint()..color = look.paper);
  }

  @override
  bool shouldRepaint(_Strip old) => old.look != look;
}

class _Owl extends CustomPainter {
  _Owl({
    required this.eyes,
    required this.look,
    required this.hat,
    required this.beak,
    required this.ruffle,
  }) : super(repaint: Listenable.merge([beak, ruffle]));

  final Eyes eyes;
  final Offset look;
  final bool hat;
  final ValueNotifier<double> beak;
  final Animation<double> ruffle;

  /// Shakes her feathers: when, how wide, how tall, and turned by how much.
  static const _shakes = [
    (0.0, 1.0, 1.0, 0.0),
    (0.4, 1.0, 1.0, 0.0),
    (0.49, 1.12, 0.94, 0.0),
    (0.58, 1.14, 0.97, -4.0),
    (0.67, 1.14, 0.97, 4.0),
    (0.76, 1.1, 0.98, -3.0),
    (0.88, 0.97, 1.04, 0.0),
    (1.0, 1.0, 1.0, 0.0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = ruffle.value;
    final next = max(1, _shakes.indexWhere((shake) => shake.$1 >= t));
    final (from, wide0, tall0, turn0) = _shakes[next - 1];
    final (to, wide1, tall1, turn1) = _shakes[next];
    final part = (t - from) / (to - from);
    double between(double a, double b) => a + (b - a) * part;
    canvas
      ..scale(size.width / _wide)
      ..translate(_wide / 2, _tall * 0.8)
      ..rotate((look.dx * 4 + between(turn0, turn1)) * pi / 180)
      ..scale(between(wide0, wide1), between(tall0, tall1))
      ..translate(_beak.dx - _wide / 2, _beak.dy - _tall * 0.8);
    paintHeadphones(canvas, 0, 0, 1);
    paintOwl(
      canvas,
      0,
      0,
      1,
      eyes: eyes,
      look: look.dx,
      up: look.dy,
      beak: beak.value < 0.02 ? 0 : beak.value,
    );
    if (hat) canvas.placed(0, -320, scale: 6, () => paintHat(canvas));
  }

  @override
  bool shouldRepaint(_Owl old) =>
      old.eyes != eyes || old.look != look || old.hat != hat;
}
