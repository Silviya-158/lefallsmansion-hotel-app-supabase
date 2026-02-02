import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import './login_page.dart';

class RoomsPage extends StatelessWidget {
  RoomsPage({super.key});

  final supabase = Supabase.instance.client;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Available Rooms"),
        actions: [
          // 🚪 Logout Button
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await supabase.auth.signOut();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: supabase.from('rooms').stream(primaryKey: ['id']),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No rooms available"));
          }

          final rooms = snapshot.data!;

          return ListView.builder(
            itemCount: rooms.length,
            itemBuilder: (context, index) {
              final room = rooms[index];

              // ✅ IMPROVED UI CARD
              return Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                margin:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // LEFT SIDE: ROOM INFO
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Room ${room['room_number']}",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "₹${room['price']} / night",
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.teal,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Chip(
                            label: Text(
                              room['status'],
                              style: const TextStyle(color: Colors.white),
                            ),
                            backgroundColor:
                            room['status'] == 'available'
                                ? Colors.green
                                : Colors.red,
                          ),
                        ],
                      ),

                      // RIGHT SIDE: ACTION
                      room['status'] == 'available'
                          ? ElevatedButton(
                        onPressed: () {
                          bookRoom(context, room['id']);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text("Book"),
                      )
                          : const Icon(
                        Icons.lock,
                        color: Colors.red,
                        size: 28,
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // ---------------- BOOK ROOM ----------------

  Future<void> bookRoom(BuildContext context, int roomId) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login to book a room")),
      );
      return;
    }

    try {
      await supabase.from('bookings').insert({
        'user_id': user.id,
        'room_id': roomId,
        'check_in': DateTime.now().toIso8601String(),
        'check_out':
        DateTime.now().add(const Duration(days: 1)).toIso8601String(),
        'status': 'confirmed',
      });

      await supabase
          .from('rooms')
          .update({'status': 'booked'})
          .eq('id', roomId);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Room booked successfully")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Booking failed")),
      );
    }
  }
}