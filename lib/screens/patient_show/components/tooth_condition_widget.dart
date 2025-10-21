import 'package:dentist_manager/common/extension/built_in_extension.dart';
import 'package:dentist_manager/common/widgets/normal_button.dart';
import 'package:dentist_manager/common/widgets/text.dart';
import 'package:dentist_manager/common/widgets/text_field.dart';
import 'package:dentist_manager/database/classes/classes.dart';
import 'package:dentist_manager/screens/patient_show/components/teeth_condition_dialog.dart';
import 'package:dentist_manager/screens/patient_show/patient_show_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../common/colors/colors.dart';

class ToothConditionWidget extends StatelessWidget {
  const ToothConditionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const DText(
          'tooth_condition',
          fontWeight: FontWeight.bold,
          fontSize: 25,
        ),
        SizedBox(
          height: Get.height * 0.01,
        ),
        Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            height: Get.height * 0.15,
            width: Get.width * 0.8,
            child: LayoutBuilder(
              builder: (context, size) => Container(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(Radius.circular(8)),
                  color: DColor.lightBlue,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: size.maxWidth * 0.08),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: List.generate(
                        2,
                        (columnChildIndex) => Row(
                              children: List.generate(
                                  16,
                                  (index) => Padding(
                                        padding: EdgeInsets.all(size.maxHeight * 0.01),
                                        child: SizedBox(
                                            height: size.maxHeight * 0.44,
                                            width: (size.maxWidth / 16) * 0.8,
                                            child:
                                                ToothWidget((index + 1) + (columnChildIndex * 16))),
                                      )),
                            )),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ToothWidget extends GetView<PatientShowController> {
  const ToothWidget(this.rank, {super.key});

  final int rank;

  void showInsertNewColorDialog(context) {
    RxString selectedColorCode = ''.obs;
    TextEditingController colorDescriptionController = TextEditingController();
    Widget colorPattern = Wrap(
        alignment: WrapAlignment.center,
        runAlignment: WrapAlignment.center,
        children: (['123456', 'ff0000', '00ff00', '0000ff', 'ff016b', 'BD4BFF'].map((e) {
          return (controller.availableColor.map((e) => e.colorCode).contains(e))
              ? Container()
              : InkWell(
                  onTap: () => selectedColorCode.value = e,
                  child: Obx(
                    () => Stack(
                      alignment: Alignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: Container(
                            height: 40,
                            width: 40,
                            decoration: BoxDecoration(
                                color: Color(
                                  int.parse(
                                    '0xFF${e}',
                                  ),
                                ),
                                borderRadius: BorderRadius.all(Radius.circular(10))),
                          ),
                        ),
                        if (e == selectedColorCode.value)
                          const Icon(
                            Icons.done,
                            size: 20,
                          )
                      ],
                    ),
                  ),
                );
        }).toList()));
    Get.back();
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          child: SizedBox(
            width: Get.width * 0.24,
            height: Get.height * 0.43,
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Stack(
                children: [
                  SingleChildScrollView(
                    child: Column(
                      children: [
                        DText(
                          'اختر اللون المُراد',
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                        colorPattern,
                        DText(
                          'أدخل وصف لمعنى اللون المختار ( اختياري ) ',
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                        DTextField(colorDescriptionController),
                        DNormalButton('إضافة', () async {
                          if (selectedColorCode.value == '') {
                            return null;
                          }

                          await controller.dbController.conductor
                              .addColor(selectedColorCode.value, colorDescriptionController.text);
                          await controller.initAvailableColor();
                          Get.back();
                        })
                      ]
                          .map((e) => Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: e,
                              ))
                          .toList(),
                    ),
                  ),
                  Align(
                    alignment: Alignment(-0.88, -0.9),
                    child: InkWell(
                      onTap: () => showEditColorMeaningType(context),
                      child: Icon(
                        Icons.edit,
                        color: DColor.lightBlue,
                        size: 30,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  showEditColorMeaningType(context) {
    Get.back();
    List<String> descriptionBackUp = controller.availableColor.map((e) => e.description).toList();
    List<TextEditingController> myTextFields =
        List.generate(controller.availableColor.length, (index) => TextEditingController());
    for (int i = 0; i < myTextFields.length; i++) {
      if (controller.availableColor[i].description.isNotEmpty) {
        myTextFields[i].text = controller.availableColor[i].description;
      }
    }
    int i = -1;
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          child: SizedBox(
            height: Get.height * (controller.availableColor.length) / 10,
            width: Get.width * 0.25,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  DText(
                    'تعديل الألوان و معانيها',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  ...controller.availableColor.map((e) {
                    i++;
                    return Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Container(
                            height: 40,
                            width: 40,
                            decoration: BoxDecoration(
                                borderRadius: const BorderRadius.all(Radius.circular(10)),
                                color: Color(
                                  int.parse('0xff${e.colorCode}'),
                                )),
                          ),
                          SizedBox(
                              height: 40,
                              width: Get.width * 0.18,
                              child: DTextField(myTextFields[i])),
                          InkWell(
                            onTap: () async {
                              await controller.dbController.conductor.deleteColor(e.id);
                              await controller.initAvailableColor();
                              await controller.initPatientSpecialToothColor(controller.id);
                              Get.back();
                            },
                            child: Icon(
                              Icons.delete,
                              size: 30,
                              color: DColor.lightBlue,
                            ),
                          )
                        ],
                      ),
                    );
                  }),
                  DNormalButton('تعديل', () async {
                    bool isThereNeedToRefresh = false;
                    for (int i = 0; i < descriptionBackUp.length; i++) {
                      if (descriptionBackUp[i] != myTextFields[i].text) {
                        isThereNeedToRefresh = true;
                        await controller.dbController.conductor.updateColor(
                            controller.availableColor[i].id,
                            controller.availableColor[i].colorCode,
                            myTextFields[i].text);
                      }
                    }
                    if (isThereNeedToRefresh) {
                      await controller.initAvailableColor();
                      await controller.initPatientSpecialToothColor(controller.id);
                      Get.back();
                    }
                  })
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    Get.put(PatientShowController());
    List helpList = List.generate(8, (index) => index + 1);
    List toothNumberInMedical = helpList.reversed.toList() + helpList;
    toothNumberInMedical = toothNumberInMedical + toothNumberInMedical;

    List<DMedicalCondition> thisToothMedicalCondition =
        controller.patientMedicalConditions.where((e) => e.toothRank == rank).toList();

    return Listener(
      onPointerDown: (PointerDownEvent event) {
        if (event.buttons == kPrimaryMouseButton) {
          // Handle left mouse button click
          showDialog(
              context: context, builder: (context) => Dialog(child: TeethConditionDialog(rank)));
        } else if (event.buttons == kSecondaryMouseButton) {
          return ;
          showDialog(
            context: context,
            builder: (context) {
              return Dialog(
                child: SizedBox(
                  width: Get.width * 0.2,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: controller.availableColor.isNotEmpty
                        ? [
                            const SizedBox(
                              height: 10,
                            ),
                            InkWell(
                              onTap: () => showInsertNewColorDialog(context),
                              child: Align(
                                alignment: const Alignment(-0.87, 0),
                                child: Icon(
                                  Icons.settings,
                                  color: DColor.lightBlue,
                                  size: 30,
                                ),
                              ),
                            ),
                            for (var color in controller.availableColor)
                              if ((!(controller.toothSpecialColor
                                      .map((e) => e.toothRank)
                                      .contains(rank))) ||
                                  (controller.toothSpecialColor
                                          .map((e) => e.toothRank)
                                          .contains(rank) &&
                                      !(controller.availableColor
                                              .firstWhere((element) =>
                                                  element.id ==
                                                  (controller.toothSpecialColor
                                                      .firstWhere(
                                                          (element) => element.toothRank == rank)
                                                      .idOfColor))
                                              .colorCode ==
                                          color.colorCode)))
                                GestureDetector(
                                  onTap: () async {
                                    print('$color selected!');
                                    await controller.dbController.conductor
                                        .addToothColor(color.id, controller.id, rank);
                                    await controller.initPatientSpecialToothColor(controller.id);

                                    Navigator.pop(context); // Close dialog on color selection
                                  },
                                  child: SingleChildScrollView(
                                    child: Row(
                                      children: [
                                        Container(
                                          margin: const EdgeInsets.all(8.0),
                                          height: 50,
                                          width: 50,
                                          decoration: BoxDecoration(
                                            color: Color(int.parse('0xFF${color.colorCode}')),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                        ),
                                        DText(
                                          color.description,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 20,
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                            if ((controller.toothSpecialColor
                                .map((element) => element.toothRank)
                                .contains(rank)))
                              GestureDetector(
                                onTap: () async {
                                  await controller.dbController.conductor.deleteToothColor(
                                      controller.toothSpecialColor
                                          .firstWhere((element) => element.toothRank == rank)
                                          .id);
                                  await controller.initPatientSpecialToothColor(controller.id);
                                  Navigator.pop(context); // Close dialog on color selection
                                },
                                child: SingleChildScrollView(
                                  child: Row(
                                    children: [
                                      Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Container(
                                            margin: const EdgeInsets.all(8.0),
                                            height: 50,
                                            width: 50,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                          ),
                                          const Icon(
                                            Icons.cancel_outlined,
                                            size: 32,
                                          )
                                        ],
                                      ),
                                      const DText(
                                        "إزالة العلامة",
                                        fontWeight: FontWeight.bold,
                                        fontSize: 20,
                                      )
                                    ],
                                  ),
                                ),
                              )
                          ]
                        : [
                            SizedBox(
                              height: Get.height * 0.18,
                              child: Align(
                                alignment: Alignment.center,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const DText(
                                      'لا يوجد حاليا أي ألوان متاحة',
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: SizedBox(
                                        height: Get.height * 0.06,
                                        width: Get.width * 0.1,
                                        child: DNormalButton(
                                          'إضافة المزيد',
                                          () => showInsertNewColorDialog(context),
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            )
                          ],
                  ),
                ),
              );
            },
          );
        }
      },
      child: Obx(
        () => !controller.varToUpdateTheScreen.value
            ? Container()
            : Stack(
                children: [
                  Container(
                      color:
                          // controller.toothSpecialColor.map((e) => e.toothRank).contains(rank)
                          //     ? Color(int.parse(
                          //     '0xff${controller.availableColor
                          //         .firstWhere((element) =>
                          //     element.id == (controller.toothSpecialColor
                          //         .firstWhere((e1) => e1.toothRank == rank)
                          //         .idOfColor))
                          //         .colorCode}'))
                          //     : (controller.fixedToothRanks.contains(rank)
                          //     ? DColor.strongBlue
                          //     :
                          DColor.myWhite
                      //),
                      ),
                  Row(
                    children: thisToothMedicalCondition.map((e) {
                      String rightColor = 'ffffff';
                      try {
                        rightColor = controller.staticStates
                            .firstWhere((element) => element.name == e.stateName)
                            .colorCode;
                      } catch (e) {}
                      return Expanded(
                        child: Container(
                          color: Color(int.parse('0xff$rightColor')),
                        ),
                      );
                    }).toList(),
                  ),
                  Container(
                    decoration: BoxDecoration(
                        color: null,
                        borderRadius: BorderRadius.horizontal(
                          left: (rank == 1 || rank == 17)
                              ? const Radius.circular(10)
                              : const Radius.circular(0),
                          right: (rank == 16 || rank == 32)
                              ? const Radius.circular(10)
                              : const Radius.circular(0),
                        )),
                    child: Center(
                      child: Text(toothNumberInMedical[rank - 1].toString()),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
