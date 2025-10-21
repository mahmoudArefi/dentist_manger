import 'package:dentist_manager/common/extension/built_in_extension.dart';
import 'package:dentist_manager/common/widgets/close_button.dart';
import 'package:dentist_manager/common/widgets/normal_button.dart';
import 'package:dentist_manager/common/widgets/text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../colors/colors.dart';

class DDialog extends StatelessWidget {
  const DDialog(this.message,
      {required this.onButtonPress,
      this.onIgnoreButtonClick,
      this.textAlign,
      this.secondMessage,
      this.textButtonLabel,
      this.widgetToShow,
      super.key});

  final String message;
  final String? secondMessage;
  final String? textButtonLabel;

  final Function onButtonPress;
  final Function? onIgnoreButtonClick;
  final Widget? widgetToShow;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: SizedBox(
        height: Get.height * 0.4,
        width: Get.width * 0.4,
        child: LayoutBuilder(
          builder: (context, size) => SingleChildScrollView(
            child: Stack(
              children: [
                SizedBox(
                  height: size.maxHeight * 0.8,
                  width: size.maxWidth,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      DText(
                        message,
                        fontSize: 22,
                        color: DColor.black,
                        textAlign: textAlign,
                      ).sizedBox(w: size.maxWidth * 0.8),
                      SizedBox(
                        height: size.maxHeight * 0.1,
                      ),
                      if (secondMessage != null)
                        DText(
                          secondMessage!,
                          fontSize: 24,
                          color: DColor.black,
                          fontWeight: FontWeight.bold,
                          textAlign: textAlign,
                        ).sizedBox(w: size.maxWidth * 0.8),
                      if (widgetToShow != null)
                        Padding(
                          padding: EdgeInsets.only(
                            bottom: size.maxHeight * 0.1,
                          ),
                          child: widgetToShow!,
                        ),
                    ],
                  ),
                ),
                SizedBox(
                  height: size.maxHeight,
                  child: Align(
                    alignment: const Alignment(0, -0.9),
                    child: Padding(
                      padding: EdgeInsets.only(bottom: size.maxHeight * 0.06),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          DNormalButton('ok', onButtonPress),
                          if (onIgnoreButtonClick != null)
                            GestureDetector(
                              onTap: () => onIgnoreButtonClick!(),
                              child: DText(
                                textButtonLabel ?? 'skip',
                                fontSize: 18,
                              ),
                            )
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: size.maxHeight,
                  child: const Align(
                    alignment: Alignment(0.8, -0.9),
                    child: DCloseButton(),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
