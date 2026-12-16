import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vlink_mobile/main.dart';

void main() {
  testWidgets('renders M0 Aqua Splash shell and toggles EN/TA localization', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: VLinkMobileApp()));
    await tester.pumpAndSettle();

    expect(find.text('VLink'), findsOneWidget);
    expect(find.text('Roadside help & vehicle service'), findsOneWidget);
    expect(find.text('₹1,234'), findsOneWidget);

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    expect(find.text('TA'), findsOneWidget);
    expect(find.text('சாலையோர உதவி & வாகன சேவை'), findsOneWidget);
  });
}
