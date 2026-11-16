import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:hoho_hanja/_core/http.dart';
import 'package:hoho_hanja/data/DTO/requestDTO/loginDTO.dart';
import 'package:hoho_hanja/services/auth/login/auto_login.dart';
import 'package:hoho_hanja/utils/network_check.dart';
import 'package:hoho_hanja/widgets/dialog/dialog.dart';

// 비밀번호 변경. 성공하면 true (화면 이동은 부르는 쪽에서)
Future<bool> passwordResetService(String id, String pwd) async {
  final connectivityController = Get.put(ConnectivityController());

  if (!connectivityController.isConnected.value) {
    failDialog("연결 실패", "인터넷 연결을 확인해주세요");
    return false;
  }

  // 요청·응답 처리를 공통 함수로 (시간 초과·서버 오류도 안내, C-17)
  final result = await postJson(dotenv.get('PASSWORD_RESET_URL'), {"id": id, "pwd": pwd});
  if (result == null) {
    failDialog(networkFailTitle, networkFailMessage);
    return false;
  }
  // 응답 데이터가 오류일 때("9999": 오류)
  if (result['result'] != "0000") {
    failDialog('변경 실패', '${result['message'] ?? ''}');
    return false;
  }

  // 이 계정으로 자동 로그인이 저장돼 있으면 새 비밀번호로 바꿔 둠 (다음 실행 때 자동 로그인이 풀리지 않게)
  try {
    final storage = Get.put(const FlutterSecureStorage());
    if (decodeStoredLogin(await storage.read(key: storedLoginKey))?.id == id) {
      await storage.write(key: storedLoginKey, value: encodeStoredLogin(id, pwd));
    }
  } catch (_) {}
  return true;
}

// 현재 비밀번호 확인 (로그인 API로 확인). 맞으면 true, 틀리면 false, 연결 실패면 null (안내창은 여기서 띄움)
Future<bool?> currentPasswordCheck(String id, String shaPassword) async {
  if (!Get.put(ConnectivityController()).isConnected.value) {
    failDialog("연결 실패", "인터넷 연결을 확인해주세요");
    return null;
  }
  final result = await postJson(dotenv.get('LOGIN_URL'), LoginDTO(email: id, shaPassword: shaPassword).toJson());
  if (result == null) {
    failDialog(networkFailTitle, networkFailMessage);
    return null;
  }
  return result['result'] == "0000";
}
