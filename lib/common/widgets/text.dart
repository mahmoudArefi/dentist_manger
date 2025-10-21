import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DText extends StatelessWidget {
  const DText(this.text,
      {this.fontSize,
      this.color,
      this.fontFamily,
      this.fontWeight,
      this.isCommonStyle = false,
      this.textAlign,
      super.key});

  final TextAlign? textAlign;

  final String text;
  final double? fontSize;
  final Color? color;
  final String? fontFamily;

  final FontWeight? fontWeight;
  final bool isCommonStyle;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.tr,
      textAlign: textAlign ?? TextAlign.center,
      style: TextStyle(
        fontSize: fontSize,
        color: color,
        fontFamily: fontFamily ?? 'Poppins',
        fontWeight: fontWeight,
      ),
    );
  }
}
