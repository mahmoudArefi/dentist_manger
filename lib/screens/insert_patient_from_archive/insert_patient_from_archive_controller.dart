import 'package:dentist_manager/common/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../common/widgets/package/select_date_widget.dart';
import '../../database/mange/database_controller.dart';

class InsertPatientFromArchiveController extends GetxController {
  InsertPatientFromArchiveController() {
    addNewPatientField();
  }

  Rx<PickAppointmentController> date =
      PickAppointmentController.setValue('2024-08-11 00:00 AM').obs;
  RxInt patientInDate = 0.obs;

  List<DArchivePatient> patients = [];

  changeDate({String? newDate, bool? changeByNext}) async {
    changingLogic(bool saveBeforeChangeDate) async {
      if (saveBeforeChangeDate) {
        await applyInsertOperation();
      }

      if (newDate != null) {
        // bug
      } else if (changeByNext != null) {
        date.value.getNextDate(changeByNext);
        date.refresh();
      }
      patients.clear();
      patientInDate.value = 0;
      addNewPatientField();
    }

    if (patients.first.name.text.isNotEmpty) {
      await Get.dialog(DDialog(
        'do_you_want_to_save_the_current_sessions_before_move_to_another_date',
        onButtonPress: () {
          Get.back(); //for closing dialog
          return changingLogic(true);
        },
        textButtonLabel: "ignore",
        onIgnoreButtonClick: () {
          Get.back(); //for closing dialog
          return changingLogic(false);
        },
      ));
    } else {
      changingLogic(false);
    }
  }

  addNewPatientField() {
    var newPatient = DArchivePatient(
      name: TextEditingController(),
      cost: TextEditingController(),
      description: TextEditingController(),
    );
    newPatient.name.addListener(listenerFunction);
    patients.add(newPatient);

    patientInDate++;
  }

  ///Done
  listenerFunction() {
    if (patients.last.name.text.isNotEmpty) {
      addNewPatientField();
    }
    for (int i = 0; i < patients.length; i++) {
      if (i != patients.length - 1 && patients[i].name.text.isNotEmpty) {
        continue;
      }
      int indexWhereShouldIRemove = i;
      if (indexWhereShouldIRemove != patients.length - 1 &&
          patients[indexWhereShouldIRemove].cost.text.isEmpty &&
          patients[indexWhereShouldIRemove].description.text.isEmpty) {
        patients.removeAt(indexWhereShouldIRemove);
        patientInDate--;
        i--;
      }
    }
  }

  DDatabaseController dbController = Get.find<DDatabaseController>();

  addPatientInfoToDB(int index) async {
    int patientId = 0;
    if (await isThereAPatientWithSameNameInDB(patients[index].name.text)) {
      patientId = (await dbController.conductor.getPatientIdBaseOnName(patients[index].name.text))!;
    } else {
      String name = patients[index].name.text;
      patientId = await dbController.conductor.addNewPatient(name: name);
      allPatientInMySystem.add(name);
    }
    String costAsString = patients[index].cost.text;
    await dbController.conductor.addNewPatientSession(
        patientId: patientId,
        amount: costAsString.isEmpty ? null : double.parse(costAsString),
        date: date.value.getDateInMyForm(),
        currentAppointmentNote: patients[index].description.text);

    if (costAsString.isNotEmpty) {
      await dbController.conductor.addToTotalCost(patientId, double.parse(costAsString));
    }
  }

  List<String> allPatientInMySystem = [];

  Future<bool> isThereAPatientWithSameNameInDB(String name) async {
    if (allPatientInMySystem.isEmpty) {
      allPatientInMySystem =
          (await dbController.conductor.getAllPatients()).map((e) => e.name).toList();
    }

    return allPatientInMySystem.contains(name);
  }

  applyInsertOperation() async {
    if (!isDataValid()) {
      return;
    }
    for (int i = 0; i < patients.length - 1; i++) {
      await addPatientInfoToDB(i);
    }
    Get.dialog(DDialog('done_successfully', onButtonPress: () {
      Get.back();
      //Get.back();
    }));
  }

  bool isDataValid() {
    for (var patient in patients.sublist(0, patients.length - 1)) {
      if (patient.name.text.isEmpty) {
        Get.dialog(DDialog('you_try_to_insert_patient_without_name', onButtonPress: () {
          Get.back();
        }));
        return false;
      }
    }
    return true;
  }
}

class DArchivePatient {
  TextEditingController name;
  TextEditingController cost;
  TextEditingController description;

  DArchivePatient({
    required this.name,
    required this.cost,
    required this.description,
  });
}
