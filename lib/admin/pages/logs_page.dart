import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'app_theme.dart';
import '../services/admin_service.dart';

class LogsPage extends StatefulWidget {
  @override
  _LogsPageState createState() => _LogsPageState();
}

class _LogsPageState extends State<LogsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "System Logs",
          style: TextStyle(
              fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.accent,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white54,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          tabs: const [
            Tab(text: "ALL LOGS", icon: Icon(Icons.list_alt_rounded)),
            Tab(text: "PATIENT LOGINS", icon: Icon(Icons.login_rounded)),
            Tab(text: "NEW PATIENTS", icon: Icon(Icons.person_add_rounded)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          LogListView(logType: LogType.all),
          LogListView(logType: LogType.patientLogins),
          LogListView(logType: LogType.newPatients),
        ],
      ),
    );
  }
}

enum LogType { all, patientLogins, newPatients }

class LogListView extends StatefulWidget {
  final LogType logType;

  const LogListView({Key? key, required this.logType}) : super(key: key);

  @override
  _LogListViewState createState() => _LogListViewState();
}

class _LogListViewState extends State<LogListView> {
  List<dynamic> logs = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    setState(() => isLoading = true);
    List<dynamic>? fetchedLogs;
    try {
      if (widget.logType == LogType.all) {
        fetchedLogs = await AdminService().getLogs();
      } else if (widget.logType == LogType.patientLogins) {
        fetchedLogs = await AdminService().getPatientLogins();
      } else if (widget.logType == LogType.newPatients) {
        fetchedLogs = await AdminService().getNewPatientsLogs();
      }
    } catch (e) {
      print("Error fetching logs: \$e");
    }

    if (mounted) {
      setState(() {
        logs = fetchedLogs ?? [];
        isLoading = false;
      });
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'Unknown Date';
    try {
      final dateTime = DateTime.parse(dateStr);
      return DateFormat('MMM dd, yyyy - hh:mm a').format(dateTime.toLocal());
    } catch (e) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppColors.accent, strokeWidth: 3),
            const SizedBox(height: 16),
            Text("Loading logs...", style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
          ],
        ),
      );
    }

    if (logs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history_rounded, size: 64, color: AppColors.textSecondary.withOpacity(0.4)),
            const SizedBox(height: 16),
            Text("No logs found", style: TextStyle(fontSize: 18, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadLogs,
      color: AppColors.accent,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        itemCount: logs.length,
        itemBuilder: (context, index) {
          final log = logs[index];
          if (log is! Map) {
            return _buildSimpleLogCard(log.toString(), index);
          }
          return _buildMapLogCard(Map<String, dynamic>.from(log), index);
        },
      ),
    );
  }

  Widget _buildSimpleLogCard(String text, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: AppColors.accent, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14, color: AppColors.textPrimary))),
        ],
      ),
    );
  }

  String _formatLogTitle(Map<String, dynamic> log) {
    // 1. Check for specific action or type or event strings first
    final rawTitle = log['action'] ?? log['type'] ?? log['event'] ?? log['message'] ?? log['msg'] ?? log['description'];
    
    if (rawTitle != null) {
      String titleStr = rawTitle.toString();
      // Clean snake_case or kebab-case to Title Case
      titleStr = titleStr
          .replaceAll('_', ' ')
          .replaceAll('-', ' ')
          .split(' ')
          .map((word) => word.isEmpty ? '' : '${word[0].toUpperCase()}${word.substring(1)}')
          .join(' ');
      
      // If it contains email, let's display it nicely
      if (log['email'] != null) {
        return "$titleStr: ${log['email']}";
      }
      return titleStr;
    }

    // 2. Fallbacks based on LogType
    switch (widget.logType) {
      case LogType.all:
        if (log['email'] != null) {
          return "Activity: ${log['email']}";
        }
        return 'System Log';
      case LogType.patientLogins:
        if (log['email'] != null) {
          return 'Patient Login: ${log['email']}';
        } else if (log['userId'] != null) {
          return 'Patient Login: User ${log['userId']}';
        }
        return 'Patient Login';
      case LogType.newPatients:
        if (log['email'] != null) {
          return 'New Patient: ${log['email']}';
        } else if (log['name'] != null) {
          return 'New Patient: ${log['name']}';
        }
        return 'New Patient Registered';
    }
  }

  Widget _buildMapLogCard(Map<String, dynamic> log, int index) {
    final title = _formatLogTitle(log);
    final date = log['createdAt'] ?? log['timestamp'] ?? log['date'];
    
    // Extract remaining keys for details
    final details = Map<String, dynamic>.from(log);
    details.remove('action');
    details.remove('type');
    details.remove('event');
    details.remove('message');
    details.remove('msg');
    details.remove('description');
    details.remove('createdAt');
    details.remove('timestamp');
    details.remove('date');
    details.remove('id');
    details.remove('_id');

    // Dynamic icon and color styling
    IconData leadingIcon = Icons.event_note_rounded;
    Color iconColor = AppColors.accent;
    Color bgLightColor = AppColors.accent.withOpacity(0.1);

    final actionLower = (log['action']?.toString() ?? '').toLowerCase();
    final typeLower = (log['type']?.toString() ?? '').toLowerCase();

    if (widget.logType == LogType.patientLogins || 
        actionLower.contains('login') || 
        typeLower.contains('login')) {
      leadingIcon = Icons.login_rounded;
      iconColor = AppColors.cardGreen;
      bgLightColor = AppColors.cardGreen.withOpacity(0.1);
    } else if (widget.logType == LogType.newPatients || 
               actionLower.contains('register') || 
               actionLower.contains('create')) {
      leadingIcon = Icons.person_add_rounded;
      iconColor = AppColors.cardOrange;
      bgLightColor = AppColors.cardOrange.withOpacity(0.1);
    } else if (actionLower.contains('delete') || actionLower.contains('remove')) {
      leadingIcon = Icons.delete_forever_rounded;
      iconColor = AppColors.cardRed;
      bgLightColor = AppColors.cardRed.withOpacity(0.1);
    } else if (actionLower.contains('disable') || actionLower.contains('enable')) {
      leadingIcon = Icons.settings_power_rounded;
      iconColor = AppColors.cardBlue;
      bgLightColor = AppColors.cardBlue.withOpacity(0.1);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
        shape: const Border(),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: bgLightColor, borderRadius: BorderRadius.circular(10)),
          child: Icon(leadingIcon, color: iconColor, size: 20),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textPrimary),
        ),
        subtitle: date != null ? Text(
          _formatDate(date.toString()),
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ) : null,
        children: details.entries.map((e) {
          // Format keys for user readability (e.g. camelCase -> Word case)
          String keyStr = e.key;
          if (keyStr.length > 1) {
            keyStr = keyStr[0].toUpperCase() + keyStr.substring(1).replaceAllMapped(
              RegExp(r'([A-Z])'), 
              (Match m) => ' ${m[1]}'
            );
          } else {
            keyStr = keyStr.toUpperCase();
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 110,
                  child: Text(
                    "$keyStr:",
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                  ),
                ),
                Expanded(
                  child: Text(
                    e.value.toString(),
                    style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
