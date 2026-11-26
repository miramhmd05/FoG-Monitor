import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class FogEvent {
  final String type;
  final String category;
  final DateTime dateTime;
  final int? durationSeconds;
  final IconData icon;
  final Color color;

  const FogEvent({
    required this.type,
    required this.category,
    required this.dateTime,
    required this.durationSeconds,
    required this.icon,
    required this.color,
  });

  String get date => _formatDate(dateTime);

  String get time => TimeOfDay.fromDateTime(dateTime).formatFromTime();
}

extension on TimeOfDay {
  String formatFromTime() {
    final hour12 = hourOfPeriod == 0 ? 12 : hourOfPeriod;
    final minuteText = minute.toString().padLeft(2, '0');

    return '$hour12:$minuteText ${period == DayPeriod.am ? 'AM' : 'PM'}';
  }
}

final List<FogEvent> sampleEvents = [
  FogEvent(
    type: 'Confirmed FoG Episode',
    category: 'Confirmed',
    dateTime: DateTime(2026, 10, 10, 14, 14),
    durationSeconds: 12,
    icon: Icons.directions_walk,
    color: AppColors.danger,
  ),
  FogEvent(
    type: 'Prediction (High Risk)',
    category: 'Predictions',
    dateTime: DateTime(2026, 10, 10, 11, 3),
    durationSeconds: null,
    icon: Icons.warning_amber_rounded,
    color: AppColors.warning,
  ),
  FogEvent(
    type: 'Prediction (Low Risk)',
    category: 'Predictions',
    dateTime: DateTime(2026, 10, 9, 16, 21),
    durationSeconds: null,
    icon: Icons.monitor_heart_outlined,
    color: AppColors.cyan,
  ),
  FogEvent(
    type: 'Confirmed FoG Episode',
    category: 'Confirmed',
    dateTime: DateTime(2026, 10, 9, 13, 5),
    durationSeconds: 8,
    icon: Icons.directions_walk,
    color: AppColors.danger,
  ),
  FogEvent(
    type: 'Prediction (Medium Risk)',
    category: 'Predictions',
    dateTime: DateTime(2026, 10, 8, 10, 17),
    durationSeconds: null,
    icon: Icons.warning_amber_rounded,
    color: AppColors.warning,
  ),
  FogEvent(
    type: 'Confirmed FoG Episode',
    category: 'Confirmed',
    dateTime: DateTime(2026, 10, 7, 17, 44),
    durationSeconds: 15,
    icon: Icons.directions_walk,
    color: AppColors.danger,
  ),
];

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String selectedFilter = 'All';

  DateTime selectedStartDate = DateTime(2026, 10, 5);
  DateTime selectedEndDate = DateTime(2026, 10, 11);

  @override
  Widget build(BuildContext context) {
    final filteredEvents = sampleEvents.where((event) {
      final matchesFilter =
          selectedFilter == 'All' || event.category == selectedFilter;

      final start = DateTime(
        selectedStartDate.year,
        selectedStartDate.month,
        selectedStartDate.day,
      );

      final endExclusive = DateTime(
        selectedEndDate.year,
        selectedEndDate.month,
        selectedEndDate.day,
      ).add(const Duration(days: 1));

      final matchesDate =
          !event.dateTime.isBefore(start) &&
          event.dateTime.isBefore(endExclusive);

      return matchesFilter && matchesDate;
    }).toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'History',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            const Text(
              'Your FoG events',
              style: TextStyle(
                color: AppColors.secondaryText,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: ['All', 'Confirmed', 'Predictions'].map((filter) {
                final selected = selectedFilter == filter;

                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: filter == 'Predictions' ? 0 : 6,
                    ),
                    child: Material(
                      color: selected ? AppColors.cyan : AppColors.card,
                      borderRadius: BorderRadius.circular(24),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(24),
                        onTap: () => setState(() => selectedFilter = filter),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 13,
                            horizontal: 4,
                          ),
                          child: Text(
                            filter,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: selected
                                  ? AppColors.background
                                  : AppColors.text,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _chooseDateRange,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 17,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_month_outlined,
                        color: AppColors.cyan,
                        size: 23,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${_formatDate(selectedStartDate)} – ${_formatDate(selectedEndDate)}',
                          style: const TextStyle(
                            color: AppColors.text,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: AppColors.secondaryText,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (filteredEvents.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 42),
                child: Column(
                  children: [
                    Icon(
                      Icons.event_busy_outlined,
                      color: AppColors.secondaryText,
                      size: 40,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'No events found',
                      style: TextStyle(
                        color: AppColors.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Try another filter or date range.',
                      style: TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...filteredEvents.map((event) => _EventCard(event: event)),
            const SizedBox(height: 12),
            const Text(
              'Illustrative sample data only — not real patient records.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.secondaryText,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _chooseDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(
        start: selectedStartDate,
        end: selectedEndDate,
      ),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.cyan,
            onPrimary: AppColors.background,
            surface: AppColors.navy,
            onSurface: AppColors.text,
          ),
        ),
        child: child!,
      ),
    );

    if (picked != null && mounted) {
      setState(() {
        selectedStartDate = picked.start;
        selectedEndDate = picked.end;
      });
    }
  }
}

class _EventCard extends StatelessWidget {
  final FogEvent event;

  const _EventCard({required this.event});

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EventDetailsScreen(event: event),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: event.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(
                    event.icon,
                    color: event.color,
                    size: 25,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.type,
                        style: const TextStyle(
                          color: AppColors.text,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${event.date} · ${event.time}',
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 11.5,
                        ),
                      ),
                      if (event.durationSeconds != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Duration: ${event.durationSeconds} seconds',
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.secondaryText,
                  size: 23,
                ),
              ],
            ),
          ),
        ),
      );
}

class EventDetailsScreen extends StatelessWidget {
  final FogEvent event;

  const EventDetailsScreen({
    super.key,
    required this.event,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text(
            'Event Details',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            const SizedBox(height: 16),
            Center(
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: event.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Icon(
                  event.icon,
                  color: event.color,
                  size: 46,
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              event.type,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: event.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  event.category,
                  style: TextStyle(
                    color: event.color,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            _DetailRow(
              icon: Icons.calendar_today_outlined,
              label: 'Date',
              value: event.date,
            ),
            _DetailRow(
              icon: Icons.access_time,
              label: 'Time',
              value: event.time,
            ),
            if (event.durationSeconds != null)
              _DetailRow(
                icon: Icons.timer_outlined,
                label: 'Duration',
                value: '${event.durationSeconds} seconds',
              ),
            const SizedBox(height: 16),
            const Text(
              'These details are sample data for the prototype. Actual device and AI records will be shown after backend integration.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.secondaryText,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ],
        ),
      );
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, color: AppColors.cyan, size: 21),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

String _formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}
