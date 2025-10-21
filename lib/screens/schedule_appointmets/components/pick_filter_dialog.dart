import 'package:dentist_manager/common/widgets/dialog.dart';
import 'package:dentist_manager/common/widgets/text.dart';
import 'package:dentist_manager/screens/schedule_appointmets/schedule_appointments_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PickAppointmentsFilterDialog extends GetView<ScheduleAppointmentsController> {
  const PickAppointmentsFilterDialog({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(ScheduleAppointmentsController());
    return Dialog(
        child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: Get.width * 0.25, // Set desired width
        maxHeight: Get.height * 0.45,
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            DText(
              'show_appointments_in',
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
            RadioButtonList(
              items: [
                Item(num: 1, label: 'today'),
                Item(num: 7, label: 'this_weak'),
                Item(num: 30, label: 'this_month'),
                Item(
                    num: -1,
                    label: 'all_un_done',
                    appointmentFilterKind: AppointmentFilterKind.unDone),
                Item(num: 0, label: 'all_done', appointmentFilterKind: AppointmentFilterKind.done),
                Item(num: -2, label: 'all', appointmentFilterKind: AppointmentFilterKind.showAll),
              ],
              onItemSelected: (number, [AppointmentFilterKind? a]) {
                controller.applyFilterOnAppointments(number, a);
                Get.back();
              },
            ),
          ],
        ),
      ),
    ));
  }
}

class Item {
  final int num;
  final String label;
  final AppointmentFilterKind? appointmentFilterKind;

  Item({required this.num, required this.label, this.appointmentFilterKind});
}

class RadioButtonList extends StatefulWidget {
  final List<Item> items;
  final Function(int, [AppointmentFilterKind? appointmentFilterKind]) onItemSelected;

  RadioButtonList({required this.items, required this.onItemSelected});

  @override
  _RadioButtonListState createState() => _RadioButtonListState();
}

class _RadioButtonListState extends State<RadioButtonList> {
  int? _selectedNum;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: widget.items.map((item) {
        return RadioListTile<int>(
          value: item.num,
          groupValue: _selectedNum,
          title: Text(item.label),
          onChanged: (value) {
            setState(() {
              _selectedNum = value;
            });
            widget.onItemSelected(item.num, item.appointmentFilterKind);
          },
        );
      }).toList(),
    );
  }
}
