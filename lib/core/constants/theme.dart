import 'package:flutter/material.dart';

class AppTheme{
 static const String fontFamily = 'Almarai';

 static const TextStyle body = TextStyle(
   fontFamily: fontFamily,
   fontSize: 14,
   color: Colors.black,
 );

 static const TextStyle bodyBold = TextStyle(
   fontFamily: fontFamily,
   fontSize: 14,
   fontWeight: FontWeight.w700,
   color: Colors.black,
 );

 static const TextStyle title = TextStyle(
   fontFamily: fontFamily,
   fontSize: 16,
   fontWeight: FontWeight.w700,
   color: Colors.black,
 );
}