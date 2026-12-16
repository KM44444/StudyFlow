import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/holiday_model.dart';

class HolidayService {
  Future<List<HolidayModel>> getHolidays(int year) async {
    final url = Uri.https('date.nager.at', '/api/v3/PublicHolidays/$year/EG');

    final response = await http.get(url).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Unable to load holidays');
    }

    final data = jsonDecode(response.body) as List;

    return data
        .map((item) => HolidayModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
