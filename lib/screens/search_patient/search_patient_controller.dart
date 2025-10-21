import 'package:dentist_manager/database/mange/database_controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

import '../../database/classes/classes.dart';

class SearchPatientController extends GetxController {
  final TextEditingController searchWord = TextEditingController();
  RxBool isSearchMode = false.obs;
  List<DPatient> allPatient = [];
  RxList<DPatient> searchResultPatients = <DPatient>[].obs;

  @override
  onInit() async {
    super.onInit();
    searchWord.addListener(onChangeSearchWord);
    DDatabaseController dbController = Get.find<DDatabaseController>();
    allPatient = await dbController.conductor.getAllPatients();
    searchResultPatients.value = allPatient;
  }

  onChangeSearchWord() {
    searchResultPatients.value =
        allPatient.where((element) => element.name.contains(searchWord.text)).toList();
    isSearchMode.value = searchWord.text.isEmpty ? false : true;
  }
}
