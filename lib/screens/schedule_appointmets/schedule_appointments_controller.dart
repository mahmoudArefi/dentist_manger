import 'package:dentist_manager/common/widgets/dialog.dart';
import 'package:dentist_manager/common/widgets/normal_button.dart';
import 'package:dentist_manager/common/widgets/text.dart';
import 'package:dentist_manager/database/classes/classes.dart';
import 'package:dentist_manager/database/mange/database_controller.dart';
import 'package:dentist_manager/screens/patient_show/patient_show_view.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../common/widgets/package/select_date_widget.dart';

class ScheduleAppointmentsController extends GetxController {
  DDatabaseController dbController = Get.find<DDatabaseController>();

  ScheduleAppointmentsController() {
    getAllAppointments();
  }

  List<DAppointment> allAppointments = <DAppointment>[];
  RxList<DAppointment> appointmentsToShow = <DAppointment>[].obs;

  getAllAppointments() async {
    allAppointments = await dbController.conductor.getAllAppointments();
    sortAppointments();
    appointmentsToShow.value = allAppointments;
    applyFilterOnAppointments(0, AppointmentFilterKind.unDone);
    //applyFilter
  }

  sortAppointments() {
    // allAppointments = allAppointments.sort();
  }

  showOptionDialog(int index) async {
    int userId = allAppointments[index].patientId;
    String userName =
        await dbController.conductor.getPatientNameBaseOnId(allAppointments[index].patientId);
    Get.dialog(Dialog(
      child: SizedBox(
        height: Get.height * 0.25,
        width: Get.width * 0.3,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            DText(
              'what_do_you_want_to_do',
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
            DNormalButton('show', () {
              Get.back();

              //return deleteOrUpdateAppointments(index, false);
              return Get.to(PatientShowView(DPatient(id: userId, name: userName)));
            }),
            DNormalButton(
              'delete',
              () {
                Get.back();
                return deleteOrUpdateAppointments(index, true);
              },
              color: Colors.red,
            ),
          ],
        ),
      ),
    ));
  }

  PickAppointmentController newDateAppointmentController = PickAppointmentController();

  deleteOrUpdateAppointments(int index, bool isDelete) async {
    await Get.dialog(
      Center(
        child: SizedBox(
          height: Get.height * (isDelete ? 0.25 : 0.3),
          width: Get.width * (isDelete ? 0.3 : 0.45),
          child: DDialog(
            isDelete ? 'are_you_sure_want_to_delete_this_appointments' : 'update',
            onButtonPress: () async {
              int id = appointmentsToShow[index].id;
              if (isDelete) {
                await dbController.conductor.deleteAppointment(id);
                appointmentsToShow
                    .remove(appointmentsToShow.firstWhere((element) => element.id == id));
              } else {
                //bug await dbController.conductor.(id,newDateAppointmentController.);
                appointmentsToShow[index].date = newDateAppointmentController;
                appointmentsToShow.refresh();
              }
              Get.back();
            },
            onIgnoreButtonClick: () {
              Get.back();
            },
            widgetToShow: isDelete
                ? null
                : Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: Get.width * 0.02,
                    ),
                    child: PickAppointment(
                      controller: newDateAppointmentController,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  editAnAppointments() async {}

  applyFilterOnAppointments(int numOfDays, [AppointmentFilterKind? appointmentFilterKind]) {
    if (appointmentFilterKind != null) {
      if (appointmentFilterKind == AppointmentFilterKind.showAll) {
        appointmentsToShow.value = allAppointments;
      } else if (appointmentFilterKind == AppointmentFilterKind.unDone) {
        appointmentsToShow.value = allAppointments.where((element) {
          return element.getDateAsDateTime().isAfter(DateTime.now());
        }).toList();
      } else if (appointmentFilterKind == AppointmentFilterKind.done) {
        appointmentsToShow.value = allAppointments.where((element) {
          return element.getDateAsDateTime().isBefore(DateTime.now());
        }).toList();
      }
      return;
    }

    appointmentsToShow.value = [];
    appointmentsToShow.value = allAppointments.where((element) {
      bool result = (element.getDateAsDateTime().difference(DateTime.now()).inDays < numOfDays &&
          (element.getDateAsDateTime().isAfter(DateTime(
                DateTime.now().year,
                DateTime.now().month,
                DateTime.now().day - 1,
              ))));
      //   print('(${element.getDateAsDateTime()}) => $result');
      return result;
    }
        //
        ).toList();
  }

  onApplyFilter(DateTime startDate, DateTime endDate) {
    print('the start date is $startDate');
    print('the start date is $endDate');
    List<DAppointment> result = [];
    for (DAppointment day in allAppointments) {
      if (day.getDateAsDateTime().isBefore(endDate) && day.getDateAsDateTime().isAfter(startDate)) {
        result.add(day);
      }
    }
    appointmentsToShow.value = result;
  }

  Future<void> showDatePickerDialog(BuildContext context) async {
    DateTime? startDate;
    DateTime? endDate;

    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Select Dates'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(startDate == null
                    ? 'Select Start Date'
                    : 'Start Date: ${startDate?.toLocal()}'.split(' ')[0]),
                trailing: Icon(Icons.calendar_today),
                onTap: () async {
                  final DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    startDate = picked;
                    (context as Element).markNeedsBuild(); // Refresh the dialog
                  }
                },
              ),
              ListTile(
                title: Text(endDate == null
                    ? 'Select End Date'
                    : 'End Date: ${endDate?.toLocal()}'.split(' ')[0]),
                trailing: Icon(Icons.calendar_today),
                onTap: () async {
                  final DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    endDate = picked;
                    (context as Element).markNeedsBuild(); // Refresh the dialog
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (startDate != null && endDate != null) {
                  onApplyFilter(startDate!, endDate!); // Trigger the callback
                  Navigator.of(context).pop(); // Close the dialog
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Please select both dates')),
                  );
                }
              },
              child: Text('Apply'),
            ),
          ],
        );
      },
    );
  }
}

enum AppointmentFilterKind { showAll, unDone, done }
