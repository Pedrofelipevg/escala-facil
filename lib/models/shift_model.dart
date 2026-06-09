/// Modelo de turno/escala de trabalho.
///
/// Armazenado na coleção 'shifts' do Firestore.
library;

import 'package:cloud_firestore/cloud_firestore.dart';

class ShiftModel {
  final String id;
  final String employeeId;
  final String employeeName;
  final DateTime date;
  final String startTime; // Formato "HH:mm"
  final String endTime;   // Formato "HH:mm"
  final String observation;
  final String managerId; // UID do gerente que criou
  final DateTime createdAt;

  ShiftModel({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.observation,
    required this.managerId,
    required this.createdAt,
  });

  /// Converte o modelo para Map do Firestore.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'employeeId': employeeId,
      'employeeName': employeeName,
      'date': Timestamp.fromDate(date),
      'startTime': startTime,
      'endTime': endTime,
      'observation': observation,
      'managerId': managerId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Cria um ShiftModel a partir de um Map do Firestore.
  factory ShiftModel.fromMap(Map<String, dynamic> map) {
    return ShiftModel(
      id: map['id'] ?? '',
      employeeId: map['employeeId'] ?? '',
      employeeName: map['employeeName'] ?? '',
      date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      startTime: map['startTime'] ?? '',
      endTime: map['endTime'] ?? '',
      observation: map['observation'] ?? '',
      managerId: map['managerId'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Cria uma cópia com campos alterados.
  ShiftModel copyWith({
    String? id,
    String? employeeId,
    String? employeeName,
    DateTime? date,
    String? startTime,
    String? endTime,
    String? observation,
    String? managerId,
    DateTime? createdAt,
  }) {
    return ShiftModel(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      employeeName: employeeName ?? this.employeeName,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      observation: observation ?? this.observation,
      managerId: managerId ?? this.managerId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
