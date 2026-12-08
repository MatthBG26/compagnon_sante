import '../models/measurement_type.dart';

enum AlertLevel { normal, warning, critical }

class HealthAlert {
  const HealthAlert(this.level, this.message);
  final AlertLevel level;
  final String message;
}

class AlertService {
  /// Retourne null si la valeur est normale ou si le type n'est pas évalué.
  /// Ces seuils sont indicatifs et ne remplacent pas un avis médical.
  static HealthAlert? evaluate(
    MeasurementType type,
    double value, {
    double? value2,
  }) {
    switch (type) {
      case MeasurementType.bloodPressure:
        final sys = value;
        final dia = value2 ?? 0;
        if (sys >= 180 || dia >= 120) {
          return const HealthAlert(AlertLevel.critical,
              'Tension très élevée. Consulte un médecin rapidement, ou les urgences en cas de malaise, douleur thoracique ou mal de tête intense.');
        }
        if (sys < 90 || (dia > 0 && dia < 60)) {
          return const HealthAlert(AlertLevel.warning,
              'Tension basse. Si tu te sens faible ou étourdi, parles-en à un professionnel de santé.');
        }
        if (sys >= 140 || dia >= 90) {
          return const HealthAlert(AlertLevel.warning,
              'Tension élevée. Refais une mesure au repos et consulte un professionnel si cela persiste.');
        }
        return null;

      case MeasurementType.glucose:
        if (value >= 3 || value < 0.5) {
          return const HealthAlert(AlertLevel.critical,
              'Glycémie très anormale (ou valeur à vérifier). Vérifie la mesure et consulte rapidement un professionnel de santé.');
        }
        if (value >= 1.26 || value < 0.7) {
          return const HealthAlert(AlertLevel.warning,
              'Glycémie hors de la plage habituelle. Parles-en à un professionnel de santé.');
        }
        return null;

      case MeasurementType.sleep:
        if (value < 5) {
          return const HealthAlert(AlertLevel.warning,
              'Sommeil court. Un adulte a généralement besoin de 7 à 9 heures.');
        }
        if (value > 11) {
          return const HealthAlert(
              AlertLevel.warning, 'Durée de sommeil inhabituellement longue.');
        }
        return null;

      case MeasurementType.water:
        if (value < 1) {
          return const HealthAlert(AlertLevel.warning,
              'Hydratation faible. Pense à boire régulièrement.');
        }
        return null;

      case MeasurementType.weight:
      case MeasurementType.steps:
        return null;
    }
  }
}
