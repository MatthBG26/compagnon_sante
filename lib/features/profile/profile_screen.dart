import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/repositories/profile_repository.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ageCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  String? _sex;
  bool _loaded = false;

  @override
  void dispose() {
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    super.dispose();
  }

  String? _validateAge(String? s) {
    final v = int.tryParse((s ?? '').trim());
    if (v == null || v < 1 || v > 120) return 'Âge entre 1 et 120';
    return null;
  }

  String? _validateHeight(String? s) {
    final v = double.tryParse((s ?? '').trim().replaceAll(',', '.'));
    if (v == null || v < 50 || v > 250) return 'Taille entre 50 et 250 cm';
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(profileRepositoryProvider).save(
          age: int.parse(_ageCtrl.text.trim()),
          sex: _sex,
          heightCm:
              double.parse(_heightCtrl.text.trim().replaceAll(',', '.')),
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil enregistré')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).value;
    if (!_loaded && profile != null) {
      _loaded = true;
      _ageCtrl.text = profile.age?.toString() ?? '';
      _heightCtrl.text = profile.heightCm?.toString() ?? '';
      _sex = profile.sex;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _ageCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Âge',
                suffixText: 'ans',
                border: OutlineInputBorder(),
              ),
              validator: _validateAge,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _heightCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              decoration: const InputDecoration(
                labelText: 'Taille',
                suffixText: 'cm',
                border: OutlineInputBorder(),
              ),
              validator: _validateHeight,
            ),
            const SizedBox(height: 16),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'F', label: Text('Femme')),
                ButtonSegment(value: 'M', label: Text('Homme')),
              ],
              emptySelectionAllowed: true,
              selected: _sex == null ? <String>{} : {_sex!},
              onSelectionChanged: (s) =>
                  setState(() => _sex = s.isEmpty ? null : s.first),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }
}
