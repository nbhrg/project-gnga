import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  await messaging.requestPermission();
  String? token = await messaging.getToken();
  print("FCM Token: $token");
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  Map<dynamic, dynamic> tanks = {};

  @override
  void initState() {
    super.initState();

    final ref = FirebaseDatabase.instance.ref('Tanks');

    ref.onValue.listen((event) {
      final data = event.snapshot.value;

      if (data != null) {
        setState(() {
          tanks = data as Map;
        });
      }
    });
  }

  String getStatus(int level) {
    if (level < 30) return "Low 🔴";
    if (level < 70) return "Medium 🟡";
    return "Full 🟢";
  }

  Color getColor(int level) {
    if (level < 30) return Colors.red;
    if (level < 70) return Colors.orange;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Water Tanks'),
      ),
      body: ListView(
        children: tanks.entries.map((entry) {
          final tank = entry.value as Map;
          final name = tank['name'];
          final level = tank['level'];
          final alert = tank['alert']??false;

          return Card(
            margin: const EdgeInsets.all(10),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (alert)
                   const Text (
                     "⚠️ LOW WATER LEVEL",
                     style: TextStyle(
                       color: Colors.red,
                        fontWeight: FontWeight.bold,
                       ),
                     ),
                  const SizedBox(height: 10),
                  Text(
                    '$level%',
                    style: const TextStyle(fontSize: 30),
                  ),
                  const SizedBox(height: 5),
                  Text(getStatus(level)),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: level / 100,
                    minHeight: 8,
                    color: getColor(level),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}