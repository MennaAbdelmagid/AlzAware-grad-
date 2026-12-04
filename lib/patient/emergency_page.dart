import 'package:flutter/material.dart';
import 'package:grad3/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:convert'; // علشان نحفظ الأسماء + الأرقام كـ JSON

// 🔹 حفظ القائمة كلها
Future<void> saveEmergencyList(List<Map<String, String>> list) async {
  final prefs = await SharedPreferences.getInstance();
  final jsonList = list.map((item) => jsonEncode(item)).toList();
  await prefs.setStringList('emergency_list', jsonList);
}

// 🔹 جلب القائمة
Future<List<Map<String, String>>> getEmergencyList() async {
  final prefs = await SharedPreferences.getInstance();
  final jsonList = prefs.getStringList('emergency_list') ?? [];
  return jsonList.map((item) => Map<String, String>.from(jsonDecode(item))).toList();
}

// 🔹 الاتصال بالرقم
Future<void> callEmergencyNumber(String number) async {
  final Uri callUri = Uri(scheme: 'tel', path: number);
  if (await canLaunchUrl(callUri)) {
    await launchUrl(callUri);
  } else {
    throw 'Could not launch $number';
  }
}

// 🔹 واجهة المستخدم
class EmergencyPage extends StatefulWidget {
  final Map<String, dynamic>? careGiver;
  const EmergencyPage({super.key, this.careGiver});

  @override
  State<EmergencyPage> createState() => _EmergencyPageState();
}

class _EmergencyPageState extends State<EmergencyPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _numberController = TextEditingController();
  List<Map<String, String>> emergencyContacts = [];
  Map<String, String>? selectedContact;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    final list = await getEmergencyList();
    setState(() {
      emergencyContacts = list;
      if (list.isNotEmpty) selectedContact = list.first;
    });
  }

  Future<void> _addContact() async {
    if (_nameController.text.isEmpty || _numberController.text.isEmpty) return;

    final newContact = {
      'name': _nameController.text,
      'number': _numberController.text,
    };

    setState(() {
      emergencyContacts.add(newContact);
      selectedContact = newContact;
      _nameController.clear();
      _numberController.clear();
    });

    await saveEmergencyList(emergencyContacts);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Emergency contact added!")),
    );
  }

  Future<void> _deleteContact(Map<String, String> contact) async {
    setState(() {
      emergencyContacts.remove(contact);
      if (selectedContact == contact && emergencyContacts.isNotEmpty) {
        selectedContact = emergencyContacts.first;
      } else if (emergencyContacts.isEmpty) {
        selectedContact = null;
      }
    });

    await saveEmergencyList(emergencyContacts);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Contact removed")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimary,
      appBar: AppBar(
        title: const Text("Emergency Contacts", style: TextStyle(color: Colors.white)),
        backgroundColor: kTextPrimary,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 🚑 Caregiver Card
            if (widget.careGiver != null) ...[
              Card(
                color: Colors.red.shade50, // Keep slightly red to indicate emergency priority/distinction? Or Blue? Plan said Blue. Let's make it distinct but styled nicely.
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: kTextPrimary,
                            radius: 30,
                            child: const Icon(Icons.health_and_safety, color: Colors.white, size: 30),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.careGiver!['name'] ?? 'Caregiver',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: kTextPrimary,
                                  ),
                                ),
                                if (widget.careGiver!['relation'] != null)
                                  Text(
                                    widget.careGiver!['relation'],
                                    style: TextStyle(color: kTextSecondary, fontSize: 16),
                                  ),
                                const SizedBox(height: 8),
                                Text(
                                  widget.careGiver!['phone'] ?? 'No number',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey[800],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton.filled(
                            onPressed: () => callEmergencyNumber(widget.careGiver!['phone'] ?? ''),
                            icon: const Icon(Icons.call, color: Colors.white),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.red, // Call action usually Red for emergency
                              iconSize: 28,
                              padding: const EdgeInsets.all(12),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Divider(thickness: 1, color: kSecondary),
              const SizedBox(height: 25),
            ],

            Text(
              "Add Other Contacts",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: kTextPrimary,
              ),
            ),
            const SizedBox(height: 15),

            // 🧍‍♀️ Input Fields
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: "Name",
                      filled: true,
                      fillColor: kSecondary.withOpacity(0.3),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: Icon(Icons.person_outline, color: kTextSecondary),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _numberController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: "Number",
                      filled: true,
                      fillColor: kSecondary.withOpacity(0.3),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: Icon(Icons.phone_outlined, color: kTextSecondary),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  decoration: BoxDecoration(
                    color: kAccent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    onPressed: _addContact,
                    icon: const Icon(Icons.add, color: Colors.white),
                    tooltip: "Add Contact",
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // 🔽 Dropdown / Call Selection
            if (emergencyContacts.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: kSecondary.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<Map<String, String>>(
                    value: selectedContact,
                    hint: Text("Select a contact", style: TextStyle(color: kTextSecondary)),
                    isExpanded: true,
                    icon: Icon(Icons.keyboard_arrow_down, color: kTextPrimary),
                    items: emergencyContacts.map((contact) {
                      return DropdownMenuItem(
                        value: contact,
                        child: Text(
                          "${contact['name']} (${contact['number']})",
                          style: TextStyle(color: kTextPrimary),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => selectedContact = value);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // 📞 Call Button
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kTextPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                ),
                onPressed: selectedContact == null
                    ? null
                    : () async {
                        await callEmergencyNumber(selectedContact!['number']!);
                      },
                icon: const Icon(Icons.call, color: Colors.white),
                label: Text(
                  selectedContact == null
                      ? "Select contact to call"
                      : "Call ${selectedContact!['name']}",
                  style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 30),
            ],

            // 📋 List
            if (emergencyContacts.isNotEmpty) ...[
               Text(
                "Saved Contacts",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: kTextPrimary,
                ),
              ),
              const SizedBox(height: 10),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: emergencyContacts.length,
                itemBuilder: (context, index) {
                  final contact = emergencyContacts[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 1,
                    color: Colors.white,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: kSecondary,
                        child: Text(
                          contact['name']!.substring(0, 1).toUpperCase(),
                          style: TextStyle(color: kTextPrimary, fontWeight: FontWeight.bold),
                        ),
                      ),
                      title: Text(
                        contact['name']!,
                        style: TextStyle(color: kTextPrimary, fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        contact['number']!,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        onPressed: () => _deleteContact(contact),
                      ),
                    ),
                  );
                },
              ),
            ]
          ],
        ),
      ),
    );
  }
}
