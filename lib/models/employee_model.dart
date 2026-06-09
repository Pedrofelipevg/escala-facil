/// Modelo de funcionário cadastrado pelo gerente.
///
/// Armazenado na coleção 'employees' do Firestore.
library;

import 'package:cloud_firestore/cloud_firestore.dart';

class EmployeeModel {
  final String id;
  final String name;
  final String role; // cargo
  final String phone;
  final String email;
  final String managerId; // UID do gerente que cadastrou
  final DateTime createdAt;

  EmployeeModel({
    required this.id,
    required this.name,
    required this.role,
    required this.phone,
    required this.email,
    required this.managerId,
    required this.createdAt,
  });

  /// Converte o modelo para Map do Firestore.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'role': role,
      'phone': phone,
      'email': email,
      'managerId': managerId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Cria um EmployeeModel a partir de um Map do Firestore.
  factory EmployeeModel.fromMap(Map<String, dynamic> map) {
    return EmployeeModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      role: map['role'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      managerId: map['managerId'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Cria uma cópia com campos alterados.
  EmployeeModel copyWith({
    String? id,
    String? name,
    String? role,
    String? phone,
    String? email,
    String? managerId,
    DateTime? createdAt,
  }) {
    return EmployeeModel(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      managerId: managerId ?? this.managerId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
