import 'package:dentist_manager/common/widgets/normal_button.dart';
import 'package:dentist_manager/common/widgets/text.dart';
import 'package:dentist_manager/common/widgets/text_field.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../common/colors/colors.dart';
import '../../../common/widgets/dialog.dart';
import '../../../common/widgets/package/select_date_widget.dart';
import '../patient_show_controller.dart';

class InsertNewSessionWidget extends GetView<PatientShowController> {
  InsertNewSessionWidget({super.key});

  bool canUserClick = true;

  @override
  Widget build(BuildContext context) {
    final daysOfWeek = ['saturday', 'sunday', 'monday', 'tuesday', 'wednesday', 'thursday'];
    Get.put(PatientShowController());
    return Padding(
      padding: EdgeInsets.all(Get.height * 0.05),
      child: SizedBox(
        height: Get.height * 0.6,
        width: Get.width * 0.4,
        child: Container(
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DText(
                'new_payment',
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
              DTextField(
                controller.paymentAmount,
              ),
              const DText(
                'current_appointment_note',
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
              DTextField(
                controller.currentAppointmentNote,
                linesNum: 4,
              ),
              const DText(
                'next_appointment_date',
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
              SizedBox(
                  width: Get.width * 0.4,
                  child: PickAppointment(
                    controller: controller.nextAppointmentController,
                  )),
              SizedBox(
                height: Get.height * 0.015,
              ),
              SizedBox(
                height: Get.height * 0.032,
                width: Get.width * 0.4,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: daysOfWeek.map((day) {
                    //return DText('hiu   ');
                    return PickDayAppointmentButton(
                      label: day,
                      onTap: () {
                        // Function to be executed when the button is tapped
                        print('$day button tapped');
                      },
                    );
                  }).toList(),
                ),
              ),
              SizedBox(
                height: Get.height * 0.015,
              ),
              Align(
                  alignment: Alignment.centerLeft,
                  child: DNormalButton('save', () async {
                    print('the value of the variable canUserClick is $canUserClick');
                    if (!canUserClick) {
                      return;
                    }
                    canUserClick = false;
                    if (controller.currentAppointmentNote.text.isNotEmpty ||
                        controller.paymentAmount.text.toString().isNotEmpty) {
                      await controller.insertNewSession();
                    }
                    print('---------------');
                    if (controller.nextAppointmentController.year.isNotEmpty) {
                      await controller.insertNextAppointment();
                    }

                    Get.dialog(DDialog('done_successfully', onButtonPress: () {
                      Get.back();
                      Get.back();
                    }));
                    await Future.delayed(const Duration(seconds: 2));
                    canUserClick = true;
                  }))
            ],
          ),
        ),
      ),
    );
  }
}

class PickDayAppointmentButton extends GetView<PatientShowController> {
  final String label;
  final VoidCallback onTap;

  PickDayAppointmentButton({required this.label, required this.onTap});

  String getDayDate(String day) {
    // Map for week days
    Map<String, int> daysMap = {
      'sunday': DateTime.sunday,
      'monday': DateTime.monday,
      'tuesday': DateTime.tuesday,
      'wednesday': DateTime.wednesday,
      'thursday': DateTime.thursday,
      'friday': DateTime.friday,
      'saturday': DateTime.saturday,
    };

    // Normalize input to lowercase
    day = day.toLowerCase();

    // Get today's date
    DateTime today = DateTime.now();

    // Check if the input day is valid
    if (!daysMap.containsKey(day)) {
      throw ArgumentError('Invalid day: $day');
    }

    // Target weekday index
    int targetWeekday = daysMap[day]!;

    // Calculate the next target date
    int daysToAdd = (targetWeekday - today.weekday + 7) % 7;
    daysToAdd = daysToAdd == 0 ? 7 : daysToAdd; // Ensure it's not "today" if same day

    DateTime targetDate = today.add(Duration(days: daysToAdd));

    // Format the date
    String formattedDate = DateFormat('dd/MM/yyyy').format(targetDate);

    controller.updateNextAppointmentDate(
        targetDate.year.toString(), targetDate.month.toString(), targetDate.day.toString(), label);
    return formattedDate;
  }

  @override
  Widget build(BuildContext context) {
    Get.put(PatientShowController());
    return InkWell(
      onTap: () => print(getDayDate(label)),
      child: SizedBox(
        width: Get.width * 0.055,
        child: Obx(
          () => Container(
            //padding: const EdgeInsets.al  l(8.0),
            decoration: BoxDecoration(
              color:
                  controller.nextAppointmentDate.value == label ? DColor.lightBlue : Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.blue),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: DText(
                label,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
