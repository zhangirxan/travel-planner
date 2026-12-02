import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/auth/auth_model.dart';
import 'package:travel_planner/features/auth/wrong_password_exception.dart';

import '../../fakes/memory_secure_store.dart';

void main() {
  test('login saves the token in secure storage', () async {
    final store = MemorySecureStore();
    final auth = AuthModel(store);

    await auth.login('a@kbtu.kz', 'password123');

    expect(auth.signedIn, isTrue);
    expect(store.token, startsWith('tok_'));
  });

  test('a short password throws and stays signed out', () async {
    final auth = AuthModel(MemorySecureStore());

    await expectLater(
      auth.login('a@kbtu.kz', 'short'),
      throwsA(isA<WrongPasswordException>()),
    );
    expect(auth.signedIn, isFalse);
  });

  test('a 401 (expire) clears the token and remembers why', () async {
    final store = MemorySecureStore('tok_1');
    final auth = AuthModel(store, token: 'tok_1');

    await auth.expire();

    expect(auth.signedIn, isFalse);
    expect(auth.expired, isTrue);
    expect(store.token, isNull);
  });
}
