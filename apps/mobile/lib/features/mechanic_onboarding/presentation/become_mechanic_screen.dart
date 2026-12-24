import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/auth/session_controller.dart';
import 'package:vlink_mobile/core/media/image_upload_service.dart';
import 'package:vlink_mobile/core/supabase/supabase_provider.dart';
import 'package:vlink_mobile/features/mechanic_onboarding/data/mechanic_repository.dart';

/// M2 Mechanic application screen (`become_mechanic` + documents & photos).
class BecomeMechanicScreen extends ConsumerStatefulWidget {
  const BecomeMechanicScreen({super.key});

  @override
  ConsumerState<BecomeMechanicScreen> createState() =>
      _BecomeMechanicScreenState();
}

class _BecomeMechanicScreenState extends ConsumerState<BecomeMechanicScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _shopCtrl;
  late final TextEditingController _expCtrl;
  late final TextEditingController _phoneCtrl;
  final Set<VehicleType> _vehicleTypes = {VehicleType.bike};
  double _radiusKm = 10;

  CompressedPhoto? _idDoc;
  CompressedPhoto? _licenseDoc;
  CompressedPhoto? _shopPhoto;
  bool _submitting = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(sessionControllerProvider).profile;
    _shopCtrl = TextEditingController();
    _expCtrl = TextEditingController(text: '3');
    _phoneCtrl = TextEditingController(text: profile?.phone ?? '');
  }

  @override
  void dispose() {
    _shopCtrl.dispose();
    _expCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFile(
    ValueChanged<CompressedPhoto> assign, {
    int maxBytes = ImageUploadService.maxPhotoBytes,
  }) async {
    final res = await ref
        .read(imageUploadServiceProvider)
        .pickAndCompress(source: ImageSource.gallery, maxBytes: maxBytes);
    if (!mounted) return;
    res.when(
      ok: (photo) {
        if (photo != null) setState(() => assign(photo));
      },
      err: (e) {
        final message = e.code == 'photo_too_large'
            ? 'That file is too large. Choose a smaller image (maximum 1 MB).'
            : 'The document could not be selected. Try a JPG or PNG image.';
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      },
    );
  }

  Future<void> _submit() async {
    if (_submitting || !(_formKey.currentState?.validate() ?? false)) return;
    final repo = ref.read(mechanicRepositoryProvider);
    final client = ref.read(supabaseClientProvider);
    final userId = client?.auth.currentUser?.id;
    if (repo == null || client == null || userId == null) return;

    setState(() {
      _submitting = true;
      _errorText = null;
    });

    final exp = int.tryParse(_expCtrl.text.trim()) ?? 1;
    final appRes = await repo.becomeMechanic(
      shopName: _shopCtrl.text,
      experienceYears: exp.clamp(0, 60),
      vehicleTypes: _vehicleTypes.toList(growable: false),
      phone: _phoneCtrl.text,
    );

    final appErr = appRes.when(ok: (_) => null, err: (e) => e);
    if (appErr != null) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorText = localizeAppError(appErr, VLinkLocalizations.of(context));
      });
      return;
    }

    // Update chosen radius on newly created mechanics row.
    await repo.updateMechanicProfile(
      mechanicId: userId,
      serviceRadiusKm: _radiusKm,
    );

    final uploader = ref.read(imageUploadServiceProvider);
    String? uploadError;
    if (_idDoc != null) {
      final up = await uploader.uploadBytes(
        client: client,
        bucket: 'mechanic-documents',
        userId: userId,
        bytes: _idDoc!.bytes,
      );
      await up.when(
        ok: (p) => repo.saveDocumentRow(
          mechanicId: userId,
          docType: 'id_proof',
          storagePath: p,
        ),
        err: (_) async {
          uploadError = 'ID proof upload failed. Try a JPG or PNG under 1 MB.';
        },
      );
    }
    if (_licenseDoc != null) {
      final up = await uploader.uploadBytes(
        client: client,
        bucket: 'mechanic-documents',
        userId: userId,
        bytes: _licenseDoc!.bytes,
      );
      await up.when(
        ok: (p) => repo.saveDocumentRow(
          mechanicId: userId,
          docType: 'license',
          storagePath: p,
        ),
        err: (_) async {
          uploadError = 'Licence upload failed. Try a JPG or PNG under 1 MB.';
        },
      );
    }
    if (_shopPhoto != null) {
      final up = await uploader.uploadBytes(
        client: client,
        bucket: 'mechanic-photos',
        userId: userId,
        bytes: _shopPhoto!.bytes,
      );
      await up.when(
        ok: (p) =>
            repo.savePhotoRow(mechanicId: userId, kind: 'shop', storagePath: p),
        err: (_) async {
          uploadError = 'Shop photo upload failed. Try a JPG or PNG under 500 KB.';
        },
      );
    }

    if (!mounted) return;
    if (uploadError != null) {
      setState(() {
        _submitting = false;
        _errorText = uploadError;
      });
      return;
    }
    await ref.read(sessionControllerProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = VLinkLocalizations.of(context);
    final colors = context.vlinkColors;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.becomeMechanicTitle)),
      bottomNavigationBar: VLinkStickyActionBar(
        label: l10n.submitApplication,
        isLoading: _submitting,
        onPressed: _submit,
        icon: Icons.send_outlined,
        hint: 'Your documents are sent privately for admin review.',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _OnboardingStep(label: 'Profile', active: true),
                    _OnboardingLine(),
                    _OnboardingStep(label: 'Documents', active: true),
                    _OnboardingLine(),
                    _OnboardingStep(label: 'Review', active: false),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.becomeMechanicSubtitle,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 12),
                InfoCard(
                  color: colors.warning.withAlpha(24),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.lock_outline, color: colors.brandDeep),
                      const SizedBox(width: 12),
                      Expanded(child: Text(l10n.becomeMechanicWarning)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                LabeledTextField(
                  label: l10n.shopNameLabel,
                  controller: _shopCtrl,
                  validator: (v) => VLinkValidators.isValidName(v)
                      ? null
                      : l10n.shopNameLabel,
                ),
                const SizedBox(height: 14),
                LabeledTextField(
                  label: l10n.experienceYearsLabel,
                  controller: _expCtrl,
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    final n = int.tryParse(v?.trim() ?? '');
                    return (n == null || n < 0 || n > 60)
                        ? l10n.experienceYearsLabel
                        : null;
                  },
                ),
                const SizedBox(height: 14),
                LabeledTextField(
                  label: l10n.phoneLabel,
                  controller: _phoneCtrl,
                  prefixText: '+91 ',
                  keyboardType: TextInputType.phone,
                  validator: (v) => VLinkValidators.isValidIndianPhone(v)
                      ? null
                      : l10n.phoneInvalid,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.vehicleTypesServed,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: VehicleType.values.map((t) {
                    final selected = _vehicleTypes.contains(t);
                    return FilterChip(
                      selected: selected,
                      label: Text(
                        t == VehicleType.bike
                            ? l10n.vehicleBike
                            : l10n.vehicleCar,
                      ),
                      onSelected: (on) {
                        setState(() {
                          if (on) {
                            _vehicleTypes.add(t);
                          } else if (_vehicleTypes.length > 1) {
                            _vehicleTypes.remove(t);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.serviceRadiusLabel(_radiusKm.round()),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                Slider(
                  min: 2,
                  max: 30,
                  divisions: 28,
                  value: _radiusKm,
                  activeColor: colors.brandDeep,
                  onChanged: (v) => setState(() => _radiusKm = v),
                ),
                const SizedBox(height: 12),
                VLinkSectionHeader(
                  title: l10n.uploadDocumentsTitle,
                  subtitle: 'Clear images are compressed before upload.',
                ),
                const SizedBox(height: 4),
                Text(
                  'Upload clear JPG or PNG images. Identity and licence documents: maximum 1 MB each. Shop photo: maximum 500 KB. Images are compressed before upload and sent privately for admin review.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                VCard(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                    VLinkUploadTile(
                      onPressed: () => _pickFile(
                        (p) => _idDoc = p,
                        maxBytes: ImageUploadService.maxDocBytes,
                      ),
                      selected: _idDoc != null,
                      icon: Icons.badge_outlined,
                      label: 'Identity document',
                      limit: 'JPG or PNG · maximum 1 MB',
                    ),
                    VLinkUploadTile(
                      onPressed: () => _pickFile(
                        (p) => _licenseDoc = p,
                        maxBytes: ImageUploadService.maxDocBytes,
                      ),
                      selected: _licenseDoc != null,
                      icon: Icons.description_outlined,
                      label: 'Licence document',
                      limit: 'JPG or PNG · maximum 1 MB',
                    ),
                    VLinkUploadTile(
                      onPressed: () => _pickFile((p) => _shopPhoto = p),
                      selected: _shopPhoto != null,
                      icon: Icons.storefront_outlined,
                      label: 'Shop photo',
                      limit: 'JPG or PNG · maximum 500 KB',
                    ),
                    ],
                  ),
                ),
                if (_idDoc != null || _licenseDoc != null || _shopPhoto != null) ...[
                  const SizedBox(height: 10),
                  VStatusChip(
                    VStatus.completed,
                    label: '${[_idDoc, _licenseDoc, _shopPhoto].where((file) => file != null).length}/3 files compressed and ready',
                  ),
                ],
                if (_errorText != null) ...[
                  const SizedBox(height: 14),
                  Text(_errorText!, style: TextStyle(color: colors.error)),
                ],
                const SizedBox(height: 88),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingStep extends StatelessWidget {
  const _OnboardingStep({required this.label, required this.active});
  final String label;
  final bool active;
  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          children: [
            Icon(active ? Icons.check_circle : Icons.circle_outlined,
                size: 20,
                color: active
                    ? context.vlinkColors.brandDeep
                    : context.vlinkColors.brandDeep.withAlpha(100)),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      );
}

class _OnboardingLine extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Expanded(
        child: Divider(color: context.vlinkColors.brandDeep.withAlpha(100)),
      );
}
