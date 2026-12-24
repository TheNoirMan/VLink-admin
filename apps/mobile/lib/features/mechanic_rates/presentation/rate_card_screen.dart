import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/auth/session_controller.dart';
import 'package:vlink_mobile/features/customer_request/data/request_repository.dart';
import 'package:vlink_mobile/features/mechanic_onboarding/data/mechanic_repository.dart';

/// M13 Rate card editor: fixed-price band-validated inputs + quote toggles.
class RateCardScreen extends ConsumerStatefulWidget {
  const RateCardScreen({super.key});

  @override
  ConsumerState<RateCardScreen> createState() => _RateCardScreenState();
}

class _RateCardScreenState extends ConsumerState<RateCardScreen> {
  VehicleType _selectedType = VehicleType.bike;
  List<RateCardEntry> _entries = const [];
  bool _loading = true;
  final Map<int, TextEditingController> _priceCtrls = {};
  final Map<int, bool> _activeFlags = {};

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  @override
  void dispose() {
    for (final c in _priceCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final repo = ref.read(mechanicRepositoryProvider);
    final uid = ref.read(sessionControllerProvider).profile?.id;
    if (repo == null || uid == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    final res = await repo.fetchRateCard(uid);
    if (!mounted) return;
    res.when(
      ok: (rows) {
        _entries = rows;
        _syncInputsForType();
        setState(() => _loading = false);
      },
      err: (_) => setState(() => _loading = false),
    );
  }

  void _syncInputsForType() {
    for (final c in _priceCtrls.values) {
      c.dispose();
    }
    _priceCtrls.clear();
    _activeFlags.clear();
    for (final e in _entries.where((x) => x.vehicleType == _selectedType)) {
      _activeFlags[e.serviceId] = e.isActive;
      if (e.price != null) {
        _priceCtrls[e.serviceId] = TextEditingController(
          text: e.price!.toStringAsFixed(0),
        );
      }
    }
  }

  Future<void> _saveService(ServiceItem service, ServicePriceBand? band) async {
    final l10n = VLinkLocalizations.of(context);
    final repo = ref.read(mechanicRepositoryProvider);
    final uid = ref.read(sessionControllerProvider).profile?.id;
    if (repo == null || uid == null) return;

    final isActive = _activeFlags[service.id] ?? false;
    double? price;
    if (!service.requiresQuote && isActive) {
      price = double.tryParse(_priceCtrls[service.id]?.text.trim() ?? '');
      if (price == null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.errPriceRequired)));
        return;
      }
      if (band != null && (price < band.minPrice || price > band.maxPrice)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.errPriceOutOfBand(
                ' (${VLinkFormatters.inr(band.minPrice)} - ${VLinkFormatters.inr(band.maxPrice)})',
              ),
            ),
          ),
        );
        return;
      }
    }

    final res = await repo.upsertRateCardEntry(
      mechanicId: uid,
      serviceId: service.id,
      vehicleType: _selectedType,
      price: price,
      isActive: isActive,
    );
    if (!mounted) return;
    res.when(
      ok: (_) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.rateCardSaved)));
        _load();
      },
      err: (err) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(localizeAppError(err, l10n))));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = VLinkLocalizations.of(context);
    final colors = context.vlinkColors;
    final servicesAsync = ref.watch(catalogServicesProvider);
    final bands = ref.watch(priceBandsProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.rateCardTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const VOverline('Vehicle pricing', icon: Icons.tune_outlined),
                const SizedBox(height: 10),
                SegmentedButton<VehicleType>(
              segments: [
                ButtonSegment(
                  value: VehicleType.bike,
                  icon: const Icon(Icons.two_wheeler),
                  label: Text(l10n.vehicleBike),
                ),
                ButtonSegment(
                  value: VehicleType.car,
                  icon: const Icon(Icons.directions_car),
                  label: Text(l10n.vehicleCar),
                ),
              ],
              selected: {_selectedType},
              onSelectionChanged: (s) {
                setState(() {
                  _selectedType = s.first;
                  _syncInputsForType();
                });
              },
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? Center(
                    child: CircularProgressIndicator(color: colors.brandDeep),
                  )
                : servicesAsync.when(
                    loading: () => Center(
                      child: CircularProgressIndicator(color: colors.brandDeep),
                    ),
                    error: (err, _) => ErrorState(
                      message: localizeAppError(
                        AppError.fromException(err),
                        l10n,
                      ),
                    ),
                    data: (services) => ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: services.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final svc = services[index];
                        ServicePriceBand? band;
                        for (final b in bands) {
                          if (b.serviceId == svc.id &&
                              b.vehicleType == _selectedType) {
                            band = b;
                            break;
                          }
                        }
                        final ctrl = _priceCtrls.putIfAbsent(
                          svc.id,
                          TextEditingController.new,
                        );
                        final active = _activeFlags[svc.id] ?? false;

                        return VCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(svc.name),
                                subtitle: Text(
                                  svc.requiresQuote
                                      ? l10n.quoteAfterInspection
                                      : (band != null
                                            ? l10n.allowedRangeHint(
                                                VLinkFormatters.inr(
                                                  band.minPrice,
                                                ),
                                                VLinkFormatters.inr(
                                                  band.maxPrice,
                                                ),
                                              )
                                            : l10n.errPriceBandNotConfigured),
                                ),
                                value: active,
                                onChanged: (val) {
                                  setState(() => _activeFlags[svc.id] = val);
                                  if (svc.requiresQuote || !val) {
                                    _saveService(svc, band);
                                  }
                                },
                              ),
                              if (!svc.requiresQuote && active) ...[
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: ctrl,
                                        keyboardType: TextInputType.number,
                                        decoration: InputDecoration(
                                          prefixText: '₹ ',
                                          labelText: svc.name,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    VButton(
                                      expand: false,
                                      kind: VButtonKind.primary,
                                      onPressed: () => _saveService(svc, band),
                                      label: l10n.save,
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
