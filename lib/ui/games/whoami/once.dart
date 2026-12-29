import 'package:flutter/material.dart';

import '../look.dart';

/// Runs from 0 to 1 once, [delay] milliseconds after it is first there. Who
/// asked for less motion gets the end of it.
class Once extends StatefulWidget {
  const Once({
    super.key,
    this.delay = 0,
    required this.length,
    required this.builder,
    this.child,
  });

  final int delay;
  final int length;
  final ValueWidgetBuilder<double> builder;
  final Widget? child;

  @override
  State<Once> createState() => _OnceState();
}

class _OnceState extends State<Once> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.delay + widget.length),
  );
  late final _part = CurvedAnimation(
    parent: _controller,
    curve: Interval(widget.delay / (widget.delay + widget.length), 1),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (holdsStill(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _part.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _part,
    builder: widget.builder,
    child: widget.child,
  );
}
