import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:grad3/constants.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  final TextEditingController _eventController = TextEditingController();
  Map<String, List<String>> _events = {}; // key: 'yyyy-mm-dd'

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    _focusedDay = DateTime.now();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString('events');
    if (stored != null) {
      final decoded = jsonDecode(stored);
      setState(() {
        _events = decoded.map((key, value) => MapEntry(key, List<String>.from(value)));
      });
    }
  }

  Future<void> _saveEvents() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('events', jsonEncode(_events));
  }

  void _addEvent() async {
    if (_eventController.text.trim().isEmpty) return;
    if (_selectedDay == null) return;

    final key = _selectedDay!.toIso8601String().split('T')[0];

    setState(() {
      if (!_events.containsKey(key)) _events[key] = [];
      _events[key]!.add(_eventController.text.trim());
    });

    await _saveEvents();
    _eventController.clear();
    if (mounted) Navigator.pop(context);
  }

  void _deleteEvent(int index) async {
    if (_selectedDay == null) return;

    final key = _selectedDay!.toIso8601String().split('T')[0];
    _events[key]?.removeAt(index);

    if (_events[key]?.isEmpty ?? false) {
      _events.remove(key);
    }

    await _saveEvents();
    setState(() {});
  }

  List<String> _getEventsForDay(DateTime day) {
    final key = day.toIso8601String().split('T')[0];
    return _events[key] ?? [];
  }

  // ----------------------------------------------------
  //  ADD EVENT DIALOG (Same style as Todo screen)
  // ----------------------------------------------------
  void _showAddEventDialog() {
    _eventController.clear();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: kPrimary,
          title: Text("Add New Event", style: TextStyle(color: kTextPrimary)),
          content: TextField(
            controller: _eventController,
            autofocus: true,
            style: TextStyle(color: kTextPrimary),
            decoration: InputDecoration(
              hintText: "Event...",
              hintStyle: TextStyle(color: kTextSecondary),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: kTextSecondary),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: kAccent),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel", style: TextStyle(color: kTextSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: kAccent),
              onPressed: _addEvent,
              child: const Text("Add", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final dayEvents = _selectedDay != null ? _getEventsForDay(_selectedDay!) : [];

    return Scaffold(
      backgroundColor: kPrimary,
      appBar: AppBar(
        title: const Text("Calendar", style: TextStyle(color: Colors.white)),
        backgroundColor: kTextPrimary,
      ),

      body: Column(
        children: [
          // ---------------------- CALENDAR -------------------------
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            eventLoader: _getEventsForDay,
            calendarStyle: CalendarStyle(
              todayDecoration: const BoxDecoration(
                  color: kAccent, shape: BoxShape.circle),
              selectedDecoration:
                  BoxDecoration(color: kTextPrimary, shape: BoxShape.circle),
              markerDecoration:
                  BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
            ),
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
            ),
            daysOfWeekHeight: 30,
          ),

          const SizedBox(height: 10),

          // ---------------------- EVENT LIST -------------------------
          Expanded(
            child: dayEvents.isEmpty
                ? Center(
                    child: Text(
                      "No events",
                      style: TextStyle(color: kTextSecondary, fontSize: 18),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: dayEvents.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          color: kSecondary,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 5),
                            title: Text(
                              dayEvents[index],
                              style: TextStyle(color: kTextPrimary, fontSize: 18),
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.redAccent),
                              onPressed: () => _deleteEvent(index),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: _showAddEventDialog,
        backgroundColor: kAccent,
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
    );
  }
}
