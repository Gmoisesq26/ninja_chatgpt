import 'package:flutter/material.dart';
import 'package:ninja_chatgpt/constants/constants.dart';
import 'package:ninja_chatgpt/widgets/drop_down.dart';
import 'package:ninja_chatgpt/widgets/text_widget.dart';

class Services {
  static Future<void> showModalSheet({required BuildContext context}) async {
    await showModalBottomSheet(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: scaffoldBackgroundColor,
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(18.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Flexible(
                child: TextWidget(label: "Chose Modal:", fontSize: 12.5),
              ),
              Flexible(flex: 2, child: ModelsDropDownWidget()),
            ],
          ),
        );
      },
    );
  }
}
