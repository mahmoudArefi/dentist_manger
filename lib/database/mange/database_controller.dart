import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:dentist_manager/screens/home_screen/home_screen_view.dart';
import 'package:dentist_manager/screens/patient_show/patient_show_view.dart';

import 'DataBaseCenter.dart';
import 'data_base_conducture.dart';

class DDatabaseController extends GetxController {
  late DataBaseConductor conductor;



  DDatabaseController(Database database) {
    conductor = DataBaseConductor(database);
    print('conductor_created_successfully');
  }
}
