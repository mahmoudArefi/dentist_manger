import 'package:dentist_manager/common/widgets/floating_action_button.dart';
import 'package:dentist_manager/common/widgets/normal_button.dart';
import 'package:dentist_manager/screens/medical_conditions/medical_condition_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../common/colors/colors.dart';
import '../../common/widgets/art_touch.dart';
import 'package:get/get.dart';

import '../../common/widgets/close_button.dart';
import '../../common/widgets/horizental_table.dart';
import '../../common/widgets/loader.dart';
import '../../common/widgets/package/select_date_widget.dart';
import '../../common/widgets/text.dart';
import 'component/add_new_medical_condition_dialog.dart';

class MedicalConditionsView extends GetView<MedicalConditionController> {
  const MedicalConditionsView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(MedicalConditionController());
    return Scaffold(
      floatingActionButton: DFloatingActionButton(() {
        showDialog(
            context: context,
            builder: (context) => Dialog(
                  child: AddMedicalConditionsDialog(),
                ));
      }),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ArtTouch(false),
          SizedBox(
            width: Get.width * 0.08,
          ),
          FutureBuilder(
              future: controller.initValue(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const DLoader(); // Show loading indicator while waiting
                } else if (snapshot.hasError) {
                  return Text('Error: ${snapshot.error}');
                } else {
                  return SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: Get.height * 0.05,
                        ),
                        SizedBox(
                          height: Get.height * 0.1,
                          width: Get.width * 0.76,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  DText(
                                    "mange_medical_conditions",
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20,
                                  ),
                                  DText(
                                    "medical_conditions_screen_header",
                                    fontSize: 18,
                                  ),
                                ],
                              ),
                              DCloseButton(
                                color: DColor.strongBlue,
                              )
                            ],
                          ),
                        ),
                        SizedBox(
                          height: Get.height * 0.05,
                        ),
                        SizedBox(
                          //height: Get.height * 0.8,
                          width: Get.width * 0.7,
                          child: Obx(
                            () => controller.varToRefreshScreen.value == false ||
                                    controller.staticStates.isEmpty
                                ? Column(
                                    children: [
                                      Image.asset('assets/image/nothing_to_show.JPG'),
                                      const DText(
                                        'لا يوجد حالات في قاعدة البيانات',
                                        fontWeight: FontWeight.bold,
                                      )
                                    ],
                                  )
                                : Column(
                                    children: [
                                      Stack(
                                        children: [

                                          DHorizentalTable(
                                            labels:
                                                controller.staticStates.map((e) => e.name).toList(),
                                            descriptions: controller.staticStates
                                                .map((e) => e.description)
                                                .toList(),
                                            onPress: (index) {},
                                            onCheckBoxClick: (index) {
                                              //controller.deleteMedicalCondition(index);
                                            },
                                          ),
                                          Column(
                                            children: controller.staticStates
                                                .map((element) => Container(
                                              color: Color(
                                                  int.parse('0xff${element.colorCode}')),
                                              height: Get.height * 0.1,
                                              width: 14,
                                            ))
                                                .toList(),
                                          ),
                                        ],
                                      ),
                                      SizedBox(
                                        height: Get.height * 0.05,
                                      ),
                                      DNormalButton('delete', () => controller.showDeleteWidget())
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  );
                }
              }),
        ],
      ),
    );
  }
}
