
import 'package:dentist_manager/common/extension/built_in_extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../colors/colors.dart';

class DHorizentalTable extends StatefulWidget {
  final List<String> labels;
  final List<String> descriptions;
  final Function(int)? onPress;
  final double fontSize;
  final TextStyle cellTextStyle =
      const TextStyle(fontWeight: FontWeight.bold, fontSize: 20); // Added text style for cells

  bool firstTextFieldReadOnly = true;

  bool secondTextFieldReadOnly = true;
  List<TextEditingController>? labelControllers;
  List<TextEditingController>? descriptionControllers;
  final bool withCheckBox;
  Function? onCheckBoxClick;
    List <bool > ? checkBoxValueList = [ ];

  DHorizentalTable({
    Key? key,
    required this.labels,
    required this.descriptions,
    this.onPress,
    this.fontSize = 22,
    this.firstTextFieldReadOnly = true,
    this.secondTextFieldReadOnly = true,
    this.labelControllers,
    this.descriptionControllers,
    this.withCheckBox = false,
    this.onCheckBoxClick,
    this.checkBoxValueList  ,
    // Added required text style parameter
  }) : super(key: key);

  @override
  _DHorizentalTableState createState() => _DHorizentalTableState();
}

class _DHorizentalTableState extends State<DHorizentalTable> {
  @override
  void initState() {
    super.initState();
    // Initialize controllers with the labels and descriptions
    if (widget.labelControllers.isNull) {
      widget.labelControllers =
          widget.labels.map((label) => TextEditingController(text: label)).toList();
    }
    if (widget.descriptionControllers.isNull) {
      widget.descriptionControllers = widget.descriptions
          .map((description) => TextEditingController(text: description))
          .toList();
    }
  }

  @override
  void dispose() {
    // Dispose of controllers when the widget is removed
    if (!widget.labelControllers.isNull) {
      for (var controller in widget.labelControllers!) {
        controller.dispose();
      }
    }

    if (!widget.descriptionControllers.isNull) {
      for (var controller in widget.descriptionControllers!) {
        controller.dispose();
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Check if the number of labels matches the number of descriptions
    if (widget.labels.length != widget.descriptions.length) {
      throw Exception("The length of labels and descriptions must be the same.");
    }

    return LayoutBuilder(
      builder: (context, size) => Column(
        children: widget.labels.asMap().entries.map((entry) {
          int index = entry.key;
          RxBool isCheck =
            ( widget.checkBoxValueList.isNull ? false.obs : (widget.checkBoxValueList![index]).obs);
          return SizedBox(
            child: Stack(
              children: [
                Row(
                  children: [
                    // First column (TextField for editing labels)
                    SizedBox(
                      height: Get.height * 0.1,
                      width: size.maxWidth * 0.25,
                      child: Container(
                        height: Get.height * 0.09,
                        width: MediaQuery.of(context).size.width * 0.25,
                        // 25% of the table width
                        padding: const EdgeInsets.all(8.0),
                        decoration: BoxDecoration(
                          color: DColor.lightBlue,
                          border: Border.all(color: DColor.black, width: 0.7),
                          borderRadius: const BorderRadius.only(
                            topRight: Radius.circular(10), // Left border radius
                            bottomRight: Radius.circular(10),
                          ),
                        ),
                        child: TextField(
                          textAlign: TextAlign.center,
                          readOnly: widget.firstTextFieldReadOnly,
                          controller: widget.labelControllers != null
                              ? widget.labelControllers![index]
                              : null,
                          style: widget.cellTextStyle.copyWith(
                            fontSize: widget.fontSize,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true, // To reduce the padding inside TextField
                          ),
                        ),
                      ),
                    ),
                    // Second column (TextField for editing descriptions)
                    SizedBox(
                      height: Get.height * 0.1,
                      width: size.maxWidth * 0.75,
                      child: Container(
                        //height: Get.height * 0.14,
                        padding: const EdgeInsets.all(8.0),
                        decoration: BoxDecoration(
                          color: DColor.myWhite,
                          border: Border.all(color: Colors.black, width: 0.7),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(10), // Right border radius
                            bottomLeft: Radius.circular(10),
                          ),
                        ),
                        child: TextField(
                          minLines: 2,
                          maxLines: 2,
                          readOnly: widget.secondTextFieldReadOnly,
                          controller: widget.descriptionControllers != null
                              ? widget.descriptionControllers![index]
                              : null,
                          textAlign: TextAlign.end,
                          style: widget.cellTextStyle.copyWith(
                            fontSize: 18,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true, // To reduce the padding inside TextField
                          ),
                          onChanged: (value) {
                            // Handle description text changes if needed
                          },
                        ),
                      ),
                    ),
                  ].reversed.toList(),
                ),
                if (widget.withCheckBox)
                  Obx(
                    () => Checkbox(
                        value: isCheck.value,
                        onChanged: (newValue) {
                          isCheck.value = newValue!;
                          widget.onCheckBoxClick!(index, newValue ?? false);
                        }),
                  )
              ],
            ),
          );
        }).toList(),
      ),
    ).dDirection();
  }
}
