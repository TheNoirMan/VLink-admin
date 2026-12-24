import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/auth/session_controller.dart';

class MechanicProfileDetailScreen extends ConsumerWidget {
  const MechanicProfileDetailScreen({super.key, required this.documents});
  final bool documents;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionControllerProvider);
    final mechanic = session.mechanic;
    return VScaffold(
      title: documents
          ? 'Documents and verification'
          : 'Shop profile and services',
      children: documents
          ? [
              const VOverline(
                'Admin verification',
                icon: Icons.verified_user_outlined,
              ),
              const SizedBox(height: 12),
              VCard(
                child: VEmptyState(
                  icon: Icons.folder_copy_outlined,
                  title: 'Documents submitted',
                  message: mechanic?.status == MechanicStatus.approved
                      ? 'Your mechanic documents have been approved.'
                      : 'Your documents are being reviewed by the VLink admin team.',
                ),
              ),
              const VSectionTitle('Accepted uploads'),
              const VCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Identity proof'),
                    SizedBox(height: 8),
                    Text('Licence or shop proof'),
                    SizedBox(height: 8),
                    Text('Shop photo'),
                  ],
                ),
              ),
            ]
          : [
              const VOverline(
                'Business profile',
                icon: Icons.storefront_outlined,
              ),
              const SizedBox(height: 12),
              VCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mechanic?.shopName ?? 'Your shop',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text('${mechanic?.experienceYears ?? 0} years experience'),
                    const SizedBox(height: 8),
                    Text(
                      'Service radius: ${mechanic?.serviceRadiusKm.toStringAsFixed(0) ?? '—'} km',
                    ),
                  ],
                ),
              ),
              const VSectionTitle('Services'),
              const VCard(
                child: VEmptyState(
                  icon: Icons.handyman_outlined,
                  title: 'Manage services in My rates',
                  message: 'Turn services on or off and set server-validated prices from the Rate card.',
                ),
              ),
            ],
    );
  }
}
