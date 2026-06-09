/// Modelo do usuário do sistema.
///
/// Armazenado na coleção 'users' do Firestore.
/// O tipo pode ser 'gerente' ou 'funcionario'.
library;

import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String type; // 'gerente' ou 'funcionario'
  final String managerId; // Opcional, o ID do gerente (se for funcionário)
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.type,
    this.managerId = '',
    required this.createdAt,
  });

  /// Verifica se o usuário é gerente.
  bool get isManager => type == 'gerente';

  /// Verifica se o usuário é funcionário.
  bool get isEmployee => type == 'funcionario';

  /// Converte o modelo para um Map para salvar no Firestore.
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'type': type,
      'managerId': managerId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Cria um UserModel a partir de um Map do Firestore.
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      type: map['type'] ?? 'funcionario',
      managerId: map['managerId'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Cria uma cópia com campos alterados.
  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? type,
    String? managerId,
    DateTime? createdAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      type: type ?? this.type,
      managerId: managerId ?? this.managerId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
