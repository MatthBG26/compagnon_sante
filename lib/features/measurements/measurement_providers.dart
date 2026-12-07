import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/app_database.dart';
import '../../data/repositories/health_repository.dart';
import '../../domain/models/measurement_type.dart';

final measurementsProvider =
    StreamProvider.family<List<Measurement>, MeasurementType>((ref, type) {
  return ref.watch(healthRepositoryProvider).watchByType(type);
});
