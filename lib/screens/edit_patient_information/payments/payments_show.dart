import 'package:dentist_manager/common/colors/colors.dart';
import 'package:dentist_manager/common/widgets/close_button.dart';
import 'package:dentist_manager/common/widgets/text.dart';
import 'package:dentist_manager/common/widgets/text_field.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../patient_show/patient_show_controller.dart';

class PatientPayment extends GetView<PatientShowController> {
  PatientPayment({super.key});

  int payment = 0, appointment = 0, medicalCondition = 0;

  @override
  Widget build(BuildContext context) {
    List<Widget> getPaymentsItem() {
      int counter = 0;
      List<Widget> resultWidget = controller.patientPayments.map((e) {
        counter++;
        return PaymentsWidget(
            counter,
            e.id,
            "تم دفع المبلغ( ${e.amount.toString()}) بتاريخ ${e.date}",
            controller.deletePaymentFromRecord);
      }).toList();
      print('hiiiiiiiiiiiiii $counter');
      payment = counter;
      return resultWidget;
    }

    List<Widget> getAppointments() {
      int counter = 0;
      List<Widget> resultWidget = controller.patientAppointment.map((e) {
        counter++;
        return PaymentsWidget(
            counter,
            e.id,
            "تمت المراجعة بتاريخ ${e.date.getDateInMyForm()}  و تم ${e.note}",
            controller.deleteAppointmentFromRecord);
      }).toList();
      appointment = counter;
      print('hiiiiiiiiiiiiiiappointment $counter');
      return resultWidget;
    }

    final List<int> toothMark = [
      ...List.generate(8, (index) => 18 - index),
      ...List.generate(8, (index) => 21 + index),
      ...List.generate(8, (index) => 48 - index),
      ...List.generate(8, (index) => 31 + index),
    ];

    List<Widget> getMedicalsStateOfPatient() {
      print(toothMark);
      int counter = 0;
      List<Widget> resultWidget = controller.patientMedicalConditions.map((e) {
        counter++;
        return PaymentsWidget(counter, e.id, "", controller.deleteConditionalState , medicalConditionName: e.stateName ,medicalConditionDescription: e.description,);
      }).toList();
      medicalCondition = counter;
      // controller.varToUpdateTheScreen.value = false ;
      // controller.varToUpdateTheScreen.value = true ;

      return resultWidget;
    }

    print(appointment + medicalCondition + payment);

    List paymentList = getPaymentsItem();
    List appointmentList = getAppointments();
    List medicalConditionList = getMedicalsStateOfPatient();

    return Column(
      children: [
        if (payment != 0)
          const DText(
            'payments',
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ...paymentList,
        SizedBox(
          height: Get.height * 0.04,
        ),
        if (appointment != 0)
          const DText(
            'appointments',
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ...appointmentList,
        SizedBox(
          height: Get.height * 0.04,
        ),
        if (medicalCondition != 0)
          const DText(
            'المعالجات',
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ...medicalConditionList
      ],
    );
  }
}

class PaymentsWidget extends StatelessWidget {
  const PaymentsWidget(this.rank, this.id, this.text, this.onPress,
      {this.medicalConditionDescription, this.medicalConditionName, super.key});

  final int rank;
  final int id;

  final String text;

  final String? medicalConditionName;
  final String? medicalConditionDescription;

  final Function onPress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Get.height * 0.05,
      width: Get.width * 0.75,
      child: Container(
        color: rank % 2 == 0 ? DColor.lightBlue : DColor.strongBlue.withOpacity(0.67),
        child: Stack(
          children: [
            Align(
                alignment: Alignment.centerRight,
                child: Row(
                  children: [
                    DText(
                      medicalConditionName != null ? "$medicalConditionName : " : text,
                      fontSize: medicalConditionName != null ? 22 : 18,
                      fontWeight: FontWeight.bold,
                    ),
                    DText(
                      medicalConditionDescription ?? '',
                      fontSize: 18,
                      fontWeight: FontWeight.normal,
                    ),
                  ],
                )).paddingSymmetric(horizontal: Get.width * 0.015),
            Align(
              alignment: Alignment.centerLeft,
              child: DCloseButton(
                onPress: () => onPress(id),
                color: DColor.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
