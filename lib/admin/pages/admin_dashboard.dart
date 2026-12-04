import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'list_page.dart';
import '../services/admin_service.dart';
import 'upload_page.dart';
import 'logs_page.dart';


class AdminDashboard extends StatefulWidget {
  @override
  _AdminDashboardState createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard>
    with SingleTickerProviderStateMixin {
  int _currentNavIndex = 0;
  late AnimationController _animationController;
  Map<String, dynamic>? overviewData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animationController.forward();
    _loadOverview();
  }

  Future<void> _loadOverview() async {
    final data = await AdminService().getOverview();
    if (mounted) {
      setState(() {
        overviewData = data;
        isLoading = false;
      });
    }
  }

  String? _getCount(String role) {
    if (overviewData == null) return null;

    var data = overviewData!['data'] ?? overviewData!;
    if (data is! Map) return null;

    String? countStr;
    if (role == 'patient') {
      countStr =
          data['patients']?.toString() ??
          data['total_patients']?.toString() ??
          data['patient_count']?.toString();
    } else if (role == 'doctor') {
      countStr =
          data['doctors']?.toString() ??
          data['total_doctors']?.toString() ??
          data['doctor_count']?.toString();
    } else if (role == 'caregiver') {
      countStr =
          data['caregivers']?.toString() ??
          data['total_caregivers']?.toString() ??
          data['caregiver_count']?.toString();
    } else if (role == '') {
      // All Users
      countStr =
          data['total']?.toString() ??
          data['total_users']?.toString() ??
          data['users']?.toString() ??
          data['all_users']?.toString();
    }

    return countStr;
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Icon(Icons.menu_rounded, color: Colors.white, size: 26),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.psychology_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              "Admin Panel",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white.withOpacity(0.2),
              child: const Icon(
                Icons.person_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
        elevation: 0,
      ),
      body: Column(
        children: [
          // ─── Header Wave ───
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            decoration: const BoxDecoration(
              color: AppColors.primaryDark,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Welcome back! 👋",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  "Manage your AlzWare users",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ─── Grid Cards ───
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  double crossAxisSpacing = 14;
                  double mainAxisSpacing = 14;
                  
                  // 2 columns, 3 rows for 5 items
                  double cellWidth = (constraints.maxWidth - crossAxisSpacing) / 2;
                  double cellHeight = (constraints.maxHeight - (mainAxisSpacing * 2)) / 3;
                  double ratio = cellWidth / cellHeight;
                  
                  return GridView.count(
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: crossAxisSpacing,
                    mainAxisSpacing: mainAxisSpacing,
                    childAspectRatio: ratio,
                children: [
                  _buildDashboardCard(
                    context,
                    title: "Patients",
                    icon: Icons.person_rounded,
                    role: "patient",
                    color: AppColors.cardBlue,
                    index: 0,
                    count: _getCount('patient'),
                  ),
                  _buildDashboardCard(
                    context,
                    title: "Doctors",
                    icon: Icons.medical_services_rounded,
                    role: "doctor",
                    color: AppColors.cardBlue,
                    index: 1,
                    count: _getCount('doctor'),
                  ),
                  _buildDashboardCard(
                    context,
                    title: "Caregivers",
                    icon: Icons.family_restroom_rounded,
                    role: "caregiver",
                    color: AppColors.cardBlue,
                    index: 2,
                    count: _getCount('caregiver'),
                  ),
                  _buildDashboardCard(
                    context,
                    title: "All Users",
                    icon: Icons.analytics_rounded,
                    role: "",
                    color: AppColors.cardRed,
                    index: 3,
                    count: _getCount(''),
                  ),
                  _buildDashboardCard(
                    context,
                    title: "Train Model",
                    icon: Icons.model_training_rounded,
                    color: AppColors.cardGreen,
                    index: 4,
                    destination: const UploadPage(),
                  ),
                  _buildDashboardCard(
                    context,
                    title: "Logs",
                    icon: Icons.history_rounded,
                    color: AppColors.accent,
                    index: 5,
                    destination: LogsPage(),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    ],
  ),

      // ─── Bottom Navigation ───
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.primaryDark,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentNavIndex,
          onTap: (index) {
            setState(() {
              _currentNavIndex = index;
            });
          },
          backgroundColor: AppColors.primaryDark,
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.white54,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded),
              activeIcon: Icon(Icons.dashboard_rounded, size: 28),
              label: "Dashboard",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.apps_rounded),
              activeIcon: Icon(Icons.apps_rounded, size: 28),
              label: "Menu",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required int index,
    String? count,
    String? role,
    Widget? destination,
  }) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        final delay = index * 0.15;
        final animValue = Curves.easeOutBack.transform(
          ((_animationController.value - delay) / (1 - delay)).clamp(0.0, 1.0),
        );
        return Transform.scale(
          scale: 0.5 + (0.5 * animValue),
          child: Opacity(opacity: animValue, child: child),
        );
      },
      child: GestureDetector(
        onTap: () {
          if (destination != null) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (c) => destination),
            );
          } else if (role != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (c) => UsersListPage(role: role, title: title),
              ),
            );
          }
        },
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.35),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            children: [
              // خلفية decorative
              Positioned(
                top: -20,
                right: -20,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.08),
                  ),
                ),
              ),
              Positioned(
                bottom: -10,
                left: -10,
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.05),
                  ),
                ),
              ),
              // المحتوى
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(icon, size: 36, color: Colors.white),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                    if (count != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          count,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// AnimatedBuilder مساعد (لأن AnimatedBuilder الأصلي يحتاج builder)
class AnimatedBuilder extends AnimatedWidget {
  final Widget? child;
  final Widget Function(BuildContext, Widget?) builder;

  const AnimatedBuilder({
    Key? key,
    required Animation<double> animation,
    required this.builder,
    this.child,
  }) : super(key: key, listenable: animation);

  @override
  Widget build(BuildContext context) {
    return builder(context, child);
  }
}
