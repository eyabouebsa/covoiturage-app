import 'package:flutter/material.dart';
import 'package:covoiturage_app/lib/theme/app_theme.dart';

/// Temporary stand-in for the 12 CDC screens not built yet.
/// `owner` tells teammates who connects the real logic.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title, required this.owner});

  final String title;
  final String owner;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(Gap.l),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.construction_rounded,
                  size: 48, color: AppColors.muted),
              const SizedBox(height: Gap.m),
              Text('Écran à construire', style: text.titleMedium),
              const SizedBox(height: Gap.s),
              Text('Logique : $owner', style: text.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
