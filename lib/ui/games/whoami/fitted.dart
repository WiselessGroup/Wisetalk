import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A [Text] whose lines come out about equally long, and small enough that no
/// word of it is broken in two.
class FittedText extends SingleChildRenderObjectWidget {
  FittedText(
    String text, {
    super.key,
    TextStyle? style,
    int? maxLines,
    TextAlign textAlign = TextAlign.center,
  }) : super(
         child: Text(
           text,
           style: style,
           maxLines: maxLines,
           overflow: maxLines == null ? null : TextOverflow.ellipsis,
           textAlign: textAlign,
           textWidthBasis: TextWidthBasis.longestLine,
         ),
       );

  const FittedText.of(Widget text, {super.key}) : super(child: text);

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFitted();
}

class _RenderFitted extends RenderProxyBox {
  /// Less than this and a long word is broken after all.
  static const _least = 0.6;
  double _scale = 1;

  @override
  void performLayout() {
    final text = child! as RenderParagraph;
    final room = constraints.maxWidth;
    final word = text.getMinIntrinsicWidth(double.infinity);
    _scale = word > room ? max(room / word, _least) : 1;
    void lay(double width) =>
        text.layout(BoxConstraints(maxWidth: width), parentUsesSize: true);

    lay(room / _scale);
    final height = text.size.height;
    // What is cut anyway takes the whole of its room.
    if (!text.didExceedMaxLines && word < text.size.width) {
      var (low, high) = (word, text.size.width.ceilToDouble());
      while (high - low > 2) {
        final middle = (low + high) / 2;
        lay(middle);
        if (text.size.height > height || text.didExceedMaxLines) {
          low = middle;
        } else {
          high = middle;
        }
      }
      lay(high);
    }
    size = constraints.constrain(text.size * _scale);
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) =>
      transform.scaleByDouble(_scale, _scale, 1, 1);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintTransform(
        transform: Matrix4.diagonal3Values(_scale, _scale, 1),
        position: position,
        hitTest: (result, position) =>
            child!.hitTest(result, position: position),
      );

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_scale == 1) return context.paintChild(child!, offset);
    layer = context.pushTransform(
      needsCompositing,
      offset,
      Matrix4.diagonal3Values(_scale, _scale, 1),
      super.paint,
      oldLayer: layer as TransformLayer?,
    );
  }
}
