// import 'package:flutter/material.dart';
// import '../widgets/doctor_menu_drawer.dart';

// class AppointmentsPage extends StatefulWidget {
//   final Map<String, dynamic>? doctorData;

//   const AppointmentsPage({super.key, this.doctorData});

//   @override
//   State<AppointmentsPage> createState() => _AppointmentsPageState();
// }

// class _AppointmentsPageState extends State<AppointmentsPage> {
//   int _selectedDayIndex = 0;

//   // Dummy dates for the top horizontal selector
//   final List<Map<String, String>> _dates = [
//     {"day": "Mon", "date": "12"},
//     {"day": "Tue", "date": "13"},
//     {"day": "Wed", "date": "14"},
//     {"day": "Thu", "date": "15"},
//     {"day": "Fri", "date": "16"},
//     {"day": "Sat", "date": "17"},
//   ];

//   // Dummy appointments
//   final List<Map<String, dynamic>> _appointments = [
//     {
//       "patientName": "Ahmed Ali",
//       "time": "10:00 AM",
//       "duration": "30 Min",
//       "type": "Follow-up",
//       "status": "Upcoming",
//       "condition": "Alzheimer's",
//       "color": const Color(0xFF3673EA)
//     },
//     {
//       "patientName": "Sara Mohamed",
//       "time": "11:30 AM",
//       "duration": "45 Min",
//       "type": "New Consultation",
//       "status": "In Progress",
//       "condition": "Diabetes",
//       "color": const Color(0xFFF2994A)
//     },
//     {
//       "patientName": "Khaled Hassan",
//       "time": "02:00 PM",
//       "duration": "30 Min",
//       "type": "Routine Check",
//       "status": "Scheduled",
//       "condition": "Heart Disease",
//       "color": const Color(0xFFE63946)
//     },
//     {
//       "patientName": "Mona Ibrahim",
//       "time": "04:15 PM",
//       "duration": "60 Min",
//       "type": "Emergency",
//       "status": "Scheduled",
//       "condition": "Hypertension",
//       "color": const Color(0xFFD97706)
//     },
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF7F9FC), // خلفية فاتحة جداً وأنيقة
//       drawer: DoctorMenuDrawer(
//         current: DoctorMenuSection.appointments,
//         doctorData: widget.doctorData,
//       ),
//       appBar: PreferredSize(
//         preferredSize: const Size.fromHeight(70),
//         child: AppBar(
//           elevation: 0,
//           backgroundColor: Colors.transparent,
//           flexibleSpace: Container(
//             decoration: const BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [Color(0xFF3673EA), Color(0xFF54E581)],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//               borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
//             ),
//           ),
//           iconTheme: const IconThemeData(color: Colors.white),
//           title: const Text(
//             'My Appointments',
//             style: TextStyle(
//               color: Colors.white,
//               fontWeight: FontWeight.w700,
//               fontSize: 22,
//             ),
//           ),
//           centerTitle: true,
//         ),
//       ),
//       body: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const SizedBox(height: 20),
//           // جزء اختيار الأيام
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 16.0),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text(
//                   'October 2026',
//                   style: TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                     color: Color(0xFF2C3E50),
//                   ),
//                 ),
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF3673EA).withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: const Text(
//                     'Today',
//                     style: TextStyle(
//                       color: Color(0xFF3673EA),
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 16),
//           // Scrollable Date Selector
//           SizedBox(
//             height: 85,
//             child: ListView.builder(
//               physics: const BouncingScrollPhysics(),
//               scrollDirection: Axis.horizontal,
//               padding: const EdgeInsets.symmetric(horizontal: 12),
//               itemCount: _dates.length,
//               itemBuilder: (context, index) {
//                 final isSelected = index == _selectedDayIndex;
//                 return GestureDetector(
//                   onTap: () {
//                     setState(() {
//                       _selectedDayIndex = index;
//                     });
//                   },
//                   child: AnimatedContainer(
//                     duration: const Duration(milliseconds: 300),
//                     curve: Curves.easeInOut,
//                     width: 65,
//                     margin: const EdgeInsets.symmetric(horizontal: 6),
//                     decoration: BoxDecoration(
//                       gradient: isSelected
//                           ? const LinearGradient(
//                               colors: [Color(0xFF3673EA), Color(0xFF54E581)],
//                               begin: Alignment.topLeft,
//                               end: Alignment.bottomRight,
//                             )
//                           : null,
//                       color: isSelected ? null : Colors.white,
//                       borderRadius: BorderRadius.circular(24),
//                       boxShadow: [
//                         BoxShadow(
//                           color: isSelected
//                               ? const Color(0xFF3673EA).withOpacity(0.3)
//                               : Colors.black.withOpacity(0.04),
//                           blurRadius: 10,
//                           offset: const Offset(0, 4),
//                         ),
//                       ],
//                     ),
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Text(
//                           _dates[index]['day']!,
//                           style: TextStyle(
//                             fontSize: 13,
//                             color: isSelected ? Colors.white.withOpacity(0.9) : Colors.grey.shade500,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                         const SizedBox(height: 6),
//                         Text(
//                           _dates[index]['date']!,
//                           style: TextStyle(
//                             fontSize: 20,
//                             color: isSelected ? Colors.white : const Color(0xFF2C3E50),
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//           const SizedBox(height: 24),
//           // Appointment List
//           Expanded(
//             child: ListView.builder(
//               physics: const BouncingScrollPhysics(),
//               padding: const EdgeInsets.symmetric(horizontal: 16),
//               itemCount: _appointments.length,
//               itemBuilder: (context, index) {
//                 final appt = _appointments[index];
//                 return _buildAppointmentCard(appt);
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildAppointmentCard(Map<String, dynamic> appt) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.03),
//             blurRadius: 12,
//             offset: const Offset(0, 6),
//           ),
//         ],
//       ),
//       child: ClipRRect(
//         borderRadius: BorderRadius.circular(20),
//         child: Stack(
//           children: [
//             // Left color border indicating condition
//             Positioned(
//               left: 0,
//               top: 0,
//               bottom: 0,
//               child: Container(
//                 width: 6,
//                 color: appt['color'],
//               ),
//             ),
//             Padding(
//               padding: const EdgeInsets.all(16.0).copyWith(left: 22),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Row(
//                         children: [
//                           Icon(Icons.schedule, size: 16, color: Colors.grey.shade600),
//                           const SizedBox(width: 6),
//                           Text(
//                             "${appt['time']}  •  ${appt['duration']}",
//                             style: TextStyle(
//                               fontSize: 13,
//                               color: Colors.grey.shade700,
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                         ],
//                       ),
//                       _buildStatusBadge(appt['status']),
//                     ],
//                   ),
//                   const SizedBox(height: 14),
//                   Row(
//                     children: [
//                       CircleAvatar(
//                         radius: 22,
//                         backgroundColor: appt['color'].withOpacity(0.1),
//                         child: Icon(Icons.person, color: appt['color'], size: 24),
//                       ),
//                       const SizedBox(width: 14),
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               appt['patientName'],
//                               style: const TextStyle(
//                                 fontSize: 17,
//                                 fontWeight: FontWeight.w700,
//                                 color: Color(0xFF2C3E50),
//                               ),
//                             ),
//                             const SizedBox(height: 4),
//                             Text(
//                               appt['type'],
//                               style: const TextStyle(
//                                 fontSize: 13,
//                                 color: Colors.black54,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       Container(
//                         padding: const EdgeInsets.all(10),
//                         decoration: BoxDecoration(
//                           color: Colors.grey.shade100,
//                           shape: BoxShape.circle,
//                         ),
//                         child: const Icon(Icons.more_horiz, color: Colors.black54, size: 20),
//                       ),
//                     ],
//                   ),
//                   const Padding(
//                     padding: EdgeInsets.symmetric(vertical: 14.0),
//                     child: Divider(height: 1, color: Color(0xFFF0F0F0)),
//                   ),
//                   Row(
//                     children: [
//                       Icon(Icons.medical_information_outlined, size: 16, color: appt['color']),
//                       const SizedBox(width: 6),
//                       Text(
//                         appt['condition'],
//                         style: TextStyle(
//                           fontSize: 13,
//                           color: appt['color'],
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                       const Spacer(),
//                       ElevatedButton(
//                         onPressed: () {},
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: const Color(0xFFF0F4FF),
//                           foregroundColor: const Color(0xFF3673EA),
//                           elevation: 0,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                           minimumSize: Size.zero,
//                         ),
//                         child: const Text('View Patient', style: TextStyle(fontWeight: FontWeight.w600)),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildStatusBadge(String status) {
//     Color bg;
//     Color fg;
//     if (status == "Upcoming" || status == "Scheduled") {
//       bg = const Color(0xFF3673EA).withOpacity(0.1);
//       fg = const Color(0xFF3673EA);
//     } else if (status == "In Progress") {
//       bg = const Color(0xFFF2994A).withOpacity(0.1);
//       fg = const Color(0xFFF2994A);
//     } else {
//       bg = Colors.grey.shade200;
//       fg = Colors.black54;
//     }

//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//       decoration: BoxDecoration(
//         color: bg,
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Text(
//         status,
//         style: TextStyle(
//           fontSize: 11,
//           color: fg,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//     );
//   }
// }