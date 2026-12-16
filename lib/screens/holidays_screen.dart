import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/holiday_model.dart';
import '../services/holiday_service.dart';

class HolidaysScreen extends StatefulWidget {
  const HolidaysScreen({super.key});

  @override
  State<HolidaysScreen> createState() => _HolidaysScreenState();
}

class _HolidaysScreenState extends State<HolidaysScreen> {
  late Future<List<HolidayModel>> _holidays;

  int _year = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _loadHolidays();
  }

  void _loadHolidays() {
    _holidays = HolidayService().getHolidays(_year);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Public Holidays'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(_loadHolidays);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: DropdownButton<int>(
              value: _year,
              items:
                  List.generate(
                    5,
                    (index) => DateTime.now().year - 2 + index,
                  ).map((year) {
                    return DropdownMenuItem(value: year, child: Text('$year'));
                  }).toList(),
              onChanged: (year) {
                if (year == null) return;

                setState(() {
                  _year = year;
                  _loadHolidays();
                });
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<List<HolidayModel>>(
              future: _holidays,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Unable to load holidays.'),
                        TextButton(
                          onPressed: () {
                            setState(_loadHolidays);
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                final holidays = snapshot.data ?? [];

                if (holidays.isEmpty) {
                  return const Center(child: Text('No holidays found.'));
                }

                return ListView.builder(
                  itemCount: holidays.length,
                  itemBuilder: (context, index) {
                    final holiday = holidays[index];

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: const Icon(Icons.event_available),
                        title: Text(holiday.name),
                        subtitle: Text(
                          DateFormat('dd MMM yyyy').format(holiday.date),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
