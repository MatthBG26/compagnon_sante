import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/app_database.dart';
import '../../data/repositories/health_repository.dart';
import '../../domain/models/measurement_type.dart';

final measurementsProvider =
    StreamProvider.family<List<Measurement>, MeasurementType>((ref, type) {
  return ref.watch(healthRepositoryProvider).watchByType(type);
});

/// Dernière mesure de chaque type (null si aucune).
final latestMeasurementProvider =
    Provider.family<Measurement?, MeasurementType>((ref, type) {
  final list = ref.watch(measurementsProvider(type)).value;
  if (list == null || list.isEmpty) return null;
  return list.first; // déjà trié par date décroissante
});
