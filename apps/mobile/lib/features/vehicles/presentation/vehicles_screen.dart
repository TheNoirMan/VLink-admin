import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/supabase/supabase_provider.dart';
import 'package:vlink_mobile/features/vehicles/data/vehicle_repository.dart';

/// C5 Vehicles CRUD screen.
class VehiclesScreen extends ConsumerStatefulWidget {
  const VehiclesScreen({super.key, this.onVehicleSelected});

  final ValueChanged<Vehicle>? onVehicleSelected;

  @override
  ConsumerState<VehiclesScreen> createState() => _VehiclesScreenState();
}

class _VehiclesScreenState extends ConsumerState<VehiclesScreen> {
  Future<void> _openEditor([Vehicle? existing]) async {
    final saved = await showModalBottomSheet<Vehicle>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _VehicleEditorSheet(existing: existing),
    );
    if (saved != null) {
      ref.invalidate(myVehiclesProvider);
      if (widget.onVehicleSelected != null && mounted) {
        widget.onVehicleSelected!(saved);
      }
    }
  }

  Future<void> _deleteVehicle(Vehicle vehicle) async {
    final l10n = VLinkLocalizations.of(context);
    final ok = await showConfirmDialog(
      context,
      title: l10n.deleteVehicle,
      message: l10n.deleteVehicleConfirm,
      confirmLabel: l10n.delete,
      destructive: true,
    );
    if (!ok || !mounted) return;
    final repo = ref.read(vehicleRepositoryProvider);
    if (repo == null) return;
    final res = await repo.deleteVehicle(vehicle.id);
    if (!mounted) return;
    res.when(
      ok: (_) => ref.invalidate(myVehiclesProvider),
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
    final vehiclesAsync = ref.watch(myVehiclesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.vehiclesTitle)),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: colors.brand,
        foregroundColor: colors.brandInk,
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add),
        label: Text(l10n.addVehicle),
      ),
      body: vehiclesAsync.when(
        loading: () =>
            Center(child: CircularProgressIndicator(color: colors.brandDeep)),
        error: (err, _) => ErrorState(
          message: localizeAppError(AppError.fromException(err), l10n),
          onRetry: () => ref.invalidate(myVehiclesProvider),
        ),
        data: (vehicles) {
          if (vehicles.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: VCard(
                child: VEmptyState(
                  icon: Icons.directions_car_outlined,
                  title: l10n.noVehiclesTitle,
                  message: l10n.noVehiclesSubtitle,
                  action: VButton(
                    label: l10n.addVehicle,
                    icon: Icons.add,
                    onPressed: () => _openEditor(),
                  ),
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: vehicles.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final v = vehicles[index];
              return VCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: colors.brandTint,
                    child: Icon(
                      v.type == VehicleType.bike
                          ? Icons.two_wheeler
                          : Icons.directions_car,
                      color: colors.brandDeep,
                    ),
                  ),
                  title: Text(v.displayLabel),
                  subtitle: Text(
                    v.type == VehicleType.bike
                        ? l10n.vehicleBike
                        : l10n.vehicleCar,
                  ),
                  onTap: widget.onVehicleSelected != null
                      ? () => widget.onVehicleSelected!(v)
                      : () => _openEditor(v),
                  trailing: PopupMenuButton<String>(
                    onSelected: (action) {
                      if (action == 'edit') _openEditor(v);
                      if (action == 'delete') _deleteVehicle(v);
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text(l10n.editVehicle),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(l10n.deleteVehicle),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _VehicleEditorSheet extends ConsumerStatefulWidget {
  const _VehicleEditorSheet({this.existing});

  final Vehicle? existing;

  @override
  ConsumerState<_VehicleEditorSheet> createState() =>
      _VehicleEditorSheetState();
}

class _VehicleEditorSheetState extends ConsumerState<_VehicleEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late VehicleType _type;
  late final TextEditingController _makeCtrl;
  late final TextEditingController _modelCtrl;
  late final TextEditingController _regCtrl;
  bool _saving = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _type = widget.existing?.type ?? VehicleType.bike;
    _makeCtrl = TextEditingController(text: widget.existing?.make ?? '');
    _modelCtrl = TextEditingController(text: widget.existing?.model ?? '');
    _regCtrl = TextEditingController(text: widget.existing?.regNumber ?? '');
  }

  @override
  void dispose() {
    _makeCtrl.dispose();
    _modelCtrl.dispose();
    _regCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) return;
    final repo = ref.read(vehicleRepositoryProvider);
    final userId = ref.read(supabaseClientProvider)?.auth.currentUser?.id;
    if (repo == null || userId == null) return;

    setState(() {
      _saving = true;
      _errorText = null;
    });

    final Result<Vehicle> res;
    if (widget.existing == null) {
      res = await repo.createVehicle(
        ownerId: userId,
        type: _type,
        make: _makeCtrl.text,
        model: _modelCtrl.text,
        regNumber: _regCtrl.text,
      );
    } else {
      res = await repo.updateVehicle(
        id: widget.existing!.id,
        type: _type,
        make: _makeCtrl.text,
        model: _modelCtrl.text,
        regNumber: _regCtrl.text,
      );
    }

    if (!mounted) return;
    res.when(
      ok: (v) => Navigator.of(context).pop(v),
      err: (err) {
        final l10n = VLinkLocalizations.of(context);
        setState(() {
          _saving = false;
          _errorText = localizeAppError(err, l10n);
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = VLinkLocalizations.of(context);
    final colors = context.vlinkColors;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.existing == null ? l10n.addVehicle : l10n.editVehicle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.vehicleTypeLabel,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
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
                selected: {_type},
                onSelectionChanged: (sel) => setState(() => _type = sel.first),
              ),
              const SizedBox(height: 14),
              LabeledTextField(
                label: l10n.makeLabel,
                controller: _makeCtrl,
                hintText: l10n.makeHint,
                textInputAction: TextInputAction.next,
                validator: (v) =>
                    (v?.trim().isEmpty ?? true) ? l10n.makeHint : null,
              ),
              const SizedBox(height: 12),
              LabeledTextField(
                label: l10n.modelLabel,
                controller: _modelCtrl,
                hintText: l10n.modelHint,
                textInputAction: TextInputAction.next,
                validator: (v) =>
                    (v?.trim().isEmpty ?? true) ? l10n.modelHint : null,
              ),
              const SizedBox(height: 12),
              LabeledTextField(
                label: l10n.regNumberLabel,
                controller: _regCtrl,
                hintText: l10n.regNumberHint,
                textInputAction: TextInputAction.done,
                validator: (v) =>
                    (v?.trim().length ?? 0) < 4 ? l10n.regNumberHint : null,
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 12),
                Text(_errorText!, style: TextStyle(color: colors.error)),
              ],
              const SizedBox(height: 20),
              PrimaryButton(
                label: l10n.save,
                isLoading: _saving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
