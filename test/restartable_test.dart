import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoho_hanja/widgets/restartable.dart';

final List<String> _log = [];

class _Game extends StatefulWidget {
  const _Game();
  @override
  State<_Game> createState() => _GameState();
}

class _GameState extends State<_Game> {
  @override
  void initState() {
    super.initState();
    _log.add('init');
  }

  @override
  void dispose() {
    _log.add('dispose');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      TextButton(onPressed: () => Restartable.restarterOf(context)!(), child: const Text('again'));
}

void main() {
  testWidgets('다시하기: 옛 화면 dispose가 새 화면 initState보다 먼저', (tester) async {
    await tester.pumpWidget(MaterialApp(home: Restartable(builder: (_) => const _Game())));
    await tester.tap(find.text('again'));
    await tester.pump(); // 빈 프레임
    await tester.pump(); // 새 화면
    expect(_log, ['init', 'dispose', 'init']);
    expect(find.text('again'), findsOneWidget);
  });

  testWidgets('Restartable 밖이면 다시하기 없음', (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(Builder(builder: (c) => (ctx = c, const SizedBox()).$2));
    expect(Restartable.restarterOf(ctx), isNull);
  });
}
