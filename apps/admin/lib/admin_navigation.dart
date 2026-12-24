import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminNavigationActions extends StatelessWidget {
  const AdminNavigationActions({super.key});

  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    tooltip: 'Admin navigation',
    icon: const Icon(Icons.dashboard_customize_outlined),
    onSelected: (value) async {
      if (value == 'signout') {
        await Supabase.instance.client.auth.signOut();
        if (context.mounted) context.go('/login');
      } else {
        context.go(value);
      }
    },
    itemBuilder: (_) => const [
      PopupMenuItem(value: '/', child: Text('Dashboard')),
      PopupMenuItem(value: '/records', child: Text('Records')),
      PopupMenuItem(value: '/finance', child: Text('Finance')),
      PopupMenuItem(value: '/audit', child: Text('Audit log')),
          PopupMenuItem(value: '/services', child: Text('Services and prices')),
      PopupMenuItem(value: '/settings', child: Text('Settings')),
      PopupMenuDivider(),
      PopupMenuItem(value: 'signout', child: Text('Sign out')),
    ],
  );
}
