import 'package:flutter/material.dart';

import 'reference_tokens.dart';

// ---------------------------------------------------------------------------
// Layout
// ---------------------------------------------------------------------------

/// Standard screen: back arrow + title + scrolling content (+ optional bottom nav).
class VScaffold extends StatelessWidget {
  const VScaffold({
    super.key,
    required this.title,
    required this.children,
    this.actions = const [],
    this.bottom,
    this.showBack = true,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 24),
  });

  final String title;
  final List<Widget> children;
  final List<Widget> actions;
  final Widget? bottom;
  final bool showBack;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: showBack,
        leading: showBack ? const BackButton() : null,
        title: Text(title),
        actions: actions,
      ),
      body: SafeArea(
        child: ListView(padding: padding, children: children),
      ),
      bottomNavigationBar: bottom,
    );
  }
}

/// White rounded card with a thin border (the old app's main surface).
class VCard extends StatelessWidget {
  const VCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.onTap,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: color ?? cs.surfaceContainerLowest,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(VRadii.card),
        side: BorderSide(color: borderColor ?? cs.outlineVariant, width: 1.2),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Large, self-signifying action tile for the primary decision on a screen.
/// The icon container, title, supporting label, and selected surface make the
/// affordance clear without relying on colour alone.
class VActionTile extends StatelessWidget {
  const VActionTile({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.subtitle,
    this.emphasized = false,
  });

  final String label;
  final String? subtitle;
  final IconData icon;
  final VoidCallback? onTap;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final foreground = emphasized ? cs.onSecondary : cs.onSurface;
    return Material(
      color: emphasized ? cs.secondary : cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(VRadii.card),
        side: BorderSide(
          color: emphasized ? Colors.transparent : cs.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 28, color: foreground),
              const Spacer(),
              Text(
                label,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: foreground, fontWeight: FontWeight.w800),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: foreground),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Section overline: small icon + SPACED UPPERCASE label in the primary colour.
class VOverline extends StatelessWidget {
  const VOverline(this.text, {super.key, this.icon});
  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20, color: cs.primary),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            text.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ),
      ],
    );
  }
}

class VSectionTitle extends StatelessWidget {
  const VSectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.titleMedium),
          ),
          // ignore: use_null_aware_elements
          if (trailing case final widget?) widget,
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Buttons
// ---------------------------------------------------------------------------

enum VButtonKind { primary, accent, outline, danger }

class VButton extends StatelessWidget {
  const VButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.kind = VButtonKind.primary,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final VButtonKind kind;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final size = Size(expand ? double.infinity : 0, 56);
    const shape = StadiumBorder();
    final textStyle = Theme.of(context).textTheme.labelLarge;
    final VoidCallback? tap = loading ? null : onPressed;

    final Widget content = loading
        ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.4),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: 8),
              ],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );

    switch (kind) {
      case VButtonKind.primary:
        return FilledButton(
          onPressed: tap,
          style: FilledButton.styleFrom(
            minimumSize: size,
            shape: shape,
            backgroundColor: cs.primary,
            foregroundColor: cs.onPrimary,
            textStyle: textStyle,
          ),
          child: content,
        );
      case VButtonKind.accent:
        return FilledButton(
          onPressed: tap,
          style: FilledButton.styleFrom(
            minimumSize: size,
            shape: shape,
            backgroundColor: cs.secondary,
            foregroundColor: cs.onSecondary,
            textStyle: textStyle,
          ),
          child: content,
        );
      case VButtonKind.outline:
        return OutlinedButton(
          onPressed: tap,
          style: OutlinedButton.styleFrom(
            minimumSize: size,
            shape: shape,
            foregroundColor: cs.onSurface,
            side: BorderSide(color: cs.outlineVariant, width: 1.4),
            textStyle: textStyle,
          ),
          child: content,
        );
      case VButtonKind.danger:
        return OutlinedButton(
          onPressed: tap,
          style: OutlinedButton.styleFrom(
            minimumSize: size,
            shape: shape,
            foregroundColor: cs.error,
            side: BorderSide(color: cs.outlineVariant, width: 1.4),
            textStyle: textStyle,
          ),
          child: content,
        );
    }
  }
}

/// Round outlined icon button (bell, refresh, map controls). 48 dp minimum.
class VIconButton extends StatelessWidget {
  const VIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.badge = false,
    this.filled = false,
    this.size = 52,
  });

  final IconData icon;
  final String label; // read by screen readers
  final VoidCallback? onPressed;
  final bool badge;
  final bool filled;
  final double size;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: label,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: filled ? cs.surfaceContainerLowest : Colors.transparent,
            shape: CircleBorder(
              side: BorderSide(color: cs.outlineVariant, width: 1.4),
            ),
            elevation: filled ? 2 : 0,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: SizedBox(
                width: size,
                height: size,
                child: Icon(icon, color: cs.onSurface),
              ),
            ),
          ),
          if (badge)
            Positioned(
              right: 4,
              top: 4,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: cs.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: cs.surface, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// List rows
// ---------------------------------------------------------------------------

/// Group of rows inside one card, with inset dividers (Profile, Settings).
class VListGroup extends StatelessWidget {
  const VListGroup({
    super.key,
    this.overline,
    this.overlineIcon,
    required this.children,
  });
  final String? overline;
  final IconData? overlineIcon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      rows.add(children[i]);
      if (i != children.length - 1) {
        rows.add(const Divider(indent: 64, endIndent: 16));
      }
    }
    return VCard(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (overline != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: VOverline(overline!, icon: overlineIcon),
            ),
          ...rows,
        ],
      ),
    );
  }
}

class VNavTile extends StatelessWidget {
  const VNavTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final color = destructive ? cs.error : cs.primary;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: tt.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: destructive ? cs.error : cs.onSurface,
                      ),
                    ),
                    if (subtitle != null) Text(subtitle!, style: tt.bodyMedium),
                  ],
                ),
              ),
              trailing ??
                  (onTap == null
                      ? const SizedBox.shrink()
                      : Icon(Icons.chevron_right, color: cs.onSurfaceVariant)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Settings row with a switch, in its own card.
class VToggleTile extends StatelessWidget {
  const VToggleTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.asCard = true,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool asCard;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final row = Row(
      children: [
        Icon(icon, color: cs.primary, size: 26),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: tt.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
              if (subtitle != null) Text(subtitle!, style: tt.bodyMedium),
            ],
          ),
        ),
        Switch(value: value, onChanged: onChanged),
      ],
    );
    final padded = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: row,
    );
    return asCard
        ? VCard(padding: const EdgeInsets.fromLTRB(16, 8, 12, 8), child: row)
        : padded;
  }
}

// ---------------------------------------------------------------------------
// Chips, segmented control, status
// ---------------------------------------------------------------------------

class VChoiceChip extends StatelessWidget {
  const VChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.dotColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? cs.secondaryContainer : cs.surfaceContainerHigh,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (dotColor != null) ...[
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ] else if (selected) ...[
                    Icon(Icons.check, size: 20, color: cs.onSecondaryContainer),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pill segmented control (Nearby / Available, All / Completed / Cancelled).
class VSegmented extends StatelessWidget {
  const VSegmented({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
  });
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == index,
                label: labels[i],
                child: Material(
                  color: i == index ? cs.primary : Colors.transparent,
                  shape: const StadiumBorder(),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () => onChanged(i),
                    child: SizedBox(
                      height: 48,
                      child: Center(
                        child: Text(
                          labels[i],
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: i == index ? cs.onPrimary : cs.onSurface,
                              ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

enum VStatus { completed, cancelled, inProgress, pending, info }

/// Status pill: ALWAYS icon + text + colour (never colour alone).
class VStatusChip extends StatelessWidget {
  const VStatusChip(this.status, {super.key, this.label});
  final VStatus status;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    late final Color bg;
    late final Color fg;
    late final IconData icon;
    late final String text;
    switch (status) {
      case VStatus.completed:
        bg = cs.primaryContainer;
        fg = cs.onPrimaryContainer;
        icon = Icons.check_circle_outline;
        text = 'Completed';
      case VStatus.cancelled:
        bg = cs.errorContainer;
        fg = cs.onErrorContainer;
        icon = Icons.cancel_outlined;
        text = 'Cancelled';
      case VStatus.inProgress:
        bg = cs.secondaryContainer;
        fg = cs.onSecondaryContainer;
        icon = Icons.timelapse;
        text = 'In progress';
      case VStatus.pending:
        bg = cs.surfaceContainerHigh;
        fg = cs.onSurface;
        icon = Icons.hourglass_empty;
        text = 'Pending';
      case VStatus.info:
        bg = cs.surfaceContainerHigh;
        fg = cs.onSurface;
        icon = Icons.info_outline;
        text = '';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(VRadii.chip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 6),
          Text(
            label ?? text,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: fg, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom navigation (pill indicator)
// ---------------------------------------------------------------------------

class VNavItem {
  const VNavItem(this.icon, this.label);
  final IconData icon;
  final String label;
}

class VBottomNav extends StatelessWidget {
  const VBottomNav({
    super.key,
    required this.items,
    required this.index,
    required this.onChanged,
  });
  final List<VNavItem> items;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == index,
                    label: items[i].label,
                    child: InkWell(
                      onTap: () => onChanged(i),
                      child: SizedBox(
                        height: 64,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: EdgeInsets.symmetric(
                                horizontal: i == index ? 24 : 0,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: i == index
                                    ? cs.secondary
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Icon(
                                items[i].icon,
                                color: i == index
                                    ? cs.onSecondary
                                    : cs.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              items[i].label,
                              style: tt.bodyMedium?.copyWith(
                                fontWeight: i == index
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: i == index
                                    ? cs.onSurface
                                    : cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// People, forms, empty states, footer
// ---------------------------------------------------------------------------

/// Avatar with initials fallback. (The old app used the offline-car artwork as a
/// default avatar; that artwork is reserved for the "no internet" screen.)
class VAvatar extends StatelessWidget {
  const VAvatar({
    super.key,
    required this.name,
    this.image,
    this.size = 84,
    this.verified = false,
  });
  final String name;
  final ImageProvider? image;
  final double size;
  final bool verified;

  String get _initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: size / 2,
            backgroundColor: cs.secondaryContainer,
            backgroundImage: image,
            child: image == null
                ? Text(
                    _initials,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontSize: size * 0.34),
                  )
                : null,
          ),
          if (verified)
            Positioned(
              right: -2,
              bottom: -2,
              child: Semantics(
                label: 'Verified',
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.verified,
                    color: cs.primary,
                    size: size * 0.3,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Outlined text field: round corners, floating label, optional prefix icon.
class VField extends StatelessWidget {
  const VField({
    super.key,
    required this.label,
    this.initialValue,
    this.icon,
    this.hint,
    this.helper,
    this.maxLength,
    this.maxLines = 1,
    this.keyboardType,
    this.onChanged,
  });

  final String label;
  final String? initialValue;
  final IconData? icon;
  final String? hint;
  final String? helper;
  final int? maxLength;
  final int maxLines;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    OutlineInputBorder border(Color c, [double w = 1.4]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(VRadii.field),
      borderSide: BorderSide(color: c, width: w),
    );
    return TextFormField(
      initialValue: initialValue,
      maxLength: maxLength,
      maxLines: maxLines,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: Theme.of(context).textTheme.bodyLarge,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helper,
        prefixIcon: icon == null ? null : Icon(icon),
        filled: true,
        fillColor: cs.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
        border: border(cs.outline),
        enabledBorder: border(cs.outline),
        focusedBorder: border(cs.primary, 2),
        errorBorder: border(cs.error),
        focusedErrorBorder: border(cs.error, 2),
      ),
    );
  }
}

class VEmptyState extends StatelessWidget {
  const VEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });
  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: cs.secondaryContainer,
            child: Icon(icon, size: 36, color: cs.primary),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          if (message != null) ...[
            const SizedBox(height: 8),
            Text(
              message!,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
          if (action != null) ...[const SizedBox(height: 20), action!],
        ],
      ),
    );
  }
}

/// "Made in India" footer (kept from the old app).
class VBrandFooter extends StatelessWidget {
  const VBrandFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final bold = tt.bodyLarge?.copyWith(fontWeight: FontWeight.w800);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          const Text('\u{1F1EE}\u{1F1F3}', style: TextStyle(fontSize: 34)),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              style: tt.bodyLarge?.copyWith(color: tt.bodyMedium?.color),
              children: [
                const TextSpan(text: 'Made in '),
                TextSpan(text: 'India', style: bold),
                const TextSpan(text: ' to change the '),
                TextSpan(text: 'world', style: bold),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(
              style: tt.bodyLarge?.copyWith(color: tt.bodyMedium?.color),
              children: [
                TextSpan(text: '\u0B89\u0BB2\u0B95\u0BC8 ', style: bold),
                const TextSpan(text: '\u0BAE\u0BBE\u0BB1\u0BCD\u0BB1, '),
                TextSpan(
                  text: '\u0B87\u0BA8\u0BCD\u0BA4\u0BBF\u0BAF\u0BBE\u0BB5\u0BBF\u0BB2\u0BCD ',
                  style: bold,
                ),
                const TextSpan(
                  text: '\u0B89\u0BB0\u0BC1\u0BB5\u0BBE\u0BA9\u0BA4\u0BC1',
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Map stand-ins (replace the placeholder with the real Mapbox MapWidget)
// ---------------------------------------------------------------------------

/// Round marker with a diamond pointer (fuel / EV / mechanic).
class VMapMarker extends StatelessWidget {
  const VMapMarker({
    super.key,
    required this.icon,
    required this.color,
    this.size = 48,
  });
  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [
              BoxShadow(blurRadius: 6, color: Color(0x33000000)),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: size * 0.5),
        ),
        Transform.translate(
          offset: const Offset(0, -2),
          child: Transform.rotate(
            angle: 0.785398,
            child: Container(width: 9, height: 9, color: color),
          ),
        ),
      ],
    );
  }
}

/// Stand-in for the Mapbox map so the screens render without a token.
/// In the real app: swap the body for MapWidget(styleUri: ...) and draw the
/// markers as Mapbox annotations (fuel, EV, verified mechanics, my location).
class VMapPlaceholder extends StatelessWidget {
  const VMapPlaceholder({
    super.key,
    this.showFuel = true,
    this.showEv = true,
    this.showMechanics = true,
  });
  final bool showFuel;
  final bool showEv;
  final bool showMechanics;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      color: cs.surfaceContainerHigh,
      child: Stack(
        children: [
          Center(
            child: Text(
              'Mapbox map goes here',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          if (showFuel)
            const Align(
              alignment: Alignment(0.7, -0.6),
              child: VMapMarker(
                icon: Icons.local_gas_station,
                color: VMarkers.fuel,
              ),
            ),
          if (showFuel)
            const Align(
              alignment: Alignment(-0.5, 0.2),
              child: VMapMarker(
                icon: Icons.local_gas_station,
                color: VMarkers.fuel,
              ),
            ),
          if (showEv)
            const Align(
              alignment: Alignment(-0.35, -0.2),
              child: VMapMarker(icon: Icons.ev_station, color: VMarkers.ev),
            ),
          if (showMechanics)
            Align(
              alignment: const Alignment(0.05, 0.05),
              child: VMapMarker(icon: Icons.build, color: VMarkers.mechanic),
            ),
          Align(
            alignment: const Alignment(0.05, -0.25),
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: cs.surfaceContainerLowest,
                shape: BoxShape.circle,
                border: Border.all(color: cs.primary, width: 7),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Faint brand watermark for the "last service" card. Replace the Text with
/// Image.asset('assets/images/vlink_logo.png') once the logo asset is copied.
class VBrandWatermark extends StatelessWidget {
  const VBrandWatermark({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'VLink',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontSize: 40, color: cs.primary),
        ),
        Text(
          'Powered by Indian Innovation',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}
