import 'package:dentist_manager/common/widgets/horizental_table.dart';
import 'package:dentist_manager/common/widgets/normal_button.dart';
import 'package:dentist_manager/screens/patient_show/patient_show_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../database/classes/classes.dart';

class TeethConditionDialog extends GetView<PatientShowController> {
  TeethConditionDialog(this.teethRank, {super.key});

  final int teethRank;

  List<String> getDescription() {
    List<String> resultList = List.generate(controller.staticStates.length, (index) => '');

    if (!controller.fixedToothRanks.contains(teethRank)) {
      return resultList;
    }

    for (var item
        in controller.patientMedicalConditions.where((element) => element.toothRank == teethRank)) {
      resultList[controller.staticStates.map((e) => e.name).toList().indexOf(item.stateName)] =
          item.description ?? '';
    }
    return resultList;
  }

  @override
  Widget build(BuildContext context) {
    List<DMedicalCondition> thisToothMedicalCondition =
        controller.patientMedicalConditions.where((e) => e.toothRank == teethRank).toList();

    final descriptionList = getDescription();
    final List<TextEditingController> descriptionsController =
        descriptionList.map((e) => TextEditingController(text: e)).toList();
    Get.put(PatientShowController());
    return SizedBox(
      // height: Get.height * 0.8,
      width: Get.width * 0.69,
      child: LayoutBuilder(
        builder: (context, size) => Container(
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
          child: Padding(
            padding: EdgeInsets.all(size.maxHeight * 0.1),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  DHorizentalTable(
                    labels: controller.staticStates.map((e) => e.name).toList(),
                    checkBoxValueList: controller.staticStates.map((e) {
                      if (thisToothMedicalCondition.map((e2) => e2.stateName).contains(e.name)) {
                        return true;
                      }
                      return false;
                    }).toList(),
                    descriptions: descriptionList,
                    secondTextFieldReadOnly: false,
                    descriptionControllers: descriptionsController,
                    withCheckBox: true,
                    onCheckBoxClick: (int index, bool value) async {
                      if (value) {
                        descriptionsController[index].text += '   ';
                      } else {
                        print('emmad is the biggest شاطئ       ');
                        print(controller.patientMedicalConditions.map((e) =>
                            'stateName : ${e.stateName} toothRank :${e.toothRank}  id: ${e.id}\n'));
                        await controller.dbController.conductor.deleteMedicalCondition(
                            controller.patientMedicalConditions.firstWhere((element) {
                          if (controller.staticStates[index].name == element.stateName &&
                              element.toothRank == teethRank) {
                            return true;
                          }
                          return false;
                        }).id);
                        descriptionsController[index].clear();
                        controller.initVariable();
                        Get.back();
                      }
                    },
                  ),
                  SizedBox(
                    height: size.maxHeight * 0.05,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // DNormalButton('edit', () {
                      //   Get.back();
                      // }),
                      DNormalButton('save', () async {
                        for (int i = 0; i < descriptionsController.length; i++) {
                          if (descriptionsController[i].text == descriptionList[i] ) {
                            continue;
                          }
                          await controller.insertOrUpdateNewMedicalCondition(
                              staticStateId: controller.staticStates[i].id,
                              toothRank: teethRank,
                              description: descriptionsController[i].text);
                        }

                        Get.back();
                      }),
                    ],
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
