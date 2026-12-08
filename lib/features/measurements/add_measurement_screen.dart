import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/repositories/health_repository.dart';
import '../../domain/models/measurement_type.dart';
import '../../domain/services/alert_service.dart';

class AddMeasurementScreen extends ConsumerStatefulWidget {
  const AddMeasurementScreen({super.key, this.initialType});

  final MeasurementType? initialType;

  @override
  ConsumerState<AddMeasurementScreen> createState() =>
      _AddMeasurementScreenState();
}

class _AddMeasurementScreenState extends ConsumerState<AddMeasurementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _valueCtrl = TextEditingController();
  final _value2Ctrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  late MeasurementType _type;
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    _type = widget.initialType ?? MeasurementType.weight;
  }

  @override
  void dispose() {
    _valueCtrl.dispose();
    _value2Ctrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  double? _parse(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

  String? _validate(String? s) {
    final v = _parse(s ?? '');
    if (v == null) return 'Valeur invalide';
    if (v <= 0) return 'Doit être positive';
    return null;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(
        () => _date = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _date.hour,
          _date.minute,
        ),
      );
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final value = _parse(_valueCtrl.text)!;
    final value2 = _type == MeasurementType.bloodPressure
        ? _parse(_value2Ctrl.text)
        : null;

    await ref
        .read(healthRepositoryProvider)
        .add(
          _type,
          value,
          value2: value2,
          date: _date,
          note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
        );
    if (!mounted) return;

    final alert = AlertService.evaluate(_type, value, value2: value2);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(alert?.message ?? 'Mesure enregistrée'),
        duration: Duration(seconds: alert == null ? 2 : 8),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isBp = _type == MeasurementType.bloodPressure;
    final numberFilter = FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'));

    return Scaffold(
      appBar: AppBar(title: const Text('Ajouter une mesure')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<MeasurementType>(
              initialValue: _type,
              decoration: const InputDecoration(
                labelText: 'Type de mesure',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final t in MeasurementType.values)
                  DropdownMenuItem(value: t, child: Text(t.label)),
              ],
              onChanged: (t) => setState(() => _type = t!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _valueCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [numberFilter],
              decoration: InputDecoration(
                labelText: isBp ? 'Systolique' : 'Valeur',
                suffixText: _type.unit,
                border: const OutlineInputBorder(),
              ),
              validator: _validate,
            ),
            if (isBp) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _value2Ctrl,
                keyboardType: TextInputType.number,
                inputFormatters: [numberFilter],
                decoration: const InputDecoration(
                  labelText: 'Diastolique',
                  suffixText: 'mmHg',
                  border: OutlineInputBorder(),
                ),
                validator: _validate,
              ),
            ],
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today),
              title: Text(
                '${_date.day.toString().padLeft(2, '0')}/${_date.month.toString().padLeft(2, '0')}/${_date.year}',
              ),
              trailing: const Icon(Icons.edit),
              onTap: _pickDate,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _noteCtrl,
              decoration: const InputDecoration(
                labelText: 'Note (optionnel)',
                border: OutlineInputBorder(),
              ),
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
