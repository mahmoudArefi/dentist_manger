import 'package:dentist_manager/common/colors/colors.dart';
import 'package:dentist_manager/common/extension/built_in_extension.dart';
import 'package:dentist_manager/common/widgets/close_button.dart';
import 'package:dentist_manager/common/widgets/floating_action_button.dart';
import 'package:dentist_manager/common/widgets/text.dart';
import 'package:dentist_manager/common/widgets/text_field.dart';
import 'package:dentist_manager/screens/insert_patient_from_archive/insert_patient_from_archive_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../common/widgets/art_touch.dart';
import '../../common/widgets/package/select_date_widget.dart';

class InsertPatientFromArchives extends GetView<InsertPatientFromArchiveController> {
  const InsertPatientFromArchives({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(InsertPatientFromArchiveController());
    return Scaffold(
      floatingActionButton: DFloatingActionButton(
        () => controller.applyInsertOperation(),
        icon: Icons.done_all,
      ),
      body: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Stack(
          children: [
            const ArtTouch(false),
            DCloseButton(
              color: DColor.myWhite,
            ),
          ],
        ),
        SizedBox(
          width: Get.width * 0.08,
        ),
        SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                height: Get.height * 0.04,
              ),

              const ShowDateWidget(),
              //i have an int value (controller.patientInDate) i wont to create an objects from "OnePatientSheet" as length as patientInDate but this number is able to update for example if it
              Obx(() {
                return Column(
                  children: [
                    for (int i = 0; i < controller.patientInDate.value; i++) OnePatientSheet(i)
                  ],
                );
              })
            ],
          ).sizedBox(w: Get.width * 0.74),
        )
      ]),
    );
  }
}

class ShowDateWidget extends GetView<InsertPatientFromArchiveController> {
  const ShowDateWidget({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(InsertPatientFromArchiveController());
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Get.height * 0.04),
      child: Material(
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        elevation: 2,
        child: SizedBox(
          height: Get.height * 0.1,
          width: Get.width * 0.3,
          child: LayoutBuilder(
            builder: (context, size) {
              changeDateButtonWidget(bool nextButton) {
                return InkWell(
                  onTap: () => controller.changeDate(changeByNext: nextButton),
                  child: SizedBox(
                      height: size.maxHeight,
                      width: size.maxWidth * 0.2,
                      child: Icon(nextButton ? Icons.arrow_right : Icons.arrow_left)),
                );
              }

              return Container(
                decoration: BoxDecoration(
                    borderRadius: const BorderRadius.all(Radius.circular(8)),
                    color: DColor.lightBlue),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    changeDateButtonWidget(false),
                    InkWell(
                      onTap: () async {
                        final DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          //controller.date = picked;
                          controller.date = PickAppointmentController.setValue(
                                  "${picked.toString().substring(0, 16)} PM")
                              .obs;
                          print(controller.date);
                          (context as Element).markNeedsBuild(); // Refresh the dialog
                        }
                      },
                      child: Obx(() => Row(
                            children: [
                              DText(
                                controller.date.value.getDayName(),
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                              DText(
                                controller.date.value.getDateWithoutHour(),
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ],
                          )),
                    ),
                    changeDateButtonWidget(true),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class OnePatientSheet extends GetView<InsertPatientFromArchiveController> {
  const OnePatientSheet(this.index, {super.key});

  final int index;

  @override
  Widget build(BuildContext context) {
    Get.put(InsertPatientFromArchiveController());
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Get.height * 0.014),
      child: SizedBox(
        height: Get.height * 0.24,
        width: Get.width * 0.7,
        child: LayoutBuilder(builder: (context, size) {
          return Material(
            elevation: 2.4,
            color: const Color(0xffe4e6ea).withBlue(255 - (index * 10)),
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: size.maxWidth * 0.04),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      DTextField(
                        controller.patients[index].name,
                        labelWidget: const DText(
                          'patient_name',
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ).sizedBox(
                        w: size.maxWidth * 0.65,
                      ),
                      DTextField(
                        controller.patients[index].cost,
                        labelWidget: const DText(
                          'cost',
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ).sizedBox(
                        w: size.maxWidth * 0.25,
                      ),
                    ],
                  ),
                  DTextField(
                    controller.patients[index].description,
                    labelWidget: const DText(
                      'description',
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ).sizedBox(w: size.maxWidth),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
