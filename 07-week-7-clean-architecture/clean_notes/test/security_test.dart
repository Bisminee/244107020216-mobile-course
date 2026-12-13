import 'package:clean_notes/core/failures.dart';
import 'package:clean_notes/core/security.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('redactSensitive', () {
    test('menyamarkan JWT', () {
      const jwt =
          'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0.abcdefghijklmnop';
      final result = redactSensitive('token=$jwt');
      expect(result, isNot(contains('eyJhbGciOiJIUzI1NiJ9')));
      expect(result, contains('***'));
    });

    test('menyamarkan Bearer token', () {
      final result = redactSensitive(
        'Authorization: Bearer abc.def.ghi123456789',
      );
      expect(result, 'Authorization: Bearer ***');
    });

    test('menyamarkan string panjang seperti API key', () {
      final result = redactSensitive(
        'key=AIzaSyDabcdefghijklmnopqrstuvwxyz012345',
      );
      expect(
        result,
        isNot(contains('AIzaSyDabcdefghijklmnopqrstuvwxyz012345')),
      );
      expect(result, contains('***'));
    });

    test('teks biasa tidak berubah', () {
      expect(redactSensitive('Gagal memuat catatan'), 'Gagal memuat catatan');
    });
  });

  group('isSecureUrl', () {
    test('HTTPS dianggap aman', () {
      expect(isSecureUrl('https://jsonplaceholder.typicode.com/posts'), isTrue);
    });

    test('HTTP dan URL tidak valid ditolak', () {
      expect(isSecureUrl('http://example.com'), isFalse);
      expect(isSecureUrl('bukan url'), isFalse);
    });
  });

  test('FailureException menyamarkan token pada pesan error', () {
    const jwt =
        'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0.abcdefghijklmnop';
    final exception = FailureException(
      NetworkFailure('Gagal memanggil API dengan token $jwt'),
    );

    expect(exception.toString(), isNot(contains('eyJhbGciOiJIUzI1NiJ9')));
    expect(exception.toString(), contains('***'));
  });
}
