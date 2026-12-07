import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/measurement_type.dart';
import '../measurements/measurement_providers.dart';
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
      appBar: AppBar(title: const Text('Tableau de bord')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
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

    return Card(
      color: scheme.primaryContainer,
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
              ],
            ),
            Text(value, style: Theme.of(context).textTheme.headlineMedium),
            Text(type.unit, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
