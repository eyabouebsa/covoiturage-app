import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:covoiturage_app/app/routes.dart';
import 'package:covoiturage_app/providers/trips_provider.dart';
import 'package:covoiturage_app/theme/app_theme.dart';

/// CDC screen 1: search form (départ, destination, date, places)
/// and frequent trips. Search hands the filters to TripsProvider.load().
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _depart = TextEditingController();
  final _arrivee = TextEditingController();
  DateTime? _date;
  int _places = 1;

  static const _frequent = [
    ('Tunis', 'Sousse'),
    ('Sousse', 'Sfax'),
    ('Tunis', 'Djerba'),
    ('Monastir', 'Tunis'),
  ];

  @override
  void dispose() {
    _depart.dispose();
    _arrivee.dispose();
    super.dispose();
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  String get _dateLabel => _date == null
      ? 'Toutes les dates'
      : '${_two(_date!.day)}/${_two(_date!.month)}/${_date!.year}';

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (!mounted) return;
    if (picked != null) setState(() => _date = picked);
  }

  void _search() {
    context.read<TripsProvider>().load(
          depart: _depart.text,
          arrivee: _arrivee.text,
          date: _date,
          places: _places,
        );
    Navigator.pushNamed(context, Routes.results);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Où allez-vous ?'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Profil',
            onPressed: () => Navigator.pushNamed(context, Routes.profile),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(Gap.m),
        children: [
          Container(
            padding: const EdgeInsets.all(Gap.l),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppColors.blue.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _depart,
                  decoration: const InputDecoration(
                    labelText: 'Départ',
                    prefixIcon:
                        Icon(Icons.trip_origin, color: AppColors.blue),
                  ),
                ),
                const SizedBox(height: Gap.m),
                TextField(
                  controller: _arrivee,
                  decoration: const InputDecoration(
                    labelText: 'Destination',
                    prefixIcon:
                        Icon(Icons.place, color: AppColors.terracotta),
                  ),
                ),
                const SizedBox(height: Gap.m),
                OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(_dateLabel),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
                const SizedBox(height: Gap.m),
                Row(
                  children: [
                    Text('Places', style: text.bodyMedium),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed:
                          _places > 1 ? () => setState(() => _places--) : null,
                    ),
                    Text('$_places', style: text.titleMedium),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed:
                          _places < 8 ? () => setState(() => _places++) : null,
                    ),
                  ],
                ),
                const SizedBox(height: Gap.m),
                ElevatedButton(
                  onPressed: _search,
                  child: const Text('Rechercher'),
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.xl),
          Text('Trajets fréquents', style: text.titleMedium),
          const SizedBox(height: Gap.m),
          Wrap(
            spacing: Gap.s,
            runSpacing: Gap.s,
            children: [
              for (final route in _frequent)
                ActionChip(
                  label: Text('${route.$1} → ${route.$2}'),
                  onPressed: () => setState(() {
                    _depart.text = route.$1;
                    _arrivee.text = route.$2;
                  }),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
