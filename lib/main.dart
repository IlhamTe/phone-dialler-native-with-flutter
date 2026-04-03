import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:simple_phone_dialler/dialler_screen.dart';
import 'package:simple_phone_dialler/dialler_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: FilledButton(
          onPressed: () async {
            if (Platform.isIOS) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DiallerScreen(number: '628123456789'),
                ),
              );
            } else {
              try {
                await DiallerService.makeCall('+628123456789');
              } on PlatformException catch (e) {
                debugPrint('Call error [${e.code}]: ${e.message}');
              }
            }
          },
          child: Text('Call'),
        ),
      ),
    );
  }
}
