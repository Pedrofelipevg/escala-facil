/// Serviço de acesso ao Cloud Firestore.
///
/// Gerencia CRUD de usuários, funcionários, escalas, pedidos de folga e avisos.
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/employee_model.dart';
import '../models/shift_model.dart';
import '../models/time_off_request_model.dart';
import '../models/notice_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ──────────────────────────────────────────────
  // Coleções
  // ──────────────────────────────────────────────

  CollectionReference get _usersCol => _db.collection('users');
  CollectionReference get _employeesCol => _db.collection('employees');
  CollectionReference get _shiftsCol => _db.collection('shifts');
  CollectionReference get _timeOffCol => _db.collection('timeOffRequests');
  CollectionReference get _noticesCol => _db.collection('notices');

  // ──────────────────────────────────────────────
  // Usuários
  // ──────────────────────────────────────────────

  /// Salva os dados do usuário no Firestore.
  Future<void> saveUser(UserModel user) async {
    await _usersCol.doc(user.uid).set(user.toMap());
  }

  /// Busca os dados do usuário pelo UID.
  Future<UserModel?> getUser(String uid) async {
    final doc = await _usersCol.doc(uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data() as Map<String, dynamic>);
    }
    return null;
  }

  /// Stream dos dados do usuário em tempo real.
  Stream<UserModel?> userStream(String uid) {
    return _usersCol.doc(uid).snapshots().map((doc) {
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    });
  }

  // ──────────────────────────────────────────────
  // Funcionários
  // ──────────────────────────────────────────────

  /// Adiciona um funcionário.
  Future<void> addEmployee(EmployeeModel employee) async {
    await _employeesCol.doc(employee.id).set(employee.toMap());
  }

  /// Atualiza um funcionário.
  Future<void> updateEmployee(EmployeeModel employee) async {
    await _employeesCol.doc(employee.id).update(employee.toMap());
  }

  /// Exclui um funcionário.
  Future<void> deleteEmployee(String id) async {
    await _employeesCol.doc(id).delete();
  }

  /// Stream de funcionários do gerente (em tempo real).
  Stream<List<EmployeeModel>> employeesStream(String managerId) {
    return _employeesCol
        .where('managerId', isEqualTo: managerId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) =>
              EmployeeModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
      list.sort((a, b) => a.name.compareTo(b.name));
      return list;
    });
  }

  /// Busca lista de funcionários do gerente (uma vez).
  Future<List<EmployeeModel>> getEmployees(String managerId) async {
    final snapshot = await _employeesCol
        .where('managerId', isEqualTo: managerId)
        .get();
    final list = snapshot.docs
        .map((doc) =>
            EmployeeModel.fromMap(doc.data() as Map<String, dynamic>))
        .toList();
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  /// Busca um funcionário pelo email. Usado no registro.
  Future<EmployeeModel?> getEmployeeByEmail(String email) async {
    final snapshot = await _employeesCol
        .where('email', isEqualTo: email)
        .limit(1)
        .get();
    
    if (snapshot.docs.isNotEmpty) {
      return EmployeeModel.fromMap(snapshot.docs.first.data() as Map<String, dynamic>);
    }
    return null;
  }

  // ──────────────────────────────────────────────
  // Escalas / Turnos
  // ──────────────────────────────────────────────

  /// Adiciona uma escala.
  Future<void> addShift(ShiftModel shift) async {
    await _shiftsCol.doc(shift.id).set(shift.toMap());
  }

  /// Exclui uma escala.
  Future<void> deleteShift(String id) async {
    await _shiftsCol.doc(id).delete();
  }

  /// Stream de todas as escalas do gerente.
  Stream<List<ShiftModel>> shiftsStream(String managerId) {
    return _shiftsCol
        .where('managerId', isEqualTo: managerId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) =>
              ShiftModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
      list.sort((a, b) => a.date.compareTo(b.date));
      return list;
    });
  }

  /// Stream de escalas de um funcionário específico (pelo email).
  Stream<List<ShiftModel>> myShiftsStream(String employeeEmail) {
    return _shiftsCol
        .where('employeeId', isEqualTo: employeeEmail)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) =>
              ShiftModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
      list.sort((a, b) => a.date.compareTo(b.date));
      return list;
    });
  }

  /// Conta total de escalas do gerente.
  Future<int> countShifts(String managerId) async {
    final snapshot = await _shiftsCol
        .where('managerId', isEqualTo: managerId)
        .count()
        .get();
    return snapshot.count ?? 0;
  }

  // ──────────────────────────────────────────────
  // Pedidos de Folga
  // ──────────────────────────────────────────────

  /// Cria um pedido de folga.
  Future<void> addTimeOffRequest(TimeOffRequestModel request) async {
    await _timeOffCol.doc(request.id).set(request.toMap());
  }

  /// Atualiza o status de um pedido de folga.
  Future<void> updateTimeOffStatus(String id, String status) async {
    await _timeOffCol.doc(id).update({'status': status});
  }

  /// Stream de pedidos de folga para o gerente.
  Stream<List<TimeOffRequestModel>> timeOffRequestsStream(String managerId) {
    return _timeOffCol
        .where('managerId', isEqualTo: managerId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) => TimeOffRequestModel.fromMap(
              doc.data() as Map<String, dynamic>))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  /// Stream de pedidos de folga do funcionário.
  Stream<List<TimeOffRequestModel>> myTimeOffRequestsStream(
      String employeeId) {
    return _timeOffCol
        .where('employeeId', isEqualTo: employeeId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) => TimeOffRequestModel.fromMap(
              doc.data() as Map<String, dynamic>))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  /// Conta pedidos pendentes do gerente.
  Future<int> countPendingTimeOff(String managerId) async {
    final snapshot = await _timeOffCol
        .where('managerId', isEqualTo: managerId)
        .where('status', isEqualTo: 'pendente')
        .count()
        .get();
    return snapshot.count ?? 0;
  }

  // ──────────────────────────────────────────────
  // Avisos
  // ──────────────────────────────────────────────

  /// Cria um aviso.
  Future<void> addNotice(NoticeModel notice) async {
    await _noticesCol.doc(notice.id).set(notice.toMap());
  }

  /// Exclui um aviso.
  Future<void> deleteNotice(String id) async {
    await _noticesCol.doc(id).delete();
  }

  /// Stream de avisos do gerente (ou todos os avisos para funcionários).
  Stream<List<NoticeModel>> noticesStream(String managerId) {
    return _noticesCol
        .where('managerId', isEqualTo: managerId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) =>
              NoticeModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  /// Stream de todos os avisos (para funcionários que precisam ver avisos do gerente).
  Stream<List<NoticeModel>> allNoticesStream() {
    return _noticesCol
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) =>
              NoticeModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }
}
