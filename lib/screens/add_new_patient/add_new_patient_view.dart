import 'package:dentist_manager/common/extension/built_in_extension.dart';
import 'package:dentist_manager/common/widgets/art_touch.dart';
import 'package:dentist_manager/common/widgets/normal_button.dart';
import 'package:dentist_manager/common/widgets/text.dart';
import 'package:dentist_manager/common/widgets/text_field.dart';
import 'package:dentist_manager/database/mange/database_controller.dart';
import 'package:dentist_manager/screens/add_new_patient/add_new_patient_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../common/colors/colors.dart';
import '../../common/widgets/close_button.dart';
import '../show_patient_image/show_image_patient.dart';

class AddNewPatientView extends StatelessWidget {
  const AddNewPatientView({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: Row(
        children: [
          const ArtTouch(false),
          SizedBox(
            width: Get.width * 0.04,
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: Get.height * 0.02,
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
                        'add_new_patient',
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
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const AddNewPatientTextFields(),
                  SizedBox(
                    width: Get.width * 0.05,
                  ),
                  const _AddNewPatientOptionalData(),
                ]
                    .map((e) => SizedBox(
                          height: Get.height * 0.779,
                          child: e,
                        ))
                    .toList(),
              )
            ],
          )
        ],
      ),
    );
  }
}

class AddNewPatientTextFields extends GetView<AddNewPatientController> {
  const AddNewPatientTextFields({super.key});

  getMainInfoTextFields() {
    List<Widget> widgets = [];
    List myControllers = [
      controller.fullName,
      controller.age,
      controller.contact,
      controller.totalCost,
    ];
    List labels = [
      'full_name',
      'age',
      'contact',
      'total_cost',
    ];
    widgets =
        List.generate(4, (index) => AddNewPatientTextField(labels[index], myControllers[index]));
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

    return widgets.map((e) => Padding(
          padding: EdgeInsets.symmetric(
            vertical: Get.height * 0.012,
          ),
          child: e,
        ));
  }

  @override
  Widget build(BuildContext context) {
    Get.put(AddNewPatientController());
    return SizedBox(
      width: Get.width * 0.35,
      child: Column(
        children: [...getMainInfoTextFields()],
      ),
    );
  }
}

class _AddNewPatientOptionalData extends GetView<AddNewPatientController> {
  const _AddNewPatientOptionalData({super.key});

  Widget getImageWidget(String label) {
    return InkWell(
      //onTap: ()=>Get.to(ImagePickerScreen()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DText(
            label,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
          SizedBox(
            height: Get.height * 0.014,
          ),
          LayoutBuilder(
            builder: (context, size) => Container(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(10)),
                color: DColor.lightBlue,
              ),
              child: Icon(
                Icons.add,
                color: DColor.iconColor,
              ).sizedBox(squareSideLength: size.maxHeight * 0.2),
            ),
          ).sizedBox(squareSideLength: Get.height * 0.14)
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // getImageWidget("patient_photo"),
        // getImageWidget("images"),
        SizedBox(
          height: Get.height * 0.01,
        ),
        SizedBox(
            height: Get.height * 0.25,
            width: Get.width * 0.4,
            child: AddNewPatientTextField('notes', controller.notes, linesNum: 4)),
        SizedBox(
          height: Get.height * 0.36,
        ),
        Padding(
          padding: EdgeInsets.only(right: Get.width * 0.0),
          child: DNormalButton('save', controller.addNewPatient).sizedBox(h: Get.height * 0.07),
        )
      ],
    );
  }
}

class AddNewPatientTextField extends StatelessWidget {
  const AddNewPatientTextField(this.label, this.controller, {this.linesNum, super.key});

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
