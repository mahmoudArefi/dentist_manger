import 'package:dentist_manager/common/extension/built_in_extension.dart';
import 'package:dentist_manager/common/icons/icons.dart';
import 'package:dentist_manager/common/widgets/normal_button.dart';
import 'package:dentist_manager/screens/add_new_patient/add_new_patient_view.dart';
import 'package:dentist_manager/screens/settings/setting_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../common/widgets/text.dart';
import '../medical_conditions/medical_conditions_view.dart';
import '../schedule_appointmets/schedule_appointmets_view.dart';
import '../search_patient/search_patient_view.dart';

class HomeScreenView extends StatelessWidget {
  const HomeScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              height: Get.height * 0.02,
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: Get.width * 0.02),
                child: SizedBox(
                  width: double.infinity,
                  child: SizedBox(
                    height: Get.height * 0.1,
                    child: SingleChildScrollView(
                      child: Row(
                        children: [
                          const Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              DText(
                                'our_categories',
                                fontWeight: FontWeight.bold,
                                fontSize: 22,
                              ),
                              DText(
                                'home_screen_label',
                                fontSize: 22,
                              ),
                            ],
                          ),
                          const Spacer(),
                          DNormalButton(
                            'settings',
                            () {
                              Get.to(const SettingsView());
                            },
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: Get.height * 0.1,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                HomeScreenCategoryShow(
                  "schedule_appointments",
                  DIcon.schedule,
                  page: const ScheduleAppointmentsView(),
                ),
                HomeScreenCategoryShow(
                  "search_patient",
                  DIcon.patient,
                  page: const SearchPatientView(),
                ),
                HomeScreenCategoryShow(
                  "add_patient",
                  DIcon.addPatient,
                  page: const AddNewPatientView(),
                ),
              ]
                  .map((e) => Padding(
                        padding: EdgeInsets.symmetric(horizontal: Get.width * 0.01),
                        child: e,
                      ))
                  .toList(),
            ),
            SizedBox(
              height: Get.height * 0.1,
            ),
            HomeScreenCategoryShow(
              "medical_conditions",
              DIcon.medicalCondition,
              page: const MedicalConditionsView(),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeScreenCategoryShow extends StatelessWidget {
  const HomeScreenCategoryShow(this.label, this.icon, {required this.page, super.key});

  final String label;

  final String icon;

  final dynamic page;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Get.to(page),
      child: SizedBox(
        height: Get.height * 0.25,
        width: Get.width * 0.18,
        child: LayoutBuilder(
          builder: (context, size) => Stack(
            children: [
              Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  height: size.maxHeight * 0.8,
                  width: size.maxWidth * 0.65,
                  child: LayoutBuilder(
                    builder: (context, iconsSize) => Stack(
                      children: [
                        Align(
                          alignment: Alignment.center,
                          child: SvgPicture.string(icon).sizedBox(
                            h: iconsSize.maxHeight * 0.9,
                            w: iconsSize.maxWidth * 0.9,
                          ),
                        ),
                        Align(
                                alignment: const Alignment(1, -1),
                                child: SvgPicture.string(DIcon.blueStar))
                            .sizedBox(h: iconsSize.maxHeight * 0.3),
                      ],
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: DText(
                  label,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ).sizedBox(
                  h: size.maxHeight * 0.15,
                  w: size.maxWidth,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
