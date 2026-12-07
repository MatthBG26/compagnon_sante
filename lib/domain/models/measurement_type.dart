enum MeasurementType {
  weight('Poids', 'kg'),
  bloodPressure('Tension', 'mmHg'),
  glucose('Glycémie', 'g/L'),
  sleep('Sommeil', 'h'),
  water('Eau', 'L'),
  steps('Pas', 'pas');

  const MeasurementType(this.label, this.unit);
  final String label;
  final String unit;
}
