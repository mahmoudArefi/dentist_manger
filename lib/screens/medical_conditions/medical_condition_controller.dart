import 'package:dentist_manager/common/widgets/dialog.dart';
import 'package:dentist_manager/common/widgets/text.dart';
import 'package:dentist_manager/database/classes/classes.dart';
import 'package:dentist_manager/database/mange/database_controller.dart';
import 'package:dentist_manager/screens/medical_conditions/medical_conditions_view.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

import 'package:get/get.dart';

import '../../common/colors/colors.dart';
import '../patient_show/patient_show_controller.dart';

class MedicalConditionController extends GetxController {
  RxList<DStaticState> staticStates = <DStaticState>[].obs;
  TextEditingController stateName = TextEditingController();
  TextEditingController stateDescription = TextEditingController();
  RxString selectedColorCode = ''.obs;

  DDatabaseController dbController = Get.find<DDatabaseController>();

  initValue() async {
    staticStates.value = await dbController.conductor.getStaticStates();
    await initAvailableColor();
  }

  List<ColorInfo> availableColor = [];

  initAvailableColor() async {
    availableColor = await dbController.conductor.getColors();
    print(availableColor.map((e) => e.description));
  }

  showDeleteWidget() async {
    print(staticStates.map((element) => element.id));
    await Get.dialog(Dialog(
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              DText(
                'اختر الحالة المُراد حذفها',
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
              SizedBox(
                height: Get.height * 0.05,
              ),
              Wrap(
                alignment: WrapAlignment.center,
                children: staticStates
                    .map((element) => Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: InkWell(
                            onTap: () => deleteMedicalCondition(element.id),
                            child: Container(
                              decoration: BoxDecoration(
                                  border: Border.all(color: DColor.black, width: 1),
                                  borderRadius: const BorderRadius.all(
                                    Radius.circular(10),
                                  ),
                                  color: DColor.lightBlue.withOpacity(0.4)),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 8.0),
                                child: DText(
                                  element.name,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                          ),
                        ))
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    ));
  }

  deleteMedicalCondition(id) async {
    await dbController.conductor.deleteMedicalCondition(id);

    staticStates
        .removeAt(staticStates.indexOf(staticStates.firstWhere((element) => element.id == id)));

    Get.back();
    staticStates.refresh();
    varToRefreshScreen.value = false;
    varToRefreshScreen.value = true;
  }

  addNewStaticState() async {

    if (stateName.text.isEmpty) {
      Get.dialog(DDialog('you_must_insert_conditional_state_name', onButtonPress: () {
        Get.back();
      }));
      return;
    }


    // if(!availableColor.map((e)=>e.colorCode).contains(selectedColorCode.value)){
    //   selectedColorId =  await dbController.conductor.addColor(colorCode, description);
    // }

    await dbController.conductor.addNewStaticState(
      stateName.text,
      stateDescription.text,
      selectedColorCode.value,
    );

    Get.dialog(DDialog('medical_condition_inserted_successfully', onButtonPress: () {
      Get.back();
      Get.back();
    }));

    stateName.clear();
    stateDescription.clear();

    await initValue();

    varToRefreshScreen.value = false;
    await Future.delayed(const Duration(milliseconds: 100));
    varToRefreshScreen.value = true;
  }

  addNewOrUpdateMedicalCondition() async {}

  RxBool varToRefreshScreen = true.obs;
}
