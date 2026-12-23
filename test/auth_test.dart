import 'package:flutter_test/flutter_test.dart';
import 'package:vre_cargo/core/router.dart';
import 'package:vre_cargo/core/validators.dart';

void main() {
  test('Зөв утас', () => expect(validatePhone('61234567'), isNull));
  test('Буруу эхлэл', () => expect(validatePhone('51234567'), isNotNull));
  test('Богино утас', () => expect(validatePhone('9123456'), isNotNull));
  test('Богино нууц үг', () => expect(validatePassword('12345'), isNotNull));
  test('Нэвтрээгүй', () => expect(redirectFor(null, '/admin'), '/login'));
  test(
    'Хэрэглэгч админ хэсэгт орохгүй',
    () => expect(redirectFor('user', '/admin'), '/user'),
  );
  test('Админ нүүр', () => expect(redirectFor('admin', '/login'), '/admin'));
  test('Давталтгүй', () => expect(redirectFor('user', '/user'), isNull));
}
