import 'package:flutter/material.dart';
import 'package:bcsv_flutter_project/utilities/constants.dart';


class AppBarHeaderText extends StatelessWidget {

  const AppBarHeaderText({super.key, required this.text1, required this.text2});
  final String text1;
  final String text2;

  @override
  Widget build(BuildContext context) {
    return Row(
      textBaseline: TextBaseline.alphabetic,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      children: <Widget>[
        Flexible(
          child: Text(text1, style: kAppBarTextStyle(context), overflow: TextOverflow.ellipsis),
        ),
        SizedBox(width: text2.isEmpty? 0 : 5.0),
        if (text2.isNotEmpty)
          Flexible(
            child: Text(text2, style: kAppBarTextStyleSmall(context), overflow: TextOverflow.ellipsis),
          ),
      ],
    );
  }
}
