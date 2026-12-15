import 'package:flutter/material.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/notes/domain/entities/checklist_item.dart';

class ChecklistItemRow extends StatelessWidget {
  final ChecklistItem item;

  const ChecklistItemRow({super.key, required this.item});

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
              value: item.isCompleted,
              onChanged: null,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
          ),
        ),
        Expanded(
          child: Text(
            item.text,
            style: context.textTheme.bodySmall?.copyWith(
              decoration: item.isCompleted ? TextDecoration.lineThrough : null,
              color: item.isCompleted ? context.theme.disabledColor : null,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
