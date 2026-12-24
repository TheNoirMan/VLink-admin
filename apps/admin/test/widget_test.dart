import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vlink_admin/main.dart';

void main() {
  testWidgets('renders the admin dashboard shell', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: VLinkAdminApp()));
    await tester.pumpAndSettle();
    expect(find.text('VLink Admin'), findsOneWidget);
  });
}
