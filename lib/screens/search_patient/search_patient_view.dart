import 'package:dentist_manager/common/extension/built_in_extension.dart';
import 'package:dentist_manager/common/icons/icons.dart';
import 'package:dentist_manager/common/widgets/close_button.dart';
import 'package:dentist_manager/common/widgets/floating_action_button.dart';
import 'package:dentist_manager/screens/add_new_patient/add_new_patient_view.dart';
import 'package:dentist_manager/screens/patient_show/patient_show_view.dart';
import 'package:dentist_manager/screens/search_patient/search_patient_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:get/get.dart';

import '../../common/colors/colors.dart';
import '../../common/widgets/text.dart';
import '../../database/classes/classes.dart';

class SearchPatientView extends StatelessWidget {
  const SearchPatientView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: Align(
          alignment: Alignment(0.94, 0.92),
          child: DFloatingActionButton(() {
            Get.to(AddNewPatientView());
          })),
      body: Padding(
        padding: EdgeInsets.symmetric(vertical: Get.height * 0.01, horizontal: Get.width * 0.04),
        child: SizedBox(
          height: Get.height,
          width: Get.width,
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: Get.height * 0.04,
                ),
                SearchPatientSearchBar(),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: Get.height * 0.01),
                  child: Row(
                    children: [
                      DText(
                        'current_patients',
                        fontWeight: FontWeight.bold,
                        fontSize: 24,
                      ),
                      DText(
                        ':',
                        fontWeight: FontWeight.bold,
                        fontSize: 24,
                      ),
                    ],
                  ),
                ),
                PatientsListShow(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SearchPatientSearchBar extends GetView<SearchPatientController> {
  @override
  Widget build(BuildContext context) {
    Get.put(SearchPatientController());
    return SizedBox(
      width: Get.width * 0.92,
      height: Get.height * 0.1,
      child: LayoutBuilder(
        builder: (context, size) => Row(
          children: [
            TextField(
              controller: controller.searchWord,
              decoration: InputDecoration(
                filled: true,
                fillColor: DColor.lightBlue,
                prefixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(width: size.maxWidth * 0.02),
                    SvgPicture.string(
                      DIcon.searchTool,
                      color: Colors.black.withOpacity(0.6),
                    ).sizedBox(squareSideLength: size.maxHeight * 0.5),
                    SizedBox(width: size.maxWidth * 0.01),
                    Obx(() {
                      return !controller.isSearchMode.value
                          ? DText(
                              "search",
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                              color: Colors.black.withOpacity(0.6),
                            )
                          : Container(height: 0, width: 0);
                    })
                  ],
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ).sizedBox(w: size.maxWidth * 0.94),
            DCloseButton().sizedBox(w: size.maxWidth * 0.06)
          ],
        ),
      ),
    );
  }
}

class PatientsListShow extends GetView<SearchPatientController> {
  const PatientsListShow({super.key});

  final int itemCount = 20;

  @override
  Widget build(BuildContext context) {
    Get.put(SearchPatientController());
    return SizedBox(
      height: Get.height * 0.76,
      width: Get.width * 0.92,
      child: LayoutBuilder(builder: (context, size) {
        return Obx(
          () => GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              mainAxisExtent: size.maxHeight * 0.32,
              crossAxisSpacing: size.maxWidth * 0.01,
              crossAxisCount: 6, // 2 columns
            ),
            itemBuilder: (context, index) {
              return Padding(
                padding: EdgeInsets.only(right: (index + 1) % 6 != 0 ? size.maxWidth * 0.01 : 0),
                child: PatientShowWidget(controller.searchResultPatients[index]),
              );
            },
            itemCount: controller.searchResultPatients.length, // Number of items
          ),
        );
      }),
    );
  }
}

class PatientShowWidget extends StatelessWidget {
  const PatientShowWidget(this.patient, {super.key});

  final DPatient patient;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
         Get.to(PatientShowView(patient));
      },
      child: SizedBox(
        height: Get.height * 0.1,
        width: Get.width * 0.1,
        child: LayoutBuilder(builder: (context, size) {
          return Padding(
            padding: EdgeInsets.symmetric(
              vertical: size.maxHeight * 0.04,
            ),
            // Vertical and horizontal padding
            child: Material(
              elevation: 5,
              borderRadius: const BorderRadius.all(
                Radius.circular(10),
              ),
              child: Container(
                decoration: BoxDecoration(
                    border: Border.all(color: Colors.black, width: 1.5),
                    borderRadius: const BorderRadius.all(
                      Radius.circular(10),
                    )),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Container(
                      decoration: BoxDecoration(shape: BoxShape.circle, color: DColor.lightBlue),
                      child: const Align(
                        alignment: Alignment(0, -0.3),
                        child: CircleAvatar(
                          backgroundColor: Colors.red,
                        ),
                      ),
                    ).sizedBox(squareSideLength: size.maxWidth * 0.5),
                    DText(
                      patient.name,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    )
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
