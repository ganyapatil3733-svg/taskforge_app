import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'login_screen.dart';
import 'add_task_screen.dart';
import 'edit_task_screen.dart';
import 'profile_screen.dart';
import 'category_tasks_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, String>> tasks = [];

  String searchText = "";
  String selectedCategory = "All";

  int get completedTasks {
    return tasks.where((task) => task["done"] == "true").length;
  }

  int get pendingTasks {
    return tasks.where((task) => task["done"] != "true").length;
  }

  double get progress {
    if (tasks.isEmpty) {
      return 0;
    }

    return completedTasks / tasks.length;
  }

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  Future<void> saveTasks() async {
    final prefs = await SharedPreferences.getInstance();

    String data = jsonEncode(tasks);

    await prefs.setString("tasks", data);
  }

  Future<void> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();

    String? data = prefs.getString("tasks");

    if (data != null) {
      setState(() {
        tasks = List<Map<String, String>>.from(
          jsonDecode(data).map((item) => Map<String, String>.from(item)),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredTasks = tasks.where((task) {
      final matchesSearch = (task["title"] ?? "").toLowerCase().contains(
        searchText.toLowerCase(),
      );

      final matchesCategory =
          selectedCategory == "All" ||
          (task["category"] ?? "Study") == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Task Management"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),

          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();

              await prefs.remove("email");
              await prefs.remove("password");
              await prefs.remove("name");

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(20.0),

        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              const Text(
                "Welcome 👋",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              const Text(
                "Manage your daily tasks easily",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),

              const SizedBox(height: 30),

              const Text(
                "Categories",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,

                children: [
                  categoryButton("Study", Icons.school),
                  categoryButton("Work", Icons.work),
                  categoryButton("Personal", Icons.person),
                  categoryButton("Shopping", Icons.shopping_cart),
                ],
              ),

              const SizedBox(height: 20),

              Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),

                child: Padding(
                  padding: const EdgeInsets.all(20),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      const Text(
                        "Your Progress",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 15),

                      LinearProgressIndicator(
                        value: progress,
                        minHeight: 10,
                        borderRadius: BorderRadius.circular(10),
                      ),

                      const SizedBox(height: 15),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,

                        children: [
                          Text("Total: ${tasks.length}"),

                          Text("Done: $completedTasks"),

                          Text("Pending: $pendingTasks"),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                "Today's Tasks",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 15),

              // IMPORTANT:
              // Expanded वापरायचा नाही.
              // SingleChildScrollView पूर्ण screen scroll करेल.
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),

                itemCount: filteredTasks.length,

                itemBuilder: (context, index) {
                  final task = filteredTasks[index];

                  return Card(
                    elevation: 5,
                    margin: const EdgeInsets.only(bottom: 15),

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),

                    child: ListTile(
                      onTap: () async {
                        final updatedTask = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EditTaskScreen(
                              title: task["title"]!,
                              description: task["description"]!,
                            ),
                          ),
                        );

                        if (updatedTask != null) {
                          setState(() {
                            // Original task शोधून update करतो
                            final originalIndex = tasks.indexOf(task);

                            if (originalIndex != -1) {
                              tasks[originalIndex]["title"] =
                                  updatedTask["title"];

                              tasks[originalIndex]["description"] =
                                  updatedTask["description"];
                            }
                          });

                          saveTasks();
                        }
                      },

                      leading: Checkbox(
                        value: task["done"] == "true",

                        onChanged: (value) {
                          setState(() {
                            final originalIndex = tasks.indexOf(task);

                            if (originalIndex != -1) {
                              tasks[originalIndex]["done"] = value.toString();
                            }
                          });

                          saveTasks();
                        },
                      ),

                      title: Text(
                        task["title"]!,

                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,

                          decoration: task["done"] == "true"
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),

                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Text(task["description"]!),

                          const SizedBox(height: 8),

                          Row(
                            children: [
                              Text(
                                task["priority"] ?? "Medium",

                                style: const TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(width: 15),

                              const Icon(Icons.calendar_today, size: 16),

                              const SizedBox(width: 5),

                              Text(task["date"] ?? "No Date"),
                            ],
                          ),
                        ],
                      ),

                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),

                        onPressed: () {
                          setState(() {
                            final originalIndex = tasks.indexOf(task);

                            if (originalIndex != -1) {
                              tasks.removeAt(originalIndex);
                            }
                          });

                          saveTasks();
                        },
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddTaskScreen()),
          );

          if (result != null) {
            setState(() {
              tasks.add(result);
            });

            saveTasks();
          }
        },

        child: const Icon(Icons.add),
      ),
    );
  }

  Widget categoryButton(String category, IconData icon) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                CategoryTasksScreen(category: category, tasks: tasks),
          ),
        );
      },

      child: Card(
        elevation: 4,

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Icon(icon, size: 40, color: Colors.blue),

            const SizedBox(height: 8),

            Text(
              category,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
