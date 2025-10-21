import 'package:dentist_manager/common/extension/built_in_extension.dart';
import 'package:dentist_manager/common/widgets/art_touch.dart';
import 'package:dentist_manager/common/widgets/normal_button.dart';
import 'package:dentist_manager/common/widgets/text.dart';
import 'package:dentist_manager/common/widgets/text_field.dart';
import 'package:dentist_manager/screens/edit_patient_information/payments/payments_show.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../common/colors/colors.dart';
import '../../common/widgets/close_button.dart';
import '../patient_show/patient_show_controller.dart';
import 'edti_patient_controller.dart';

class EditPatientInformationScreen extends GetView<PatientShowController> {
  const EditPatientInformationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(
        () => controller.varToUpdateTheScreen.value == false
            ? Container()
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ArtTouch(false),
                  SizedBox(
                    width: Get.width * 0.04,
                  ),
                  SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: Get.height * 0.05,
                        ),
                        SizedBox(
                          width: Get.width * 0.84,
                          height: Get.height * 0.05,
                          child: LayoutBuilder(builder: (context, size) {
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const DText(
                                  'edit_patient',
                                  fontWeight: FontWeight.bold,
                                  fontSize: 25,
                                ),
                                DCloseButton(
                                  color: DColor.black,
                                ).sizedBox(squareSideLength: size.maxHeight)
                              ],
                            );
                          }),
                        ),
                        SizedBox(
                          height: Get.height * 0.05,
                        ),
                        SizedBox(
                          height: Get.height * 0.38,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              EdtPatientTextFields(),
                            ]
                                .map((e) => SizedBox(
                                      height: Get.height * 0.779,
                                      child: e,
                                    ))
                                .toList(),
                          ),
                        ),
                        //SizedBox(height: Get.height*0.05,),
                        PatientPayment()
                      ],
                    ),
                  )
                ],
              ),
      ),
    );
  }
}

class EdtPatientTextFields extends GetView<PatientShowController> {
  EdtPatientTextFields({super.key});

  final TextEditingController totalCost = TextEditingController();
  final TextEditingController age = TextEditingController();
  final TextEditingController contact = TextEditingController();

  List<TextEditingController> myControllers = [];

  List<Widget> getMainInfoTextFields() {
    myControllers = [
      totalCost,
      age,
      contact,
    ];
    totalCost.text = controller.totalCost.toString();
    age.text = controller.age;
    contact.text = controller.contact;

    List<Widget> widgets = [];

    List labels = [
      'cost',
      'age',
      'contact',
    ];
    widgets =
        List.generate(3, (index) => EditPatientTextField(labels[index], myControllers[index]));
    widgets.insert(
        2,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DText(
              "gender",
              fontWeight: FontWeight.bold,
            ),
            SizedBox(
              height: Get.height * 0.02,
            ),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.black),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.blue),
                ),
              ),
              value: 'Male', // Default value
              items: [
                const DropdownMenuItem(value: 'Male', child: DText('male')),
                const DropdownMenuItem(value: 'Female', child: DText('female')),
              ],
              onChanged: (String? newValue) {
                if (newValue != null) {
                  controller.gender = newValue;
                }
              },
            ),
          ],
        ));

    // widgets.removeAt(2);
    // widgets.removeAt(3);

    return widgets
        .map((e) => Padding(
              padding: EdgeInsets.symmetric(
                vertical: Get.height * 0.012,
              ),
              child: e,
            ))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    Get.put(EditPatientController());

    var myTextFields = getMainInfoTextFields();
    return Column(
      children: [
        Row(
          children: [
            SizedBox(
              width: Get.width * 0.35,
              child: Column(
                children: myTextFields.sublist(1, 2),
              ),
            ),
            SizedBox(
              width: Get.width * 0.05,
            ),
            SizedBox(
              width: Get.width * 0.35,
              child: Column(
                children: myTextFields.sublist(3, 4),
              ),
            ),
          ],
        ),
        SizedBox(
          width: Get.width * 0.35,
          child: Column(
            children: myTextFields.sublist(0, 1),
          ),
        ),
        SizedBox(
          height: Get.height * 0.01,
        ),
        DNormalButton('edit', () async {
          await controller.editPatientMainInfo(controller.id,
              contact: myControllers[2].text,
              age: myControllers[1].text,
              totalCost: myControllers[0].text);


          controller.varToUpdateTheScreen.value = false ;
          controller.varToUpdateTheScreen.value = true ;
        }),


      ],
    );
  }
}

class EditPatientTextField extends StatelessWidget {
  const EditPatientTextField(this.label, this.controller, {this.linesNum, super.key});

  final String label;

  final TextEditingController controller;

  final int? linesNum;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DText(
          label,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
        SizedBox(
          height: Get.height * 0.012,
        ),
        DTextField(
          controller,
          linesNum: linesNum ?? 1,
        )
      ],
    );
  }
}
