import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vlink_admin/main.dart';

void main() {
  testWidgets('renders M0 admin web shell with Aqua Splash theme', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: VLinkAdminApp()));
    await tester.pumpAndSettle();

    expect(find.text('VLink Admin'), findsOneWidget);
    expect(find.text('₹4,500'), findsOneWidget);
  });
}
