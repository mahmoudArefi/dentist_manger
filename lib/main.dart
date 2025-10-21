import 'dart:io';
import 'dart:ui';

//import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:dentist_manager/common/widgets/loader.dart';
import 'package:dentist_manager/screens/home_screen/home_screen_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';



 import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:dentist_manager/screens/home_screen/home_screen_view.dart';
import 'package:dentist_manager/trans/trans.dart';
import 'package:window_size/window_size.dart';

import 'database/mange/DataBaseCenter.dart';
import 'database/mange/database_controller.dart';

void main()
{
  // ✅ Optional: Only set window size on desktop platforms
  //
  //
  WidgetsFlutterBinding.ensureInitialized(); // Ensures Flutter bindings are ready
  //setWindowTitle('My Flutter Windows App'); // Set the window title

  setWindowMinSize(const Size(1920, 1080)); // Set a minimum window size

    setWindowMaxSize(const Size(1920, 1080)); // Set a maximum window size
    setWindowFrame(const Rect.fromLTWH(0, 0, 800, 600)); // Set the position and size of the window


  // // Initialize sqflite_common_ffi for desktop platforms




  runApp(const DentistApp());
}

class DentistApp extends StatelessWidget {
  const DentistApp({super.key});

  @override
  Widget build(BuildContext context) {


    testFunction() async {
      DataBaseCenter dbCenter = DataBaseCenter();
      Database myDB = await dbCenter.database;
      Get.put(DDatabaseController(myDB));
    }

    return GetMaterialApp(
      translations: Messages(),
      // Your translations
      locale: const Locale('ar', 'SY'),
      // Initial locale
      fallbackLocale: const Locale('ar', 'SY'),
      // Fallback locale
      debugShowCheckedModeBanner: false,
      home:  FutureBuilder(
          future: testFunction(), // A future function
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const DLoader(); // Show loading indicator while waiting
            } else if (snapshot.hasError) {
              return Text('Error: ${snapshot.error}');
            }
            else{
              return HomeScreenView();
            }
          }),
    );
  }
}

class TestController extends GetxController {
  RxBool isDoneInitProcess = false.obs;
  RxString message = 'you have not start yet '.obs;

  updateMessage(String newMessage){
    message.value += newMessage ;
    message.value += '\n' ;

  }

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    test();
  }



  void test() async {
    super.onInit();
    updateMessage('now i will start with ensureInitialized');
    WidgetsFlutterBinding.ensureInitialized();


    // ✅ Required for Windows/Linux support


    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      updateMessage('now with sqfliteFfiInit');
      sqfliteFfiInit();
      updateMessage('now with databaseFactoryFfi');
      databaseFactory = databaseFactoryFfi;
    } else {
      updateMessage('non-desktop platform – skipping sqfliteFfiInit');
    }

    updateMessage('defining dbCenter');
    DataBaseCenter dbCenter = DataBaseCenter();

    updateMessage('creating myDB');
    Database myDB = await dbCenter.database;

    updateMessage('putting DDatabaseController');
    Get.put(DDatabaseController(myDB));

    isDoneInitProcess.value = true;

    if (true) {
      setWindowTitle('My Flutter Windows App');
      setWindowMinSize(const Size(1920, 1080));
      setWindowMaxSize(const Size(1920, 1080));
      setWindowFrame(const Rect.fromLTWH(0, 0, 0, 0));
    }
    Get.to(HomeScreenView());
  }

}

class SplashScreen extends GetView<TestController> {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(TestController());
    return Scaffold(
      backgroundColor: Colors.white,
      body: InkWell(
        onTap: () async {
          if (controller.isDoneInitProcess.value) {
            Get.to(const HomeScreenView());
          } else {
            try {
              controller.test();
            } catch (e) {}
          }
        },
        child: Obx(
          () => Center(
            child: Text(
                controller.isDoneInitProcess.value.toString() + '\n' + controller.message.value),
          ),
        ),
      ),
    );
  }
}
