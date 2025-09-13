import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void setNotificationBarColor(Color backgroundColor) {
  final brightness = ThemeData.estimateBrightnessForColor(backgroundColor);

  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: backgroundColor, // actual background
      statusBarIconBrightness: brightness == Brightness.dark ? Brightness.light : Brightness.dark,
      statusBarBrightness: brightness == Brightness.dark ? Brightness.light : Brightness.dark, // for iOS
    ),
  );
}
