/// Utilitas keamanan: menyamarkan nilai sensitif sebelum ditulis ke log
/// atau ditampilkan pada pesan error.
String redactSensitive(String input) {
  var out = input;

  // JWT: header.payload.signature
  out = out.replaceAll(
    RegExp(r'[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}'),
    '***.***.***',
  );

  // Authorization: Bearer <token>
  out = out.replaceAll(
    RegExp(r'Bearer\s+[A-Za-z0-9._~+/-]+=*', caseSensitive: false),
    'Bearer ***',
  );

  // Token/API key panjang (>= 32 karakter alfanumerik, underscore, dash).
  out = out.replaceAll(RegExp(r'\b[A-Za-z0-9_-]{32,}\b'), '***');

  return out;
}

/// Komunikasi data hanya dianggap aman bila memakai HTTPS.
bool isSecureUrl(String url) {
  final uri = Uri.tryParse(url);
  return uri != null && uri.scheme.toLowerCase() == 'https';
}
