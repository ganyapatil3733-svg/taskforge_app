import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  List<Map<String, String>> notifications = [];

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  // ================= LOAD NOTIFICATIONS =================

  Future<void> loadNotifications() async {
    final prefs = await SharedPreferences.getInstance();

    final data = prefs.getString("notification_history");

    if (data == null) {
      return;
    }

    final allNotifications = List<Map<String, String>>.from(
      jsonDecode(data).map((item) => Map<String, String>.from(item)),
    );

    final now = DateTime.now();

    // ================= FILTER =================

    final visibleNotifications = allNotifications.where((notification) {
      final scheduledAt = notification["scheduledAt"] ?? "";

      if (scheduledAt.isEmpty) {
        return true;
      }

      try {
        final scheduledTime = DateTime.parse(scheduledAt);

        return !scheduledTime.isAfter(now);
      } catch (e) {
        return true;
      }
    }).toList();

    setState(() {
      notifications = visibleNotifications;
    });
  }

  // ================= DELETE NOTIFICATION =================

  Future<void> deleteNotification(Map<String, String> notification) async {
    final prefs = await SharedPreferences.getInstance();

    final data = prefs.getString("notification_history");

    if (data == null) {
      return;
    }

    final allNotifications = List<Map<String, String>>.from(
      jsonDecode(data).map((item) => Map<String, String>.from(item)),
    );

    // Remove selected notification
    allNotifications.remove(notification);

    await prefs.setString("notification_history", jsonEncode(allNotifications));

    // Update screen immediately
    setState(() {
      notifications.remove(notification);
    });
  }

  // ================= DELETE CONFIRMATION =================

  Future<void> confirmDelete(Map<String, String> notification) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            "Delete Notification",
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
          ),

          content: const Text(
            "Are you sure you want to delete this notification?",
          ),

          actions: [
            // ================= NO =================
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text(
                "No",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // ================= YES =================
            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text(
                "Yes",
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      await deleteNotification(notification);
    }
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    // ================= GROUP BY DATE =================

    final Map<String, List<Map<String, String>>> grouped = {};

    for (final notification in notifications) {
      final date = notification["date"] ?? "Unknown Date";

      grouped.putIfAbsent(date, () => []);

      grouped[date]!.add(notification);
    }

    final dates = grouped.keys.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Notifications",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),

      body: notifications.isEmpty
          ? const Center(
              child: Text(
                "No notifications yet",
                style: TextStyle(fontSize: 17, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),

              itemCount: dates.length,

              itemBuilder: (context, index) {
                final date = dates[index];

                final dayNotifications = grouped[date]!;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    // ================= DATE =================
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 12),

                      child: Text(
                        date,

                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    // ================= NOTIFICATIONS =================
                    ...dayNotifications.map((notification) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),

                        child: NotificationCard(
                          title: notification["title"] ?? "",

                          message: notification["message"] ?? "",

                          time: notification["time"] ?? "",

                          onDelete: () {
                            confirmDelete(notification);
                          },
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
    );
  }
}

// ================= NOTIFICATION CARD =================

class NotificationCard extends StatelessWidget {
  final String title;
  final String message;
  final String time;

  final VoidCallback onDelete;

  const NotificationCard({
    super.key,

    required this.title,
    required this.message,
    required this.time,

    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),

      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // ================= NOTIFICATION ICON =================
            const CircleAvatar(child: Icon(Icons.notifications)),

            const SizedBox(width: 12),

            // ================= TEXT =================
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    title,

                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(message, style: const TextStyle(fontSize: 14)),

                  const SizedBox(height: 5),

                  Text(
                    time,

                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),

            // ================= DELETE BUTTON =================
            IconButton(
              onPressed: onDelete,

              icon: const Icon(Icons.delete, color: Colors.red),

              tooltip: "Delete Notification",
            ),
          ],
        ),
      ),
    );
  }
}
