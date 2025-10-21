import 'package:flutter/material.dart';

import '../colors/colors.dart';

class DTextField extends StatelessWidget {
  const DTextField(this.controller, { this.linesNum = 1, this.label,this.labelWidget, super.key});

  final TextEditingController controller;
  final int linesNum;
  final String ? label;
  final Widget ? labelWidget ;
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: linesNum,
      decoration: InputDecoration(
        labelText: label,
        label: labelWidget,
        floatingLabelBehavior: FloatingLabelBehavior.always, // Always show the label on top

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.black),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: DColor.lightBlue, width: 2),
        ),
      ),
    );
  }
}
