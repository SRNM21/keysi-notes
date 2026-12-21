import 'package:flutter/material.dart';
import 'package:keysi_notes/core/style/app_style.dart';

class ChecklistItemRow extends StatelessWidget {
  final InlineSpan textSpan;
  final bool isChecked;
  final int maxLines;
  final TextAlign textAlign;

  const ChecklistItemRow({
    super.key,
    required this.textSpan,
    required this.isChecked,
    this.maxLines = 1,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppStyle.s3,
      children: <Widget>[
        ExcludeSemantics(
          child: SizedBox(
            width: AppStyle.s6,
            height: AppStyle.s6,
            child: Checkbox(
              value: isChecked,
              onChanged: null,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
          ),
        ),
        Expanded(
          child: Text.rich(
            textSpan,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            textAlign: textAlign,
          ),
        ),
      ],
    );
  }
}
