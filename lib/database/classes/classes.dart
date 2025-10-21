import '../../common/widgets/package/select_date_widget.dart';

class DPatient {
  final int id;
  final String name;
  String? userImagePath;
  int? age;
  String? gender;
  String? contact;
  double? totalCost;
  String? note;
  final PickAppointmentController? nextAppointment;

  DPatient(
      {required this.id,
      required this.name,
      this.userImagePath = '',
      this.age,
      this.gender,
      this.contact,
      this.totalCost,
      this.note,
      this.nextAppointment});
}

class DAppointment {
  final int id;
  PickAppointmentController date;
  final String? note;
  final int patientId;
  final String patientName; // Add this field

  DateTime getDateAsDateTime() {
    return DateTime(int.parse(date.year), int.parse(date.month), int.parse(date.day));
  }

  DAppointment({
    required this.id,
    required this.date,
    this.note,
    required this.patientId,
    required this.patientName, // Add it to the constructor
  });
}

class DPayment {
  final int id;
  final String date;
  final double amount;
  final int patientId;

  DPayment({
    required this.id,
    required this.date,
    required this.amount,
    required this.patientId,
  });
}

class DMedicalCondition {
  final int id;
  final String stateName;
  final int toothRank;
  final String? description;

  DMedicalCondition({
    required this.id,
    required this.stateName,
    required this.toothRank,
    this.description,
  });
}

class DStaticState {
  final int id;
  final String name;
  final String description;
  final String colorCode;

  DStaticState({
    required this.id,
    required this.name,
    required this.description,
    required this.colorCode,
  });
}
