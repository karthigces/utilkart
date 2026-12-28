import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/storage/local_preferences.dart';
import '../../../core/widgets/neon_components.dart';
import '../domain/days_calculator.dart';

class DaysScreen extends StatefulWidget {
  const DaysScreen({super.key});

  @override
  State<DaysScreen> createState() => _DaysScreenState();
}

class _DaysScreenState extends State<DaysScreen> {
  final _calculator = const DaysCalculator();

  DateTime _start = DateTime.now();
  DateTime _end = DateTime.now().add(const Duration(days: 7));
  bool _hasEditedDates = false;

  @override
  void initState() {
    super.initState();
    _restoreDates();
  }

  Future<void> _restoreDates() async {
    final startValue = await LocalPreferences.getString('days.start');
    final endValue = await LocalPreferences.getString('days.end');
    if (!mounted || _hasEditedDates) return;
    final start = startValue == null ? null : DateTime.tryParse(startValue);
    final end = endValue == null ? null : DateTime.tryParse(endValue);
    if (start == null && end == null) return;
    setState(() {
      if (start != null) _start = start;
      if (end != null) _end = end;
    });
  }

  Future<void> _selectDate({required bool isStart}) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: isStart ? _start : _end,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF27CFC9),
            surface: Color(0xFF172344),
          ),
        ),
        child: child!,
      ),
    );

    if (selected == null || !mounted) return;

    _hasEditedDates = true;
    setState(() {
      if (isStart) {
        _start = selected;
      } else {
        _end = selected;
      }
    });
    unawaited(LocalPreferences.setString(
      isStart ? 'days.start' : 'days.end',
      selected.toIso8601String(),
    ));
  }

  DateTime _addMonthsClamped(DateTime date, int months) {
    final totalMonths = date.year * 12 + date.month - 1 + months;
    final year = totalMonths ~/ 12;
    final month = totalMonths % 12 + 1;
    final lastDay = DateTime(year, month + 1, 0).day;

    return DateTime(
      year,
      month,
      date.day > lastDay ? lastDay : date.day,
    );
  }

  DateTime _addYearsClamped(DateTime date, int years) {
    final year = date.year + years;
    final lastDay = DateTime(year, date.month + 1, 0).day;

    return DateTime(
      year,
      date.month,
      date.day > lastDay ? lastDay : date.day,
    );
  }

  ({int years, int months, int days}) _getCalendarDifference(
    DateTime first,
    DateTime second,
  ) {
    var start = DateTime(first.year, first.month, first.day);
    final end = DateTime(second.year, second.month, second.day);

    if (start.isAfter(end)) {
      final temp = start;
      start = end;
      // The end remains the later date.
      return _getCalendarDifference(end, temp);
    }

    var years = 0;
    var months = 0;

    while (true) {
      final next = _addYearsClamped(start, 1);
      if (next.isAfter(end)) break;
      start = next;
      years++;
    }

    while (true) {
      final next = _addMonthsClamped(start, 1);
      if (next.isAfter(end)) break;
      start = next;
      months++;
    }

    final days = end.difference(start).inDays;

    return (years: years, months: months, days: days);
  }

  @override
  Widget build(BuildContext context) {
    final days = _calculator.differenceInDays(_start, _end);
    final breakdown = _getCalendarDifference(_start, _end);
    final formatter = DateFormat.yMMMMd();

    return NeonPage(
      title: 'Days calculator',
      subtitle: 'Find the time between two dates.',
      icon: Icons.calendar_month_rounded,
      children: [
        NeonPanel(
          child: Column(
            children: [
              _DatePickerTile(
                label: 'START DATE',
                value: formatter.format(_start),
                icon: Icons.flag_rounded,
                accent: const Color(0xFFB59BFF),
                tint: const Color(0xFF302853),
                onTap: () => _selectDate(isStart: true),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 13),
                child: Divider(color: Color(0xFF29385F)),
              ),
              _DatePickerTile(
                label: 'END DATE',
                value: formatter.format(_end),
                icon: Icons.location_on_rounded,
                accent: const Color(0xFF39DCC8),
                tint: const Color(0xFF173A43),
                onTap: () => _selectDate(isStart: false),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Total days
        NeonPanel(
          padding: const EdgeInsets.all(22),
          gradient: const LinearGradient(
            colors: [
              Color(0xFF243B82),
              Color(0xFF26306B),
              Color(0xFF153E56),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          child: Column(
            children: [
              const Text(
                'TOTAL DIFFERENCE',
                style: TextStyle(
                  color: Color(0xFFB6C8F5),
                  fontSize: 10,
                  letterSpacing: 1.6,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                '$days',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 58,
                  height: 1,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'days',
                style: TextStyle(color: Color(0xFFB8C9EA)),
              ),
            ],
          ),
        ),

        const SizedBox(height: 15),

        // Years, months and days
        NeonPanel(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text(
                'CALENDAR BREAKDOWN',
                style: TextStyle(
                  color: Color(0xFF91A0C1),
                  fontSize: 10,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _BreakdownValue(
                    value: breakdown.years,
                    label: 'YEARS',
                    color: const Color(0xFFB59BFF),
                  ),
                  _BreakdownValue(
                    value: breakdown.months,
                    label: 'MONTHS',
                    color: const Color(0xFF39DCC8),
                  ),
                  _BreakdownValue(
                    value: breakdown.days,
                    label: 'DAYS',
                    color: const Color(0xFFFFB66E),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 15),
        const Text(
          'The start date is not counted as an elapsed day. '
          'Calendar breakdown uses complete years and months.',
          style: TextStyle(
            color: Color(0xFF8998BA),
            fontSize: 12,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _BreakdownValue extends StatelessWidget {
  const _BreakdownValue({
    required this.value,
    required this.label,
    required this.color,
  });

  final int value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$value',
            style: TextStyle(
              color: color,
              fontSize: 32,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF91A0C1),
              fontSize: 9,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _DatePickerTile extends StatelessWidget {
  const _DatePickerTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
    required this.tint,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;
  final Color tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: accent,
              size: 20,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF91A0C1),
                    fontSize: 10,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.edit_calendar_rounded,
            color: Color(0xFF9AA8C8),
          ),
        ],
      ),
    );
  }
}
