import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' hide ImageSource;
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/auth/session_controller.dart';
import 'package:vlink_mobile/core/location/location_service.dart';
import 'package:vlink_mobile/core/maps/mapbox_rest_service.dart';
import 'package:vlink_mobile/core/media/image_upload_service.dart';
import 'package:vlink_mobile/core/router/app_router.dart';
import 'package:vlink_mobile/core/supabase/supabase_provider.dart';
import 'package:vlink_mobile/features/customer_request/data/request_repository.dart';
import 'package:vlink_mobile/features/vehicles/data/vehicle_repository.dart';
import 'package:vlink_mobile/features/vehicles/presentation/vehicles_screen.dart';

/// C6 4-step request flow: Vehicle -> Service -> Confirm Pin -> Review & Send.
class RequestFlowScreen extends ConsumerStatefulWidget {
  const RequestFlowScreen({super.key, this.initialPoint});

  final GeoPoint? initialPoint;

  @override
  ConsumerState<RequestFlowScreen> createState() => _RequestFlowScreenState();
}

class _RequestFlowScreenState extends ConsumerState<RequestFlowScreen> {
  int _step = 0;
  Vehicle? _selectedVehicle;
  ServiceItem? _selectedService;
  late GeoPoint _pin;
  String _address = '';
  bool _loadingAddress = false;
  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _noteCtrl = TextEditingController();
  Timer? _searchDebounce;
  List<GeocodeSuggestion> _suggestions = const [];
  CompressedPhoto? _photo;
  bool _submitting = false;
  String? _submitError;
  MapboxMap? _mapboxMap;
  final ViewportController _viewportController = ViewportController();

  @override
  void initState() {
    super.initState();
    _pin = widget.initialPoint ?? LocationService.defaultFallbackChennai;
    Future.microtask(() async {
      if (widget.initialPoint == null) {
        final loc = await ref
            .read(locationServiceProvider)
            .getCurrentOrFallback();
        if (!mounted) return;
        setState(() => _pin = loc.point);
        _moveCameraTo(_pin);
      }
      await _reverseGeocode(_pin);
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchCtrl.dispose();
    _noteCtrl.dispose();
    _viewportController.dispose();
    super.dispose();
  }

  void _moveCameraTo(GeoPoint point) {
    _viewportController.moveTo(
      CameraViewportState(
        center: Point(coordinates: Position(point.lng, point.lat)),
        zoom: 15.5,
      ),
    );
  }

  Future<void> _reverseGeocode(GeoPoint point) async {
    setState(() => _loadingAddress = true);
    final addr = await ref
        .read(mapboxRestServiceProvider)
        .reverseGeocode(point);
    if (!mounted) return;
    setState(() {
      _address = addr;
      _loadingAddress = false;
    });
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    if (value.trim().length < 3) {
      setState(() => _suggestions = const []);
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 400), () async {
      final hits = await ref
          .read(mapboxRestServiceProvider)
          .searchAddress(value, proximity: _pin);
      if (mounted) setState(() => _suggestions = hits);
    });
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final l10n = VLinkLocalizations.of(context);
    final res = await ref
        .read(imageUploadServiceProvider)
        .pickAndCompress(source: source);
    if (!mounted) return;
    res.when(
      ok: (photo) {
        if (photo != null) setState(() => _photo = photo);
      },
      err: (e) {
        final msg = e.code == 'photo_too_large'
            ? l10n.photoTooLargeError
            : localizeAppError(e, l10n);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(msg)));
      },
    );
  }

  Future<void> _submit() async {
    if (_submitting || _selectedVehicle == null || _selectedService == null) {
      return;
    }
    final client = ref.read(supabaseClientProvider);
    final repo = ref.read(requestRepositoryProvider);
    final userId = client?.auth.currentUser?.id;
    if (client == null || repo == null || userId == null) return;

    setState(() {
      _submitting = true;
      _submitError = null;
    });

    String? photoPath;
    if (_photo != null) {
      final up = await ref
          .read(imageUploadServiceProvider)
          .uploadBytes(
            client: client,
            bucket: 'issue-photos',
            userId: userId,
            bytes: _photo!.bytes,
          );
      final failed = up.when(
        ok: (path) {
          photoPath = path;
          return null;
        },
        err: (e) => e,
      );
      if (failed != null) {
        if (!mounted) return;
        setState(() {
          _submitting = false;
          _submitError = localizeAppError(
            failed,
            VLinkLocalizations.of(context),
          );
        });
        return;
      }
    }

    final result = await repo.requestJob(
      vehicleId: _selectedVehicle!.id,
      serviceId: _selectedService!.id,
      lat: _pin.lat,
      lng: _pin.lng,
      address: _address,
      note: _noteCtrl.text,
      photoPath: photoPath,
    );

    if (!mounted) return;
    await result.when(
      ok: (jobId) async {
        await ref.read(sessionControllerProvider.notifier).refresh();
        if (!mounted) return;
        context.go('/customer/searching/$jobId');
      },
      err: (err) async {
        setState(() {
          _submitting = false;
          _submitError = localizeAppError(err, VLinkLocalizations.of(context));
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = VLinkLocalizations.of(context);
    final colors = context.vlinkColors;
    final vehiclesAsync = ref.watch(myVehiclesProvider);
    final servicesAsync = ref.watch(catalogServicesProvider);
    final bandsAsync = ref.watch(priceBandsProvider);
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();

    final stepTitles = [
      l10n.stepChooseVehicle,
      l10n.stepChooseService,
      l10n.stepConfirmPin,
      l10n.stepReviewSend,
    ];

    final canNext = switch (_step) {
      0 => _selectedVehicle != null,
      1 => _selectedService != null,
      2 => _address.isNotEmpty || !_loadingAddress,
      _ => true,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.requestHelpTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.stepCounter(_step + 1, 4),
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: colors.brandDeep),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    stepTitles[_step],
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (var index = 0; index < 4; index++)
                        Expanded(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            height: 6,
                            margin: EdgeInsets.only(right: index == 3 ? 0 : 6),
                            decoration: BoxDecoration(
                              color: index <= _step
                                  ? colors.brandDeep
                                  : colors.brand.withAlpha(70),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: KeyedSubtree(
                  key: ValueKey(_step),
                  child: switch (_step) {
                    0 => _buildVehicleStep(l10n, colors, vehiclesAsync),
                    1 => _buildServiceStep(l10n, colors, servicesAsync, bandsAsync.value ?? const []),
                    2 => _buildPinStep(l10n, colors),
                    _ => _buildReviewStep(l10n, colors, settings, bandsAsync.value ?? const []),
                  },
                ),
              ),
            ),
            Material(
              elevation: 10,
              color: Theme.of(context).colorScheme.surface,
              child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (_step > 0) ...[
                    Expanded(
                      child: SecondaryButton(
                        label: l10n.backStep,
                        onPressed: _submitting
                            ? null
                            : () => setState(() => _step--),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: 2,
                    child: _step < 3
                        ? PrimaryButton(
                            label: l10n.nextStep,
                            onPressed: canNext
                                ? () => setState(() => _step++)
                                : null,
                          )
                        : PrimaryButton(
                            label: l10n.sendRequest,
                            isLoading: _submitting,
                            onPressed: _submit,
                          ),
                  ),
                ],
              ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleStep(
    VLinkLocalizations l10n,
    VLinkColors colors,
    AsyncValue<List<Vehicle>> vehiclesAsync,
  ) {
    return vehiclesAsync.when(
      loading: () =>
          Center(child: CircularProgressIndicator(color: colors.brandDeep)),
      error: (err, _) => ErrorState(
        message: localizeAppError(AppError.fromException(err), l10n),
        onRetry: () => ref.invalidate(myVehiclesProvider),
      ),
      data: (vehicles) {
        if (vehicles.isEmpty) {
          return EmptyState(
            icon: Icons.directions_car_outlined,
            title: l10n.noVehiclesTitle,
            subtitle: l10n.noVehiclesSubtitle,
            action: PrimaryButton(
              label: l10n.addVehicle,
              onPressed: () async {
                await Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => VehiclesScreen(
                      onVehicleSelected: (v) {
                        Navigator.of(context).pop();
                        setState(() => _selectedVehicle = v);
                      },
                    ),
                  ),
                );
                ref.invalidate(myVehiclesProvider);
              },
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final v in vehicles) ...[
              InfoCard(
                color: _selectedVehicle?.id == v.id
                    ? colors.brand.withAlpha(65)
                    : null,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    v.type == VehicleType.bike
                        ? Icons.two_wheeler
                        : Icons.directions_car,
                    color: colors.brandDeep,
                  ),
                  title: Text(v.displayLabel),
                  trailing: _selectedVehicle?.id == v.id
                      ? Icon(Icons.check_circle, color: colors.brandDeep)
                      : null,
                  onTap: () => setState(() => _selectedVehicle = v),
                ),
              ),
              const SizedBox(height: 10),
            ],
            SecondaryButton(
              label: l10n.manageVehicles,
              icon: Icons.edit_outlined,
              onPressed: () => context.push(AppRoutes.vehicles),
            ),
          ],
        );
      },
    );
  }

  Widget _buildServiceStep(
    VLinkLocalizations l10n,
    VLinkColors colors,
    AsyncValue<List<ServiceItem>> servicesAsync,
    List<ServicePriceBand> bands,
  ) {
    return servicesAsync.when(
      loading: () =>
          Center(child: CircularProgressIndicator(color: colors.brandDeep)),
      error: (err, _) => ErrorState(
        message: localizeAppError(AppError.fromException(err), l10n),
        onRetry: () => ref.invalidate(catalogServicesProvider),
      ),
      data: (services) {
        final vType = _selectedVehicle?.type ?? VehicleType.bike;
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: services.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final svc = services[index];
            ServicePriceBand? band;
            for (final b in bands) {
              if (b.serviceId == svc.id && b.vehicleType == vType) {
                band = b;
                break;
              }
            }
            final priceSubtitle = svc.requiresQuote
                ? l10n.quoteAfterInspection
                : (band != null
                      ? l10n.usuallyRange(
                          VLinkFormatters.inr(band.minPrice),
                          VLinkFormatters.inr(band.maxPrice),
                        )
                      : (svc.description ?? ''));
            final selected = _selectedService?.id == svc.id;
            return InfoCard(
              color: selected ? colors.brand.withAlpha(65) : null,
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  svc.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                subtitle: Text(priceSubtitle),
                trailing: selected
                    ? Icon(Icons.check_circle, color: colors.brandDeep)
                    : const Icon(Icons.chevron_right),
                onTap: () => setState(() => _selectedService = svc),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPinStep(VLinkLocalizations l10n, VLinkColors colors) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _searchCtrl,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: l10n.searchAddressHint,
              prefixIcon: const Icon(Icons.search),
            ),
          ),
          if (_suggestions.isNotEmpty)
            Card(
              margin: const EdgeInsets.only(top: 6),
              child: Column(
                children: [
                  for (final s in _suggestions)
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.place_outlined),
                      title: Text(s.placeName),
                      onTap: () {
                        setState(() {
                          _pin = s.point;
                          _address = s.placeName;
                          _suggestions = const [];
                          _searchCtrl.text = s.placeName;
                        });
                        _moveCameraTo(s.point);
                      },
                    ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          SizedBox(
            height: 220,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (EnvConfig.hasMapboxToken)
                    MapWidget(
                      styleUri: EnvConfig.mapboxStyleUrl,
                      viewport: CameraViewportState(
                        center: Point(
                          coordinates: Position(_pin.lng, _pin.lat),
                        ),
                        zoom: 15.5,
                      ),
                      viewportController: _viewportController,
                      onMapCreated: (map) => _mapboxMap = map,
                      onMapIdleListener: (_) async {
                        final cam = await _mapboxMap?.getCameraState();
                        final coords = cam?.center.coordinates;
                        if (coords == null) return;
                        final moved = GeoPoint(
                          coords.lat.toDouble(),
                          coords.lng.toDouble(),
                        );
                        if ((moved.lat - _pin.lat).abs() > 1e-5 ||
                            (moved.lng - _pin.lng).abs() > 1e-5) {
                          _pin = moved;
                          unawaited(_reverseGeocode(moved));
                        }
                      },
                    )
                  else
                    Container(
                      color: colors.brand.withAlpha(45),
                      alignment: Alignment.center,
                      child: Text(
                        '${_pin.lat.toStringAsFixed(4)}, ${_pin.lng.toStringAsFixed(4)}',
                      ),
                    ),
                  IgnorePointer(
                    child: Icon(
                      Icons.location_pin,
                      size: 44,
                      color: colors.brandDeeper,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.selectedAddressLabel,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 4),
          Text(
            _loadingAddress ? l10n.fetchingAddress : _address,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          LabeledTextField(
            label: l10n.landmarkNoteLabel,
            controller: _noteCtrl,
            hintText: l10n.landmarkNoteHint,
          ),
          const SizedBox(height: 12),
          if (_photo == null)
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _pickPhoto(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: Text(l10n.addIssuePhoto),
                ),
                OutlinedButton.icon(
                  onPressed: () => _pickPhoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(l10n.photoAttached),
                ),
              ],
            )
          else
            InfoCard(
              child: Row(
                children: [
                  Image.memory(
                    _photo!.bytes,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(_photo!.previewName)),
                  IconButton(
                    tooltip: l10n.removePhoto,
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() => _photo = null),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildReviewStep(
    VLinkLocalizations l10n,
    VLinkColors colors,
    AppSettings settings,
    List<ServicePriceBand> bands,
  ) {
    final feeEstimate = VLinkFormatters.inr(settings.estimateCancelFee());
    final selectedBand = bands.where(
      (band) =>
          band.serviceId == _selectedService?.id &&
          band.vehicleType == _selectedVehicle?.type,
    );
    final priceText = _selectedService?.requiresQuote == true
        ? l10n.quoteAfterInspection
        : selectedBand.isEmpty
        ? l10n.quoteAfterInspection
        : '${VLinkFormatters.inr(selectedBand.first.minPrice)}–'
            '${VLinkFormatters.inr(selectedBand.first.maxPrice)}';
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        InfoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _selectedVehicle?.displayLabel ?? '',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                _selectedService?.name ?? '',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 6),
              Text(_address, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 10),
              VLinkStatusBanner(
                label: 'Estimated service price',
                message: priceText,
                icon: Icons.payments_outlined,
                color: colors.brandDeep,
              ),
              if (_noteCtrl.text.trim().isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  _noteCtrl.text.trim(),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        InfoCard(
          color: colors.brand.withAlpha(45),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: colors.brandDeeper),
              const SizedBox(width: 10),
              Expanded(child: Text(l10n.cancelFeeNotice(feeEstimate))),
            ],
          ),
        ),
        if (_submitError != null) ...[
          const SizedBox(height: 12),
          InfoCard(
            color: colors.error.withAlpha(24),
            child: Text(_submitError!, style: TextStyle(color: colors.error)),
          ),
        ],
      ],
    );
  }
}
