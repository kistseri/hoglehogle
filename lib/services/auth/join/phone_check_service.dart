import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:hoho_hanja/_core/http.dart';
import 'package:hoho_hanja/utils/network_check.dart';
import 'package:hoho_hanja/utils/split_string.dart';
import 'package:hoho_hanja/widgets/dialog/dialog.dart';

// 전화번호 중복검사: 아이디 찾기 API로 그 번호로 가입한 계정이 있는지 확인 ("0000"=가입됨, "9999"=없음)
// 'available' = 사용 가능, 'duplication' = 중복, '예외발생' = 서버 응답 없음, '인터넷 연결 확인'
Future<String> phoneCheckService(String phone) async {
  final connectivityController = Get.put(ConnectivityController());
  if (!connectivityController.isConnected.value) {
    failDialog("연결 실패", "인터넷 연결을 확인해주세요");
    return '인터넷 연결 확인';
  }

  // 가입된 번호일 때 응답이 JSON으로 안 읽히는 경우가 있어(계정 여러 개·닉네임 특수문자 등) 결과 코드를 글자로 찾음
  final p = splitPhoneNumber(phone);
  try {
    final response = await dio.post(dotenv.get('EMAIL_FIND_URL'),
        data: jsonEncode({'tel1': p['firstNum'], 'tel2': p['middleNum'], 'tel3': p['lastNum']}));
    final body = '${response.data}'.replaceAll(' ', '');
    if (body.contains('"result":"0000"')) return 'duplication';
    if (body.contains('"result":"9999"')) return 'available';
    // 릴리즈에서도 기기 로그(logcat)에 남도록 debugPrint (Logger는 릴리즈에서 안 찍힘)
    debugPrint('전화번호 중복검사 응답 이상: ${response.statusCode} $body');
    return '예외발생';
  } catch (e) {
    debugPrint('전화번호 중복검사 실패: $e');
    return '예외발생';
  }
}
