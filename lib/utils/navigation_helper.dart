import 'package:flutter/material.dart';
import '../home_page.dart';

void goHome(BuildContext context){
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const HomePage()),
    );
}