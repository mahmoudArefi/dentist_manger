import 'package:dentist_manager/common/extension/built_in_extension.dart';
import 'package:dentist_manager/common/widgets/text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../colors/colors.dart';

class DTable extends StatelessWidget {
  final List<String> labels;
  final List<List<String>> data;
  final int? indexOfMainColumn;
  final Function? logicOnPress;
  final List<double>? widthFactorForEachColumn;

  const DTable(
      {Key? key,
      required this.labels,
      required this.data,
      this.indexOfMainColumn,
      this.logicOnPress,
      this.widthFactorForEachColumn})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    int columnIndex = 0;
    getColumnIndex() {
      int returnedDate = columnIndex;
      if (columnIndex + 1 == labels.length) {
        columnIndex = 0;
      } else {
        columnIndex++;
      }
      return returnedDate;
    }

    // Check if all data rows have the same length as the labels
    for (var row in data) {
      if (row.length != labels.length) {
        throw Exception("All rows must have the same number of columns as the labels.");
      }
    }

    return LayoutBuilder(
      builder: (context, size) {
        int i = 0;
        getRightWidth() {
          if (widthFactorForEachColumn != null) {
            double sumOfWidthFactor = 0;
            for (var item in widthFactorForEachColumn!) {
              sumOfWidthFactor += item;
            }
            return (size.maxWidth / sumOfWidthFactor) * widthFactorForEachColumn![getColumnIndex()];
          }
          return indexOfMainColumn.isNull
              ? size.maxWidth / labels.length
              : (getColumnIndex() == indexOfMainColumn)
                  ? size.maxWidth * 0.4
                  : (size.maxWidth * 0.6) / (labels.length - 1);
        }

        return Column(
          children: [
            // First row (header) with red background
            Row(
              children: labels.asMap().entries.map((entry) {
                int index = entry.key;
                String label = entry.value;
                return SizedBox(
                  width: getRightWidth(),
                  child: Container(
                    decoration: _buildCellDecoration(index, isHeader: true),
                    padding: const EdgeInsets.all(8.0),
                    child: DText(
                      label,
                      textAlign: TextAlign.center,
                      fontWeight: FontWeight.bold,
                      color: DColor.black, // White text for labels
                    ),
                  ),
                );
              }).toList(),
            ),
            // Create the rows for the data
            Column(
              children: data.map((row) {
                i++;
                return InkWell(
                  onTap: () {
                    if (logicOnPress != null) {
                      logicOnPress!(i - 1);
                    }
                  },
                  child: Row(
                    children: row.asMap().entries.map((entry) {
                      int index = entry.key;
                      String cellData = entry.value;
                      return SizedBox(
                        width: getRightWidth(),
                        child: Container(
                          decoration: _buildCellDecoration(index, isHeader: false),
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            cellData,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: DColor.black, // White text for labels
                                fontSize: 20
                                // Blue text color for data cells
                                ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                );
              }).toList(),
            ),
          ],
        ).dDirection();
      },
    );
  }

  // Method to build decoration for the cells with radius on first and last columns
  BoxDecoration _buildCellDecoration(int index, {required bool isHeader}) {
    BorderRadius borderRadius = BorderRadius.zero;
    if (index == 0) {
      // Apply radius to the first column cells
      borderRadius = const BorderRadius.horizontal(left: Radius.circular(10));
    } else if (index == labels.length - 1) {
      // Apply radius to the last column cells
      borderRadius = const BorderRadius.horizontal(right: Radius.circular(10));
    }

    return BoxDecoration(
      color: isHeader ? DColor.lightBlue : DColor.myWhite,
      // Red for header cells, white for data cells
      border: Border.all(color: DColor.black, width: 0.5),
      borderRadius: borderRadius,
    );
  }
}
