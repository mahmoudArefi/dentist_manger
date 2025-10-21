import 'package:dentist_manager/common/extension/built_in_extension.dart';
import 'package:dentist_manager/common/widgets/dialog.dart';
import 'package:dentist_manager/common/widgets/floating_action_button.dart';
import 'package:dentist_manager/common/widgets/loader.dart';
import 'package:dentist_manager/common/widgets/normal_button.dart';
import 'package:dentist_manager/common/widgets/text.dart';
import 'package:dentist_manager/common/widgets/text_field.dart';
import 'package:dentist_manager/screens/patient_show/patient_show_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../../common/colors/colors.dart';
import '../../common/widgets/art_touch.dart';
import '../../database/classes/classes.dart';
import '../edit_patient_information/edit_patient_information_view.dart';
import '../settings/setting_view.dart';
import '../show_patient_image/show_image_patient.dart';
import 'components/insert_new_session_dialog.dart';
import 'components/show_appointments_dialog.dart';
import 'components/tooth_condition_widget.dart';

class PatientShowView extends GetView<PatientShowController> {
  const PatientShowView(this.patient, {super.key});

  final DPatient patient;

  @override
  Widget build(BuildContext context) {
    Get.put(PatientShowController.set(patient));
    return Obx(
      () => controller.varToUpdateTheScreen.value == false
          ? Container()
          : Scaffold(
              floatingActionButton: DFloatingActionButton(() {
                showDialog(
                  context: context,
                  builder: (context) =>  Dialog(child: InsertNewSessionWidget()),
                );
              }),
              body: FutureBuilder(
                future: controller.calcReceivedMoney(), // A future function
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const DLoader(); // Show loading indicator while waiting
                  } else if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}');
                  } else {
                    return Column(
                      children: [
                        SizedBox(
                          height: Get.height * 0.2,
                          child: Stack(
                            children: [
                              const ArtTouch(true),
                              const Align(
                                  alignment: Alignment(-0.9, 0), child: HomePagePictureShow()),
                              InkWell(
                                onTap: () {
                                  //var pasController = Get.find<PasswordController>();

                                  PasswordController pasController = Get.find<PasswordController>();
                                  print('the value of medreshoo is ${pasController.isPasswordSetting} ${pasController.correctPassword}');

                                  if(pasController.isPasswordSetting) {
                                    Get.dialog(PinEntryWidget((entryPassword) {

                                    if (pasController.correctPassword == entryPassword) {
                                      Get.to(const EditPatientInformationScreen());
                                    } else {
                                      Get.dialog(DDialog('كلمة المرور خاظئة يرجى إعادة المحاولة',
                                          onButtonPress: () => Get.back()));
                                    }
                                  }));
                                  }
                                  else{
                                    Get.to(const EditPatientInformationScreen());
                                  }
                                },
                                child: Align(
                                    alignment: const Alignment(0.98, -0.8),
                                    child: CloseButton(
                                      color: DColor.myWhite,
                                    )),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: Get.height * 0.02,
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: Get.width * 0.05),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const BasicInfoShow(),
                                  Expanded(child: Container()),
                                  const HomePageButtons(),
                                ],
                              ),
                              SizedBox(
                                height: Get.height * 0.015,
                              ),
                              Row(
                                children: [
                                  const DText(
                                    'contact',
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  const DText(
                                    ':',
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  SizedBox(
                                    width: Get.width * 0.01,
                                  ),
                                  DText(
                                    controller.contact,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  //NextAppointmentShowWidget(),
                                ],
                              ),
                              SizedBox(
                                height: Get.height * 0.025,
                              ),
                              const ToothConditionWidget(),
                              SizedBox(
                                height: Get.height * 0.05,
                              ),
                              SizedBox(
                                  width: Get.width * 0.8,
                                  child: Stack(
                                    children: [
                                      DTextField(
                                        controller.specialNote,
                                        linesNum: 3,
                                        labelWidget: Padding(
                                          padding: EdgeInsets.all(Get.width * 0.01),
                                          child: const DText(
                                            "special_note",
                                            fontSize: 30,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
                                      Align(
                                        alignment: const Alignment(-1, 1),
                                        child: InkWell(
                                          onTap: () => controller.updateNote(),
                                          child: Obx(
                                            () => AnimatedOpacity(
                                              opacity: controller.isUpdateNoteButtonVisibility.value
                                                  ? 1
                                                  : 0,
                                              duration: const Duration(milliseconds: 500),
                                              child: Container(
                                                decoration: BoxDecoration(
                                                    color: DColor.strongBlue.withOpacity(0.8),
                                                    borderRadius: const BorderRadius.only(
                                                        topLeft: Radius.circular(10))),
                                                child: Padding(
                                                  padding: const EdgeInsets.symmetric(
                                                      horizontal: 8.0, vertical: 2),
                                                  child: DText(
                                                    'update',
                                                    color: DColor.myWhite,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 18,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      )
                                    ],
                                  ))
                            ],
                          ),
                        ),
                      ],
                    );
                  }
                },
              ),
            ),
    );
  }
}

class HomePagePictureShow extends StatelessWidget {
  const HomePagePictureShow({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, size) => Material(
          borderRadius: const BorderRadius.all(Radius.circular(10)),
          color: Colors.white,
          elevation: 3,
          child: Center(
            child: Container(
              child: FittedBox(
                  child: Image.asset(
                'assets/image/patient_profile.jpg',
                fit: BoxFit.contain,
              )),
            ),
          ).sizedBox(squareSideLength: size.maxHeight * 0.8, test: false)),
    ).sizedBox(squareSideLength: Get.height * 0.15);
  }
}

class BasicInfoShow extends GetView<PatientShowController> {
  const BasicInfoShow({super.key});

  Widget showInfo(String label, String data) {
    return SizedBox(
      width: Get.width * 0.1,
      height: Get.height * 0.08,
      child: FittedBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                DText(
                  label,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                const DText(
                  ':',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ],
            ),
            DText(
              data,
              fontSize: 20,
              fontWeight: FontWeight.normal,
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Get.put(PatientShowController());
    return SizedBox(
      width: Get.width * 0.35,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              showInfo('full_name', controller.name),
              showInfo('age', controller.age),
              showInfo('gender', controller.gender),
            ],
          ),
          SizedBox(
            height: Get.height * 0.05,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              showInfo('total_cost', controller.totalCost.toString()),
              showInfo('received', controller.receivedMoney.toString()),
              showInfo('remaining', controller.remainingMoney.toString()),
            ],
          )
        ],
      ),
    );
  }
}

class HomePageButtons extends GetView<PatientShowController> {
  const HomePageButtons({super.key});

  myButtonsStyle(String label, Function onPress) {
    return SizedBox(
        height: Get.height * 0.07,
        child: DNormalButton(
          label,
          onPress,
          color: DColor.strongBlue,
          labelColor: DColor.myWhite,
          fontSize: 18,
        ));
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: Get.width * 0.45,
      height: Get.height * 0.25,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              myButtonsStyle('orthopantomogram', () {
                Get.to(ImagePickerScreen(
                  patientId: controller.name,
                ));
              }),
              myButtonsStyle('appointments', () {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return const Dialog(
                      child: ShowAppointmentsAndPaymentsDialog(),
                    );
                  },
                );
              }),
            ],
          ),
          myButtonsStyle('payments', () {
            showDialog(
                context: context,
                builder: (BuildContext context) => const Dialog(
                        child: ShowAppointmentsAndPaymentsDialog(
                      isShowAppointmentsDialog: false,
                    )));
          }),
        ],
      ),
    );
  }
}

class NextAppointmentShowWidget extends GetView<PatientShowController> {
  const NextAppointmentShowWidget({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(PatientShowController());
    return controller.nextAppointment.isNull
        ? Container()
        : Container(
            decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(10)), color: DColor.lightBlue),
            child: Column(
              children: [
                const Text('next_appointment'),
                Text(controller.nextAppointment!.getDateInMyForm()),
              ],
            ),
          );
  }
}
