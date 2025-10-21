import 'package:dentist_manager/common/widgets/art_touch.dart';
import 'package:dentist_manager/common/widgets/close_button.dart';
import 'package:dentist_manager/common/widgets/dialog.dart';
import 'package:dentist_manager/common/widgets/normal_button.dart';
import 'package:dentist_manager/common/widgets/text.dart';
import 'package:dentist_manager/database/mange/database_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../common/colors/colors.dart';
import '../insert_patient_from_archive/insert_patient_from_archive_view.dart';

class SettingsView extends GetView<PasswordController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    DDatabaseController dbController = Get.find<DDatabaseController>();
    Get.put(PasswordController());
    const String backupFilePath = r"C:\Users\USER\Documents\Patients\backup_my_database.db";

    return Scaffold(
      body: SizedBox(
        height: Get.height,
        width: Get.width,
        child: Row(
          children: [
            Stack(
              children: [
                const ArtTouch(false),
                DCloseButton(
                  color: DColor.myWhite,
                ),
              ],
            ),
            Column(
              children: [
                DNormalButton('take_a_backup', () async {
                  await dbController.conductor.backupDatabase(backupFilePath);
                  await Get.dialog(
                      DDialog('تم أخذ نسخة احتياطية بنجاح', onButtonPress: () => Get.back()));
                }),
                DNormalButton('restore_a_backup', () async {
                  await dbController.conductor.restoreDatabase(backupFilePath);
                  await Get.dialog(DDialog('تم استيراد النسخة الاحتياطية بنجاح',
                      onButtonPress: () => Get.back()));
                }),
                DNormalButton('clear_my_db', () async {
                  dbController.conductor.deleteAllData();

                  await Get.dialog(
                      DDialog('تم حذف قاعدة البيانات بنجاح', onButtonPress: () => Get.back()));
                }),
                // DNormalButton('change_language', () {
                //   if (Get.locale == const Locale('en', 'US')) {
                //     Get.updateLocale(const Locale('ar', 'SY'));
                //   } else {
                //     Get.updateLocale(const Locale('en', 'US'));
                //   }
                // }),
                DNormalButton('insert_from_archive', () {
                  Get.to(const InsertPatientFromArchives());
                }),
                DNormalButton('إعدادات الحماية', () {
                  if (controller.isPasswordSetting) {
                    Get.dialog(PinEntryWidget((String pas) {
                      if (pas == controller.correctPassword) {
                        Get.dialog(PasswordOption());
                      } else {
                        controller.showMessageDialog('كلمة المرور المُدخلة غير صحيحة');
                      }
                    }));
                  } else {
                    Get.dialog(const PasswordOption());
                  }
                }),
              ]
                  .map((e) => Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: e,
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

///pin widget
class PinEntryWidget extends StatelessWidget {
  Function logic;

  PinEntryWidget(this.logic);

  final List<TextEditingController> _controllers =
      List.generate(5, (index) => TextEditingController());

  final List<FocusNode> _focusNodes = List.generate(5, (index) => FocusNode());

  final List<String> _pin = List.filled(5, '');

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: SizedBox(
        height: Get.height * 0.3,
        width: Get.width * 0.24,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            DText(
              "أدخل كلمة السر",
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            SizedBox(height: 10),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return Container(
                    width: 50,
                    margin: EdgeInsets.symmetric(horizontal: 5),
                    child: TextField(
                      controller: _controllers[index],
                      focusNode: _focusNodes[index],
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      maxLength: 1,
                      decoration: InputDecoration(
                        counterText: "", // Hides character count indicator
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        if (value.isNotEmpty) {
                          _pin[index] = value;
                          if (index < 4) {
                            FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
                          } else {
                            FocusScope.of(context).unfocus(); // Hide keyboard if last digit entered
                          }
                        }
                      },
                    ),
                  );
                }),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                String enteredPin = _pin.join();
                // Add your validation logic here
                print("Entered PIN: $enteredPin");
                Get.back();
                try {
                  logic(enteredPin);
                } catch (e) {
                  logic();
                }
              },
              child: Text("إدخال"),
            ),
          ],
        ),
      ),
    );
  }
}

///password option
class PasswordOption extends GetView<PasswordController> {
  const PasswordOption({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(PasswordController());
    return Dialog(
      child: controller.isPasswordSetting
          ? SizedBox(
              height: Get.height * 0.2,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  DNormalButton(
                    'تغيير كلمة المرور',
                    () {
                      Get.back();
                      Get.dialog(PinEntryWidget(controller.changePassword));
                    },
                  ),
                  DNormalButton(
                    'إزالة كلمة المرور',
                    () {
                      Get.back();
                      controller.removePassword();
                    },
                  )
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(22.0),
              child: DNormalButton('وضع كلمة سر', () {
                Get.back();
                Get.dialog(PinEntryWidget(controller.setPassword));
              }),
            ),
    );
  }
}

class PasswordController extends GetxController {
  String? correctPassword;
  bool isPasswordSetting = false;

  Future<void> saveString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  Future<String?> getString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  Future<void> deleteString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }

  @override
  onInit() async {
    super.onInit();
    correctPassword = await getString('password');
    isPasswordSetting = !correctPassword.isNull;
  }

  Future<bool> changePassword(String newPassword) async {
    showMessageDialog('تم تغيير كلمة المرور و أصبحت الكلمة الجديدة هي $newPassword');
    correctPassword = newPassword;
    await saveString('password', newPassword);
    return true;
  }

  Future<bool> removePassword() async {
    showMessageDialog('تمت إزالة كلمة السر بنجاح');
    isPasswordSetting = false;
    correctPassword = null;
    await deleteString('password');
    return true;
  }

  Future<bool> setPassword(String newPassword) async {
    correctPassword = newPassword;
    isPasswordSetting = true;
    showMessageDialog('تم تعيين كلمة سر جديدة و هي $newPassword');
    await saveString('password', newPassword);
    return true;
  }

  showMessageDialog(String message) {
    Get.dialog(DDialog(
      message,
      onButtonPress: () {
        Get.back();
      },
    ));
  }
}
