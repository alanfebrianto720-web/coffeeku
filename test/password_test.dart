import 'package:coffeeku/utils/password.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('hash sama untuk kata sandi dan salt yang sama', () {
    expect(hashPassword('rahasia', 'abc'), hashPassword('rahasia', 'abc'));
  });

  test('hash berbeda untuk salt yang berbeda', () {
    expect(
      hashPassword('rahasia', 'abc'),
      isNot(hashPassword('rahasia', 'xyz')),
    );
  });

  test('salt acak tidak pernah sama', () {
    expect(makeSalt(), isNot(makeSalt()));
  });
}