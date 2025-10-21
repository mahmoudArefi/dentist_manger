import 'package:dentist_manager/database/mange/database_controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

class DLoader extends GetView {
  const DLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return CircularProgressIndicator();
  }
}
