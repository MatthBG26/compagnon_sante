import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/repositories/profile_repository.dart';
import '../../domain/models/measurement_type.dart';
import '../../domain/services/alert_service.dart';
import '../../domain/services/bmi_calculator.dart';
import '../measurements/measurement_providers.dart';
import '../profile/profile_screen.dart';
import 'trend_chart.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  static const _icons = {
    MeasurementType.weight: Icons.monitor_weight_outlined,
    MeasurementType.bloodPressure: Icons.favorite_outline,
    MeasurementType.glucose: Icons.bloodtype_outlined,
    MeasurementType.sleep: Icons.bedtime_outlined,
    MeasurementType.water: Icons.water_drop_outlined,
    MeasurementType.steps: Icons.directions_walk,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = MediaQuery.of(context).size.width > 700;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Mon profil',
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const ProfileScreen())),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _BmiCard(),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: wide ? 3 : 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: wide ? 2.2 : 1.4,
            children: [
              for (final t in MeasurementType.values)
                _SummaryCard(type: t, icon: _icons[t]!),
            ],
          ),
          const SizedBox(height: 16),
          const TrendChart(),
        ],
      ),
    );
  }
}

class _BmiCard extends ConsumerWidget {
  const _BmiCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final profile = ref.watch(profileProvider).value;
    final weight = ref.watch(latestMeasurementProvider(MeasurementType.weight));
    final bmi = BmiCalculator.compute(weight?.value, profile?.heightCm);

    return Card(
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.accessibility_new, color: scheme.onSecondaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: bmi == null
                  ? const Text(
                      'IMC : renseigne ta taille (icône profil) et ajoute un poids.',
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'IMC ${bmi.value.toStringAsFixed(1)}',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        Text(bmi.category),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends ConsumerWidget {
  const _SummaryCard({required this.type, required this.icon});

  final MeasurementType type;
  final IconData icon;

  String _n(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref.watch(latestMeasurementProvider(type));
    final scheme = Theme.of(context).colorScheme;
    final value = m == null
        ? '--'
        : (m.value2 != null ? '${_n(m.value)}/${_n(m.value2!)}' : _n(m.value));

    final alert = m == null
        ? null
        : AlertService.evaluate(type, m.value, value2: m.value2);
    final alertColor = alert == null
        ? null
        : (alert.level == AlertLevel.critical
              ? scheme.error
              : Colors.orange.shade800);

    return Tooltip(
      message: alert?.message ?? '',
      child: Card(
        color: alert?.level == AlertLevel.critical
            ? scheme.errorContainer
            : scheme.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, color: scheme.onPrimaryContainer),
                  const SizedBox(width: 8),
                  Text(
                    type.label,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Spacer(),
                  if (alert != null)
                    Icon(Icons.warning_amber_rounded, color: alertColor),
                ],
              ),
              Text(value, style: Theme.of(context).textTheme.headlineMedium),
              Text(type.unit, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
