import 'package:material_ui/material_ui.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rappels')),
      body: const Center(child: Text('Rappels')),
    );
  }
}
