// Reminder.dart
import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import 'package:grad3/constants.dart';

// const kPrimary = Color(0xFF121212);
// const kSecondary = Color(0xFF1E1E1E);
// const kTextPrimary = Colors.white;
// const kTextSecondary = Color(0xFFBB86FC);

class Reminder extends StatefulWidget {
  const Reminder({super.key});

  @override
  State<Reminder> createState() => _ReminderState();
}

class _ReminderState extends State<Reminder> {
  final _nameController = TextEditingController();
  final _doseController = TextEditingController();
  String? selectedType;

  bool useMorning = false;
  bool useAfternoon = false;
  bool useNight = false;
  final List<TimeOfDay> customTimes = [];
  String repeat = 'Daily';

  final Map<String, TimeOfDay> presetTimes = {
    'Morning': const TimeOfDay(hour: 8, minute: 0),
    'Afternoon': const TimeOfDay(hour: 13, minute: 0),
    'Night': const TimeOfDay(hour: 20, minute: 0),
  };

  IconData _iconForPreset(String label) {
    switch (label) {
      case 'Morning':
        return FeatherIcons.sunrise;
      case 'Afternoon':
        return FeatherIcons.sun;
      case 'Night':
        return FeatherIcons.moon;
      default:
        return Icons.access_time;
    }
  }

  Future<void> _addCustomTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        customTimes.add(picked);
        customTimes.sort((a, b) =>
            (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute));
      });
    }
  }

  void _removeCustomTime(int index) {
    setState(() => customTimes.removeAt(index));
  }

  void _saveAndReturn() async {
    final name = _nameController.text.trim();
    final dose = _doseController.text.trim();

    final selected = <MapEntry<String, TimeOfDay>>[];
    if (useMorning) selected.add(MapEntry('Morning', presetTimes['Morning']!));
    if (useAfternoon)
      selected.add(MapEntry('Afternoon', presetTimes['Afternoon']!));
    if (useNight) selected.add(MapEntry('Night', presetTimes['Night']!));
    for (var t in customTimes) {
      selected.add(MapEntry('Custom', t));
    }

    if (name.isEmpty || dose.isEmpty || selectedType == null || selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all fields and select time(s)'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    // Just save and return (no notifications)
    final timeText = selected
        .map((e) => '${e.key} ${e.value.format(context)}')
        .join(', ');

    Navigator.pop(context, {
      'name': name,
      'dose': dose,
      'type': selectedType!,
      'time': timeText,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimary,
      appBar: AppBar(
        backgroundColor: kPrimary,
        centerTitle: true,
        title: Text('Add Reminder',
            style: TextStyle(color: kTextPrimary, fontSize: 24)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label('Medicine Name'),
              _input(_nameController, 'Enter medicine name'),
              const SizedBox(height: 12),
              _label('Dose'),
              _input(_doseController, 'e.g. 2 pills'),
              const SizedBox(height: 12),
              _label('Type'),
              _typeDropdown(),
              const SizedBox(height: 16),
              _label('When to take?'),
              const SizedBox(height: 10),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _presetToggle('Morning', useMorning, () => setState(() => useMorning = !useMorning)),
                  _presetToggle('Afternoon', useAfternoon, () => setState(() => useAfternoon = !useAfternoon)),
                  _presetToggle('Night', useNight, () => setState(() => useNight = !useNight)),
                ],
              ),

              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _addCustomTime,
                icon: const Icon(Icons.add),
                label: const Text('Add custom time'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kSecondary,
                  foregroundColor: kTextPrimary,
                ),
              ),
              const SizedBox(height: 10),
              if (customTimes.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(customTimes.length, (i) {
                    final t = customTimes[i];
                    return Chip(
                      label: Text(t.format(context)),
                      deleteIcon: const Icon(Icons.close),
                      onDeleted: () => _removeCustomTime(i),
                    );
                  }),
                ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saveAndReturn,
                  icon: const Icon(FeatherIcons.bell),
                  label: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Set Reminder', style: TextStyle(fontSize: 18)),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kTextSecondary,
                    foregroundColor: kPrimary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: TextStyle(
                color: kTextPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
      );

  Widget _input(TextEditingController controller, String hint) => Container(
        decoration: BoxDecoration(
            color: kSecondary, borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: TextField(
          controller: controller,
          style: TextStyle(color: kTextPrimary),
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.grey),
          ),
        ),
      );

  Widget _typeDropdown() => Container(
        decoration: BoxDecoration(
            color: kSecondary, borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: DropdownButtonFormField<String>(
          value: selectedType,
          dropdownColor: kSecondary,
          style: TextStyle(color: kTextPrimary),
          decoration: const InputDecoration(border: InputBorder.none),
          hint: const Text('Select medicine type',
              style: TextStyle(color: Colors.grey)),
          items: ['Pill', 'Liquid', 'Injection', 'Syrup', 'Capsule']
              .map((type) =>
                  DropdownMenuItem(value: type, child: Text(type)))
              .toList(),
          onChanged: (value) => setState(() => selectedType = value),
        ),
      );

  Widget _presetToggle(String label, bool enabled, VoidCallback onTap) {
    final selected = enabled;
    final icon = _iconForPreset(label);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        height: 96,
        decoration: BoxDecoration(
          color: selected ? kTextSecondary : kSecondary,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 28, color: selected ? kPrimary : kTextPrimary),
            const SizedBox(height: 6),
            Text(label,
                style: TextStyle(color: selected ? kPrimary : kTextPrimary)),
            if (selected)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(presetTimes[label]!.format(context),
                    style: TextStyle(color: kPrimary, fontSize: 12)),
              ),
          ],
        ),
      ),
    );
  }
}
