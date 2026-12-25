import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:transitioned_indexed_stack/transitioned_indexed_stack.dart';

const _duration = Duration(milliseconds: 200);
const _first = ValueKey<String>('first');
const _second = ValueKey<String>('second');
const _third = ValueKey<String>('third');

Widget _host(int? index, List<Widget> children,
    {Duration duration = _duration}) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: CrossFadeIndexedStack(
        index: index,
        duration: duration,
        curve: Curves.linear,
        children: children,
      ),
    ),
  );
}

double _opacity(WidgetTester tester, Key key) {
  final transition = find.ancestor(
    of: find.byKey(key),
    matching: find.byType(FadeTransition),
  );
  return tester.widget<FadeTransition>(transition).opacity.value;
}

const _pages = <Widget>[
  SizedBox(key: _first, width: 100, height: 100),
  SizedBox(key: _second, width: 200, height: 150),
  SizedBox(key: _third, width: 80, height: 80),
];

void main() {
  testWidgets('cross-fades outgoing and incoming pages together',
      (tester) async {
    await tester.pumpWidget(_host(0, _pages));
    expect(_opacity(tester, _first), 1);
    expect(_opacity(tester, _second), 0);

    await tester.pumpWidget(_host(1, _pages));
    await tester.pump(const Duration(milliseconds: 100));

    expect(_opacity(tester, _first), closeTo(0.5, 0.01));
    expect(_opacity(tester, _second), closeTo(0.5, 0.01));
    expect(_opacity(tester, _third), 0);

    await tester.pumpAndSettle();
    expect(_opacity(tester, _first), 0);
    expect(_opacity(tester, _second), 1);
    expect(_opacity(tester, _third), 0);
  });

  testWidgets('interrupted transitions continue from current opacities',
      (tester) async {
    await tester.pumpWidget(_host(0, _pages));
    await tester.pumpWidget(_host(1, _pages));
    await tester.pump(const Duration(milliseconds: 100));

    await tester.pumpWidget(_host(2, _pages));
    expect(_opacity(tester, _first), closeTo(0.5, 0.01));
    expect(_opacity(tester, _second), closeTo(0.5, 0.01));
    expect(_opacity(tester, _third), 0);

    await tester.pumpAndSettle();
    expect(_opacity(tester, _first), 0);
    expect(_opacity(tester, _second), 0);
    expect(_opacity(tester, _third), 1);
  });

  testWidgets('preserves keyed state and the largest child size',
      (tester) async {
    final first = GlobalKey<_CounterState>();
    final second = GlobalKey<_CounterState>();
    final pages = <Widget>[
      _Counter(key: first, size: 100),
      _Counter(key: second, size: 200),
    ];

    await tester.pumpWidget(_host(0, pages));
    final initialSize = tester.getSize(find.byType(CrossFadeIndexedStack));
    expect(initialSize, const Size(200, 200));

    first.currentState!.increment();
    await tester.pump();

    await tester.pumpWidget(_host(1, pages));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(CrossFadeIndexedStack)), initialSize);

    await tester.pumpWidget(_host(0, pages.reversed.toList()));
    await tester.pumpAndSettle();
    expect(first.currentState!.count, 1);
    expect(second.currentState!.count, 0);
    expect(_opacity(tester, second), 1);
  });

  testWidgets('only the incoming page receives taps during a fade',
      (tester) async {
    int tapsFirst = 0;
    int tapsSecond = 0;
    final children = <Widget>[
      GestureDetector(
        key: _first,
        behavior: HitTestBehavior.opaque,
        onTap: () => tapsFirst++,
        child: const SizedBox(width: 100, height: 100),
      ),
      GestureDetector(
        key: _second,
        behavior: HitTestBehavior.opaque,
        onTap: () => tapsSecond++,
        child: const SizedBox(width: 100, height: 100),
      ),
    ];
    await tester.pumpWidget(_host(1, children));
    await tester.pumpWidget(_host(0, children));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tapAt(tester.getCenter(find.byType(CrossFadeIndexedStack)));
    expect(tapsFirst, 1);
    expect(tapsSecond, 0);
  });

  testWidgets('outgoing page is excluded from focus and accessibility',
      (tester) async {
    final semantics = tester.ensureSemantics();
    addTearDown(semantics.dispose);
    final firstNode = FocusNode();
    final secondNode = FocusNode();
    addTearDown(firstNode.dispose);
    addTearDown(secondNode.dispose);
    final children = <Widget>[
      Focus(focusNode: firstNode, child: const Text('First page')),
      Focus(focusNode: secondNode, child: const Text('Second page')),
    ];
    await tester.pumpWidget(_host(0, children));
    firstNode.requestFocus();
    await tester.pump();
    expect(firstNode.hasFocus, isTrue);

    await tester.pumpWidget(_host(1, children));
    await tester.pump(const Duration(milliseconds: 100));
    expect(firstNode.canRequestFocus, isFalse);
    expect(firstNode.hasFocus, isFalse);
    expect(secondNode.canRequestFocus, isTrue);
    expect(find.bySemanticsLabel('First page'), findsNothing);
    expect(find.bySemanticsLabel('Second page'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('supports null index and empty children', (tester) async {
    await tester.pumpWidget(_host(0, _pages));
    await tester.pumpWidget(_host(null, _pages));
    await tester.pumpAndSettle();
    expect(_opacity(tester, _first), 0);
    expect(_opacity(tester, _second), 0);
    expect(_opacity(tester, _third), 0);

    await tester.pumpWidget(_host(0, <Widget>[]));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('zero duration changes visibility immediately', (tester) async {
    await tester.pumpWidget(_host(0, _pages, duration: Duration.zero));
    await tester.pumpWidget(_host(1, _pages, duration: Duration.zero));
    await tester.pumpAndSettle();
    expect(_opacity(tester, _first), 0);
    expect(_opacity(tester, _second), 1);
  });

  testWidgets('legacy FadeIndexedStack remains a single IndexedStack',
      (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: FadeIndexedStack(index: 1, children: _pages),
      ),
    );
    expect(find.byType(IndexedStack), findsOneWidget);
    expect(tester.widget<IndexedStack>(find.byType(IndexedStack)).index, 1);
    await tester.pumpAndSettle();
  });
}

class _Counter extends StatefulWidget {
  const _Counter({super.key, required this.size});

  final double size;

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int count = 0;

  void increment() => setState(() => count++);

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(dimension: widget.size, child: Text('$count'));
  }
}
