import 'package:material_ui/material_ui.dart';

class MeasurementsScreen extends StatelessWidget {
  const MeasurementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mesures')),
      body: const Center(child: Text('Mesures')),
    );
  }
}
