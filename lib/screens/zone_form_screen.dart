// OWNER: Syamil — Add / Edit zone form.
// Pops a StudyZone on save, or null if the user goes back.
import 'package:flutter/material.dart';

import '../models/study_zone.dart';

class ZoneFormScreen extends StatefulWidget {
  final StudyZone? zone; // null = add, non-null = edit

  const ZoneFormScreen({super.key, this.zone});

  @override
  State<ZoneFormScreen> createState() => _ZoneFormScreenState();
}

class _ZoneFormScreenState extends State<ZoneFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _level;
  late final TextEditingController _capacity;
  late final TextEditingController _inUse;
  late String _type;

  @override
  void initState() {
    super.initState();
    final z = widget.zone;
    // Edit: fill in the zone's values. Add: start empty.
    _name = TextEditingController(text: z?.zone ?? '');
    _level = TextEditingController(text: z?.level ?? '');
    _capacity = TextEditingController(text: z == null ? '' : '${z.capacity}');
    _inUse = TextEditingController(text: z == null ? '0' : '${z.inUse}');
    _type = z?.type ?? zoneTypes.first;
  }

  @override
  void dispose() {
    _name.dispose();
    _level.dispose();
    _capacity.dispose();
    _inUse.dispose();
    super.dispose();
  }

  // Rule 1: name must not be empty
  String? _validateName(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Zone name is required' : null;

  // Rule 2: capacity must be a whole number, at least 1
  String? _validateCapacity(String? v) {
    final n = int.tryParse(v?.trim() ?? '');
    if (n == null) return 'Enter a whole number';
    if (n < 1) return 'Must be at least 1';
    return null;
  }

  // Rule 3: seats in use must be between 0 and capacity
  String? _validateInUse(String? v) {
    final n = int.tryParse(v?.trim() ?? '');
    if (n == null) return 'Enter a whole number';
    if (n < 0) return 'Cannot be negative';
    final cap = int.tryParse(_capacity.text.trim());
    if (cap != null && n > cap) return 'Cannot be more than capacity';
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final zone = StudyZone(
      // Edit keeps the old id and favourite. Add makes a new id.
      id: widget.zone?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      zone: _name.text.trim(),
      type: _type,
      level: _level.text.trim(),
      capacity: int.parse(_capacity.text.trim()),
      inUse: int.parse(_inUse.text.trim()),
      isFavourite: widget.zone?.isFavourite ?? false,
    );
    Navigator.pop(context, zone);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.zone == null ? 'Add Zone' : 'Edit Zone')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Zone name'),
              validator: _validateName,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Type'),
              items: zoneTypes
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (v) => setState(() => _type = v!),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _level,
              decoration: const InputDecoration(labelText: 'Level'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _capacity,
              decoration: const InputDecoration(labelText: 'Capacity'),
              keyboardType: TextInputType.number,
              validator: _validateCapacity,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _inUse,
              decoration: const InputDecoration(labelText: 'Seats in use'),
              keyboardType: TextInputType.number,
              validator: _validateInUse,
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}