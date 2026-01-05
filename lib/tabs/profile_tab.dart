import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  // Helper to wrap widgets in a slide-fade animation
  Widget _animatedItem(Widget child, int delayIndex) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 400 + (delayIndex * 150)),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "PROFILE",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_note, color: Colors.black, size: 28),
            onPressed: () => context.push('/edit_profile'),
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user?.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.black));
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("No Profile Data Found"));
          }

          var userData = snapshot.data!.data() as Map<String, dynamic>;
          String? profilePicBase64 = userData['profilePicture'];

          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 20),

                // 1. Profile Picture Animation
                _animatedItem(
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.grey[200],
                    backgroundImage:
                    (profilePicBase64 != null && profilePicBase64.isNotEmpty)
                        ? MemoryImage(base64Decode(profilePicBase64))
                        : null,
                    child: (profilePicBase64 == null || profilePicBase64.isEmpty)
                        ? const Icon(Icons.person, size: 60, color: Colors.grey)
                        : null,
                  ),
                  0,
                ),

                const SizedBox(height: 15),

                // 2. Name & Membership Animation
                _animatedItem(
                  Column(
                    children: [
                      Text(
                        (userData['fullName'] ?? "User").toUpperCase(),
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 22,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const Text(
                        "Basic member",
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                    ],
                  ),
                  1,
                ),

                const SizedBox(height: 30),

                // 3. Stats Row Animation
                _animatedItem(
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildPhysicalStat(
                          _formatValue(userData['currentWeight']),
                          (userData['weightUnit'] ?? 'kg').toLowerCase(),
                          "Weight",
                        ),
                        _buildVerticalDivider(),
                        _buildPhysicalStat(
                          _formatValue(userData['height']),
                          (userData['heightUnit'] ?? 'cm').toLowerCase(),
                          "Height",
                        ),
                        _buildVerticalDivider(),
                        _buildPhysicalStat(
                          "${userData['age'] ?? '--'}",
                          "year",
                          "Age",
                        ),
                      ],
                    ),
                  ),
                  2,
                ),

                const SizedBox(height: 40),

                // 4. Section Header Animation
                _animatedItem(_buildSectionHeader("Goal"), 3),

                const SizedBox(height: 15),

                // 5. Goal List Animation
                _animatedItem(_buildGoalList(), 4),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPhysicalStat(String value, String unit, String label) {
    return Column(
      children: [
        RichText(
          text: TextSpan(
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
            children: [
              TextSpan(text: value),
              TextSpan(
                text: " $unit",
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
      ],
    );
  }

  Widget _buildVerticalDivider() =>
      Container(height: 30, width: 1, color: Colors.grey[300]);

  Widget _buildSectionHeader(String title) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
      ),
    ),
  );

  Widget _buildGoalList() {
    final goals = [
      {'name': 'Yoga', 'img': 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?w=200&q=80'},
      {'name': 'Gym', 'img': 'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=200&q=80'},
      {'name': 'Cardio', 'img': 'https://images.unsplash.com/photo-1538805060514-97d9cc17730c?w=200&q=80'},
      {'name': 'Stretch', 'img': 'https://images.unsplash.com/photo-1552196563-55cd4e45efb3?w=200&q=80'},
    ];
    return SizedBox(
      height: 110,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        itemCount: goals.length,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            children: [
              CircleAvatar(
                radius: 35,
                backgroundImage: NetworkImage(goals[index]['img']!),
              ),
              const SizedBox(height: 8),
              Text(
                goals[index]['name']!,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatValue(dynamic value) {
    if (value == null || value == '--') return '--';
    double? numValue = double.tryParse(value.toString());
    if (numValue == null) return value.toString();
    return numValue.toStringAsFixed(2);
  }
}