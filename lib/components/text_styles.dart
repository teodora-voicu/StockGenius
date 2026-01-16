import 'package:flutter/material.dart';

class TextStyles {
  static const Color headerColor = Color(0xFF434B53);
  static const Color subHeaderColor = Color(0xFF545B62);
  static const Color subHeaderLighterColor = Color.fromARGB(255, 79, 79, 79);
  static const Color hintColor = Color(0xFF858B92);
  static const Color settingsTitleColor = Color.fromARGB(255, 157, 157, 157);
  static const Color settingsTextColor = Color(0xFF535353);
  static const Color proTextColor = Color(0xFF232323);

  static const TextStyle headerStyle = TextStyle(
    color: headerColor,
    fontSize: 17,
    fontFamily: 'Montserrat',
    fontWeight: FontWeight.w500,
    height: 0,
    letterSpacing: 1.36,
  );

  static const TextStyle subHeaderStyle = TextStyle(
    color: subHeaderColor,
    fontSize: 16,
    fontFamily: 'Montserrat',
    fontWeight: FontWeight.w400,
    letterSpacing: 1.28,
  );

  static const TextStyle subHeaderLighterStyle = TextStyle(
    color: subHeaderLighterColor,
    fontSize: 19,
    fontFamily: 'Montserrat',
    fontWeight: FontWeight.w300,
    letterSpacing: 1.28,
  );

  static const TextStyle valuesStyle = TextStyle(
    color: Colors.black,
    fontSize: 15,
    height: 0,
    fontFamily: 'Montserrat',
    fontWeight: FontWeight.w400,
    letterSpacing: 1.28,
  );

  static const TextStyle hintStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: hintColor,
    fontFamily: 'Montserrat',
  );

  static const TextStyle unitStyle = TextStyle(
    color: Colors.black,
    fontSize: 12,
    fontFamily: 'Montserrat',
    fontWeight: FontWeight.w400,
    letterSpacing: 1.28,
  );

  static const TextStyle settingsTitleStyle = TextStyle(
    color: settingsTitleColor,
    fontSize: 15,
    fontFamily: 'Montserrat',
    fontWeight: FontWeight.w600,
    letterSpacing: 1.28,
  );

  static const TextStyle settingsTextStyle = TextStyle(
    color: settingsTextColor,
    fontSize: 15,
    fontFamily: 'Montserrat',
    fontWeight: FontWeight.w500,
    letterSpacing: 1.28,
  );

  static const TextStyle proPageTextStyle = TextStyle(
    color: proTextColor,
    fontSize: 14,
    fontFamily: 'Montserrat',
    fontWeight: FontWeight.w500,
    letterSpacing: 1.28,
  );

  static const TextStyle popUpTitleStyle = TextStyle(
    fontSize: 18,
    fontFamily: 'Montserrat',
    fontWeight: FontWeight.w600,
    letterSpacing: 1.8,
  );

  static const TextStyle popUpBodyStyle = TextStyle(
    fontSize: 16,
    fontFamily: 'Montserrat',
    fontWeight: FontWeight.w400,
  );

  static const TextStyle postTextStyle = TextStyle(
    color: Color(0xFF555555),
    fontSize: 14,
    fontFamily: 'Montserrat',
    fontWeight: FontWeight.w500,
  );

  static const TextStyle postCommentTextStyle = TextStyle(
    color: Color(0xFF545454),
    fontSize: 13.5,
    fontFamily: 'Montserrat',
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  static const TextStyle notificationsTitles = TextStyle(
    color: Color(0xFFA0A0A0),
    fontSize: 18,
    fontFamily: 'Montserrat',
    fontWeight: FontWeight.w500,
  );
}
