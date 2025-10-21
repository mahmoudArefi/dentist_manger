import 'package:dentist_manager/common/widgets/dialog.dart';
import 'package:dentist_manager/database/mange/database_controller.dart';
import 'package:dentist_manager/screens/home_screen/home_screen_view.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../trans/trans.dart';

class AddNewPatientController extends GetxController {
  TextEditingController fullName = TextEditingController();
  TextEditingController age = TextEditingController();
  TextEditingController contact = TextEditingController();
  TextEditingController totalCost = TextEditingController();
  TextEditingController notes = TextEditingController();
  String gender = 'male';

  final DDatabaseController databaseController = Get.find<DDatabaseController>();

  addNewPatient() async {
    if (await checkTheDataValue()) {
      storePatientInDB();
    }
  }

  Future<bool> checkTheDataValue() async {
    String message = '';
    Messages messages = Messages();

    updateErrorMessage(String errorCode) {
      message += messages.keys['ar_SY']![errorCode]!;
      message += '\n';
    }

    if (fullName.text.isEmpty) {
      updateErrorMessage('name_error_notification');
    } else if (await isTherePatientWithTheSameName()) {
      updateErrorMessage('there_is_patient_with_same_name');
    } else if (false &&
        !fullName.text.contains(' ') &&
        fullName.text[0] != ' ' &&
        fullName.text[fullName.text.length - 1] != ' ') {
      updateErrorMessage('may_you_want_to_add_the_full_name');
    }

    var theFinalAge = int.tryParse(age.text);
    if (theFinalAge.runtimeType != int) {
      if (age.text.isNotEmpty) {
        updateErrorMessage('age_error_notification');
      }
    } else if (theFinalAge! < 1 || theFinalAge > 99) {
      updateErrorMessage('age_range_error');
    }

    if (contact.text.isNotEmpty) {
      if (int.tryParse(contact.text).runtimeType != int) {
        updateErrorMessage('contact_error_notification');
      } else if (contact.text.length != 10 && contact.text.length != 7) {
        updateErrorMessage('contact_range_error');
      }
    }

    var finalCost = int.tryParse(totalCost.text);
    if (finalCost.runtimeType != int) {
      if (totalCost.text.isNotEmpty) {
        updateErrorMessage('cost_error_notification');
      }
    } else if (finalCost!.isNegative) {
      updateErrorMessage('cost_are_not_valid');
    }

    if (message.isNotEmpty) {
      await Get.dialog(DDialog(
        message,
        onButtonPress: () => Get.back(),
        textAlign: TextAlign.start,
      ));
      return false;
    } else {
      String insertingComma(String text) {
        // Remove any existing commas to avoid confusion
        text = text.replaceAll(',', '');

        // Start from the end and insert a comma every 3 characters
        String result = '';
        int count = 0;
        for (int i = text.length - 1; i >= 0; i--) {
          result = text[i] + result;
          count++;
          if (count % 3 == 0 && i != 0) {
            result = ',$result';
          }
        }

        return result;
      }

      bool accept = true;
      await Get.dialog(DDialog(
        'your_entry_cost_is',
        secondMessage: insertingComma(totalCost.text),
        onButtonPress: () => Get.back(),
        textButtonLabel: 'back',
        onIgnoreButtonClick: () {
          accept = false;
          Get.back();
        },
        textAlign: TextAlign.center,
      ));
      return accept;
    }
  }

  Future<bool> isTherePatientWithTheSameName() async {
    //here base on emmad request this function will not be active any more
    //return false;
    return (await databaseController.conductor.getAllPatients())
        .map((e) => e.name)
        .contains(fullName.text);
  }

  storePatientInDB() {
    databaseController.conductor.addNewPatient(
      name: fullName.text,
      age: int.tryParse(age.text),
      contact: contact.text,
      gender: gender,
      note: notes.text,
      totalCost: totalCost.text.isEmpty ? 0 : double.parse(totalCost.text) * 1.0,
      userImagePath: 'test_user_image_path',
      medicalImages: ['medical_image 1 ', ' 2 ', '3 '],
    );
    Get.dialog(DDialog(
      'adding_new_patient_done_successfully',
      onButtonPress: () {
        Get.to(const HomeScreenView());
      },
    ));
    fullName.clear();
    contact.clear();
    notes.clear();
    age.clear();
    totalCost.clear();

  }
}
