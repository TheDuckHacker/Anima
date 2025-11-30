import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:miapp/core/constants/app_colors.dart';
import 'package:miapp/core/constants/app_strings.dart';
import 'package:miapp/models/calendar_entry.dart';
import 'package:miapp/models/emotion_state.dart';
import 'package:miapp/providers/calendar_provider.dart';
import 'package:intl/intl.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedDay = now;
    _selectedDay = now;
  }

  @override
  Widget build(BuildContext context) {
    final calendarEntries = ref.watch(calendarProvider);
    final selectedEntry = ref
        .read(calendarProvider.notifier)
        .getEntryForDate(_selectedDay);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.emotionalCalendar)),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(16),
            child: TableCalendar<CalendarEntry>(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              calendarFormat: _calendarFormat,
              onFormatChanged: (format) {
                setState(() {
                  _calendarFormat = format;
                });
              },
              onDaySelected: (selectedDay, focusedDay) {
                if (!isSameDay(_selectedDay, selectedDay)) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                }
              },
              onPageChanged: (focusedDay) {
                setState(() {
                  _focusedDay = focusedDay;
                });
              },
              calendarStyle: CalendarStyle(
                outsideDaysVisible: false,
                weekendTextStyle: const TextStyle(
                  color: AppColors.primaryPurple,
                ),
                selectedDecoration: const BoxDecoration(
                  color: AppColors.primaryBlue,
                  shape: BoxShape.circle,
                ),
                todayDecoration: const BoxDecoration(
                  color: AppColors.primaryTurquoise,
                  shape: BoxShape.circle,
                ),
                markerDecoration: const BoxDecoration(
                  color: AppColors.emotionStressed,
                  shape: BoxShape.circle,
                ),
                defaultTextStyle: const TextStyle(color: AppColors.textPrimary),
                holidayTextStyle: const TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),
              headerStyle: const HeaderStyle(
                formatButtonVisible: true,
                titleCentered: true,
                formatButtonShowsNext: false,
                formatButtonDecoration: BoxDecoration(
                  color: AppColors.primaryBlue,
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
                formatButtonTextStyle: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
              ),
              eventLoader: (day) {
                return calendarEntries.where((entry) {
                  return isSameDay(
                    DateTime(entry.date.year, entry.date.month, entry.date.day),
                    DateTime(day.year, day.month, day.day),
                  );
                }).toList();
              },
              calendarBuilders: CalendarBuilders(
                markerBuilder: (context, date, events) {
                  if (events.isNotEmpty) {
                    final entry = events.first;
                    return Positioned(
                      bottom: 1,
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 1.5),
                        decoration: BoxDecoration(
                          color:
                              entry.emotionType?.color ?? AppColors.primaryBlue,
                          shape: BoxShape.circle,
                        ),
                        width: 6,
                        height: 6,
                      ),
                    );
                  }
                  return null;
                },
              ),
            ),
          ),
          Expanded(
            child: selectedEntry != null
                ? _buildDayDetails(selectedEntry)
                : _buildEmptyState(),
          ),
        ],
      ),
    );
  }

  Widget _buildDayDetails(CalendarEntry entry) {
    return SingleChildScrollView(
      child: Card(
        margin: const EdgeInsets.all(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat(
                  'EEEE, d \'de\' MMMM \'de\' yyyy',
                  'es',
                ).format(entry.date),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              if (entry.emotionType != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: entry.emotionType!.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Text(
                        entry.emotionType!.icon,
                        style: const TextStyle(fontSize: 32),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        entry.emotionType!.label,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: entry.emotionType!.color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (entry.averageStress != null || entry.averageMood != null) ...[
                Text(
                  'Métricas',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                if (entry.averageStress != null) ...[
                  _buildMetricRow('Estrés promedio', entry.averageStress!),
                  const SizedBox(height: 8),
                ],
                if (entry.averageMood != null) ...[
                  _buildMetricRow('Ánimo promedio', entry.averageMood!),
                  const SizedBox(height: 8),
                ],
              ],
              if (entry.note != null) ...[
                const SizedBox(height: 16),
                Text('Nota', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.lightBlue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    entry.note!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
              if (entry.tags != null && entry.tags!.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Etiquetas',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: entry.tags!.map((tag) {
                    return Chip(
                      label: Text(tag),
                      backgroundColor: AppColors.lightBlue,
                      labelStyle: const TextStyle(fontSize: 12),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricRow(String label, double value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(
          '${(value * 100).toInt()}%',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.primaryBlue,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.calendar_today_outlined,
            size: 64,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 16),
          Text(
            'No hay datos para este día',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
