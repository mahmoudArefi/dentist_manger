import 'package:flutter/material.dart';

class FilterBetweenTwoDays extends StatelessWidget {
  final Function(DateTime, DateTime) onApplyFilter;

  FilterBetweenTwoDays({required this.onApplyFilter});

  Future<void> _showDatePickerDialog(BuildContext context) async {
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

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: ()=>print('') ,
      child: Text('Filter Between Two Days'),
    );
  }
}