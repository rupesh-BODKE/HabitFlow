// Presentation Layer - Notifications

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:habit_flow/domain/entities.dart';

class NotificationsPage extends ConsumerStatefulWidget {
  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  late FlutterLocalNotificationsPlugin _flutterLocalNotifications;
  final _notificationsController = ListController<Habit>();

  @override
  void initState() {
    super.initState();
    _flutterLocalNotifications = FlutterLocalNotificationsPlugin();
    _initializeNotifications();
  }

  void _initializeNotifications() {
    // Configure notification settings
    _flutterLocalNotifications.initialize({
      android: AndroidInitializationSettings('habit_icon'),
      iOS: IOSInitializationSettings(sound: true),
    });
  }

  Future<void> _scheduleHabitNotification(Habit habit) async {
    final id = habit.id.hashCode;
    await _flutterLocalNotifications.schedulePeriodically(initialNotice: NotificationDetail()
      ..id = id
      ..title = 'Habit Reminder'
      ..body = 'Don't forget your $habit.name habit!'
      ..scheduleDate = DateTime.now().add(Duration(days: 1)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text('Notifications')),
      body: StreamBuilder(
        stream: ref.watch(notificationsController.stream),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) => NotificationCard(habit: snapshot.data![index]),
            );
          }
          return Center(child: CircularProgressIndicator());
        };
      ),
    );
  }
}

// NotificationCard widget would implement here