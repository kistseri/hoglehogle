import 'package:flutter_test/flutter_test.dart';
import 'package:hoho_hanja/_core/constants.dart';
import 'package:hoho_hanja/services/grade_service.dart';

void main() {
  test('서버 급수: yn=Y만, 8급부터 순서대로 grades·alias·dias 채움', () {
    applyGrades([
      {'phase': '50', 'grades': '5급', 'gamok': '한스쿨2', 'yn': 'Y', 'dia': '55'},
      {'phase': '62', 'grades': '준6급', 'gamok': '천재', 'yn': 'N', 'dia': '40'},
      {'phase': '80', 'grades': '8급', 'gamok': '수재', 'yn': 'Y', 'dia': '30'},
    ]);
    expect(grades, {'80': '8급', '50': '5급'});
    expect(grades.keys.first, '80');
    expect(alias['50'], '한스쿨2');
    expect(dias['80'], '30');
  });

  test('빈 목록이면 기존 값 유지', () {
    final before = Map.of(grades);
    applyGrades([]);
    expect(grades, before);
  });
}
