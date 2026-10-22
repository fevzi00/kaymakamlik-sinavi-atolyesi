import 'package:flutter_test/flutter_test.dart';
import 'package:kaymakam_app/core/backend_configuration.dart';

void main() {
  const url = 'https://abcdefghijklmnopqrst.supabase.co';
  const key = 'sb_publishable_example-key_';
  test(
    'public client settings are validated without starting network or auth',
    () {
      const config = BackendConfiguration(url: url, publishableKey: key);
      expect(config.configured, true);
      expect(config.validate, returnsNormally);
      expect(
        const BackendConfiguration(url: '', publishableKey: '').configured,
        false,
      );
    },
  );
  test(
    'server secrets, legacy keys, incomplete or escaped keys are rejected',
    () {
      for (final value in [
        '',
        'sb_secret_private',
        'eyJhbGci.legacy',
        '$key\\',
        '$key\n',
      ]) {
        expect(
          BackendConfiguration(url: url, publishableKey: value).validate,
          throwsFormatException,
        );
      }
    },
  );
  test('credentials, alternate hosts, ports, query and HTTP are rejected', () {
    for (final value in [
      '',
      'http://abcdefghijklmnopqrst.supabase.co',
      'https://abcdefghijklmnopqrst.supabase.co.evil.test',
      '$url:443',
      '$url/path',
      '$url?token=x',
      '$url#fragment',
      'https://password@abcdefghijklmnopqrst.supabase.co',
    ]) {
      expect(
        BackendConfiguration(url: value, publishableKey: key).validate,
        throwsFormatException,
      );
    }
  });
}
