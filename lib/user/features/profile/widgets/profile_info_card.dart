// import 'package:flutter/material.dart';

// class ProfileInfoCard extends StatelessWidget {
//   final String name;
//   final String phone;
//   final String email;
//   final String city;

//   const ProfileInfoCard({
//     super.key,
//     required this.name,
//     required this.phone,
//     required this.email,
//     required this.city,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       // elevation: 0,
//       // // color: Colors.white,
//       // margin: const EdgeInsets.symmetric(horizontal: 16),
//       // shape: RoundedRectangleBorder(
//       //   borderRadius: BorderRadius.circular(18),
//       //   side: BorderSide(color: Colors.grey.shade200),
//       // ),
//       child: Column(
//         children: [
//           _ProfileInfoTile(
//             icon: Icons.person_outline,
//             title: "Name",
//             value: name,
//           ),
//           const Divider(height: 1),

//           _ProfileInfoTile(
//             icon: Icons.phone_outlined,
//             title: "Phone",
//             value: phone,
//           ),
//           const Divider(height: 1),

//           _ProfileInfoTile(
//             icon: Icons.email_outlined,
//             title: "Email",
//             value: email,
//           ),
//           const Divider(height: 1),

//           _ProfileInfoTile(
//             icon: Icons.location_city_outlined,
//             title: "City",
//             value: city,
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _ProfileInfoTile extends StatelessWidget {
//   final IconData icon;
//   final String title;
//   final String value;

//   const _ProfileInfoTile({
//     required this.icon,
//     required this.title,
//     required this.value,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return ListTile(
//       leading: Icon(icon, color: const Color(0xFFFD8A37)),
//       title: Text(
//         title,
//         style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
//       ),
//       subtitle: Padding(
//         padding: const EdgeInsets.only(top: 2),
//         child: Text(
//           value,
//           style: const TextStyle(
//             fontSize: 16,
//             fontWeight: FontWeight.w600,
//             color: Colors.black87,
//           ),
//         ),
//       ),
//     );
//   }
// }
