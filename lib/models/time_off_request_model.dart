/// Modelo de pedido de folga.
///
/// Armazenado na coleção 'timeOffRequests' do Firestore.
/// Status pode ser: 'pendente', 'aprovado' ou 'recusado'.
library;

import 'package:cloud_firestore/cloud_firestore.dart';

class TimeOffRequestModel {
  final String id;
  final String employeeId;   // UID do funcionário que solicitou
  final String employeeName;
  final DateTime date;        // Data da folga solicitada
  final String reason;        // Motivo da folga
  final String status;        // 'pendente', 'aprovado' ou 'recusado'
  final String managerId;     // UID do gerente (para filtrar)
  final DateTime createdAt;

  TimeOffRequestModel({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.date,
    required this.reason,
    required this.status,
    required this.managerId,
    required this.createdAt,
  });

  /// Verifica se está pendente.
  bool get isPending => status == 'pendente';

  /// Verifica se foi aprovado.
  bool get isApproved => status == 'aprovado';

  /// Verifica se foi recusado.
  bool get isDenied => status == 'recusado';

  /// Converte o modelo para Map do Firestore.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'employeeId': employeeId,
      'employeeName': employeeName,
      'date': Timestamp.fromDate(date),
      'reason': reason,
      'status': status,
      'managerId': managerId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Cria um TimeOffRequestModel a partir de um Map do Firestore.
  factory TimeOffRequestModel.fromMap(Map<String, dynamic> map) {
    return TimeOffRequestModel(
      id: map['id'] ?? '',
      employeeId: map['employeeId'] ?? '',
      employeeName: map['employeeName'] ?? '',
      date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      reason: map['reason'] ?? '',
      status: map['status'] ?? 'pendente',
      managerId: map['managerId'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Cria uma cópia com campos alterados.
  TimeOffRequestModel copyWith({
    String? id,
    String? employeeId,
    String? employeeName,
    DateTime? date,
    String? reason,
    String? status,
    String? managerId,
    DateTime? createdAt,
  }) {
    return TimeOffRequestModel(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      employeeName: employeeName ?? this.employeeName,
      date: date ?? this.date,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      managerId: managerId ?? this.managerId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
