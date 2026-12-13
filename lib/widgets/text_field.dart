
import 'package:material_ui/material_ui.dart';

/// M3 text field: styling (filled surface-container, rounded
/// corners) comes from the app-wide `InputDecorationTheme`.
class MyTextField extends StatelessWidget {
  final TextEditingController controller;
  final String? placeholder;
  MyTextField({required this.controller, this.placeholder});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(hintText: placeholder),
    );
  }
}
