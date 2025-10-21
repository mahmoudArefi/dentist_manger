import 'package:dentist_manager/common/colors/colors.dart';
import 'package:dentist_manager/common/extension/built_in_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'dart:math' as math;
import '../icons/icons.dart';

class ArtTouch extends StatelessWidget {
  const ArtTouch(this.isHorizontal, {super.key});

  final bool isHorizontal;

  @override
  Widget build(BuildContext context) {
    return RotatedBox(
      quarterTurns: isHorizontal ? 0 : 3,
      child: SizedBox(
        height: Get.height * (0.2),
        width: Get.width * (1),
        child: LayoutBuilder(builder: (context, size) {
          Widget columnOrRow({required List<Widget> children}) {
            return SingleChildScrollView(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: children,
              ),
            );
          }

          Widget toothIcon([int angle = 0]) {
            return Column(
              children: [
                if (angle != 0)
                  SizedBox(
                    height: size.maxHeight * 0.28,
                  ),
                Transform.rotate(
                  angle: angle * math.pi / 180,
                  child: SvgPicture.string(DIcon.tooth),
                ),
              ],
            );
          }

          return Container(
            color: DColor.lightBlue,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: size.maxHeight * (isHorizontal ? 0.2 : 0)),
              child: Padding(
                padding: EdgeInsets.only(left: size.maxWidth * (isHorizontal ? 0.14 : 0)),
                child: Row(
                  mainAxisAlignment:
                      isHorizontal ? MainAxisAlignment.spaceEvenly : MainAxisAlignment.spaceAround,
                  children: List.generate(
                      3,
                      (index) => SizedBox(
                            width: size.maxWidth * 0.26,
                            height: size.maxWidth * 0.15,
                            child: columnOrRow(
                              children: [
                                toothIcon(30),
                                toothIcon(),
                                toothIcon(-30),
                                toothIcon(),
                              ].map((e) => FittedBox(child: e ,)).toList(),
                            ),
                          )
                      //.test(isHorizontal ? Colors.red : Colors.lightGreenAccent)
                      ),
                ) ,
              ),
            ),
          );
        }),
      ),
    );
  }
}
