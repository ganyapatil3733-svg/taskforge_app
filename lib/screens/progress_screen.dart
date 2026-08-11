import 'package:flutter/material.dart';

import 'home_screen.dart';

class ProgressScreen extends StatelessWidget {
  final int totalTasks;
  final int completedTasks;
  final int pendingTasks;

  const ProgressScreen({
    super.key,
    required this.totalTasks,
    required this.completedTasks,
    required this.pendingTasks,
  });

  @override
  Widget build(BuildContext context) {
    double progress = totalTasks == 0 ? 0 : completedTasks / totalTasks;

    int percentage = (progress * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Your Progress"),
        centerTitle: true,

        // ================= HOME ARROW =================
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen()),
            );
          },
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            const SizedBox(height: 30),

            const Text(
              "Task Progress",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 35),

            // ================= CIRCULAR PROGRESS =================
            SizedBox(
              height: 220,
              width: 220,

              child: Stack(
                alignment: Alignment.center,

                children: [
                  SizedBox(
                    height: 220,
                    width: 220,

                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 18,
                      backgroundColor: Colors.grey.shade200,
                    ),
                  ),

                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,

                    children: [
                      Text(
                        "$percentage%",
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const Text(
                        "Completed",
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // ================= TOTAL =================
            Card(
              child: ListTile(
                leading: const Icon(Icons.task, color: Colors.blue),

                title: const Text("Total Tasks"),

                trailing: Text(
                  "$totalTasks",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // ================= COMPLETED =================
            Card(
              child: ListTile(
                leading: const Icon(Icons.check_circle, color: Colors.green),

                title: const Text("Completed"),

                trailing: Text(
                  "$completedTasks",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // ================= PENDING =================
            Card(
              child: ListTile(
                leading: const Icon(Icons.pending, color: Colors.orange),

                title: const Text("Pending"),

                trailing: Text(
                  "$pendingTasks",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
