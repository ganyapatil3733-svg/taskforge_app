import 'package:flutter/material.dart';
import 'task_details_screen.dart';

class CategoryTasksScreen extends StatelessWidget {
  final String category;
  final List<Map<String, String>> tasks;

  const CategoryTasksScreen({
    super.key,
    required this.category,
    required this.tasks,
  });

  @override
  Widget build(BuildContext context) {
    final categoryTasks = tasks
        .where(
          (task) => task["category"] == category,
    )
        .toList();

    // Date नुसार tasks वेगळे करण्यासाठी
    final Map<String, List<Map<String, String>>> groupedTasks = {};

    for (final task in categoryTasks) {
      final date = task["date"] ?? "No Date";

      if (!groupedTasks.containsKey(date)) {
        groupedTasks[date] = [];
      }

      groupedTasks[date]!.add(task);
    }

    final dates = groupedTasks.keys.toList();

    // नवीन date वर आधी दाखवण्यासाठी
    dates.sort((a, b) {
      DateTime? dateA = _parseDate(a);
      DateTime? dateB = _parseDate(b);

      if (dateA == null || dateB == null) {
        return 0;
      }

      return dateB.compareTo(dateA);
    });

    return Scaffold(
      appBar: AppBar(
        title: Text("$category Tasks"),
      ),

      body: categoryTasks.isEmpty
          ? const Center(
        child: Text(
          "No tasks in this category",
          style: TextStyle(
            fontSize: 18,
            color: Colors.grey,
          ),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(15),

        itemCount: dates.length,

        itemBuilder: (context, dateIndex) {
          final date = dates[dateIndex];

          final dateTasks = groupedTasks[date]!;

          return Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [
              // DATE HEADER
              Padding(
                padding: const EdgeInsets.only(
                  top: 10,
                  bottom: 12,
                ),

                child: Text(
                  date,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // त्या date चे tasks
              ...dateTasks.map(
                    (task) {
                  return Card(
                    margin: const EdgeInsets.only(
                      bottom: 15,
                    ),

                    child: ListTile(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                TaskDetailsScreen(
                                  task: task,
                                ),
                          ),
                        );
                      },

                      leading: const Icon(
                        Icons.task_alt,
                        color: Colors.blue,
                      ),

                      title: Text(
                        task["title"] ?? "",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      subtitle: Text(
                        task["description"] ?? "",
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 10),
            ],
          );
        },
      ),
    );
  }

  // "9/8/2026" ला DateTime मध्ये convert करतो
  static DateTime? _parseDate(String date) {
    try {
      final parts = date.split("/");

      if (parts.length != 3) {
        return null;
      }

      return DateTime(
        int.parse(parts[2]),
        int.parse(parts[1]),
        int.parse(parts[0]),
      );
    } catch (e) {
      return null;
    }
  }
}