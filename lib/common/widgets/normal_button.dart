import 'package:dentist_manager/common/colors/colors.dart';
import 'package:dentist_manager/common/widgets/text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DNormalButton extends StatelessWidget {
  const DNormalButton(this.label, this.onPress,
      {this.color, this.labelColor, this.fontSize, super.key});

  final String label;

  final Function onPress;
  final Color? color;
  final Color? labelColor;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onPress(),
      child: SizedBox(
        width: Get.width * 0.15,
        height: Get.height * 0.05,
        child: Material(
          elevation: 3,
          borderRadius: BorderRadius.all(Radius.circular(10)),
          child: Container(
            decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(10)),
                color: color ?? DColor.lightBlue),
            child: Center(
                child: DText(
              label,
              fontSize: fontSize??20,
              color: labelColor,
              fontWeight: FontWeight.bold,
            )),
          ),
        ),
      ),
    );
  }
}
