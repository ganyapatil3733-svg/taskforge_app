import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'login_screen.dart';
import 'add_task_screen.dart';
import 'edit_task_screen.dart';
import 'profile_screen.dart';
import 'category_tasks_screen.dart';
import 'search_screen.dart';
import 'progress_screen.dart';
import 'notification_screen.dart';
import 'settings_screen.dart';
import 'notification_service.dart';

class HomeScreen extends StatefulWidget {
  final void Function(ThemeMode)? onThemeChanged;

  const HomeScreen({
    super.key,
    this.onThemeChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // =====================================================
  // TASKS
  // =====================================================

  List<Map<String, String>> tasks = [];

  String searchText = "";
  String selectedCategory = "All";

  // Home selected by default
  int selectedIndex = 2;

  // =====================================================
  // TASK COUNTS
  // =====================================================

  int get completedTasks {
    return tasks
        .where((task) => task["done"] == "true")
        .length;
  }

  int get pendingTasks {
    return tasks
        .where((task) => task["done"] != "true")
        .length;
  }

  // =====================================================
  // INIT
  // =====================================================

  @override
  void initState() {
    super.initState();

    loadTasks();
  }

  // =====================================================
  // CURRENT USER
  // =====================================================

  Future<String?> getCurrentUserEmail() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString("currentUserEmail");
  }

  // =====================================================
  // SAVE USER TASKS
  // =====================================================

  Future<void> saveTasks() async {
    final prefs = await SharedPreferences.getInstance();

    final email = prefs.getString("currentUserEmail");

    // Login नसल्यास save करू नका
    if (email == null || email.isEmpty) {
      return;
    }

    // प्रत्येक user साठी वेगळी task key
    final userTasksKey = "tasks_$email";

    final data = jsonEncode(tasks);

    await prefs.setString(userTasksKey, data);
  }

  // =====================================================
  // LOAD USER TASKS
  // =====================================================

  Future<void> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();

    final email = prefs.getString("currentUserEmail");

    // Login नसल्यास empty tasks
    if (email == null || email.isEmpty) {
      if (!mounted) return;

      setState(() {
        tasks = [];
      });

      return;
    }

    // User-specific task key
    final userTasksKey = "tasks_$email";

    final data = prefs.getString(userTasksKey);

    // नवीन user असल्यास
    if (data == null) {
      if (!mounted) return;

      setState(() {
        tasks = [];
      });

      return;
    }

    try {
      final decoded = jsonDecode(data);

      final loadedTasks = List<Map<String, String>>.from(
        decoded.map(
              (item) => Map<String, String>.from(item),
        ),
      );

      if (!mounted) return;

      setState(() {
        tasks = loadedTasks;
      });
    } catch (e) {
      debugPrint("TASK LOAD ERROR: $e");

      if (!mounted) return;

      setState(() {
        tasks = [];
      });
    }
  }

  // =====================================================
  // HOME BODY
  // =====================================================

  Widget homeBody() {
    final today = DateTime.now();

    final todayDate =
        "${today.day}/${today.month}/${today.year}";

    final todayTasks = tasks.where((task) {
      return task["date"] == todayDate;
    }).toList();

    return RefreshIndicator(
      onRefresh: loadTasks,

      child: Padding(
        padding: const EdgeInsets.all(20),

        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              // =================================================
              // WELCOME
              // =================================================

              const Text(
                "Welcome 👋",

                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                "Manage your daily tasks easily",

                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 25),

              // =================================================
              // CATEGORIES
              // =================================================

              const Text(
                "Categories",

                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              GridView.count(
                crossAxisCount: 2,

                shrinkWrap: true,

                physics:
                const NeverScrollableScrollPhysics(),

                crossAxisSpacing: 12,

                mainAxisSpacing: 12,

                children: [
                  categoryButton(
                    "Study",
                    Icons.school,
                  ),

                  categoryButton(
                    "Work",
                    Icons.work,
                  ),

                  categoryButton(
                    "Personal",
                    Icons.person,
                  ),

                  categoryButton(
                    "Shopping",
                    Icons.shopping_cart,
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // =================================================
              // TODAY'S TASKS
              // =================================================

              const Text(
                "Today's Tasks",

                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              // =================================================
              // NO TASK
              // =================================================

              if (todayTasks.isEmpty)
                const Padding(
                  padding:
                  EdgeInsets.symmetric(vertical: 30),

                  child: Center(
                    child: Text(
                      "No tasks for today",

                      style: TextStyle(
                        fontSize: 17,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),

              // =================================================
              // TODAY TASK LIST
              // =================================================

              ListView.builder(
                shrinkWrap: true,

                physics:
                const NeverScrollableScrollPhysics(),

                itemCount: todayTasks.length,

                itemBuilder: (context, index) {
                  final task = todayTasks[index];

                  return Card(
                    elevation: 5,

                    margin:
                    const EdgeInsets.only(bottom: 15),

                    shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(15),
                    ),

                    child: ListTile(
                      contentPadding:
                      const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),

                      // =================================================
                      // CHECKBOX
                      // =================================================

                      leading: Checkbox(
                        value:
                        task["done"] == "true",

                        onChanged: (value) {
                          setState(() {
                            final originalIndex =
                            tasks.indexOf(task);

                            if (originalIndex != -1) {
                              tasks[originalIndex]["done"] =
                                  value.toString();
                            }
                          });

                          saveTasks();
                        },
                      ),

                      // =================================================
                      // EDIT TASK
                      // =================================================

                      onTap: () async {
                        final updatedTask =
                        await Navigator.push(
                          context,

                          MaterialPageRoute(
                            builder: (context) =>
                                EditTaskScreen(
                                  title:
                                  task["title"] ?? "",

                                  description:
                                  task["description"] ??
                                      "",
                                ),
                          ),
                        );

                        if (updatedTask != null) {
                          setState(() {
                            final originalIndex =
                            tasks.indexOf(task);

                            if (originalIndex != -1) {
                              tasks[originalIndex]["title"] =
                              updatedTask["title"];

                              tasks[originalIndex]
                              ["description"] =
                              updatedTask[
                              "description"];
                            }
                          });

                          await saveTasks();
                        }
                      },

                      // =================================================
                      // TITLE
                      // =================================================

                      title: Text(
                        task["title"] ?? "",

                        style: TextStyle(
                          fontSize: 18,

                          fontWeight:
                          FontWeight.bold,

                          decoration:
                          task["done"] == "true"
                              ? TextDecoration
                              .lineThrough
                              : TextDecoration.none,
                        ),
                      ),

                      // =================================================
                      // DETAILS
                      // =================================================

                      subtitle: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,

                        children: [
                          const SizedBox(height: 5),

                          Text(
                            task["description"] ?? "",
                          ),

                          const SizedBox(height: 8),

                          Row(
                            children: [
                              Text(
                                task["priority"] ??
                                    "Medium",

                                style: const TextStyle(
                                  color: Colors.red,

                                  fontWeight:
                                  FontWeight.bold,
                                ),
                              ),

                              const SizedBox(width: 15),

                              const Icon(
                                Icons.calendar_today,
                                size: 16,
                              ),

                              const SizedBox(width: 5),

                              Text(
                                task["date"] ??
                                    "No Date",
                              ),

                              const SizedBox(width: 10),

                              if (task["time"] != null)
                                Text(task["time"]!),
                            ],
                          ),
                        ],
                      ),

                      // =================================================
                      // DELETE
                      // =================================================

                      trailing: IconButton(
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                        ),

                        onPressed: () {
                          setState(() {
                            final originalIndex =
                            tasks.indexOf(task);

                            if (originalIndex != -1) {
                              tasks.removeAt(
                                originalIndex,
                              );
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
    );
  }

  // =====================================================
  // CURRENT SCREEN
  // =====================================================

  Widget getCurrentScreen() {
    // =================================================
    // PROGRESS SCREEN
    // =================================================

    if (selectedIndex == 0) {
      return ProgressScreen(
        totalTasks: tasks.length,

        completedTasks: completedTasks,

        pendingTasks: pendingTasks,
      );
    }

    // =================================================
    // SEARCH SCREEN
    // =================================================

    if (selectedIndex == 1) {
      return SearchScreen(tasks: tasks);
    }

    // =================================================
    // HOME SCREEN
    // =================================================

    if (selectedIndex == 2) {
      return homeBody();
    }

    // =================================================
    // PROFILE SCREEN
    // =================================================

    if (selectedIndex == 3) {
      return ProfileScreen(
        onBackToHome: () {
          setState(() {
            selectedIndex = 2;
          });
        },
      );
    }

    return homeBody();
  }

  // =====================================================
  // LOGOUT
  // =====================================================

  Future<void> logout() async {
    final shouldLogout = await showDialog(
      context: context,

      builder: (context) {
        return AlertDialog(
          title: const Text(
            "Logout",

            style: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),

          content: const Text(
            "Are you sure you want to logout?",
          ),

          actions: [
            // =================================================
            // NO
            // =================================================

            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },

              child: const Text(
                "No",

                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // =================================================
            // YES
            // =================================================

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,

                foregroundColor: Colors.white,
              ),

              onPressed: () {
                Navigator.pop(context, true);
              },

              child: const Text("Yes"),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true) {
      return;
    }

    final prefs =
    await SharedPreferences.getInstance();

    // =================================================
    // IMPORTANT
    // =================================================
    //
    // email/password/name DELETE करू नका.
    //
    // Registration कायम राहील.
    //
    // फक्त current user logout होईल.
    //
    // =================================================

    await prefs.remove("currentUserEmail");

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,

      MaterialPageRoute(
        builder: (context) => LoginScreen(
          onThemeChanged:
          widget.onThemeChanged ??
                  (ThemeMode mode) {},
        ),
      ),

          (route) => false,
    );
  }

  // =====================================================
  // BUILD
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // =================================================
      // APP BAR
      // =================================================

      appBar: selectedIndex == 2
          ? AppBar(
        title:
        const Text("Task Management"),

        centerTitle: true,

        actions: [
          // =================================================
          // NOTIFICATION
          // =================================================

          IconButton(
            icon: const Icon(
              Icons.notifications,
            ),

            onPressed: () {
              Navigator.push(
                context,

                MaterialPageRoute(
                  builder: (context) =>
                  const NotificationScreen(),
                ),
              );
            },
          ),

          // =================================================
          // SETTINGS
          // =================================================

          IconButton(
            icon: const Icon(Icons.settings),

            onPressed: () {
              Navigator.push(
                context,

                MaterialPageRoute(
                  builder: (context) =>
                      SettingsScreen(
                        onThemeChanged:
                        widget.onThemeChanged ??
                                (ThemeMode mode) {},
                      ),
                ),
              );
            },
          ),
        ],
      )
          : null,

      // =================================================
      // BODY
      // =================================================

      body: getCurrentScreen(),

      // =================================================
      // ADD TASK BUTTON
      // =================================================

      floatingActionButton: selectedIndex == 2
          ? FloatingActionButton(
        onPressed: () async {
          final result =
          await Navigator.push(
            context,

            MaterialPageRoute(
              builder: (context) =>
              const AddTaskScreen(),
            ),
          );

          if (result != null) {
            setState(() {
              tasks.add(
                Map<String, String>.from(
                  result,
                ),
              );
            });

            await saveTasks();

            // =================================================
            // IMMEDIATE NOTIFICATION
            // =================================================

            await NotificationService
                .showNotification(
              title: "Task Added",

              body:
              "New task added: ${result["title"] ?? "New Task"}",
            );

            // =================================================
            // SCHEDULE REMINDER
            // =================================================

            final dateText = result["date"];

            final timeText = result["time"];

            if (dateText != null &&
                dateText != "Select Date" &&
                timeText != null &&
                timeText != "Select Time") {
              try {
                final dateParts =
                dateText.split("/");

                final timeParts =
                timeText.split(" ");

                if (dateParts.length == 3 &&
                    timeParts.length == 2) {
                  final day =
                  int.parse(dateParts[0]);

                  final month =
                  int.parse(dateParts[1]);

                  final year =
                  int.parse(dateParts[2]);

                  final clockParts =
                  timeParts[0].split(":");

                  int hour =
                  int.parse(clockParts[0]);

                  final minute =
                  int.parse(clockParts[1]);

                  final amPm =
                  timeParts[1].toUpperCase();

                  // PM
                  if (amPm == "PM" &&
                      hour != 12) {
                    hour += 12;
                  }

                  // 12 AM
                  if (amPm == "AM" &&
                      hour == 12) {
                    hour = 0;
                  }

                  final scheduledDate =
                  DateTime(
                    year,
                    month,
                    day,
                    hour,
                    minute,
                  );

                  debugPrint(
                    "CURRENT TIME: ${DateTime.now()}",
                  );

                  debugPrint(
                    "SCHEDULED TIME: $scheduledDate",
                  );

                  // Future time असल्यास notification schedule
                  if (scheduledDate
                      .isAfter(DateTime.now())) {
                    await NotificationService
                        .scheduleNotification(
                      id: DateTime.now()
                          .millisecondsSinceEpoch ~/
                          1000,

                      title:
                      "Task Reminder 🔔",

                      body:
                      result["title"] ??
                          "You have a task",

                      scheduledDate:
                      scheduledDate,
                    );

                    debugPrint(
                      "NOTIFICATION SCHEDULED SUCCESSFULLY",
                    );
                  }
                }
              } catch (e) {
                debugPrint(
                  "SCHEDULE ERROR: $e",
                );
              }
            }
          }
        },

        child: const Icon(Icons.add),
      )
          : null,

      // =================================================
      // BOTTOM NAVIGATION BAR
      // =================================================

      bottomNavigationBar:
      BottomNavigationBar(
        currentIndex: selectedIndex,

        backgroundColor: Theme.of(context)
            .bottomNavigationBarTheme
            .backgroundColor,

        selectedItemColor: Colors.blue,

        unselectedItemColor: Colors.grey,

        type: BottomNavigationBarType.fixed,

        onTap: (index) {
          // =================================================
          // LOGOUT
          // =================================================

          if (index == 4) {
            logout();

            return;
          }

          setState(() {
            selectedIndex = index;
          });
        },

        items: [
          // =================================================
          // PROGRESS
          // =================================================

          BottomNavigationBarItem(
            icon: selectedIndex == 0
                ? Transform.scale(
              scale: 1.35,

              child: const Icon(
                Icons.bar_chart,
              ),
            )
                : const Icon(
              Icons.bar_chart,
            ),

            label: "Progress",
          ),

          // =================================================
          // SEARCH
          // =================================================

          BottomNavigationBarItem(
            icon: selectedIndex == 1
                ? Transform.scale(
              scale: 1.35,

              child: const Icon(
                Icons.search,
              ),
            )
                : const Icon(
              Icons.search,
            ),

            label: "Search",
          ),

          // =================================================
          // HOME
          // =================================================

          BottomNavigationBarItem(
            icon: selectedIndex == 2
                ? Transform.scale(
              scale: 1.35,

              child: const Icon(
                Icons.home,
              ),
            )
                : const Icon(
              Icons.home,
            ),

            label: "Home",
          ),

          // =================================================
          // PROFILE
          // =================================================

          BottomNavigationBarItem(
            icon: selectedIndex == 3
                ? Transform.scale(
              scale: 1.35,

              child: const Icon(
                Icons.person,
              ),
            )
                : const Icon(
              Icons.person,
            ),

            label: "Profile",
          ),

          // =================================================
          // LOGOUT
          // =================================================

          const BottomNavigationBarItem(
            icon: Icon(Icons.logout),

            label: "Logout",
          ),
        ],
      ),
    );
  }

  // =====================================================
  // CATEGORY BUTTON
  // =====================================================

  Widget categoryButton(
      String category,
      IconData icon,
      ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,

          MaterialPageRoute(
            builder: (context) =>
                CategoryTasksScreen(
                  category: category,
                  tasks: tasks,
                ),
          ),
        );
      },

      child: Card(
        elevation: 4,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),

        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,

          children: [
            Icon(
              icon,
              size: 40,
              color: Colors.blue,
            ),

            const SizedBox(height: 8),

            Text(
              category,

              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}