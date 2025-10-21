import 'package:dentist_manager/database/classes/classes.dart';
import 'package:dentist_manager/database/mange/database_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get/get_rx/get_rx.dart';

import '../../common/widgets/dialog.dart';
import '../../common/widgets/package/select_date_widget.dart';
import '../search_patient/search_patient_controller.dart';
import '../settings/setting_view.dart';

class PatientShowController extends GetxController {
  RxBool varToUpdateTheScreen = true.obs;

  PatientShowController();

  PatientShowController.set(DPatient patient) {
    name = patient.name;
    age = patient.age.toString();
    gender = patient.gender ?? 'male';
    totalCost = patient.totalCost ?? 0;
    contact = patient.contact ?? 'not_exist';
    id = patient.id;
    specialNote.text = patient.note ?? '';
    initVariable();
    theSpecialNoteFromDB = specialNote.text;
    nextAppointment = patient.nextAppointment;

    specialNote.addListener(() {
      if (specialNote.text == theSpecialNoteFromDB) {
        isUpdateNoteButtonVisibility.value = false;
      } else {
        isUpdateNoteButtonVisibility.value = true;
      }
    });
    initAvailableColor();
    initPatientSpecialToothColor(patient.id);

    Get.put(PasswordController());
  }

  DDatabaseController dbController = Get.find<DDatabaseController>();
  List<ColorInfo> availableColor = [];

  initAvailableColor() async {
    availableColor = await dbController.conductor.getColors();
    print(availableColor.map((e) => e.description));
  }

  RxList<ToothSpecialColor> toothSpecialColor = <ToothSpecialColor>[].obs;

  initPatientSpecialToothColor(id) async {
    toothSpecialColor.value = await dbController.conductor.getToothColors(id);
  }

  late final int id;

  late String name, age, gender, contact;

  late double totalCost, receivedMoney = 0, remainingMoney = 0;
  PickAppointmentController? nextAppointment;

  TextEditingController specialNote = TextEditingController();
  TextEditingController paymentAmount = TextEditingController();
  TextEditingController currentAppointmentNote = TextEditingController();
  PickAppointmentController nextAppointmentController = PickAppointmentController();
  String theSpecialNoteFromDB = '';
  RxBool isUpdateNoteButtonVisibility = false.obs;

  List<DPayment> patientPayments = [];
  List<DAppointment> patientAppointment = [];
  List<DMedicalCondition> patientMedicalConditions = [];

  List<DStaticState> staticStates = [];
  RxList<int> fixedToothRanks = <int>[].obs;

  RxString nextAppointmentDate = ''.obs;

  updateNextAppointmentDate(year, month, day, label) {
    nextAppointmentController.year = year;
    nextAppointmentController.month = month;
    nextAppointmentController.day = day;
    nextAppointmentDate.value = label;
  }

  initVariable() async {
    nextAppointment =
        PickAppointmentController.setValue(await dbController.conductor.getNextAppointment(id));
    patientAppointment = await dbController.conductor.getPatientAppointments(id);
    patientMedicalConditions = await dbController.conductor.getPatientMedicalCondition(id);
    staticStates = await dbController.conductor.getStaticStates();
    fixedToothRanks.value = patientMedicalConditions.map((e) => e.toothRank).toList();
    varToUpdateTheScreen.value = false;
    varToUpdateTheScreen.value = true;
  }

  calcReceivedMoney() async {
    receivedMoney = 0 ;
    patientPayments = await dbController.conductor.getPatientPayments(id);
    print ('the patienPayment number is ${patientPayments.length}');
    for (var item in patientPayments) {
      receivedMoney += item.amount;
    }

    print('hi ===> totalCost  =  $receivedMoney ');
    remainingMoney = totalCost - receivedMoney;
  }

  insertNewSession() async {
    String newPayment = paymentAmount.text.toString();

    await dbController.conductor.addNewPatientSession(
        patientId: id,
        amount: (newPayment.isEmpty || newPayment == '0.0') ? null : double.parse(newPayment),
        date: PickAppointmentController.setValue("${DateTime.now().toString().substring(0, 16)} PM")
            .getDateInMyForm(),
        currentAppointmentNote: currentAppointmentNote.text);
    await initVariable();
    refresh();
  }

  insertNextAppointment() async {
    if (nextAppointmentController.hour.isEmpty) {
      nextAppointmentController.hour = '00';
    }
    if (nextAppointmentController.minute.isEmpty) {
      nextAppointmentController.minute = '00';
    }
    // print(nextAppointmentController.getDateInMyForm());
    //return;
    dbController.conductor.addNewPatientSession(
        patientId: id,
        amount: null,
        // date: PickAppointmentController.setValue("${DateTime.now().toString().substring(0, 16)} PM")
        //     .getDateInMyForm(),
        date: nextAppointmentController.getDateInMyForm(),
        currentAppointmentNote: 'appointment');
    await initVariable();
  }

  insertOrUpdateNewMedicalCondition(
      {required staticStateId, required toothRank, required description}) async {
    int medicalConditionID = await dbController.conductor
        .insertOrUpdateMedicalCondition(id, staticStateId, toothRank, description);
    print(
        'i will insert new medical_condition the patientId : $id \n and the description : $description \nthe id of it is $medicalConditionID');

    patientMedicalConditions = await dbController.conductor.getPatientMedicalCondition(id);
    fixedToothRanks.value = patientMedicalConditions.map((e) => e.toothRank).toList();
    varToUpdateTheScreen.value = false;
    varToUpdateTheScreen.value = true;
  }

  updateNote() async {
    await dbController.conductor.updatePatientSpecialNote(id, specialNote.text);
    SearchPatientController allPatientController = Get.put(SearchPatientController());
    allPatientController
        .searchResultPatients[allPatientController.searchResultPatients.indexOf(
            allPatientController.searchResultPatients.firstWhere((element) => element.id == id))]
        .note = specialNote.text;
    await Get.dialog(DDialog(
      "note_updated_successfully",
      onButtonPress: () {
        Get.back();
      },
    ));
    theSpecialNoteFromDB = specialNote.text;
    isUpdateNoteButtonVisibility.value = false;
  }

  updateTheScreen() {
    varToUpdateTheScreen.value = false;
    varToUpdateTheScreen.value = true;
  }

  deletePaymentFromRecord(int paymentId) async {
    print('it work');

    try {
      await dbController.conductor.deletePayment(paymentId);
      patientPayments.removeWhere((element) => element.id == paymentId);
    } catch (e) {
      print('an error happen while deleting the payment ');
    }
    updateTheScreen();
  }

  deleteAppointmentFromRecord(int appointmentId) async {
    try {
      await dbController.conductor.deleteAppointment(appointmentId);
      patientAppointment.removeWhere((element) => element.id == appointmentId);
    } catch (e) {
      print('an error happen while deleting the appoint');
    }
    updateTheScreen();
  }

  onCheckBoxClicked(int index) {}

  deleteConditionalState(int conditionalStateId) async {
    try {
      await dbController.conductor.deleteMedicalCondition(conditionalStateId);
      patientMedicalConditions.removeWhere((element) => element.id == conditionalStateId);
    } catch (e) {
      print('an error happen while deleting the conditional state');
    }
    updateTheScreen();
  }

  editPatientMainInfo(int id, {required age, required contact, required totalCost}) async {
    await dbController.conductor.updatePatientInformation(
        id: id,
        totalCost: double.parse(totalCost ?? '0'),
        contact: contact,
        age: int.tryParse(age ?? '0'));

    this.age = age;
    this.contact = contact;
    this.totalCost = double.parse(totalCost ?? '0');

    Get.dialog(DDialog('done_successfully', onButtonPress: () {
      Get.back();
      //Get.back();
    }));
  }
}

class ColorInfo {
  int id;

  String description;

  String colorCode;

  ColorInfo(this.id, this.description, this.colorCode);
}

class ToothSpecialColor {
  int id;

  int toothRank;

  int idOfColor;

  ToothSpecialColor(this.id, this.toothRank, this.idOfColor);
}
