import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/models.dart';
import '../../data/store_service.dart';
import '../../theme.dart';
import '../../widgets/brand.dart';
import '../../widgets/common.dart';
import '../../widgets/skeletons.dart';

class ReportTab extends StatefulWidget {
  const ReportTab({super.key});

  @override
  State<ReportTab> createState() => _ReportTabState();
}

class _ReportTabState extends State<ReportTab> {
  DateTime _day = DateUtils.dateOnly(DateTime.now());

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: 'Select report date',
    );
    if (picked != null) setState(() => _day = picked);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.read<StoreService>();
    return Column(
      children: [
        _dayStrip(),
        Expanded(
          child: ContentWidth(
            child: StreamView<List<Rental>>(
              key: ValueKey(_day),
              create: () => store.rentedOn(_day),
              loading: const TicketSkeleton(),
              builder: (context, rented) => StreamView<List<Rental>>(
                create: () => store.returnedOn(_day),
                loading: const TicketSkeleton(),
                builder: (context, returned) =>
                    _Report(day: _day, rented: rented, returned: returned),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// The last seven days, ending today, with a calendar for anything older.
  Widget _dayStrip() {
    final today = DateUtils.dateOnly(DateTime.now());
    final older = _day.isBefore(DateUtils.addDaysToDate(today, -6));
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.only(left: 16, bottom: 14),
      height: 14 + MediaQuery.textScalerOf(context).scale(62),
      child: Row(
        children: [
          IconButton.filled(
            tooltip: 'Pick another date',
            style: IconButton.styleFrom(
              backgroundColor: older ? AppColors.cobalt : AppColors.tint,
              foregroundColor: older ? Colors.white : AppColors.cobalt,
              fixedSize: const Size(52, double.infinity),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: _pickDay,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ListView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              padding: const EdgeInsets.only(right: 16),
              children: [
                for (var i = 0; i < 7; i++)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: _DayTile(
                      day: DateUtils.addDaysToDate(today, -i),
                      selected: DateUtils.addDaysToDate(today, -i) == _day,
                      onTap: (day) => setState(() => _day = day),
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

class _DayTile extends StatelessWidget {
  const _DayTile({
    required this.day,
    required this.selected,
    required this.onTap,
  });

  final DateTime day;
  final bool selected;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: formatDay(day),
    excludeSemantics: true,
    child: Material(
      color: selected ? AppColors.cobalt : AppColors.canvas,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onTap(day),
        child: SizedBox(
          width: 52,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 4,
            children: [
              Text(
                DateFormat('EEE').format(day),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: selected ? Colors.white : AppColors.muted,
                ),
              ),
              Headline(
                '${day.day}',
                size: 16,
                color: selected ? Colors.white : AppColors.ink,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Report extends StatelessWidget {
  const _Report({
    required this.day,
    required this.rented,
    required this.returned,
  });

  final DateTime day;
  final List<Rental> rented;
  final List<Rental> returned;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final income = roundMoney(rented.fold(0.0, (sum, r) => sum + r.total));
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(formatDate(day), style: text.titleLarge),
        const SizedBox(height: 2),
        Text(
          '${plural(rented.length, 'rental')} worth ${money(income)}, '
          '${plural(returned.length, 'return')}',
          style: text.bodyLarge,
        ),
        ..._section('Rented out', rented, 'No rentals on this date.'),
        ..._section('Returned', returned, 'No returns on this date.'),
      ],
    );
  }

  List<Widget> _section(String title, List<Rental> rentals, String empty) => [
    const SizedBox(height: 28),
    Headline(title, color: AppColors.ink),
    const SizedBox(height: 12),
    if (rentals.isEmpty) Text(empty),
    for (final r in rentals) RentalCard(rental: r, showCustomer: true),
  ];
}
