import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'firebase_options.dart';

/// Handles notifications when the app is in the background
Future<void> _messageHandler(RemoteMessage message) async {
  print('background message: ${message.notification?.body}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(_messageHandler);

  runApp(const MessagingTutorial());
}

class MessagingTutorial extends StatelessWidget {
  const MessagingTutorial({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Firebase Messaging',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MyHomePage(title: 'Firebase Messaging'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  final String title;
  const MyHomePage({super.key, required this.title});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late FirebaseMessaging messaging;

  @override
  void initState() {
    super.initState();

    // 🔥 Request permissions before doing anything else
    requestNotificationPermission();

    messaging = FirebaseMessaging.instance;

    // 🔥 Get FCM Device Token
    messaging.getToken().then((token) {
      print("🔥 FCM Token: $token");
    });

    // 🔥 Foreground message listener
    FirebaseMessaging.onMessage.listen((RemoteMessage event) {
      print("🔥 Message received!");

      final title = event.notification?.title ?? "Notification";
      final body = event.notification?.body ?? "";
      final type = event.data['type'] ?? "regular";

      _showStyledNotification(type, title, body);
    });

    // 🔥 When notification is tapped
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      print("🔥 Notification clicked!");
    });
  }

  /// 🔥 Request notification permission (Android 13+)
  void requestNotificationPermission() async {
    final status = await Permission.notification.status;

    if (status.isDenied || status.isRestricted || status.isLimited) {
      final result = await Permission.notification.request();
      print("🔥 Notification permission result: $result");
    } else {
      print("🔥 Notification permission already granted: $status");
    }
  }

  /// 🔥 Custom styled notification popup
  void _showStyledNotification(String type, String title, String body) {
    Color bgColor;
    IconData icon;
    String label;

    switch (type) {
      case "important":
        bgColor = Colors.red.shade700;
        icon = Icons.warning_rounded;
        label = "IMPORTANT";
        break;

      case "wisdom":
        bgColor = Colors.purple.shade700;
        icon = Icons.lightbulb_outline;
        label = "Wisdom";
        break;

      case "motivation":
        bgColor = Colors.blue.shade700;
        icon = Icons.emoji_events_outlined;
        label = "Motivation";
        break;

      default:
        bgColor = Colors.grey.shade800;
        icon = Icons.format_quote;
        label = "Quote";
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: bgColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Row(
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(width: 10),
              Text(label, style: const TextStyle(color: Colors.white)),
            ],
          ),
          content: Text(
            body,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          actions: [
            TextButton(
              child: const Text("OK", style: TextStyle(color: Colors.white)),
              onPressed: () => Navigator.of(context).pop(),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: const Center(
        child: Text(
          "Waiting for notifications...",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
