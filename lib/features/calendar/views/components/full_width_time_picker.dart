import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/calendar/utils/reminder_schedule_utils.dart';

class FullWidthTimePicker extends StatefulWidget {
  final DateTime initialDateTime;
  final void Function(int hour, int minute) onTimeChanged;

  const FullWidthTimePicker({
    super.key,
    required this.initialDateTime,
    required this.onTimeChanged,
  });

  @override
  State<FullWidthTimePicker> createState() => _FullWidthTimePickerState();
}

class _FullWidthTimePickerState extends State<FullWidthTimePicker> {
  late int _hour12;
  late int _minute;
  late bool _isPm;

  late final FixedExtentScrollController _hourController;
  late final FixedExtentScrollController _minuteController;
  late final FixedExtentScrollController _periodController;

  @override
  void initState() {
    super.initState();
    final int hour24 = widget.initialDateTime.hour;
    _hour12 = ReminderScheduleUtils.to12Hour(hour24);
    _minute = widget.initialDateTime.minute;
    _isPm = hour24 >= AppDimensions.hoursPerHalfDay;

    _hourController = FixedExtentScrollController(initialItem: _hour12 - 1);
    _minuteController = FixedExtentScrollController(initialItem: _minute);
    _periodController = FixedExtentScrollController(initialItem: _isPm ? 1 : 0);
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    _periodController.dispose();
    super.dispose();
  }

  void _emitTime() {
    final int hour24 = ReminderScheduleUtils.to24Hour(
      hour12: _hour12,
      isPm: _isPm,
    );
    widget.onTimeChanged(hour24, _minute);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return SizedBox(
      width: double.infinity,
      height: AppDimensions.timePickerHeight,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          IgnorePointer(
            child: Container(
              width: double.infinity,
              height: AppDimensions.timePickerItemExtent,
              decoration: BoxDecoration(
                color: colors.secondary.withValues(
                  alpha: AppDimensions.alphaTimeHighlight,
                ),
                borderRadius: AppStyle.borderRadiusLG,
              ),
            ),
          ),
          Row(
            children: <Widget>[
              _TimePickerWheel(
                controller: _hourController,
                looping: true,
                onSelectedItemChanged: (int index) {
                  _hour12 = index + 1;
                  _emitTime();
                },
                children: List<Widget>.generate(
                  AppDimensions.hoursPerHalfDay,
                  (int index) => _TimePickerWheelItem(text: '${index + 1}'),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: AppStyle.s1),
                child: Text(
                  AppStrings.timeSeparator,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontSize: AppStyle.fontSizeLG,
                    color: colors.secondary,
                  ),
                ),
              ),
              _TimePickerWheel(
                controller: _minuteController,
                looping: true,
                onSelectedItemChanged: (int index) {
                  _minute = index;
                  _emitTime();
                },
                children: List<Widget>.generate(
                  AppDimensions.minutesPerHour,
                  (int index) => _TimePickerWheelItem(
                    text: index.toString().padLeft(
                      AppDimensions.minutePadWidth,
                      AppStrings.zeroPadChar,
                    ),
                  ),
                ),
              ),
              _TimePickerWheel(
                controller: _periodController,
                onSelectedItemChanged: (int index) {
                  _isPm = index == 1;
                  _emitTime();
                },
                children: const <Widget>[
                  _TimePickerWheelItem(text: AppStrings.amLabel),
                  _TimePickerWheelItem(text: AppStrings.pmLabel),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimePickerWheel extends StatelessWidget {
  final FixedExtentScrollController controller;
  final ValueChanged<int> onSelectedItemChanged;
  final List<Widget> children;
  final bool looping;

  const _TimePickerWheel({
    required this.controller,
    required this.onSelectedItemChanged,
    required this.children,
    this.looping = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: CupertinoPicker(
        scrollController: controller,
        itemExtent: AppDimensions.timePickerItemExtent,
        looping: looping,
        squeeze: AppDimensions.timePickerSqueeze,
        useMagnifier: true,
        magnification: AppDimensions.timePickerMagnification,
        backgroundColor: Colors.transparent,
        selectionOverlay: const SizedBox.shrink(),
        onSelectedItemChanged: onSelectedItemChanged,
        children: children,
      ),
    );
  }
}

class _TimePickerWheelItem extends StatelessWidget {
  final String text;

  const _TimePickerWheelItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        text,
        style: context.textTheme.titleMedium?.copyWith(
          fontSize: AppStyle.fontSizeLG,
          fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
