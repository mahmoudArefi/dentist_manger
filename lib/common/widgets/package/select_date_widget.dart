import 'dart:math';

import 'package:dentist_manager/common/extension/built_in_extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../trans/trans.dart';
import '../text.dart';

// Controller to manage form values
class PickAppointmentController {
  String year = '';
  String month = '';
  String day = '';
  String hour = '';
  String minute = '';
  String timePeriod = 'AM';

  String getDateInMyForm() {
    //print('$year-$month-$day $hour:$minute $timePeriod');
    if (int.parse(month) < 10 && month.length == 1) {
      month = '0$month';
    }
    if (int.parse(day) < 10 && day.length == 1) {
      day = '0$day';
    }
    if (int.parse(hour) < 10 && hour.length == 1) {
      hour = '0$hour';
    }
    if (int.parse(minute) < 10 && minute.length == 1) {
      minute = '0$minute';
    }

    String data = '$year-$month-$day $hour:$minute $timePeriod';

    return data;
  }

  String getDateWithoutHour() {
    String help = getDateInMyForm();
    return help.substring(0, 10);
  }

  String getJustDate() {
    return '$day - $month - $year';
  }

  String getJustHour() {
    return '$hour : $minute $timePeriod';
  }

  getNextDate(bool getNextDay) {
    DateTime resultDate = DateTime(
      int.parse(year),
      int.parse(month),
      int.parse(day) + (getNextDay ? 1 : -1),
    );
    year = resultDate.year.toString();
    month = resultDate.month.toString();
    day = resultDate.day.toString();
  }

  Messages messages = Messages();

  String getDayName() {
    return DateFormat('EEEE')
        .format(DateTime(int.parse(year), int.parse(month), int.parse(day)))
        .toLowerCase()
        .tr; // This will return the full day name
  }

  PickAppointmentController();

  PickAppointmentController.setValue(String? value) {
    String date = value ?? '';

    year = date.substring(0, 4);
    month = date.substring(5, 7);
    day = date.substring(8, 10);

    try {
      hour = date.substring(11, 13);
      minute = date.substring(14, 16);
      timePeriod = date.substring(17, 19);
    } catch (e) {
      hour = '00';
      minute = '00';
      timePeriod = 'PM';
    }
  }
}

class PickAppointment extends StatefulWidget {
  final PickAppointmentController controller; // Accept the controller

  const PickAppointment({required this.controller, Key? key}) : super(key: key);

  @override
  _PickAppointmentState createState() => _PickAppointmentState();
}

class _PickAppointmentState extends State<PickAppointment> {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double textFieldWidth = constraints.maxWidth * 0.145; // Adjust width based on screen size
        double spaceBetween = constraints.maxWidth * 0.1; // Space between the fields
        BorderSide textFieldBorder = const BorderSide(color: Colors.black, width: 0.7);

        return Row(
          children: [
            _buildTextField('YYYY', textFieldWidth,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(10),
                  bottomLeft: Radius.circular(10),
                ), onChanged: (value) {
              widget.controller.year = value;
            }),
            _buildTextField('MM', textFieldWidth, onChanged: (value) {
              widget.controller.month = value;
            }),
            _buildTextField('DD', textFieldWidth,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(10),
                  bottomRight: Radius.circular(10),
                ), onChanged: (value) {
              widget.controller.day = value;
            }),
            SizedBox(
              width: spaceBetween,
              child: const Center(
                child: DText('at'),
              ),
            ),
            _buildTextField('HH', textFieldWidth,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(10),
                  bottomLeft: Radius.circular(10),
                ), onChanged: (value) {
              widget.controller.hour = value;
            }),
            Expanded(
              child: Container(
                color: Colors.white,
                child: const Center(
                  child: Text(
                    ":",
                    style: TextStyle(fontSize: 22),
                  ),
                ),
              ),
            ),
            _buildTextField('MM', textFieldWidth,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(10),
                  bottomRight: Radius.circular(10),
                ), onChanged: (value) {
              widget.controller.minute = value;
            }),
            SizedBox(width: spaceBetween * 0.2),
            Container(
              width: textFieldWidth,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Colors.white,
              ),
              child: DropdownButton<String>(
                value: widget.controller.timePeriod,
                underline: const SizedBox(), // No border
                items: <String>['AM', 'PM'].map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Center(
                        child: DText(
                      value.toLowerCase(),
                    )),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    widget.controller.timePeriod = newValue!;
                  });
                },
              ),
            ),
          ],
        );
      },
    ).dDirection();
  }

  // Reusable TextField widget with parameters for customization
  Widget _buildTextField(String hint, double width,
      {BorderRadius? borderRadius, required Function(String) onChanged}) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        borderRadius: borderRadius ?? BorderRadius.zero,
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 0.7),
      ),
      child: TextField(
        decoration: InputDecoration(
          hintText: hint,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        ),
        keyboardType: TextInputType.number,
        onChanged: onChanged,
      ),
    );
  }
}
