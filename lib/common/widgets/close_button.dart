import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../colors/colors.dart';

class DCloseButton extends StatelessWidget {
  const DCloseButton({this.onPress, this.color, super.key});

  final Color? color;
  final Function? onPress;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
        child: CloseButton(
      onPressed: () {
        if (onPress.isNull) {
          Get.back();
        } else {
          onPress!();
        }
      },
      color: color ?? DColor.lightBlue,
    ));
  }
}
