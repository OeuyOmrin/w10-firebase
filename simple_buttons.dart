import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ButtonStatus {
  final String title;
  final bool completed;

  ButtonStatus({
    required this.title,
    required this.completed,
  });

  ButtonStatus withCompleted(bool newCompleted) {
    return ButtonStatus(
      title: title,
      completed: newCompleted,
    );
  }

  factory ButtonStatus.fromJson(Map<String, dynamic> json) {
    return ButtonStatus(
      title: json['title'],
      completed: json['completed'],
    );
  }
}

class ButtonStatusRepository {
  ButtonStatusRepository();
  static final instance = ButtonStatusRepository();

  final Uri url = Uri.parse(
    'https://week-8-practice-a4ec3-default-rtdb.asia-southeast1.firebasedatabase.app/buttonStatus/1.json',
  );

  Future<ButtonStatus> getButtonStatus() async {
    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to fetch button status (${response.statusCode})',
      );
    }

    final decoded = jsonDecode(response.body);

    if (decoded == null) {
      throw Exception('No button status found');
    }

    return ButtonStatus.fromJson(decoded);
  }

  Future<void> updateCompleted(bool completed) async {
    final response = await http.patch(
      url,
      body: jsonEncode({
        'completed': completed,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to update button status (${response.statusCode})',
      );
    }
  }
}

void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ButtonScreen(),
    ),
  );
}

class ButtonScreen extends StatefulWidget {
  const ButtonScreen({super.key});

  @override
  State<ButtonScreen> createState() => _ButtonScreenState();
}

class _ButtonScreenState extends State<ButtonScreen> {
  final ButtonStatusRepository repository = ButtonStatusRepository.instance;

  ButtonStatus? buttonStatus;
  String? error;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _fetchButtonData();
  }

  void _fetchButtonData() async {
    loading = true;
    error = null;
    setState(() {});

    try {
      buttonStatus = await repository.getButtonStatus();
    } on Exception catch (e) {
      error = e.toString();
    }

    loading = false;
    setState(() {});
  }

  void onTap() async {
    if (buttonStatus == null) return;

    try {
      bool newCompleted = !buttonStatus!.completed;

      await repository.updateCompleted(newCompleted);

      buttonStatus = buttonStatus!.withCompleted(newCompleted);

      setState(() {});
    } on Exception catch (e) {
      error = e.toString();
      setState(() {});
    }
  }

  Widget get body {
    if (loading) {
      return const CircularProgressIndicator();
    }

    if (error != null) {
      return Text(error!);
    }

    if (buttonStatus != null) {
      return AppButton(
        buttonStatus: buttonStatus!,
        onTap: onTap,
      );
    }

    return const Text("No value for now");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Just A Clickable Button"),
      ),
      body: Center(
        child: body,
      ),
    );
  }
}

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.buttonStatus,
    required this.onTap,
  });

  final ButtonStatus buttonStatus;
  final VoidCallback onTap;

  Color get color =>
      buttonStatus.completed ? Colors.blue : Colors.white;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.black),
        ),
        padding: const EdgeInsets.all(20),
        child: Text(buttonStatus.title),
      ),
    );
  }
}