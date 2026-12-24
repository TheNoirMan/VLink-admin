import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/auth/session_controller.dart';

/// C3 Complete Profile screen: required full name and 10-digit Indian mobile.
class CompleteProfileScreen extends ConsumerStatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  ConsumerState<CompleteProfileScreen> createState() =>
      _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends ConsumerState<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  bool _saving = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(sessionControllerProvider).profile;
    _nameController = TextEditingController(text: profile?.fullName ?? '');
    _phoneController = TextEditingController(text: profile?.phone ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _saving = true;
      _submitError = null;
    });

    final result = await ref
        .read(sessionControllerProvider.notifier)
        .saveProfile(
          fullName: _nameController.text,
          phone: _phoneController.text,
        );

    if (!mounted) return;
    result.when(
      ok: (_) => setState(() => _saving = false),
      err: (error) {
        final l10n = VLinkLocalizations.of(context);
        setState(() {
          _saving = false;
          _submitError = localizeAppError(error, l10n);
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = VLinkLocalizations.of(context);
    final profile = ref.watch(sessionControllerProvider).profile;
    final colors = context.vlinkColors;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.completeProfileTitle),
        actions: [
          IconButton(
            tooltip: l10n.signOut,
            icon: const Icon(Icons.logout),
            onPressed: () =>
                ref.read(sessionControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      VOverline('Profile details', icon: Icons.person_outline),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          AvatarWithFallback(
                            imageUrl: profile?.avatarUrl,
                            name: _nameController.text.isNotEmpty
                                ? _nameController.text
                                : profile?.fullName,
                            radius: 28,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (profile?.email != null) ...[
                                  Text(
                                    l10n.emailLabel,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge,
                                  ),
                                  Text(
                                    profile!.email!,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.completeProfileSubtitle,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 10),
                      VStatusChip(VStatus.info, label: 'Required to continue'),
                      const SizedBox(height: 20),
                      LabeledTextField(
                        label: l10n.fullNameLabel,
                        controller: _nameController,
                        hintText: l10n.fullNameHint,
                        textInputAction: TextInputAction.next,
                        validator: (val) => VLinkValidators.isValidName(val)
                            ? null
                            : l10n.fullNameRequired,
                      ),
                      const SizedBox(height: 16),
                      LabeledTextField(
                        label: l10n.phoneLabel,
                        controller: _phoneController,
                        hintText: l10n.phoneHint,
                        prefixText: '+91 ',
                        maxLength: 14,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.done,
                        validator: (val) =>
                            VLinkValidators.isValidIndianPhone(val)
                            ? null
                            : l10n.phoneInvalid,
                      ),
                      if (_submitError != null) ...[
                        const SizedBox(height: 16),
                        VCard(
                          color: colors.error.withAlpha(20),
                          child: Row(
                            children: [
                              Icon(Icons.error_outline, color: colors.error),
                              const SizedBox(width: 10),
                              Expanded(child: Text(_submitError!, style: TextStyle(color: colors.error))),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: PrimaryButton(
                label: l10n.saveAndContinue,
                isLoading: _saving,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
