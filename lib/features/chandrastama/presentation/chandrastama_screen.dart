import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/storage/local_preferences.dart';
import '../../../core/widgets/neon_components.dart';
import '../domain/chandrastama_calendar.dart';

class ChandrastamaScreen extends StatefulWidget {
  const ChandrastamaScreen({super.key});

  @override
  State<ChandrastamaScreen> createState() => _ChandrastamaScreenState();
}

class _ChandrastamaScreenState extends State<ChandrastamaScreen> {
  late final Future<List<RasiInfo>> _calendarFuture;
  String _selectedRasiId = 'aries';
  bool _changedSelection = false;

  @override
  void initState() {
    super.initState();
    _calendarFuture = ChandrashtamaCalendar.load();
    _restoreRasi();
  }

  Future<void> _restoreRasi() async {
    final saved = await LocalPreferences.getString('chandrastama.rasi');
    if (!mounted || _changedSelection || saved == null) return;
    setState(() => _selectedRasiId = saved);
  }

  void _selectRasi(String? id) {
    if (id == null || id == _selectedRasiId) return;
    _changedSelection = true;
    setState(() => _selectedRasiId = id);
    unawaited(LocalPreferences.setString('chandrastama.rasi', id));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<RasiInfo>>(
      future: _calendarFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const NeonPage(
            title: 'Chandrashtama day',
            subtitle: 'Check today and your next period',
            icon: Icons.nights_stay_rounded,
            children: [
              NeonPanel(
                child: Text(
                  'The calendar could not be loaded. Please reopen the app.',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          );
        }

        final signs = snapshot.data;
        if (signs == null) {
          return const NeonPage(
            title: 'Chandrashtama day',
            subtitle: 'Check today and your next period',
            icon: Icons.nights_stay_rounded,
            children: [
              Center(
                child: Padding(
                  padding: EdgeInsets.all(28),
                  child: CircularProgressIndicator(
                    color: Color(0xFFB59BFF),
                  ),
                ),
              ),
            ],
          );
        }

        final selected = signs.firstWhere(
          (sign) => sign.id == _selectedRasiId,
          orElse: () => signs.first,
        );
        final status = ChandrashtamaCalendar.statusFor(
          selected,
          DateTime.now().toUtc(),
        );

        return NeonPage(
          title: 'Chandrashtama day',
          subtitle: 'See if it is today, or when it is next',
          icon: Icons.nights_stay_rounded,
          children: [
            _RasiPicker(
              signs: signs,
              selected: selected,
              onChanged: _selectRasi,
            ),
            const SizedBox(height: 14),
            _StatusCard(status: status),
            if (status.period != null) ...[
              const SizedBox(height: 14),
              _PeriodCard(period: status.period!),
            ],
            if (status.kind == ChandrashtamaStatusKind.endedToday &&
                status.nextPeriod != null) ...[
              const SizedBox(height: 14),
              _NextPeriodCard(period: status.nextPeriod!),
            ],
            const SizedBox(height: 12),
            const Text(
              'Based on the supplied 2027 timetable. Times are shown in IST.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF8292B6),
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _RasiPicker extends StatelessWidget {
  const _RasiPicker({
    required this.signs,
    required this.selected,
    required this.onChanged,
  });

  final List<RasiInfo> signs;
  final RasiInfo selected;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return NeonPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SELECT YOUR RASI',
            style: TextStyle(
              color: Color(0xFFAAB6D2),
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: selected.id,
            isExpanded: true,
            dropdownColor: const Color(0xFF172344),
            iconEnabledColor: const Color(0xFFC0A5FF),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFF0D1730),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFF2A3960)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFF2A3960)),
              ),
            ),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
            items: [
              for (final sign in signs)
                DropdownMenuItem(
                  value: sign.id,
                  child: Text(
                    '${sign.symbol}  ${sign.englishName} · ${sign.tamilName}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.status});

  final ChandrashtamaDayStatus status;

  @override
  Widget build(BuildContext context) {
    final (title, detail, icon, colors) = switch (status.kind) {
      ChandrashtamaStatusKind.activeNow => (
          'Chandrashtama is active now',
          'This period ends ${_formatIst(status.period!.endUtc)}.',
          Icons.nights_stay_rounded,
          const [Color(0xFF714577), Color(0xFF302853)],
        ),
      ChandrashtamaStatusKind.laterToday => (
          'Chandrashtama starts today',
          'It begins ${_formatIst(status.period!.startUtc)}.',
          Icons.event_available_rounded,
          const [Color(0xFF54458C), Color(0xFF263961)],
        ),
      ChandrashtamaStatusKind.endedToday => (
          'Chandrashtama was active today',
          'This period ended ${_formatIst(status.period!.endUtc)}.',
          Icons.check_circle_outline_rounded,
          const [Color(0xFF285B63), Color(0xFF203754)],
        ),
      ChandrashtamaStatusKind.upcoming => (
          'Your next Chandrashtama',
          'It begins ${_formatIst(status.period!.startUtc)}.',
          Icons.upcoming_rounded,
          const [Color(0xFF54458C), Color(0xFF263961)],
        ),
      ChandrashtamaStatusKind.noUpcoming => (
          'No upcoming dates in this schedule',
          'The supplied 2027 timetable has no later period for this rasi.',
          Icons.info_outline_rounded,
          const [Color(0xFF285B63), Color(0xFF203754)],
        ),
    };

    return NeonPanel(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: colors,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFDCCBFF), size: 25),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  detail,
                  style: const TextStyle(
                    color: Color(0xFFE5E3F5),
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodCard extends StatelessWidget {
  const _PeriodCard({required this.period});

  final ChandrashtamaPeriod period;

  @override
  Widget build(BuildContext context) {
    return NeonPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PERIOD DETAILS',
            style: TextStyle(
              color: Color(0xFF9F8BFF),
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 14),
          _DateRow(label: 'Starts', value: _formatIst(period.startUtc)),
          const SizedBox(height: 10),
          _DateRow(label: 'Ends', value: _formatIst(period.endUtc)),
        ],
      ),
    );
  }
}

class _NextPeriodCard extends StatelessWidget {
  const _NextPeriodCard({required this.period});

  final ChandrashtamaPeriod period;

  @override
  Widget build(BuildContext context) {
    return NeonPanel(
      child: _DateRow(
        label: 'Next period starts',
        value: _formatIst(period.startUtc),
      ),
    );
  }
}

class _DateRow extends StatelessWidget {
  const _DateRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 82,
          child: Text(
            label,
            style: const TextStyle(color: Color(0xFF9EACCC), fontSize: 12),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}

String _formatIst(DateTime instantUtc) {
  final ist = instantUtc.add(const Duration(hours: 5, minutes: 30));
  return "${DateFormat('EEE, d MMM yyyy').format(ist)} · ${DateFormat('h:mm a').format(ist)} IST";
}
