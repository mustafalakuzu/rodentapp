import 'package:flutter/material.dart';
import 'package:rodent_control/constants/colors.dart';

class BlackButtonWidget extends StatelessWidget {
  final String title;
  final VoidCallback onPress;
  final double heightt;
  final double widtht;

  const BlackButtonWidget({super.key, 
    required this.title,
    required this.onPress,
    required this.heightt,
    required this.widtht,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ButtonStyle(
        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
        minimumSize: WidgetStateProperty.resolveWith<Size?>(
          (Set<WidgetState> states) {
            return Size(
                widtht * 0.8, heightt * 0.1); // Use the component's default.
          },
        ),
        backgroundColor: WidgetStateProperty.resolveWith<Color?>(
          (Set<WidgetState> states) {
            if (states.contains(WidgetState.pressed)) {
              return null;
            }
            return black; // Use the component's default.
          },
        ),
      ),
      onPressed: onPress,
      child: Text(
        title,
        style: TextStyle(color: white, fontSize: widtht * 0.07),
      ),
    );
  }
}

class TextInfo extends StatelessWidget {
  final String title;
  final double heightt;
  final double widtht;

  const TextInfo({super.key, 
    required this.title,
    required this.heightt,
    required this.widtht,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: heightt,
      width: widtht,
      decoration: BoxDecoration(
        border: Border.all(
          color: Colors.black,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(widtht * 0.6),
      ),
      child: Center(
        child: Text(
          title,
          style: TextStyle(fontSize: widtht * 0.08),
        ),
      ),
    );
  }
}

class BlackTextField extends StatelessWidget {
  final String title;
  final double screenHeight;
  final double screenWidth;

  const BlackTextField({super.key, 
    required this.title,
    required this.screenHeight,
    required this.screenWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(screenWidth * 0.05),
            color: black),
        //color: black,
        margin: EdgeInsets.all(screenWidth * 0.04),
        padding: EdgeInsets.all(screenWidth * 0.04),
        height: screenHeight * 0.1,
        width: screenWidth * 0.9,
        child: TextField(
          style: TextStyle(color: white),
          cursorColor: white,
          decoration: InputDecoration(
            hintStyle: TextStyle(fontWeight: FontWeight.w300, color: white),
            hoverColor: white,
            focusColor: white,

            /*border: OutlineInputBorder(
              borderSide:
                  BorderSide(color: Colors.black, width: screenWidth * 0.04),
              borderRadius: BorderRadius.circular(screenWidth * 0.05),
            ),
            focusedBorder: OutlineInputBorder(
              // width: 0.0 produces a thin "hairline" border
              borderSide:
                  BorderSide(color: Colors.black, width: screenWidth * 0.06),
              borderRadius: BorderRadius.circular(screenWidth * 0.05),
            ),
            filled: true,
            fillColor: black,*/
            labelStyle: TextStyle(color: white),
            labelText: title,
          ),
        ));
  }
}
