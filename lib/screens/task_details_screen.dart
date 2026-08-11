import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class TaskDetailsScreen extends StatefulWidget {
  final Map<String, String> task;

  const TaskDetailsScreen({super.key, required this.task});

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  late TextEditingController informationController;

  @override
  void initState() {
    super.initState();

    informationController = TextEditingController(
      text: widget.task["information"] ?? "",
    );
  }

  @override
  void dispose() {
    informationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Task Details")),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Text(
              widget.task["title"] ?? "",
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            Text(
              "Description",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(
              widget.task["description"] ?? "No description",
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 20),

            Text(
              "Additional Information",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: informationController,
              maxLines: 6,
              decoration: InputDecoration(
                hintText: "Type your information here...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,

              child: ElevatedButton(
                onPressed: () async {
                  widget.task["information"] =
                      informationController.text;

                  final prefs = await SharedPreferences.getInstance();

                  final data = prefs.getString("tasks");

                  if (data != null) {
                    final tasks =
                    List<Map<String, String>>.from(
                      jsonDecode(data).map(
                            (item) => Map<String, String>.from(item),
                      ),
                    );

                    final index = tasks.indexWhere(
                          (item) =>
                      item["title"] == widget.task["title"],
                    );

                    if (index != -1) {
                      tasks[index]["information"] =
                          informationController.text;

                      await prefs.setString(
                        "tasks",
                        jsonEncode(tasks),
                      );
                    }
                  }

                  ScaffoldMessenger.of(context)
                      .showSnackBar(
                    const SnackBar(content: Text("Information saved")),
                  );
                },

                child: const Text("Save Information"),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              "Priority: ${widget.task["priority"] ?? "Medium"}",
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 12),

            Text(
              "Date: ${widget.task["date"] ?? "No Date"}",
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 12),

            Text(
              widget.task["done"] == "true"
                  ? "Status: Completed"
                  : "Status: Pending",

              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
