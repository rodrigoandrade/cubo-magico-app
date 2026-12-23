import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cubo_magico/app/app.dart';

void main() {
  testWidgets('Cubo Magico app starts successfully', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: CuboMagicoApp()));

    expect(find.text('Cubo Mágico'), findsOneWidget);
    expect(find.text('Olá, cubista!'), findsOneWidget);
    expect(find.text('Resolver cubo'), findsOneWidget);
  });
}
