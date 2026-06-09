/// Modelo de aviso para a equipe.
///
/// Armazenado na coleção 'notices' do Firestore.
library;

import 'package:cloud_firestore/cloud_firestore.dart';

class NoticeModel {
  final String id;
  final String title;
  final String message;
  final String managerId;    // UID do gerente que criou
  final String managerName;  // Nome do gerente para exibição
  final DateTime createdAt;

  NoticeModel({
    required this.id,
    required this.title,
    required this.message,
    required this.managerId,
    required this.managerName,
    required this.createdAt,
  });

  /// Converte o modelo para Map do Firestore.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'managerId': managerId,
      'managerName': managerName,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Cria um NoticeModel a partir de um Map do Firestore.
  factory NoticeModel.fromMap(Map<String, dynamic> map) {
    return NoticeModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      managerId: map['managerId'] ?? '',
      managerName: map['managerName'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Cria uma cópia com campos alterados.
  NoticeModel copyWith({
    String? id,
    String? title,
    String? message,
    String? managerId,
    String? managerName,
    DateTime? createdAt,
  }) {
    return NoticeModel(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      managerId: managerId ?? this.managerId,
      managerName: managerName ?? this.managerName,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
