import 'package:flutter/material.dart';
import 'app_theme.dart';
import '../services/admin_service.dart';

class UserDetailPage extends StatelessWidget {
  final Map<String, dynamic> user;
  UserDetailPage({required this.user});

  // ─── أيقونة مناسبة لكل نوع بيانات ───
  IconData _getIcon(String key) {
    final k = key.toLowerCase();
    if (k.contains('name')) return Icons.person_rounded;
    if (k.contains('email')) return Icons.email_rounded;
    if (k.contains('phone')) return Icons.phone_rounded;
    if (k.contains('gender')) return Icons.wc_rounded;
    if (k.contains('age')) return Icons.cake_rounded;
    if (k.contains('city')) return Icons.location_city_rounded;
    if (k.contains('address')) return Icons.place_rounded;
    if (k.contains('hospital')) return Icons.local_hospital_rounded;
    if (k.contains('disease') || k.contains('chronic')) return Icons.medical_information_rounded;
    if (k.contains('special')) return Icons.star_rounded;
    if (k.contains('clinic')) return Icons.business_rounded;
    if (k.contains('relation')) return Icons.family_restroom_rounded;
    if (k.contains('role')) return Icons.badge_rounded;
    if (k.contains('patient')) return Icons.accessible_rounded;
    if (k.contains('doctor')) return Icons.medical_services_rounded;
    if (k.contains('care_giver') || k.contains('caregiver')) return Icons.family_restroom_rounded;
    if (k.contains('prescription')) return Icons.medication_rounded;
    if (k.contains('created') || k.contains('date')) return Icons.calendar_today_rounded;
    return Icons.info_outline_rounded;
  }

  // ─── لون لتصنيف المعلومات ───
  Color _getColor(String key) {
    final k = key.toLowerCase();
    if (k.contains('name') || k.contains('gender') || k.contains('age')) return AppColors.primary;
    if (k.contains('email') || k.contains('phone')) return AppColors.accent;
    if (k.contains('hospital') || k.contains('disease') || k.contains('special') || k.contains('prescription')) return AppColors.cardGreen;
    if (k.contains('city') || k.contains('address')) return AppColors.cardOrange;
    if (k.contains('patient')) return const Color(0xFF0277BD);
    if (k.contains('doctor')) return const Color(0xFF2E7D32);
    if (k.contains('care_giver') || k.contains('caregiver')) return const Color(0xFFEF6C00);
    return AppColors.textSecondary;
  }

  // ─── اسم مفرد للعناصر ───
  String _getSingularName(String key) {
    final k = key.toLowerCase();
    if (k.contains('patient')) return 'Patient';
    if (k.contains('doctor')) return 'Doctor';
    if (k.contains('care_giver') || k.contains('caregiver')) return 'Caregiver';
    if (k.contains('prescription')) return 'Prescription';
    // Remove trailing 's' if exists as fallback
    if (key.endsWith('s')) return key.substring(0, key.length - 1);
    return key;
  }

  // ─── عنوان مقروء لكل section ───
  String _getSectionTitle(String key) {
    final k = key.toLowerCase();
    if (k.contains('patient')) return '👤 Patient Information';
    if (k.contains('doctor')) return '🩺 Doctor Information';
    if (k.contains('care_giver') || k.contains('caregiver')) return '🤝 Caregiver Information';
    if (k.contains('prescription')) return '💊 Prescriptions';
    return key.replaceAll('_', ' ').toUpperCase();
  }

  // ─── أيقونة الـ Section ───
  IconData _getSectionIcon(String key) {
    final k = key.toLowerCase();
    if (k.contains('patient')) return Icons.accessible_rounded;
    if (k.contains('doctor')) return Icons.medical_services_rounded;
    if (k.contains('care_giver') || k.contains('caregiver')) return Icons.family_restroom_rounded;
    if (k.contains('prescription')) return Icons.medication_rounded;
    return Icons.folder_rounded;
  }

  @override
  Widget build(BuildContext context) {
    // فصل البيانات العادية عن البيانات المتداخلة
    final simpleDetails = <MapEntry<String, dynamic>>[];
    final nestedDetails = <MapEntry<String, dynamic>>[];

    for (var entry in user.entries) {
      if (entry.key == 'id' || entry.key == '_id') continue; // تخطي الـ ID الرئيسي فقط
      if (entry.value is Map || entry.value is List) {
        nestedDetails.add(entry);
      } else {
        simpleDetails.add(entry);
      }
    }

    final String userName = user['name'] ?? 'User';
    final String userEmail = user['email'] ?? '';
    final String initial = userName.isNotEmpty ? userName[0].toUpperCase() : '?';

    final String userId = user['id']?.toString() ?? user['patient_id']?.toString() ?? '';
    final bool isPatient = user.containsKey('patient') || user.containsKey('patient_id') || user['role'] == 'patient';

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: isPatient && userId.isNotEmpty ? _buildPatientActions(context, userId) : null,
      body: CustomScrollView(
        slivers: [
          // ─── Header ───
          SliverAppBar(
            expandedHeight: 220, pinned: true,
            backgroundColor: AppColors.primaryDark,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 18),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      Container(
                        width: 80, height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                        ),
                        child: Center(child: Text(initial, style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold))),
                      ),
                      const SizedBox(height: 14),
                      Text(userName, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      if (userEmail.isNotEmpty)
                        Text(userEmail, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14)),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ─── Basic Info Section ───
          SliverToBoxAdapter(child: _buildSectionHeader("User Information")),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                var entry = simpleDetails[index];
                return _buildInfoCard(entry.key, entry.value?.toString() ?? 'N/A');
              }, childCount: simpleDetails.length),
            ),
          ),

          // ─── Nested Data Sections ───
          ...nestedDetails.map((entry) {
            if (entry.value is Map) {
              return _buildNestedMapSection(entry.key, Map<String, dynamic>.from(entry.value));
            } else if (entry.value is List) {
              return _buildNestedListSection(entry.key, List.from(entry.value));
            }
            return const SliverToBoxAdapter(child: SizedBox.shrink());
          }),

          const SliverToBoxAdapter(child: SizedBox(height: 30)),
        ],
      ),
    );
  }

  // ─── Patient Actions ───
  Widget _buildPatientActions(BuildContext context, String userId) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildActionButton(
              context,
              label: "Disable",
              icon: Icons.block_rounded,
              color: AppColors.cardOrange,
              onTap: () => _handleAction(context, userId, "disable"),
            ),
            _buildActionButton(
              context,
              label: "Enable",
              icon: Icons.check_circle_outline_rounded,
              color: AppColors.cardGreen,
              onTap: () => _handleAction(context, userId, "enable"),
            ),
            _buildActionButton(
              context,
              label: "Delete",
              icon: Icons.delete_outline_rounded,
              color: AppColors.cardRed,
              onTap: () => _confirmDelete(context, userId),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, {required String label, required IconData icon, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  void _handleAction(BuildContext context, String userId, String action) async {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Processing...")));
    final success = await AdminService().updatePatientAccountAction(userId, action);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Account \${action}d successfully."), backgroundColor: AppColors.cardGreen));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to \$action account."), backgroundColor: AppColors.cardRed));
    }
  }

  void _confirmDelete(BuildContext context, String userId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirm Delete"),
        content: const Text("Are you sure you want to permanently delete this patient?"),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel", style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _handleAction(context, userId, "delete");
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.cardRed, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            child: const Text("Delete", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ─── Section Header ───
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: Row(children: [
        Container(width: 4, height: 20, decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 10),
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      ]),
    );
  }

  // ─── كارت معلومة واحدة ───
  Widget _buildInfoCard(String key, String value) {
    final icon = _getIcon(key);
    final color = _getColor(key);
    final label = key.toUpperCase().replaceAll('_', ' ');
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary, letterSpacing: 0.8)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
          ])),
        ]),
      ),
    );
  }

  // ═══════════════════════════════════════════════════
  //  عرض Map متداخل (مثل: patient, doctor, care_giver)
  // ═══════════════════════════════════════════════════
  Widget _buildNestedMapSection(String key, Map<String, dynamic> data) {
    final sectionTitle = _getSectionTitle(key);
    final sectionIcon = _getSectionIcon(key);
    final sectionColor = _getColor(key);

    // فلترة الـ IDs الرئيسية والقيم الفارغة
    final entries = data.entries
        .where((e) => e.key != 'id' && e.key != '_id' && e.value != null && e.value.toString().isNotEmpty)
        .toList();

    if (entries.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

    // لو فيه بيانات متداخلة جوه (nested inside nested)
    final simpleEntries = entries.where((e) => e.value is! Map && e.value is! List).toList();
    final nestedEntries = entries.where((e) => e.value is Map || e.value is List).toList();

    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header مع أيقونة ولون
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: Row(children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: sectionColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(sectionIcon, color: sectionColor, size: 20),
              ),
              const SizedBox(width: 12),
              Text(sectionTitle, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: sectionColor)),
            ]),
          ),

          // كارت يحتوي كل البيانات
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: sectionColor.withOpacity(0.15), width: 1),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Column(
              children: [
                ...simpleEntries.asMap().entries.map((mapEntry) {
                  final idx = mapEntry.key;
                  final entry = mapEntry.value;
                  final label = entry.key.replaceAll('_', ' ');
                  final icon = _getIcon(entry.key);
                  final color = _getColor(entry.key);

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(children: [
                          Container(
                            width: 38, height: 38,
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(icon, color: color, size: 18),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                label[0].toUpperCase() + label.substring(1),
                                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                entry.value.toString(),
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                              ),
                            ],
                          )),
                        ]),
                      ),
                      if (idx < simpleEntries.length - 1)
                        Divider(height: 1, indent: 66, color: AppColors.divider),
                    ],
                  );
                }),
                // لو فيه بيانات متداخلة جوه
                ...nestedEntries.map((entry) {
                  if (entry.value is List) {
                    return _buildInlineList(entry.key, List.from(entry.value));
                  }
                  return const SizedBox.shrink();
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════
  //  عرض List متداخل (مثل: prescriptions)
  // ═══════════════════════════════════════════════════
  Widget _buildNestedListSection(String key, List data) {
    final sectionTitle = _getSectionTitle(key);
    final sectionIcon = _getSectionIcon(key);
    final sectionColor = _getColor(key);

    if (data.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: Row(children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: sectionColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(sectionIcon, color: sectionColor, size: 20),
              ),
              const SizedBox(width: 12),
              Text(sectionTitle, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: sectionColor)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: sectionColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text("${data.length}", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: sectionColor)),
              ),
            ]),
          ),

          // عرض كل عنصر في الـ List
          ...data.asMap().entries.map((mapEntry) {
            final idx = mapEntry.key;
            final item = mapEntry.value;

            if (item is Map) {
              return _buildListItemCard(idx, Map<String, dynamic>.from(item), sectionColor, key);
            } else {
              // لو عنصر بسيط (نص)
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4)],
                ),
                child: Row(children: [
                  Container(
                    width: 28, height: 28,
                    decoration: BoxDecoration(color: sectionColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                    child: Center(child: Text("${idx + 1}", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: sectionColor))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(item.toString(), style: const TextStyle(fontSize: 14, color: AppColors.textPrimary))),
                ]),
              );
            }
          }),
        ],
      ),
    );
  }

  // ─── كارت عنصر من List (مثلاً prescription واحد) ───
  Widget _buildListItemCard(int index, Map<String, dynamic> item, Color accentColor, String listKey) {
    final entries = item.entries
        .where((e) => e.key != 'id' && e.key != '_id' && e.value != null && e.value.toString().isNotEmpty)
        .toList();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withOpacity(0.12), width: 1),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          // Header بالرقم
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.05),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
              ),
            ),
            child: Row(children: [
              Container(
                width: 28, height: 28,
                decoration: BoxDecoration(color: accentColor.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                child: Center(child: Text("#${index + 1}", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: accentColor))),
              ),
              const SizedBox(width: 10),
              Text("${_getSingularName(listKey)} ${index + 1}", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: accentColor)),
            ]),
          ),
          // البيانات
          ...entries.asMap().entries.map((mapEntry) {
            final idx = mapEntry.key;
            final entry = mapEntry.value;
            final label = entry.key.replaceAll('_', ' ');

            return Column(children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(children: [
                  SizedBox(
                    width: 110,
                    child: Text(
                      label[0].toUpperCase() + label.substring(1),
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      entry.value.toString(),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                    ),
                  ),
                ]),
              ),
              if (idx < entries.length - 1)
                Divider(height: 1, indent: 16, endIndent: 16, color: AppColors.divider),
            ]);
          }),
        ],
      ),
    );
  }

  // ─── List داخل Map (مثلاً prescriptions جوه patient) ───
  Widget _buildInlineList(String key, List data) {
    if (data.isEmpty) return const SizedBox.shrink();
    final color = _getColor(key);
    final label = key.replaceAll('_', ' ');

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 12),
          Row(children: [
            Icon(_getIcon(key), color: color, size: 18),
            const SizedBox(width: 8),
            Text(
              "${label[0].toUpperCase()}${label.substring(1)} (${data.length})",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color),
            ),
          ]),
          const SizedBox(height: 10),
          ...data.asMap().entries.map((mapEntry) {
            final item = mapEntry.value;
            if (item is Map) {
              final entries = item.entries.where((e) => e.key != 'id' && e.key != '_id' && e.value != null).toList();
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: color.withOpacity(0.1)),
                ),
                child: Column(
                  children: entries.map((e) {
                    final lbl = e.key.replaceAll('_', ' ');
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(children: [
                        SizedBox(
                          width: 100,
                          child: Text("${lbl[0].toUpperCase()}${lbl.substring(1)}", style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        ),
                        Expanded(child: Text(e.value.toString(), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary))),
                      ]),
                    );
                  }).toList(),
                ),
              );
            }
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text("• ${item.toString()}", style: const TextStyle(fontSize: 13, color: AppColors.textPrimary)),
            );
          }),
        ],
      ),
    );
  }
}