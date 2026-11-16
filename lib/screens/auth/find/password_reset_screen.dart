import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hoho_hanja/_core/colors.dart';
import 'package:hoho_hanja/_core/constants.dart';
import 'package:hoho_hanja/screens/auth/auth_widgets/auth_layout.dart';
import 'package:hoho_hanja/screens/auth/join/join_widgets/join_textfield.dart';
import 'package:hoho_hanja/screens/auth/login/social_login_screen.dart';
import 'package:hoho_hanja/services/auth/update/password_reset_service.dart';
import 'package:hoho_hanja/utils/design_scale.dart';
import 'package:hoho_hanja/utils/encryption.dart';
import 'package:hoho_hanja/widgets/dialog/dialog.dart';

class PasswordResetScreen extends StatefulWidget {
  final String id;
  // true: 설정에서 들어온 비밀번호 변경 (현재 비밀번호 확인 후 바꾸고 설정으로 돌아감)
  // false: 비밀번호 찾기(휴대폰 인증 후) → 바꾸고 로그인 화면으로
  final bool fromSetting;

  const PasswordResetScreen({super.key, required this.id, this.fromSetting = false});

  @override
  State<PasswordResetScreen> createState() => _PasswordResetScreenState();
}

class _PasswordResetScreenState extends State<PasswordResetScreen> {
  final TextEditingController currentPasswordController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController passwordConfirmController = TextEditingController();

  bool _busy = false;

  @override
  void dispose() {
    currentPasswordController.dispose();
    passwordController.dispose();
    passwordConfirmController.dispose();
    super.dispose();
  }

  void _showInputError(String message) {
    failDialog('입력 확인', message);
  }

  @override
  Widget build(BuildContext context) {
    final sc = DesignScale.fromContext(context);
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: authAppBar(sc),
        body: SingleChildScrollView(
          child: AuthContent(
            scale: sc,
            child: Padding(
              padding: EdgeInsets.all(sc.d(16)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                    height: sc.d(100),
                    child: Text(
                      widget.fromSetting ? '비밀번호를\n변경해 주세요.' : '비밀번호를\n재설정 해주세요.',
                      style: TextStyle(color: mFontMain, fontSize: sc.d(24), fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(
                    height: sc.d(360),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Column(
                        children: [
                          if (widget.fromSetting)
                            JoinTextField(
                              controller: currentPasswordController,
                              hintText: '현재 비밀번호',
                              icon: ('assets/images/icon/login_pw.png'),
                              type: TextFieldType.password,
                            ),
                          JoinTextField(
                            controller: passwordController,
                            hintText: widget.fromSetting ? '새 비밀번호' : '비밀번호',
                            icon: ('assets/images/icon/login_pw.png'),
                            type: TextFieldType.password,
                          ),
                          JoinTextField(
                            controller: passwordConfirmController,
                            hintText: widget.fromSetting ? '새 비밀번호 확인' : '비밀번호 확인',
                            icon: ('assets/images/icon/login_pw.png'),
                            type: TextFieldType.password,
                          ),
                        ],
                      ),
                    ),
                  ),
                  AuthButton(
                    text: '변경하기',
                    color: mBtnActive,
                    onTap: () async {
                      if (_busy) return; // 연타 방지
                      final password = passwordController.text;
                      final passwordConfirm = passwordConfirmController.text;

                      if (password.isEmpty) {
                        _showInputError('비밀번호를 입력해주세요.');
                        return;
                      }
                      if (password.length < 6) {
                        _showInputError('비밀번호는 6자 이상이어야 합니다.');
                        return;
                      }
                      if (password != passwordConfirm) {
                        _showInputError('비밀번호와 비밀번호 확인이 일치하지 않습니다.');
                        return;
                      }

                      _busy = true;
                      try {
                        if (widget.fromSetting) {
                          final current = currentPasswordController.text;
                          if (current.isEmpty) {
                            _showInputError('현재 비밀번호를 입력해주세요.');
                            return;
                          }
                          final ok = await currentPasswordCheck(widget.id, sha256_convertHash(current));
                          if (ok == null) return; // 연결 실패 (안내창은 currentPasswordCheck가 띄움)
                          if (!ok) {
                            _showInputError('현재 비밀번호가 맞지 않습니다.');
                            return;
                          }
                        }
                        if (!await passwordResetService(widget.id, sha256_convertHash(password))) return;
                        if (widget.fromSetting) {
                          Get.back();
                          failDialog('변경 완료', '비밀번호가 변경되었습니다.');
                        } else {
                          Get.offAll(() => const LoginScreen());
                        }
                      } finally {
                        _busy = false;
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
