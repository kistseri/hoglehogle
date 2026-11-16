import 'package:flutter/material.dart';
import 'package:hoho_hanja/utils/design_scale.dart';
import 'package:hoho_hanja/widgets/dialog/withdraw_dialog.dart';

/// 회원 탈퇴: 큰 버튼 대신 빨간 밑줄 글자
class WithdrawButton extends StatelessWidget {
  final DesignScale scale;

  const WithdrawButton({super.key, required this.scale});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showWithdrawDialog(context),
      // 글자가 작아도 누르기 쉽게 위아래 여유
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: scale.d(6), horizontal: scale.d(8)),
        child: Text(
          '회원 탈퇴',
          style: TextStyle(
            color: Colors.red,
            fontSize: scale.d(13),
            decoration: TextDecoration.underline,
            decorationColor: Colors.red,
          ),
        ),
      ),
    );
  }
}
