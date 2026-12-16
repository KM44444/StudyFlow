class HolidayModel {
  final String name;
  final String localName;
  final DateTime date;

  const HolidayModel({
    required this.name,
    required this.localName,
    required this.date,
  });

  factory HolidayModel.fromJson(Map<String, dynamic> json) {
    return HolidayModel(
      name: json['name'] as String,
      localName: json['localName'] as String,
      date: DateTime.parse(json['date'] as String),
    );
  }
}
