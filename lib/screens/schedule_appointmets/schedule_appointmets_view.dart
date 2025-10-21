import 'package:dentist_manager/common/widgets/close_button.dart';
import 'package:dentist_manager/common/widgets/floating_action_button.dart';
import 'package:dentist_manager/common/widgets/text.dart';
import 'package:dentist_manager/screens/schedule_appointmets/components/add_new_appointment_dialog.dart';
import 'package:dentist_manager/screens/schedule_appointmets/components/pick_filter_dialog.dart';
import 'package:dentist_manager/screens/schedule_appointmets/schedule_appointments_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../common/colors/colors.dart';
import '../../common/widgets/art_touch.dart';

import '../../common/widgets/table.dart';
import '../patient_show/components/insert_new_session_dialog.dart';
import 'components/dialog_to_filter_between_two_days.dart';

class ScheduleAppointmentsView extends GetView<ScheduleAppointmentsController> {
  const ScheduleAppointmentsView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(ScheduleAppointmentsController());
    return Scaffold(
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          DFloatingActionButton(
            () {
              controller.showDatePickerDialog(context);
            },
            icon: Icons.filter_1_outlined,
          ),
          SizedBox(height: Get.height * 0.02),
          DFloatingActionButton(
            () {
              Get.dialog(const PickAppointmentsFilterDialog());
            },
            icon: Icons.youtube_searched_for,
          ),
          SizedBox(height: Get.height * 0.02),
          // DFloatingActionButton(() {
          //   Get.dialog(AddNewAppointmentDialog());
          // }),
        ],
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ArtTouch(false),
          SizedBox(
            width: Get.width * 0.08,
          ),
          SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: Get.height * 0.1,
                  width: Get.width * 0.76,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      DText(
                        "schedule_appointments",
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                      DCloseButton(
                        color: DColor.strongBlue,
                      )
                    ],
                  ),
                ),
                SizedBox(
                  //height: Get.height * 0.8,
                  width: Get.width * 0.7,
                  child: Obx(
                    () {
                      if (controller.appointmentsToShow.isEmpty) {
                        return Padding(
                          padding: EdgeInsets.only(top: Get.height * 0.35),
                          child: Center(child: DText('no_appointmets')),
                        );
                      }
                      return DTable(
                          labels: const ['day', 'date', 'hour', 'patient_name'],
                          data: controller.appointmentsToShow
                              .map((e) => [
                                    e.date.getDayName(),
                                    e.date.getJustDate(),
                                    e.date.getJustHour(),
                                    e.patientName,
                                  ])
                              .toList(),
                          indexOfMainColumn: 3,
                          logicOnPress: controller.showOptionDialog);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
