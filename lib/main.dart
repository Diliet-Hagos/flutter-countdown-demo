import 'package:flutter/material.dart';

import 'resend_demo.dart';

void main() => runApp(const CountdownApp());

class CountdownApp extends StatelessWidget {
  const CountdownApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Resend Countdown',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF137C72)),
          scaffoldBackgroundColor: const Color(0xFFF2F7F5),
        ),
        home: Scaffold(
          appBar: AppBar(title: const Text('Resend Countdown')),
          body: const SafeArea(child: ResendDemo()),
        ),
      );
}
