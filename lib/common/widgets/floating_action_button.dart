import 'package:flutter/material.dart';

import '../colors/colors.dart';

class DFloatingActionButton extends StatelessWidget {
  const DFloatingActionButton(this.onPress, {this.icon, super.key});

  final Function onPress;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => onPress(),
      backgroundColor: DColor.lightBlue,
      shape: CircleBorder(),
      // Ensure the button is circular

      // Set the background color
      foregroundColor: DColor.iconColor,
      // Set the foreground color
      elevation: 10.0,
      // Set the elevation
      heroTag: icon,
      child: Icon(icon ?? Icons.add), // Add an icon or any widget here
    );
  }
}
