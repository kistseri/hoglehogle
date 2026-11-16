import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hoho_hanja/_core/constants.dart';
import 'package:hoho_hanja/_core/http.dart';
import 'package:logger/logger.dart';

/// 급수 목록(이름·별명·다이아)을 서버에서 받아 constants의 grades·alias·dias를 바꿈.
/// 못 받으면(인터넷·서버 오류, 빈 목록) constants 기본값을 그대로 씀.
Future<void> gradeService() async {
  final result = await postJson(dotenv.get('GRADE_URL'));
  if (result == null || result['result'] != '0000') {
    Logger().w('gradeService: 기본 급수 사용 ($result)');
    return;
  }
  applyGrades(jsonMapList(result['data']));
}

/// yn == "Y"인 급수만, 8급 → 5급 순서(phase 큰 순)로 채움
void applyGrades(List<Map<String, dynamic>> data) {
  final list = data.where((e) => e['yn'] == 'Y' && int.tryParse('${e['phase']}') != null).toList()
    ..sort((a, b) => int.parse('${b['phase']}').compareTo(int.parse('${a['phase']}')));
  if (list.isEmpty) return;

  grades = {for (final e in list) '${e['phase']}': '${e['grades'] ?? ''}'};
  alias = {for (final e in list) '${e['phase']}': '${e['gamok'] ?? ''}'};
  dias = {for (final e in list) '${e['phase']}': '${e['dia'] ?? ''}'};
}
