import 'package:flutter/material.dart';
import '../format.dart';
import '../widgets.dart';
import 'shared_screens.dart';

// All data below is MOCK data so the screens render.

// ---------------------------------------------------------------------------
// Mechanic shell: Earnings · Jobs · Profile
// ---------------------------------------------------------------------------
class MechanicShell extends StatefulWidget {
  const MechanicShell({super.key});

  @override
  State<MechanicShell> createState() => _MechanicShellState();
}

class _MechanicShellState extends State<MechanicShell> {
  int _tab = 1;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const EarningsTab(),
      const MechanicJobsTab(),
      const MechanicProfileScreen(showBack: false),
    ];
    return Scaffold(
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: VBottomNav(
        index: _tab,
        onChanged: (i) => setState(() => _tab = i),
        items: const [
          VNavItem(Icons.account_balance_wallet_outlined, 'Earnings'),
          VNavItem(Icons.assignment_outlined, 'Jobs'),
          VNavItem(Icons.person_outline, 'Profile'),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Jobs
// ---------------------------------------------------------------------------
class MechanicJobsTab extends StatefulWidget {
  const MechanicJobsTab({super.key});

  @override
  State<MechanicJobsTab> createState() => _MechanicJobsTabState();
}

class _MechanicJobsTabState extends State<MechanicJobsTab> {
  bool _online = true;
  int _segment = 0;
  // From app settings, NOT hard-coded. (The old UI said "100 km"; the backend
  // limit is 50 km and the default broadcast radius is 10 km.)
  final double _radiusKm = 10;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Row(
            children: [
              Expanded(child: Text('Jobs', style: tt.titleLarge)),
              VIconButton(
                icon: Icons.notifications_none,
                label: 'Notifications',
                badge: true,
                size: 48,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const NotificationsScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
              VIconButton(
                icon: Icons.history,
                label: 'Job history',
                size: 48,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const JobHistoryScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
              VIconButton(
                icon: Icons.refresh,
                label: 'Refresh',
                size: 48,
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 16),
          VCard(
            child: Row(
              children: [
                Icon(
                  _online ? Icons.wifi : Icons.wifi_off,
                  color: cs.primary,
                  size: 32,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _online ? 'You are online' : 'You are offline',
                        style: tt.titleMedium,
                      ),
                      Text(
                        _online
                            ? 'Accepting requests within ${_radiusKm.round()} km.'
                            : 'Go online to receive requests.',
                        style: tt.bodyMedium,
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _online,
                  onChanged: (v) => setState(() => _online = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: Text('Incoming requests', style: tt.titleMedium)),
              Text('1', style: tt.bodyLarge),
            ],
          ),
          const SizedBox(height: 12),
          // The old labels were "Nearby / Available". v1 only has offers sent to this
          // mechanic, so: Nearby = open offers, Missed = expired or declined.
          VSegmented(
            labels: const ['Nearby', 'Missed'],
            index: _segment,
            onChanged: (i) => setState(() => _segment = i),
          ),
          const SizedBox(height: 16),
          if (!_online)
            const VEmptyState(
              icon: Icons.wifi_off,
              title: 'You are offline',
              message: 'Switch online to see nearby requests.',
            )
          else if (_segment == 1)
            const VEmptyState(
              icon: Icons.inbox_outlined,
              title: 'No missed requests',
            )
          else
            const _RequestCard(),
        ],
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return VCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: cs.secondaryContainer,
                child: Icon(Icons.tire_repair, color: cs.onSecondaryContainer),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text('PUNCTURE', style: tt.titleMedium)),
              Text('2 min ago', style: tt.bodyMedium),
            ],
          ),
          const SizedBox(height: 12),
          // Approximate area only: the exact pin is revealed after Accept.
          Text('Near NH48, Sriperumbudur Toll Plaza', style: tt.bodyLarge),
          const SizedBox(height: 12),
          // IMPROVEMENT: the old card hid the facts a mechanic needs to decide.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Fact(icon: Icons.two_wheeler, text: 'Bike'),
              _Fact(icon: Icons.route, text: '2.4 km away'),
              _Fact(icon: Icons.payments_outlined, text: vMoney(250)),
              _Fact(icon: Icons.timer_outlined, text: 'Expires in 2:41'),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: VButton(label: 'Accept', onPressed: () {}),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: VButton(
                  label: 'Reject',
                  kind: VButtonKind.outline,
                  onPressed: () {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: cs.primary),
          const SizedBox(width: 6),
          Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: cs.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Earnings (new screen in the same style; data comes from mechanic_balances,
// earnings_ledger and payouts)
// ---------------------------------------------------------------------------
class EarningsTab extends StatelessWidget {
  const EarningsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Text('Earnings', style: tt.titleLarge),
          const SizedBox(height: 16),
          VCard(
            color: cs.primaryContainer,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const VOverline(
                  'Payable balance',
                  icon: Icons.account_balance_wallet_outlined,
                ),
                const SizedBox(height: 8),
                Text(
                  vMoney(1240),
                  style: tt.headlineSmall?.copyWith(fontSize: 38),
                ),
                const SizedBox(height: 4),
                Text(
                  'VLink pays this out after admin approval.',
                  style: tt.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Shown only when the balance is negative (cash-job commission owed).
          VCard(
            color: cs.errorContainer,
            borderColor: cs.errorContainer,
            child: Row(
              children: [
                Icon(Icons.info_outline, color: cs.onErrorContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Cash jobs: VLink commission is deducted from your next online earnings.',
                    style: tt.bodyMedium?.copyWith(color: cs.onErrorContainer),
                  ),
                ),
              ],
            ),
          ),
          const VSectionTitle('Recent activity'),
          for (final e in const [
            ('Online payment \u00B7 Puncture', 225.0, '26 Oct 2026'),
            ('Cash job commission \u00B7 Battery', -15.0, '26 Oct 2026'),
            ('Payout sent \u00B7 UPI ref 8841', -400.0, '20 Oct 2026'),
          ]) ...[
            VCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.$1, style: tt.titleSmall),
                        Text(e.$3, style: tt.bodyMedium),
                      ],
                    ),
                  ),
                  Text(
                    (e.$2 >= 0 ? '+' : '') + vMoney(e.$2),
                    style: tt.titleSmall?.copyWith(
                      color: e.$2 >= 0 ? cs.primary : cs.error,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Mechanic profile
// ---------------------------------------------------------------------------
class MechanicProfileScreen extends StatelessWidget {
  const MechanicProfileScreen({super.key, this.showBack = true});
  final bool showBack;

  void _open(BuildContext c, Widget w) =>
      Navigator.of(c).push(MaterialPageRoute<void>(builder: (_) => w));

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return VScaffold(
      title: 'Profile',
      showBack: showBack,
      children: [
        VCard(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              const VAvatar(name: 'Ravi Kumar', verified: true, size: 80),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ravi Kumar', style: tt.titleMedium),
                    const SizedBox(height: 4),
                    Text('8940205616', style: tt.bodyLarge),
                    Text(
                      'ravi@example.com',
                      style: tt.bodyMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.star, size: 18, color: cs.primary),
                        const SizedBox(width: 4),
                        Text('4.8 (126 reviews)', style: tt.bodyMedium),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        VListGroup(
          children: [
            VNavTile(
              icon: Icons.storefront_outlined,
              title: 'Ravi Auto Care',
              subtitle: 'Sriperumbudur',
              onTap: () => _open(context, const ShopProfileScreen()),
            ),
            const VNavTile(
              icon: Icons.verified_outlined,
              title: 'Verification status',
              subtitle: 'Verified',
            ),
            VNavTile(
              icon: Icons.fact_check_outlined,
              title: 'Verification documents',
              subtitle: 'Upload or review your documents',
              onTap: () => _open(context, const DocumentVerificationScreen()),
            ),
            VNavTile(
              icon: Icons.sell_outlined,
              title: 'My rates',
              subtitle: 'Set your price for fixed-price services',
              onTap: () => _open(context, const ShopProfileScreen()),
            ),
            VNavTile(
              icon: Icons.history,
              title: 'Job history',
              onTap: () => _open(context, const JobHistoryScreen()),
            ),
            // The old "Workshop (customers, job cards, invoices and money)" row is
            // intentionally removed: outside v1 scope.
            VNavTile(
              icon: Icons.settings_outlined,
              title: 'Settings',
              onTap: () => _open(context, const SettingsScreen()),
            ),
          ],
        ),
        const SizedBox(height: 16),
        VButton(
          label: 'Log out',
          icon: Icons.logout,
          kind: VButtonKind.danger,
          onPressed: () {},
        ),
        const VBrandFooter(),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Shop profile + services offered (+ price per service)
// ---------------------------------------------------------------------------
class ShopProfileScreen extends StatefulWidget {
  const ShopProfileScreen({super.key});

  @override
  State<ShopProfileScreen> createState() => _ShopProfileScreenState();
}

class _ShopProfileScreenState extends State<ShopProfileScreen> {
  // service -> price (null = quote after inspection)
  final Map<String, double?> _services = {
    'Puncture': 250,
    'Battery': null,
    'Fuel': null,
    'Engine': null,
  };
  final Set<String> _vehicles = {'Two-wheeler', 'Car'};
  double _radius = 10;

  static const Map<String, (double, double)> _bands = {
    'Puncture': (100.0, 400.0),
  };

  Future<void> _togglePriced(String name) async {
    if (_services.containsKey(name)) {
      setState(() => _services.remove(name));
      return;
    }
    final band = _bands[name];
    if (band == null) {
      setState(() => _services[name] = null); // quote-after-inspection service
      return;
    }
    // Fixed-price service: ask for the price inside the admin band.
    final price = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _PriceSheet(service: name, min: band.$1, max: band.$2),
    );
    if (price != null) setState(() => _services[name] = price);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    const all = ['Puncture', 'Battery', 'Fuel', 'Engine', 'Towing', 'Other'];
    return VScaffold(
      title: 'Shop profile',
      children: [
        const VField(
          label: 'Shop name',
          initialValue: 'Ravi Auto Care',
          maxLength: 120,
        ),
        const SizedBox(height: 8),
        const VField(
          label: 'Shop address',
          initialValue: 'Sriperumbudur',
          maxLines: 3,
          maxLength: 300,
        ),
        const SizedBox(height: 8),
        const VField(
          label: 'Service vehicle registration',
          initialValue: 'TN 32 BC 3735',
          helper: 'Required before you can go online.',
          maxLength: 32,
        ),
        const SizedBox(height: 16),
        Text('Services offered', style: tt.titleMedium),
        const SizedBox(height: 4),
        Text(
          'Tap a service to add it. Fixed-price services ask for your price.',
          style: tt.bodyMedium,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final s in all)
              VChoiceChip(
                label: _services[s] != null
                    ? '$s \u00B7 ${vMoney(_services[s]!)}'
                    : s,
                selected: _services.containsKey(s),
                onTap: () => _togglePriced(s),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text('Vehicle types', style: tt.titleMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            // The old UI also had "Other"; the backend only supports bike and car.
            for (final v in const ['Two-wheeler', 'Car'])
              VChoiceChip(
                label: v,
                selected: _vehicles.contains(v),
                onTap: () => setState(
                  () => _vehicles.contains(v)
                      ? _vehicles.remove(v)
                      : _vehicles.add(v),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text('Service radius: ${_radius.round()} km', style: tt.titleMedium),
        // IMPROVEMENT: 1 to 50 km (the old slider went to 100 km, which the backend rejects).
        Slider(
          value: _radius,
          min: 1,
          max: 50,
          divisions: 49,
          label: '${_radius.round()} km',
          onChanged: (v) => setState(() => _radius = v),
        ),
        const SizedBox(height: 8),
        VButton(
          label: 'Adjust shop location on map',
          icon: Icons.place_outlined,
          kind: VButtonKind.outline,
          onPressed: () {},
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            '12.97775, 79.96866',
            style: tt.bodyMedium?.copyWith(color: cs.onSurface),
          ),
        ),
        const SizedBox(height: 20),
        VButton(label: 'Save shop profile', onPressed: () {}),
      ],
    );
  }
}

class _PriceSheet extends StatelessWidget {
  const _PriceSheet({
    required this.service,
    required this.min,
    required this.max,
  });
  final String service;
  final double min;
  final double max;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    var value = '';
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$service price', style: tt.titleMedium),
          const SizedBox(height: 6),
          Text(
            'Allowed range: ${vMoney(min)} to ${vMoney(max)}',
            style: tt.bodyMedium,
          ),
          const SizedBox(height: 16),
          VField(
            label: 'Your price (\u20B9)',
            keyboardType: TextInputType.number,
            onChanged: (v) => value = v,
          ),
          const SizedBox(height: 16),
          VButton(
            label: 'Save price',
            onPressed: () {
              final p = double.tryParse(value);
              if (p != null && p >= min && p <= max) {
                Navigator.of(context).pop(p);
              }
            },
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Document verification
// ---------------------------------------------------------------------------
class DocumentVerificationScreen extends StatefulWidget {
  const DocumentVerificationScreen({super.key});

  @override
  State<DocumentVerificationScreen> createState() =>
      _DocumentVerificationScreenState();
}

class _DocumentVerificationScreenState
    extends State<DocumentVerificationScreen> {
  String _type = 'Shop licence';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return VScaffold(
      title: 'Document verification',
      children: [
        Text('Keep your documents up to date', style: tt.titleMedium),
        const SizedBox(height: 6),
        Text(
          'Upload or review the documents needed to verify your mechanic account.',
          style: tt.bodyMedium,
        ),
        const SizedBox(height: 16),
        VCard(
          color: cs.surfaceContainerHighest,
          borderColor: cs.surfaceContainerHighest,
          child: Row(
            children: [
              Icon(Icons.lock_outline, color: cs.onSurface, size: 30),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Private and secure', style: tt.titleSmall),
                    Text(
                      'Only you and authorised VLink reviewers can access these files.',
                      style: tt.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        VCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Verification documents', style: tt.titleMedium),
              const SizedBox(height: 8),
              Text(
                'Upload a shop licence, identity proof or address proof so an administrator can verify your account.',
                style: tt.bodyMedium,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(Icons.verified_outlined, color: cs.primary, size: 30),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Shop licence', style: tt.titleSmall),
                        const SizedBox(height: 4),
                        const VStatusChip(
                          VStatus.completed,
                          label: 'Approved \u00B7 13 Oct 2026',
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    tooltip: 'Open document',
                    icon: const Icon(Icons.open_in_new),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Document type',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: PopupMenuButton<String>(
                  initialValue: _type,
                  onSelected: (v) => setState(() => _type = v),
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'Shop licence',
                      child: Text('Shop licence'),
                    ),
                    PopupMenuItem(
                      value: 'Identity proof',
                      child: Text('Identity proof'),
                    ),
                    PopupMenuItem(
                      value: 'Address proof',
                      child: Text('Address proof'),
                    ),
                  ],
                  child: Row(
                    children: [
                      Expanded(child: Text(_type, style: tt.bodyLarge)),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              VButton(
                label: 'Choose and upload',
                icon: Icons.upload_file,
                kind: VButtonKind.outline,
                onPressed: () {},
              ),
              const SizedBox(height: 8),
              // IMPROVEMENT: honest limit (server accepts up to 1 MB; photos are compressed automatically).
              Text(
                'PDF, JPG, PNG or WebP \u00B7 up to 1 MB. Photos are compressed automatically.',
                style: tt.bodyMedium?.copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Job history
// ---------------------------------------------------------------------------
class JobHistoryScreen extends StatelessWidget {
  const JobHistoryScreen({super.key});

  static final List<(String, String, DateTime, num)> _jobs = [
    ('Fuel', 'Cash', DateTime(2026, 10, 31, 13, 45), 123),
    ('Fuel', 'Cash', DateTime(2026, 10, 26, 22, 40), 123),
    ('Towing', 'Online', DateTime(2026, 10, 26, 22, 17), 111),
    ('Battery', 'Cash', DateTime(2026, 10, 26, 22, 3), 150),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return VScaffold(
      title: 'Job history',
      children: [
        VCard(
          color: cs.surfaceContainerHighest,
          borderColor: cs.surfaceContainerHighest,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Completed services', style: tt.bodyLarge),
              const SizedBox(height: 4),
              Text(
                '${_jobs.length}',
                style: tt.headlineSmall?.copyWith(color: cs.primary),
              ),
              const SizedBox(height: 4),
              Text(
                'Payment and earnings details are in Earnings.',
                style: tt.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (final j in _jobs) ...[
          VCard(
            onTap: () {},
            child: Row(
              children: [
                Icon(Icons.check_circle_outline, color: cs.primary, size: 30),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(j.$1.toUpperCase(), style: tt.titleMedium),
                      Text('Completed \u00B7 ${j.$2}', style: tt.bodyLarge),
                      Text(vDateTime(j.$3), style: tt.bodyMedium),
                    ],
                  ),
                ),
                Text(vMoney(j.$4), style: tt.titleSmall),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
