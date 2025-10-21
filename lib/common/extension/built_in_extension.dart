import 'package:flutter/material.dart';
import 'package:get/get.dart';

extension BuildInWidgetExtension on Widget {

  fullSizedBox() {
    return SizedBox(height: Get.height, width: Get.width, child: this,);
  }

  sizedBox({double? h, double? w, bool test = false, double ? squareSideLength }) {
    if (squareSideLength != null) {
      h = squareSideLength;
      w = squareSideLength;
    }
    // test = false ;
    return Container(
      color: test ? Colors.green : null,
      child: SizedBox(
        height: h,
        width: w,
        child: this,
      ),
    );
  }

  rotatedBox({int? quarterTurns}) {
    return RotatedBox(
      quarterTurns: quarterTurns ?? 2,
      child: this,
    );
  }

  test([Color? color]) {
    return Container(
      color: color ?? Colors.green,
      child: this,
    );
  }

  onTap(Function function) {
    return InkWell(
      onTap: function(),
      child: this,
    );
  }

  dDirection() {
    return Directionality(textDirection: TextDirection.ltr, child: this);
  }


}
