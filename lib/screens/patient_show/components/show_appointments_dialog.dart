import 'package:dentist_manager/common/colors/colors.dart';
import 'package:dentist_manager/common/widgets/close_button.dart';
import 'package:dentist_manager/common/widgets/table.dart';
import 'package:dentist_manager/database/classes/classes.dart';
import 'package:dentist_manager/screens/patient_show/patient_show_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/text.dart';

class ShowAppointmentsAndPaymentsDialog extends GetView<PatientShowController> {
  const ShowAppointmentsAndPaymentsDialog({this.isShowAppointmentsDialog = true, super.key});

  final bool isShowAppointmentsDialog;

  @override
  Widget build(BuildContext context) {
    int i = 0;
    Get.put(PatientShowController());
    final List<String> appointmentLabels = ['appo_num', 'appo_date', 'note'];
    final List<String> paymentsLabels = ['appo_num', 'appo_date', 'note'];
    return SizedBox(
        height: Get.height * 0.75,
        width: Get.width * 0.75,
        child: LayoutBuilder(
          builder: (context, size) => Container(
            decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(
                  Radius.circular(10),
                ),
                color: DColor.myWhite),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: size.maxWidth * 0.06),
              child: Row(
                children: [
                  SizedBox(
                    height: size.maxHeight * 0.8,
                    width: size.maxWidth * 0.8,
                    child: SingleChildScrollView(
                      child: (isShowAppointmentsDialog
                              ? (controller.patientAppointment.isEmpty)
                              : (controller.patientPayments.isEmpty))
                          ? Center(
                              child: Column(
                                children: [
                                  Image.asset('assets/image/nothing_to_show.JPG'),
                                  DText(
                                    'no_information_to_show',
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  )
                                ],
                              ),
                            )
                          : Column(
                              children: [
                                DTable(
                                  labels:
                                      isShowAppointmentsDialog ? appointmentLabels : paymentsLabels,
                                  data: isShowAppointmentsDialog
                                      ? controller.patientAppointment.map((DAppointment e) {
                                          return <String>[
                                            '${++i}',
                                            e.date.getDateInMyForm(),
                                            e.note.toString()
                                          ];
                                        }).toList()
                                      : controller.patientPayments.map((DPayment e) {
                                          return <String>['${++i}', e.date, e.amount.toString()];
                                        }).toList(),
                                  indexOfMainColumn: isShowAppointmentsDialog ? 1 : 2,
                                  widthFactorForEachColumn: const [1, 2.5, 6],
                                ),
                              ],
                            ),
                    ),
                  ),
                  SizedBox(
                    width: size.maxWidth * 0.02,
                  ),
                  DCloseButton()
                ],
              ),
            ),
          ),
        ));
  }
}
