import 'package:flutter/widgets.dart';

/// 결과창 '다시하기': 감싼 게임 화면을 버리고 처음 상태로 새로 만듦.
/// 게임으로 이동할 때 Get.to(() => Restartable(builder: (_) => 게임화면())) 처럼 감싸 둔다.
class Restartable extends StatefulWidget {
  final WidgetBuilder builder;

  const Restartable({super.key, required this.builder});

  /// [context] 위에 Restartable이 없으면 null (다시하기 버튼을 숨김)
  static VoidCallback? restarterOf(BuildContext context) =>
      context.findAncestorStateOfType<_RestartableState>()?._restart;

  @override
  State<Restartable> createState() => _RestartableState();
}

class _RestartableState extends State<Restartable> {
  bool _visible = true;

  void _restart() {
    // 한 프레임 비워서 옛 화면 dispose(배경음 끄기)가 새 화면 initState(배경음 켜기)보다 먼저 끝나게
    setState(() => _visible = false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  Widget build(BuildContext context) => _visible ? widget.builder(context) : const SizedBox.expand();
}
