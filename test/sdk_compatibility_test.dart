import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:transitioned_indexed_stack/transitioned_indexed_stack.dart';

typedef _StackBuilder = Widget Function(int? index, List<Widget> children);

Widget _host(Widget child) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: MediaQuery(
      data: const MediaQueryData(size: Size(320, 480)),
      child: Center(child: child),
    ),
  );
}

void main() {
  // Exercise the real public export as a Flutter application would. No
  // MaterialApp, CupertinoApp, or design-system package is needed.
  final builders = <String, _StackBuilder>{
    'FadeIndexedStack': (index, children) => FadeIndexedStack(
          index: index,
          children: children,
        ),
    'ScaleIndexedStack': (index, children) => ScaleIndexedStack(
          index: index,
          children: children,
        ),
    'SlideIndexedStack': (index, children) => SlideIndexedStack(
          index: index,
          children: children,
        ),
    'SlideIndexedStack.up': (index, children) => SlideIndexedStack.up(
          index: index,
          children: children,
        ),
    'SlideIndexedStack.down': (index, children) => SlideIndexedStack.down(
          index: index,
          children: children,
        ),
    'SlideIndexedStack.left': (index, children) => SlideIndexedStack.left(
          index: index,
          children: children,
        ),
    'SlideIndexedStack.right': (index, children) => SlideIndexedStack.right(
          index: index,
          children: children,
        ),
    'SizeFactorIndexedStack': (index, children) => SizeFactorIndexedStack(
          index: index,
          children: children,
        ),
    'RotationIndexedStack': (index, children) => RotationIndexedStack(
          index: index,
          children: children,
        ),
    'DiagonalIndexedStack.topLeft': (index, children) => DiagonalIndexedStack.topLeft(
          index: index,
          children: children,
        ),
    'DiagonalIndexedStack.topRight': (index, children) => DiagonalIndexedStack.topRight(
          index: index,
          children: children,
        ),
    'DiagonalIndexedStack.bottomLeft': (index, children) => DiagonalIndexedStack.bottomLeft(
          index: index,
          children: children,
        ),
    'DiagonalIndexedStack.bottomRight': (index, children) => DiagonalIndexedStack.bottomRight(
          index: index,
          children: children,
        ),
    'ShakeIndexedStack': (index, children) => ShakeIndexedStack(
          index: index,
          children: children,
          shakesCount: 2,
        ),
    'FlipIndexedStack': (index, children) => FlipIndexedStack(
          index: index,
          children: children,
        ),
    'FlipIndexedStack.horizontally': (index, children) => FlipIndexedStack.horizontally(
          index: index,
          children: children,
        ),
    'FlipIndexedStack.vertically': (index, children) => FlipIndexedStack.vertically(
          index: index,
          children: children,
        ),
  };

  for (final entry in builders.entries) {
    testWidgets('${entry.key} builds and retains state when index changes',
        (tester) async {
      final first = GlobalKey<_PageState>();
      final second = GlobalKey<_PageState>();
      final pages = <Widget>[
        _Page(key: first, label: 'first'),
        _Page(key: second, label: 'second'),
      ];

      await tester.pumpWidget(_host(entry.value(0, pages)));
      await tester.pumpAndSettle();

      final firstState = first.currentState;
      final secondState = second.currentState;
      expect(firstState, isNotNull);
      expect(secondState, isNotNull);
      expect(tester.widget<IndexedStack>(find.byType(IndexedStack)).index, 0);

      await tester.pumpWidget(_host(entry.value(1, pages)));
      await tester.pumpAndSettle();
      expect(tester.widget<IndexedStack>(find.byType(IndexedStack)).index, 1);
      expect(first.currentState, same(firstState));
      expect(second.currentState, same(secondState));

      await tester.pumpWidget(_host(entry.value(null, pages)));
      await tester.pumpAndSettle();
      expect(tester.widget<IndexedStack>(find.byType(IndexedStack)).index, isNull);
      expect(first.currentState, same(firstState));
      expect(second.currentState, same(secondState));
      expect(tester.takeException(), isNull);
    });
  }
}

class _Page extends StatefulWidget {
  const _Page({required super.key, required this.label});
  final String label;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(width: 100, height: 100, child: Text(widget.label));
  }
}
