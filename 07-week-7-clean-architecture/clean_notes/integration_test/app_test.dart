import 'package:clean_notes/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('pengguna dapat menambah catatan dan membuka detail', (
    tester,
  ) async {
    app.main();
    await tester.pumpAndSettle();

    // Arrange: halaman utama tampil.
    expect(find.text('Catatan (Clean Architecture)'), findsOneWidget);

    final title = 'Catatan integrasi ${DateTime.now().millisecondsSinceEpoch}';
    const body = 'Dibuat oleh integration test';

    // Act: tambah catatan baru.
    await tester.tap(find.byKey(const Key('add-note-fab')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('note-title-field')), title);
    await tester.enterText(find.byKey(const Key('note-body-field')), body);
    await tester.tap(find.byKey(const Key('save-note-button')));
    await tester.pumpAndSettle();

    // Assert: catatan muncul di daftar.
    expect(find.text(title), findsOneWidget);

    // Act: buka detail catatan.
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();

    // Assert: halaman detail menampilkan isi lengkap.
    expect(find.text('Detail Catatan'), findsOneWidget);
    expect(find.text(body), findsOneWidget);

    // Cleanup: kembali lalu hapus catatan uji dari database perangkat.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hapus').first);
    await tester.pumpAndSettle();
    expect(find.text(title), findsNothing);
  });
}
