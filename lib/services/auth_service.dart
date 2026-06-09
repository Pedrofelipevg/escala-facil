/// Serviço de autenticação Firebase.
///
/// Encapsula login, cadastro, logout e monitoramento de estado.
library;

import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Retorna o usuário autenticado atual, ou null.
  User? get currentUser => _auth.currentUser;

  /// Stream que emite mudanças no estado de autenticação.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Faz login com e-mail e senha.
  ///
  /// Retorna o [UserCredential] em caso de sucesso.
  /// Lança [FirebaseAuthException] em caso de erro.
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// Cria um novo usuário com e-mail e senha.
  ///
  /// Retorna o [UserCredential] em caso de sucesso.
  Future<UserCredential> register({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// Faz logout do usuário atual.
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Converte erros do Firebase Auth em mensagens amigáveis em português.
  String _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Usuário não encontrado. Verifique o e-mail.';
      case 'wrong-password':
        return 'Senha incorreta. Tente novamente.';
      case 'email-already-in-use':
        return 'Este e-mail já está cadastrado.';
      case 'weak-password':
        return 'A senha é muito fraca. Use pelo menos 6 caracteres.';
      case 'invalid-email':
        return 'E-mail inválido.';
      case 'too-many-requests':
        return 'Muitas tentativas. Aguarde alguns minutos.';
      case 'network-request-failed':
        return 'Erro de conexão. Verifique sua internet.';
      default:
        return 'Erro de autenticação: ${e.message}';
    }
  }
}
