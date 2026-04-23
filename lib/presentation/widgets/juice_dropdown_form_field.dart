import 'package:flutter/material.dart';
import '../../core/constants/juice_list.dart';
import '../../domain/entities/report.dart';

class JuiceDropdownFormField extends StatefulWidget {
  final Juice juice;
  final ValueChanged<Juice> onChanged;
  final VoidCallback? onRemove;
  final bool showRemove;

  const JuiceDropdownFormField({
    super.key,
    required this.juice,
    required this.onChanged,
    this.onRemove,
    this.showRemove = false,
  });

  @override
  State<JuiceDropdownFormField> createState() => _JuiceDropdownFormFieldState();
}

class _JuiceDropdownFormFieldState extends State<JuiceDropdownFormField> {
  late TextEditingController _brixController;
  late TextEditingController _phController;
  late TextEditingController _temperatureController;
  late TextEditingController _viscosityController;
  JuiceItem? _selectedJuice;

  @override
  void initState() {
    super.initState();
    _brixController = TextEditingController(
        text: widget.juice.brix == 0 ? '' : widget.juice.brix.toString());
    _phController = TextEditingController(
        text: widget.juice.ph == 0 ? '' : widget.juice.ph.toString());
    _temperatureController = TextEditingController(
        text: widget.juice.temperature == 0
            ? ''
            : widget.juice.temperature.toString());
    _viscosityController = TextEditingController(
        text: widget.juice.viscosity == 0
            ? ''
            : widget.juice.viscosity.toString());

    // Find selected juice if it exists
    if (widget.juice.name.isNotEmpty) {
      _selectedJuice = JuiceList.findByName(widget.juice.name);
    }

    _brixController.addListener(_updateJuice);
    _phController.addListener(_updateJuice);
    _temperatureController.addListener(_updateJuice);
    _viscosityController.addListener(_updateJuice);
  }

  @override
  void dispose() {
    _brixController.dispose();
    _phController.dispose();
    _temperatureController.dispose();
    _viscosityController.dispose();
    super.dispose();
  }

  void _updateJuice() {
    if (_selectedJuice == null) return;

    final juice = Juice(
      name: _selectedJuice!.name,
      arabicName: _selectedJuice!.arabicName,
      brix: double.tryParse(_brixController.text) ?? 0,
      ph: double.tryParse(_phController.text) ?? 0,
      temperature: double.tryParse(_temperatureController.text) ?? 0,
      viscosity: double.tryParse(_viscosityController.text) ?? 0,
    );
    widget.onChanged(juice);
  }

  void _onJuiceSelected(JuiceItem? juiceItem) {
    if (juiceItem == null) return;

    setState(() {
      _selectedJuice = juiceItem;
    });

    final juice = Juice(
      name: juiceItem.name,
      arabicName: juiceItem.arabicName,
      brix: double.tryParse(_brixController.text) ?? 0,
      ph: double.tryParse(_phController.text) ?? 0,
      temperature: double.tryParse(_temperatureController.text) ?? 0,
      viscosity: double.tryParse(_viscosityController.text) ?? 0,
    );
    widget.onChanged(juice);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: DropdownButtonFormField<JuiceItem>(
                    initialValue: _selectedJuice,
                    decoration: const InputDecoration(
                      labelText: 'Select Juice',
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: JuiceList.juices.map((juice) {
                      return DropdownMenuItem<JuiceItem>(
                        value: juice,
                        child: Text('${juice.name} (${juice.arabicName})'),
                      );
                    }).toList(),
                    onChanged: _onJuiceSelected,
                    validator: (value) {
                      if (value == null) {
                        return 'Please select a juice';
                      }
                      return null;
                    },
                  ),
                ),
                if (widget.showRemove)
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: widget.onRemove,
                  ),
              ],
            ),
            const SizedBox(height: 16),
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
                    controller: _phController,
                    decoration: const InputDecoration(
                      labelText: 'pH (Sourness)',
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
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _temperatureController,
                    decoration: const InputDecoration(
                      labelText: 'Temperature',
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
                    controller: _viscosityController,
                    decoration: const InputDecoration(
                      labelText: 'Viscosity',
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
          ],
        ),
      ),
    );
  }
}

