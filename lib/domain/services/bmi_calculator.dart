class BmiResult {
  const BmiResult(this.value, this.category);
  final double value;
  final String category;
}

class BmiCalculator {
  /// IMC = poids (kg) / taille (m)². Retourne null si les données sont invalides.
  static BmiResult? compute(double? weightKg, double? heightCm) {
    if (weightKg == null || heightCm == null) return null;
    if (weightKg <= 0 || heightCm <= 0) return null;
    final m = heightCm / 100;
    final bmi = weightKg / (m * m);
    return BmiResult(bmi, _category(bmi));
  }

  static String _category(double bmi) {
    if (bmi < 18.5) return 'Insuffisance pondérale';
    if (bmi < 25) return 'Corpulence normale';
    if (bmi < 30) return 'Surpoids';
    return 'Obésité';
  }
}
