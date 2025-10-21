import 'dart:io';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:dentist_manager/common/widgets/package/select_date_widget.dart';
import 'package:get/get.dart';
import 'package:path/path.dart';

import 'package:path_provider/path_provider.dart';
import '../../screens/patient_show/patient_show_controller.dart';
import '../classes/classes.dart';
import 'DataBaseCenter.dart';

class DataBaseConductor {
  final Database _db;

  DataBaseConductor(this._db);

  // 1 - Add a new patient
  Future<int> addNewPatient({
    required String name,
    int? age,
    String? gender,
    String? contact,
    double? totalCost,
    String? note,
    String? userImagePath,
    List<String>? medicalImages,
  }) async {
    String removeExtraWhitespace(String text) {
      // Remove leading and trailing whitespace
      text = text.trim();
      // Replace multiple spaces with a single space
      text = text.replaceAll(RegExp(r'\s+'), ' ');
      return text;
    }

    name = removeExtraWhitespace(name);
    print('the name which will  be saved is($name)');
    int patientId = await _db.insert('patient', {
      'name': name,
      'age': age,
      'gender': gender,
      'contact': contact,
      'total_cost': totalCost ?? '0',
      'note': note,
      'user_image_path': userImagePath,
    });

    if (medicalImages != null) {
      for (String imagePath in medicalImages) {
        await _db.insert('medical_image', {
          'patient_id': patientId,
          'image_path': imagePath,
        });
      }
    }

    return patientId;
  }

  // 2 - Get all patients
  Future<List<DPatient>> getAllPatients() async {
    final patientsData = await _db.query('patient');
    return patientsData
        .map((e) => DPatient(
              id: e['id'] as int,
              name: e['name'] as String,
              userImagePath: '',
              //e['user_image_path'] as String,
              age: e['age'] as int?,
              gender: e['gender'] as String?,
              contact: e['contact'] as String?,
              totalCost: e['total_cost'] as double?,
              note: e['note'] as String?,
            ))
        .toList();
  }

  // 3 - Get patient appointments
  Future<List<DAppointment>> getPatientAppointments(int patientId) async {
    final appointmentData =
        await _db.query('appointment', where: 'patient_id = ?', whereArgs: [patientId]);

    return appointmentData
        .map((e) => DAppointment(
            id: e['id'] as int,
            date: PickAppointmentController.setValue(e['date'].toString()),
            note: e['note'] as String?,
            patientId: e['patient_id'] as int,
            patientName: 'you leave it null'))
        .toList();
  }

  // 4 - Get patient payments
  Future<List<DPayment>> getPatientPayments(int patientId) async {
    final paymentData = await _db.query('payment', where: 'patient_id = ?', whereArgs: [patientId]);

    return paymentData
        .map((e) => DPayment(
              id: e['id'] as int,
              date: e['date'] as String,
              amount: e['amount'] as double,
              patientId: e['patient_id'] as int,
            ))
        .toList();
  }

  // 5 - Get patient medical images
  Future<List<String>> getPatientMedicalImages(int patientId) async {
    final imageData =
        await _db.query('medical_image', where: 'patient_id = ?', whereArgs: [patientId]);

    return imageData.map((e) => e['image_path'] as String).toList();
  }

  Future<String> getPatientNameBaseOnId(int patientId) async {
    final patientData =
        await _db.query('patient', where: 'id = ?', whereArgs: [patientId], limit: 1);
    final e = patientData.first;
    return e['name'] as String;
  }

  // 6 - Get patient basic info
  Future<DPatient> getPatientBasicInfo(int patientId) async {
    final patientData =
        await _db.query('patient', where: 'id = ?', whereArgs: [patientId], limit: 1);
    final e = patientData.first;

    return DPatient(
      id: e['id'] as int,
      name: e['name'] as String,
      userImagePath: e['user_image_path'] as String,
      age: e['age'] as int?,
      gender: e['gender'] as String?,
      contact: e['contact'] as String?,
      totalCost: e['total_cost'] as double?,
      note: e['note'] as String?,
    );
  }

  // 7 - Get patient medical conditions
  Future<List<DMedicalCondition>> getPatientMedicalCondition(int patientId) async {
    final conditionData = await _db.rawQuery('''
      SELECT mc.id, ss.name AS state_name, mc.tooth_rank, mc.description
      FROM medical_condition mc
      INNER JOIN static_states ss ON mc.state_id = ss.id
      WHERE mc.patient_id = ?
    ''', [patientId]);

    return conditionData
        .map((e) => DMedicalCondition(
              id: e['id'] as int,
              stateName: e['state_name'] as String,
              toothRank: e['tooth_rank'] as int,
              description: e['description'] as String?,
            ))
        .toList();
  }

  // 8 - Update medical condition
  Future<int> updateMedicalCondition(int conditionId, String newDescription) async {
    return await _db.update('medical_condition', {'description': newDescription},
        where: 'id = ?', whereArgs: [conditionId]);
  }

  Future<bool> updatePatientInformation({
    required int id,
    int? age,
    String? contact,
    double? totalCost,
    String? name,
    String? gender,
    String? note,
    String? userImagePath,
    String? nextAppointment,
  }) async {
    // Create a map to hold the values to update
    final updatedData = <String, dynamic>{};

    // Add only the fields that are provided
    if (age != null) updatedData['age'] = age;
    if (contact != null) updatedData['contact'] = contact;
    if (totalCost != null) updatedData['total_cost'] = totalCost;
    if (name != null) updatedData['name'] = name;
    if (gender != null) updatedData['gender'] = gender;
    if (note != null) updatedData['note'] = note;
    if (userImagePath != null) updatedData['user_image_path'] = userImagePath;
    if (nextAppointment != null) updatedData['next_appointment'] = nextAppointment;

    // Ensure there's something to update
    if (updatedData.isEmpty) {
      print('No data to update');
      return false;
    }

    // Perform the update query
    final rowsAffected = await _db.update(
      'patient',
      updatedData,
      where: 'id = ?',
      whereArgs: [id],
    );

    return rowsAffected > 0; // Return true if any rows were updated
  }

  // 9 - Add a new patient session
  Future<void> addNewPatientSession({
    required int patientId,
    double? amount,
    String? currentAppointmentNote,
    String? nextAppointmentDate,
    String? date,
  }) async {
    String sessionDate =
        date ?? PickAppointmentController.setValue(DateTime.now().toString()).getDateInMyForm();
    // Add payment if amount is provided
    if (amount != null) {
      print('the amount of money are not null and it is $amount ');
      await _db.insert('payment', {
        'date': sessionDate,
        'amount': amount,
        'patient_id': patientId,
      });
    }

    // Add new appointment
    await _db.insert('appointment',
        {'date': sessionDate, 'patient_id': patientId, 'note': currentAppointmentNote});

    //edit the line below (bug)
    if (currentAppointmentNote != 'appointment') {
      await _db.delete('appointment',
          where: 'patient_id = ? AND note = ?', whereArgs: [patientId, "appointment"]);
    }
  }

  Future<void> addToTotalCost(int id, double amount) async {
    // Get the current total cost for the patient with the given ID
    final List<Map<String, dynamic>> patientData = await _db.query(
      'patient',
      columns: ['total_cost'],
      where: 'id = ?',
      whereArgs: [id],
    );

    if (patientData.isNotEmpty) {
      // Retrieve the current total cost
      double currentCost = patientData[0]['total_cost'] ?? 0.0;

      // Add the specified amount to the current total cost
      double newTotalCost = currentCost + amount;

      // Update the total cost in the database
      await _db.update(
        'patient',
        {'total_cost': newTotalCost},
        where: 'id = ?',
        whereArgs: [id],
      );
    } else {
      throw Exception('Patient with id $id not found');
    }
  }

  // 10 - Get active static states
  Future<List<DStaticState>> getStaticStates() async {
    final stateData = await _db.query('static_states', where: 'active = 1');

    return stateData
        .map((e) => DStaticState(
              id: e['id'] as int,
              name: e['name'] as String,
              description: e['description'] as String,
              colorCode: e['color_code'] as String,
            ))
        .toList();
  }

  // 11 - Add a new static state
  Future<int> addNewStaticState(String name, String description, String colorCode) async {
    print('the medication state name $name , while the description is $description ');

    return await _db.insert('static_states', {
      'name': name,
      'description': description,
      'active': '1',
      'color_code': colorCode,
    });
  }

  // 12 - Delete a static state (mark as inactive)
  Future<int> deleteStaticState(int stateId) async {
    return await _db.update('static_states', {'active': false},
        where: 'id = ?', whereArgs: [stateId]);
  }

  // 13 - Get undone appointments (from today and future)
  Future<List<DAppointment>> getUndoneAppointments() async {
    final now = DateTime.now().toString();
    final appointmentData = await _db.query('appointment', where: 'date >= ?', whereArgs: [now]);

    return appointmentData
        .map((e) => DAppointment(
            id: e['id'] as int,
            date: PickAppointmentController.setValue(e['date'].toString()),
            note: e['note'] as String?,
            patientId: e['patient_id'] as int,
            patientName: 'you set it as null'))
        .toList();
  }

  // 14 - Get all appointments
  Future<List<DAppointment>> getAllAppointments() async {
    const query = '''
    SELECT appointment.id, appointment.date, appointment.note, appointment.patient_id, patient.name
    FROM appointment
    INNER JOIN patient ON appointment.patient_id = patient.id
  ''';

    final appointmentData = await _db.rawQuery(query);

    return appointmentData
        .map((e) => DAppointment(
              id: e['id'] as int,
              date: PickAppointmentController.setValue(e['date'].toString()),
              note: e['note'] as String?,
              patientId: e['patient_id'] as int,
              patientName: e['name'] as String, // Extract patient's name
            ))
        .toList();
  }

  // 15 - Edit an appointment
  Future<int> editAppointment(int appointmentId, String newDate) async {
    return await _db.update('appointment', {'date': newDate},
        where: 'id = ?', whereArgs: [appointmentId]);
  }

  // 16 - Delete a patient and related records
  Future<void> deletePatient(int patientId) async {
    await _db.delete('patient', where: 'id = ?', whereArgs: [patientId]);
    await _db.delete('appointment', where: 'patient_id = ?', whereArgs: [patientId]);
    await _db.delete('payment', where: 'patient_id = ?', whereArgs: [patientId]);
    await _db.delete('medical_image', where: 'patient_id = ?', whereArgs: [patientId]);
    await _db.delete('medical_condition', where: 'patient_id = ?', whereArgs: [patientId]);
  }

  // 17 - Edit a patient
  Future<int> editPatient({
    required int patientId,
    required String name,
    int? age,
    String? gender,
    String? contact,
    double? totalCost,
    String? note,
    String? userImagePath,
  }) async {
    return await _db.update(
        'patient',
        {
          'name': name,
          'age': age,
          'gender': gender,
          'contact': contact,
          'total_cost': totalCost,
          'note': note,
          'user_image_path': userImagePath,
        },
        where: 'id = ?',
        whereArgs: [patientId]);
  }

  // 18 - Delete an appointment
  Future<int> deleteAppointment(int appointmentId) async {
    return await _db.delete('appointment', where: 'id = ?', whereArgs: [appointmentId]);
  }

  // 19 - Delete a payment
  Future<int> deletePayment(int paymentId) async {
    return await _db.delete('payment', where: 'id = ?', whereArgs: [paymentId]);
  }

  // 20 - Delete a medical image
  Future<int> deleteMedicalImage(int imageId) async {
    return await _db.delete('medical_image', where: 'id = ?', whereArgs: [imageId]);
  }

  //
  Future<int> deleteMedicalCondition(int medicalStateId) async {
    print('the id is $medicalStateId');
    print('i will delete medical condition which have id = ($medicalStateId)');
    await _db.delete('medical_condition', where: 'id = ?', whereArgs: [medicalStateId]);
    return 0;
    // return await _db.delete('medical_condition', where: 'id = ?', whereArgs: [medicalStateId]);
  }

  // 21 - Edit a payment
  Future<int> editPayment(int paymentId, double newAmount) async {
    return await _db.update('payment', {'amount': newAmount},
        where: 'id = ?', whereArgs: [paymentId]);
  }

  // 22 - Edit a static state
  Future<int> editStaticState(int stateId, String newName, String? newDescription) async {
    return await _db.update(
        'static_states',
        {
          'name': newName,
          'description': newDescription,
        },
        where: 'id = ?',
        whereArgs: [stateId]);
  }

  Future<int> insertOrUpdateMedicalCondition(
    int patientId,
    int staticStateId,
    int toothRank,
    String description,
  ) async {
    final db = await DataBaseCenter().database;

    // Check if the medical condition already exists
    final List<Map<String, dynamic>> existingConditions = await db.query(
      'medical_condition',
      where: 'patient_id = ? AND state_id = ? AND tooth_rank = ?',
      whereArgs: [patientId, staticStateId, toothRank],
    );

    if (existingConditions.isNotEmpty) {
      // If a condition is found, update the description
      await db.update(
        'medical_condition',
        {'description': description},
        where: 'patient_id = ? AND state_id = ? AND tooth_rank = ?',
        whereArgs: [patientId, staticStateId, toothRank],
      );

      // Return the id of the existing condition
      return existingConditions.first['id'];
    } else {
      // If no condition is found, insert a new medical condition
      int newId = await db.insert(
        'medical_condition',
        {
          'patient_id': patientId,
          'state_id': staticStateId,
          'tooth_rank': toothRank,
          'description': description,
        },
      );

      // Return the id of the newly inserted condition
      return newId;
    }
  }

  ///backup and format functions
  Future<void> deleteAllData() async {
    final db = await DataBaseCenter().database;

    // Delete data from each table
    await db.delete('patient');
    await db.delete('appointment');
    await db.delete('payment');
    await db.delete('static_states');
    await db.delete('medical_condition');
    await db.delete('medical_image');
    await db.delete('tooth_color');
    await db.delete('colors');
  }

  Future<void> updatePatientSpecialNote(int patientId, String newNote) async {
    final db = await DataBaseCenter().database;

    // Update the patient's note where the id matches
    int count = await db.update(
      'patient', // Table name
      {'note': newNote}, // Set new note value
      where: 'id = ?', // Condition to identify the patient
      whereArgs: [patientId], // Argument for condition
    );

    if (count > 0) {
      print('Patient special note updated successfully.');
    } else {
      print('Failed to update patient note. Patient not found.');
    }
  }

  Future<int?> getPatientIdBaseOnName(String name) async {
    final db = await DataBaseCenter().database;

    // Query the patient table to get the id based on the name
    final result = await db.query(
      'patient', // Table name
      columns: ['id'], // Column to retrieve
      where: 'name = ?', // Condition to search for name
      whereArgs: [name], // Argument for the condition
      limit: 1, // Limit to get only the first match
    );

    if (result.isNotEmpty) {
      return result.first['id'] as int; // Return the id if found
    } else {
      print('No patient found with the name $name.');
      return null; // Return null if not found
    }
  }

  Future<String?> getNextAppointment(int patientId) async {
    final patientData =
        await _db.query('patient', where: 'id = ?', whereArgs: [patientId], limit: 1);
    final e = patientData.first;
    String? value;
    try {
      value = e['next_appointment'] as String;
    } catch (e) {
      value = "error in db";
    }

    return value;
  }

  /////////////////////////
  Future<void> backupDatabase(String backupPath) async {
    try {
      String dbPath = join(await getDatabasesPath(), 'my_database.db');
      File dbFile = File(dbPath);
      File backupFile = File(backupPath);

      if (await dbFile.exists()) {
        await dbFile.copy(backupPath);
        print('Database backed up to: $backupPath');
      } else {
        print('No database found to back up.');
      }
    } catch (e) {
      print('Backup failed: $e');
    }
  }

  Future<void> restoreDatabase(String backupPath) async {
    try {
      String dbPath = join(await getDatabasesPath(), 'my_database.db');
      File backupFile = File(backupPath);
      File dbFile = File(dbPath);

      if (await backupFile.exists()) {
        await deleteDatabase(dbPath);
        await backupFile.copy(dbPath);
        print('Database restored from: $backupPath');
      } else {
        print('No backup file found at: $backupPath');
      }
    } catch (e) {
      print('Restore failed: $e');
    }
  }

  // CRUD Operations for 'tooth_color'
  Future<int> addToothColor(int colorId, int patientId, int toothRank) async {
    List<ToothSpecialColor> allToothSpecialCase = await getToothColors(patientId);
    for (var item in allToothSpecialCase) {
      if (item.toothRank == toothRank) {
        await deleteToothColor(item.id);
      }
    }

    return await _db.insert('tooth_color', {
      'color_id': colorId,
      'patient_id': patientId,
      'tooth_rank': toothRank,
    });
  }

  Future<List<ToothSpecialColor>> getToothColors(int patientId) async {
    final List<Map<String, dynamic>> rows = await _db.query(
      'tooth_color',
      where: 'patient_id = ?',
      whereArgs: [patientId],
    );

    return rows
        .map((row) =>
            ToothSpecialColor(row['id'] as int, row['tooth_rank'] as int, row['color_id'] as int))
        .toList();
  }

  Future<int> updateToothColor(int id, int colorId, int patientId, int toothRank) async {
    return await _db.update(
      'tooth_color',
      {'color_id': colorId, 'patient_id': patientId, 'tooth_rank': toothRank},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteToothColor(int id) async {
    return await _db.delete('tooth_color', where: 'id = ?', whereArgs: [id]);
  }

  // CRUD Operations for 'colors'
  Future<int> addColor(String colorCode, String description) async {
    return await _db.insert('colors', {
      'color_code': colorCode,
      'description': description,
    });
  }

  Future<List<ColorInfo>> getColors() async {
    final List<Map<String, dynamic>> colorMaps = await _db.query('colors');

    return colorMaps
        .map((map) => ColorInfo(
              map['id'],
              map['description'] ?? '',
              map['color_code'] ?? '',
            ))
        .toList();
  }

  Future<int> updateColor(int id, String colorCode, String description) async {
    return await _db.update(
      'colors',
      {'color_code': colorCode, 'description': description},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteColor(int id) async {
    await _db.delete(
      'tooth_color',
      where: 'color_id = ?',
      whereArgs: [id],
    );
    return await _db.delete('colors', where: 'id = ?', whereArgs: [id]);
  }
}
