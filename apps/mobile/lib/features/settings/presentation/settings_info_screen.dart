import 'package:flutter/material.dart';
import 'package:vlink_core/vlink_core.dart';

class SettingsInfoScreen extends StatelessWidget {
  const SettingsInfoScreen({super.key, required this.title, required this.sections});

  final String title;
  final List<SettingsInfoSection> sections;

  @override
  Widget build(BuildContext context) {
    return VScaffold(
      title: title,
      children: [
        for (final section in sections) ...[
          VSectionTitle(section.title),
          VCard(
            child: Text(
              section.body,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ],
    );
  }
}

class SettingsInfoSection {
  const SettingsInfoSection(this.title, this.body);
  final String title;
  final String body;
}
