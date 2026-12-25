import 'package:flutter/widgets.dart';

/// An indexed stack which cross-fades its children when [index] changes.
///
/// All children remain mounted and participate in layout, so switching pages
/// preserves their state and the stack's size. The selected child fades in
/// while the previous child fades out. Only the selected child receives input,
/// keyboard focus and accessibility semantics, even during a transition.
///
/// Unlike [AnimatedCrossFade], this accepts any number of children and does
/// not resize to the selected child. Supply non-positioned page widgets; use
/// a nested [Stack] for positioned content within a page.
class CrossFadeIndexedStack extends StatelessWidget {
  /// Creates an indexed stack with simultaneous fade-in and fade-out.
  const CrossFadeIndexedStack({
    super.key,
    this.children = const <Widget>[],
    this.sizing = StackFit.loose,
    this.alignment = AlignmentDirectional.topStart,
    this.index = 0,
    this.textDirection,
    this.duration = const Duration(milliseconds: 250),
    this.curve = Curves.easeInOut,
  });

  /// The children to keep mounted and lay out.
  final List<Widget> children;

  /// How non-positioned children are sized.
  final StackFit sizing;

  /// How non-positioned children are aligned.
  final AlignmentGeometry alignment;

  /// The text direction used to resolve [alignment].
  final TextDirection? textDirection;

  /// The selected child, or null to fade every child out.
  final int? index;

  /// The time for both the incoming and outgoing fades.
  final Duration duration;

  /// The curve used by both fades.
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    assert(
      index == null ||
          children.isEmpty ||
          (index! >= 0 && index! < children.length),
      'index must be null or a valid child index',
    );

    return Stack(
      alignment: alignment,
      textDirection: textDirection,
      fit: sizing,
      children: List<Widget>.generate(children.length, (int childIndex) {
        final child = children[childIndex];
        final selected = childIndex == index;
        return AnimatedOpacity(
          key: child.key == null
              ? ValueKey<int>(childIndex)
              : _CrossFadeChildKey(child.key!),
          opacity: selected ? 1.0 : 0.0,
          duration: duration,
          curve: curve,
          alwaysIncludeSemantics: selected,
          child: IgnorePointer(
            ignoring: !selected,
            child: ExcludeFocus(
              excluding: !selected,
              child: ExcludeSemantics(
                excluding: !selected,
                child: child,
              ),
            ),
          ),
        );
      }),
    );
  }
}

/// Keeps keyed pages associated with their implicit opacity animations when
/// reordered. The original key stays on the page (including a GlobalKey).
class _CrossFadeChildKey extends ValueKey<Key> {
  const _CrossFadeChildKey(super.value);
}
