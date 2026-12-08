import 'package:flutter/material.dart';

import '../domain/log_entry.dart';

class EntryForm extends StatefulWidget {
  const EntryForm({
    super.key,
    required this.kind,
    this.existing,
    this.latestKm,
  });

  final EntryKind kind;
  final LogEntry? existing;
  final int? latestKm;

  @override
  State<EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends State<EntryForm> {
  final _form = GlobalKey<FormState>();
  late final _km = TextEditingController(
    text: (widget.existing?.odometer ?? widget.latestKm)?.toString(),
  );
  late final _liters = TextEditingController(
    text: widget.existing?.liters?.toString(),
  );
  late final _cost = TextEditingController(
    text: widget.existing?.cost?.toString(),
  );
  late final _notes = TextEditingController(text: widget.existing?.details);
  late DateTime _date =
      widget.existing?.date ?? DateUtils.dateOnly(DateTime.now());
  late String _category =
      widget.existing?.category ?? (_categories.firstOrNull ?? '');

  List<String> get _categories => switch (widget.kind) {
    EntryKind.fuel => [
      'Petrol 95',
      'Petrol 98',
      'Petrol 100',
      'Diesel',
      'LPG',
      'Other',
    ],
    EntryKind.service => [
      'Engine oil',
      'Oil filter',
      'Air filter',
      'Cabin filter',
      'Fuel filter',
      'Brake fluid',
      'Brake pads / discs',
      'Coolant',
      'Transmission fluid',
      'Tires',
      'Battery',
      'Part replacement',
      'Other',
    ],
    EntryKind.odometer => [],
  };

  @override
  void dispose() {
    _km.dispose();
    _liters.dispose();
    _cost.dispose();
    _notes.dispose();
    super.dispose();
  }

  double? _number(String? value) =>
      double.tryParse(value?.trim().replaceAll(',', '.') ?? '');

  String? _validateAmount(String? value, {required bool positive}) {
    final amount = _number(value);
    if (amount == null ||
        !amount.isFinite ||
        amount < 0 ||
        (positive && amount == 0)) {
      return positive
          ? 'Enter a value greater than zero.'
          : 'Enter zero or a positive amount.';
    }
    return null;
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      LogEntry(
        id:
            widget.existing?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        kind: widget.kind,
        date: _date,
        odometer: int.parse(_km.text.trim()),
        category: _category,
        details: _notes.text.trim(),
        cost: widget.kind == EntryKind.odometer ? null : _number(_cost.text),
        liters: widget.kind == EntryKind.fuel ? _number(_liters.text) : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fuel = widget.kind == EntryKind.fuel;
    final day = MaterialLocalizations.of(context).formatFullDate(_date);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${widget.existing == null ? 'Add' : 'Edit'} ${widget.kind.label.toLowerCase()}',
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(day),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime(1950),
                    lastDate: DateUtils.dateOnly(DateTime.now()),
                  );
                  if (picked != null && mounted) setState(() => _date = picked);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _km,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Odometer (km)'),
                validator: (value) {
                  final km = int.tryParse(value?.trim() ?? '');
                  return km == null || km < 0
                      ? 'Enter a non-negative whole number.'
                      : null;
                },
              ),
              if (_categories.isNotEmpty) ...[
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: fuel ? 'Fuel type' : 'Service type',
                  ),
                  items: [
                    for (final category in _categories)
                      DropdownMenuItem(value: category, child: Text(category)),
                  ],
                  onChanged: (value) => setState(() => _category = value!),
                ),
              ],
              if (fuel) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _liters,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Liters'),
                  validator: (value) => _validateAmount(value, positive: true),
                ),
              ],
              if (widget.kind != EntryKind.odometer) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _cost,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Total paid (MDL)',
                  ),
                  validator: (value) => _validateAmount(value, positive: false),
                ),
              ],
              const SizedBox(height: 16),
              TextFormField(
                controller: _notes,
                minLines: 2,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: widget.kind == EntryKind.service
                      ? 'Parts and work performed'
                      : 'Notes',
                  hintText: widget.kind == EntryKind.service
                      ? 'Example: front brake pads and discs'
                      : null,
                ),
                validator: (value) {
                  if ((_category == 'Part replacement' ||
                          _category == 'Other') &&
                      (value == null || value.trim().isEmpty)) {
                    return 'Enter the details for this entry.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check),
                label: const Text('Save entry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
