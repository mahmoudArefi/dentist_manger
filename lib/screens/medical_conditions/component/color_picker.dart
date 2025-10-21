import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

void showColorPickerDialog(BuildContext context, Function(Color) onColorSelected) {
  Color selectedColor = Colors.blue; // Default color

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text("Pick a Color"),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: selectedColor,
            onColorChanged: (color) {
              selectedColor = color;
            },
            showLabel: true,
            pickerAreaHeightPercent: 0.8,
          ),
        ),
        actions: <Widget>[
          TextButton(
            child: Text("Select"),
            onPressed: () {
              onColorSelected(selectedColor);
              Navigator.pop(context);
            },
          ),
        ],
      );
    },
  );
}