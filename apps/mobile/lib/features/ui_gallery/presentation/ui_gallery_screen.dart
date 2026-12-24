import 'package:flutter/material.dart';
import 'package:vlink_core/vlink_core.dart';

/// Development-only reference catalogue. It has no repositories or production
/// data so visual review cannot change an app flow.
class UiGalleryScreen extends StatefulWidget {
  const UiGalleryScreen({super.key});

  @override
  State<UiGalleryScreen> createState() => _UiGalleryScreenState();
}

class _UiGalleryScreenState extends State<UiGalleryScreen> {
  int _segment = 0;
  int _nav = 0;
  bool _online = true;

  @override
  Widget build(BuildContext context) {
    return VScaffold(
      title: 'VLink UI Gallery',
      showBack: false,
      actions: [
        IconButton(
          tooltip: 'Toggle theme',
          onPressed: () {},
          icon: const Icon(Icons.brightness_6_outlined),
        ),
      ],
      bottom: VBottomNav(
        index: _nav,
        onChanged: (value) => setState(() => _nav = value),
        items: const [
          VNavItem(Icons.home_outlined, 'Home'),
          VNavItem(Icons.receipt_long_outlined, 'Jobs'),
          VNavItem(Icons.person_outline, 'Profile'),
        ],
      ),
      children: [
        const VOverline('Reference design system', icon: Icons.auto_awesome),
        const SizedBox(height: 8),
        Text(
          'Shared building blocks for Customer and Mechanic',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'Gallery sample data only. This route is available in debug builds.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const VSectionTitle('Role direction'),
        VSegmented(
          labels: const ['Customer', 'Mechanic', 'Shared'],
          index: _segment,
          onChanged: (value) => setState(() => _segment = value),
        ),
        const VSectionTitle('Status and feedback'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: const [
            VStatusChip(VStatus.inProgress, label: 'Mechanic en route'),
            VStatusChip(VStatus.pending, label: 'Pending admin review'),
            VStatusChip(VStatus.completed),
            VStatusChip(VStatus.info, label: 'Gallery sample'),
          ],
        ),
        const VSectionTitle('Tracking card'),
        VCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const VAvatar(name: 'Arun Kumar', verified: true, size: 56),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Arun Kumar', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text('4.9 · 2.4 km away', style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 16),
              const Row(
                children: [
                  Icon(Icons.route_outlined),
                  SizedBox(width: 8),
                  Expanded(child: Text('Arriving in 8 min · Live location shared')),
                ],
              ),
            ],
          ),
        ),
        const VSectionTitle('Form and actions'),
        const VField(
          label: 'Pickup address',
          hint: 'Search an address',
          helper: 'Autocomplete and reverse geocoding appear in production flows.',
          icon: Icons.location_on_outlined,
        ),
        const SizedBox(height: 12),
        VToggleTile(
          icon: Icons.online_prediction_outlined,
          title: 'Available for requests',
          subtitle: 'Mechanic location sharing is active during a job.',
          value: _online,
          onChanged: (value) => setState(() => _online = value),
        ),
        const SizedBox(height: 12),
        VButton(label: 'Request roadside help', icon: Icons.arrow_forward, onPressed: () {}),
        const SizedBox(height: 10),
        VButton(label: 'Preview secondary action', kind: VButtonKind.outline, onPressed: () {}),
        const VSectionTitle('Empty and recovery state'),
        VCard(
          child: VEmptyState(
            icon: Icons.wifi_off_outlined,
            title: 'No active job',
            message: 'Your saved drafts remain available when the connection returns.',
            action: VButton(label: 'Try again', kind: VButtonKind.outline, onPressed: () {}),
          ),
        ),
      ],
    );
  }
}
