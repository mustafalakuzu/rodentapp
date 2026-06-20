import 'package:flutter/material.dart';
import 'package:rodent_control/constants/colors.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DropDown extends StatefulWidget {
  final String title;
  final List<dynamic> listt;
  final double heightt;
  final double widtht;

  const DropDown({super.key, 
    required this.title,
    required this.listt,
    required this.heightt,
    required this.widtht,
  });

  @override
  State<DropDown> createState() => _DropDown();
}

class _DropDown extends State<DropDown> {
  late String title;
  late List<dynamic> listt;
  late double heightt;
  late double widtht;

  @override
  void initState() {
    super.initState();
    title = widget.title;
    listt = widget.listt;
    heightt = widget.heightt;
    widtht = widget.widtht;
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: EdgeInsets.only(left: widtht * 0.05, right: widtht * 0.05),
        height: heightt * 0.05,
        width: widtht * 0.8,
        decoration: BoxDecoration(
          border: Border.all(
            color: Colors.black,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(widtht * 0.6),
        ),
        child: DropdownButton(
          underline: const SizedBox(),
          alignment: AlignmentDirectional.center,
          // Initial Value
          value: title,
          style: TextStyle(fontSize: 24, color: black),
          isExpanded: true,

          // Down Arrow Icon
          icon: const Icon(Icons.keyboard_arrow_down),
          iconSize: 30,

          // Array list of items
          items: listt.map((dynamic items) {
            return DropdownMenuItem(
              value: items,
              child: Text(items),
            );
          }).toList(),
          // After selecting the desired option,it will
          // change button value to selected value
          onChanged: (dynamic newValue) async {
            final prefs = await SharedPreferences.getInstance();

            if (title == 'FARM 1') {
              prefs.setString('FARM', newValue);
            } else if (title == 'SHED 1') {
              prefs.setString('SHED', newValue);
            } else if (title == 'BOX 1') {
              prefs.setString('BOX', newValue);
            }

            setState(() {
              title = newValue!;
              debugPrint(title);
            });
          },
        ),
      ),
    );
  }
}
