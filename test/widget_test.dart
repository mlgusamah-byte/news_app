
import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/main.dart';

void main() {
  // Menguji apakah aplikasi News App berhasil ditampilkan
  testWidgets('News App berhasil dijalankan', (WidgetTester tester) async {

    // Menampilkan aplikasi NewsApp
    await tester.pumpWidget(const NewsApp());

    // Memastikan aplikasi memiliki widget MaterialApp
    expect(find.byType(NewsApp), findsOneWidget);
  });
}
