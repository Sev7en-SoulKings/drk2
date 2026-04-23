import 'package:flutter/material.dart';
import '../../domain/entities/report.dart';

class JuiceFormField extends StatefulWidget {
  final Juice juice;
  final ValueChanged<Juice> onChanged;
  final VoidCallback? onRemove;
  final bool showRemove;

  const JuiceFormField({
    super.key,
    required this.juice,
    required this.onChanged,
    this.onRemove,
    this.showRemove = false,
  });

  @override
  State<JuiceFormField> createState() => _JuiceFormFieldState();
}

class _JuiceFormFieldState extends State<JuiceFormField> {
  late TextEditingController _nameController;
  late TextEditingController _arabicNameController;
  late TextEditingController _brixController;
  late TextEditingController _temperatureController;
  late TextEditingController _viscosityController;
  late TextEditingController _phController;

  String _getJuiceEmoji(String name) {
    final lowerName = name.toLowerCase();
    if (lowerName.contains('strawberry')) return '🍓';
    if (lowerName.contains('mango')) return '🥭';
    if (lowerName.contains('orange')) return '🍊';
    if (lowerName.contains('apple')) return '🍎';
    if (lowerName.contains('grape')) return '🍇';
    if (lowerName.contains('pineapple')) return '🍍';
    if (lowerName.contains('watermelon')) return '🍉';
    if (lowerName.contains('banana')) return '🍌';
    return '🥤';
  }

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.juice.name);
    _arabicNameController = TextEditingController(text: widget.juice.arabicName);
    _brixController = TextEditingController(
        text: widget.juice.brix == 0 ? '' : widget.juice.brix.toString());
    _temperatureController = TextEditingController(
        text: widget.juice.temperature == 0
            ? ''
            : widget.juice.temperature.toString());
    _viscosityController = TextEditingController(
        text: widget.juice.viscosity == 0
            ? ''
            : widget.juice.viscosity.toString());
    _phController = TextEditingController(
        text: widget.juice.ph == 0 ? '' : widget.juice.ph.toString());

    _nameController.addListener(_updateJuice);
    _arabicNameController.addListener(_updateJuice);
    _brixController.addListener(_updateJuice);
    _temperatureController.addListener(_updateJuice);
    _viscosityController.addListener(_updateJuice);
    _phController.addListener(_updateJuice);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _arabicNameController.dispose();
    _brixController.dispose();
    _temperatureController.dispose();
    _viscosityController.dispose();
    _phController.dispose();
    super.dispose();
  }

  void _updateJuice() {
    final juice = Juice(
      name: _nameController.text,
      arabicName: _arabicNameController.text,
      brix: double.tryParse(_brixController.text) ?? 0,
      temperature: double.tryParse(_temperatureController.text) ?? 0,
      viscosity: double.tryParse(_viscosityController.text) ?? 0,
      ph: double.tryParse(_phController.text) ?? 0,
    );
    widget.onChanged(juice);
  }

  @override
  Widget build(BuildContext context) {
    final emoji = _getJuiceEmoji(_nameController.text);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      emoji,
                      style: const TextStyle(fontSize: 24),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Juice Name',
                          border: OutlineInputBorder(),
                          contentPadding:
                              EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Required';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                if (widget.showRemove)
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: widget.onRemove,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _arabicNameController,
              decoration: const InputDecoration(
                labelText: 'Arabic Name',
                border: OutlineInputBorder(),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              textDirection: TextDirection.rtl,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Required';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _brixController,
                    decoration: const InputDecoration(
                      labelText: 'Brix',
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Required';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Invalid';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _temperatureController,
                    decoration: const InputDecoration(
                      labelText: 'Temp',
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Required';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Invalid';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _viscosityController,
                    decoration: const InputDecoration(
                      labelText: 'Visc',
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Required';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Invalid';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _phController,
                    decoration: const InputDecoration(
                      labelText: 'pH',
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Required';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Invalid';
                      }
                      final ph = double.tryParse(value);
                      if (ph != null && (ph < 0 || ph > 14)) {
                        return '0-14';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
