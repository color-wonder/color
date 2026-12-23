import 'package:flutter_test/flutter_test.dart';
import 'package:color/utils/user_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('stores, clears and scopes the personal signature per user', () async {
    SharedPreferences.setMockInitialValues({});
    await UserStorage.saveUser('color');

    expect(await UserStorage.getUserSignature(), isNull);

    await UserStorage.setUserSignature('  记录今天  ');
    expect(await UserStorage.getUserSignature(), '记录今天');

    await UserStorage.setUserSignature('   ');
    expect(await UserStorage.getUserSignature(), isNull);

    await UserStorage.setUserSignature('A');
    await UserStorage.saveUser('other');
    expect(await UserStorage.getUserSignature(), isNull);

    await UserStorage.saveUser('color');
    expect(await UserStorage.getUserSignature(), 'A');
  });
}
