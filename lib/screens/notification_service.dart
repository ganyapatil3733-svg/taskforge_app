
import 'dart:convert';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
static final FlutterLocalNotificationsPlugin notifications =
FlutterLocalNotificationsPlugin();

// ================= INIT =================

static Future init() async {
const AndroidInitializationSettings androidSettings =
AndroidInitializationSettings('@mipmap/ic_launcher');

const InitializationSettings settings = InitializationSettings(
android: androidSettings,
);

await notifications.initialize(settings);

// ================= INDIA TIMEZONE =================

tz.initializeTimeZones();

tz.setLocalLocation(
tz.getLocation('Asia/Kolkata'),
);

// ================= ANDROID 13+ PERMISSION =================

final androidPlugin =
notifications.resolvePlatformSpecificImplementation<
AndroidFlutterLocalNotificationsPlugin>();

await androidPlugin?.requestNotificationsPermission();

// ================= NOTIFICATION CHANNEL =================

const AndroidNotificationChannel channel =
AndroidNotificationChannel(
'task_channel',
'Task Notifications',
description: 'Notifications for task reminders',
importance: Importance.max,
);

await androidPlugin?.createNotificationChannel(channel);
}

// ================= SAVE NOTIFICATION =================

static Future saveNotification({
required String title,
required String message,
required String date,
required String time,
String? scheduledAt,
}) async {
final prefs = await SharedPreferences.getInstance();

final data = prefs.getString("notification_history");

List<Map<String, String>> history = [];

if (data != null) {
history = List<Map<String, String>>.from(
jsonDecode(data).map(
(item) => Map<String, String>.from(item),
),
);
}

history.insert(
0,
{
"title": title,
"message": message,
"date": date,
"time": time,
"scheduledAt": scheduledAt ?? "",
},
);

await prefs.setString(
"notification_history",
jsonEncode(history),
);

print("💾 NOTIFICATION SAVED");
}

// ================= IMMEDIATE NOTIFICATION =================

static Future showNotification({
required String title,
required String body,
}) async {
const AndroidNotificationDetails androidDetails =
AndroidNotificationDetails(
'task_channel',
'Task Notifications',
channelDescription: 'Notifications for task reminders',
importance: Importance.max,
priority: Priority.high,
);

const NotificationDetails details = NotificationDetails(
android: androidDetails,
);

print("🔔 SHOW NOTIFICATION CALLED");

await notifications.show(
1,
title,
body,
details,
);

print("✅ NOTIFICATION SHOW DONE");

// ================= SAVE IMMEDIATE NOTIFICATION =================

final now = tz.TZDateTime.now(tz.local);

final date =
"${now.day}/${now.month}/${now.year}";

final hour = now.hour > 12
? now.hour - 12
    : (now.hour == 0 ? 12 : now.hour);

final minute =
now.minute.toString().padLeft(2, '0');

final amPm =
now.hour >= 12 ? "PM" : "AM";

final time =
"$hour:$minute $amPm";

await saveNotification(
title: title,
message: body,
date: date,
time: time,
);
}

// ================= SCHEDULED NOTIFICATION =================

static Future scheduleNotification({
required int id,
required String title,
required String body,
required DateTime scheduledDate,
}) async {
const AndroidNotificationDetails androidDetails =
AndroidNotificationDetails(
'task_channel',
'Task Notifications',
channelDescription: 'Notifications for task reminders',
importance: Importance.max,
priority: Priority.high,
);

const NotificationDetails details = NotificationDetails(
android: androidDetails,
);

final scheduledTime = tz.TZDateTime.from(
scheduledDate,
tz.local,
);

print(
"🔔 FINAL SCHEDULE TIME: $scheduledTime",
);

await notifications.zonedSchedule(
id,
title,
body,
scheduledTime,
details,
androidScheduleMode:
AndroidScheduleMode.exactAllowWhileIdle,
);

print("✅ REMINDER SCHEDULED");

// ================= SAVE SCHEDULED NOTIFICATION =================
//
// Notification Screen will use scheduledAt
// and show it only after its scheduled time.

final date =
"${scheduledTime.day}/${scheduledTime.month}/${scheduledTime.year}";

final hour = scheduledTime.hour > 12
? scheduledTime.hour - 12
    : (scheduledTime.hour == 0
? 12
    : scheduledTime.hour);

final minute =
scheduledTime.minute.toString().padLeft(2, '0');

final amPm =
scheduledTime.hour >= 12 ? "PM" : "AM";

final time =
"$hour:$minute $amPm";

await saveNotification(
title: title,
message: body,
date: date,
time: time,
scheduledAt: scheduledTime.toIso8601String(),
);
}
}
