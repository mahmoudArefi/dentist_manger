import 'package:dentist_manager/common/widgets/normal_button.dart';
import 'package:dentist_manager/common/widgets/text.dart';
import 'package:dentist_manager/common/widgets/text_field.dart';
import 'package:dentist_manager/screens/medical_conditions/medical_condition_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'color_picker.dart';

class AddMedicalConditionsDialog extends GetView<MedicalConditionController> {
  AddMedicalConditionsDialog({super.key});

  //TextEditingController colorDescriptionController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    Get.put(MedicalConditionController());

    Widget colorPattern = Wrap(
        alignment: WrapAlignment.center,
        runAlignment: WrapAlignment.center,
        children: (['123456', 'ff0000', '00ff00', '0000ff', 'ff016b', 'BD4BFF'].map((e) {
          return (!controller.availableColor.map((e) => e.colorCode).contains(e))
              ? Container()
              : InkWell(
            onTap: () {
              controller.selectedColorCode.value = e;
            },
            child: Obx(
                  () =>
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Container(
                          height: 40,
                          width: 40,
                          decoration: BoxDecoration(
                              color: Color(
                                int.parse(
                                  '0xFF${e}',
                                ),
                              ),
                              borderRadius: BorderRadius.all(Radius.circular(10))),
                        ),
                      ),
                      if (e == controller.selectedColorCode.value)
                        const Icon(
                          Icons.done,
                          size: 20,
                        )
                    ],
                  ),
            ),
          );
        }).toList()));

    return SizedBox(
      height: Get.height * 0.45,
      width: Get.width * 0.45,
      child: Padding(
        padding: EdgeInsets.all(Get.width * 0.02),
        child: LayoutBuilder(builder: (context, size) {
          return Container(
            decoration: const BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(10))),
            child: Row(
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const DText(
                      'condition_name',
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    DTextField(controller.stateName),
                    Expanded(child: Container()),
                    const DText(
                      'condition_description',
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    DTextField(
                      controller.stateDescription,
                      linesNum: 4,
                    ),
                  ],
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const CloseButton(),
                    colorPattern,
                    DNormalButton('save', () =>
                        showColorPickerDialog(context, (selectedColor) {
                          // Use the selected color as needed
                          print("Selected Color: $selectedColor");
                          String hexColor = "0x${selectedColor.value.toRadixString(16).toUpperCase()}";
                          print("Selected Color: ${hexColor.substring(4)}");
                          controller.selectedColorCode.value = hexColor.substring(4);
                          controller.addNewStaticState();
                        })
                    )
                  ],
                )
              ].map((e) => SizedBox(width: size.maxWidth * 0.5, child: e)).toList(),
            ),
          );
        }),
      ),
    );
  }
}


