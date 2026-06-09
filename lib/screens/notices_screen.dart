/// Tela de Avisos.
///
/// Gerente: Pode criar e ver avisos.
/// Funcionário: Apenas vê os avisos.
library;

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/notice_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/notice_card.dart';

class NoticesScreen extends StatefulWidget {
  const NoticesScreen({super.key});

  @override
  State<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends State<NoticesScreen> {
  final _authService = AuthService();
  final _firestoreService = FirestoreService();
  
  UserModel? _currentUser;
  bool _isLoadingUser = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = _authService.currentUser;
    if (user != null) {
      final userData = await _firestoreService.getUser(user.uid);
      if (mounted) {
        setState(() {
          _currentUser = userData;
          _isLoadingUser = false;
        });
      }
    } else {
      if (mounted) {
        setState(() {
          _isLoadingUser = false;
        });
      }
    }
  }

  Future<void> _showCreateNoticeDialog() async {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final messageController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Novo Aviso'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomTextField(
                  controller: titleController,
                  label: 'Título',
                  validator: (val) => validateRequired(val, 'o título'),
                ),
                const SizedBox(height: AppSpacing.md),
                CustomTextField(
                  controller: messageController,
                  label: 'Mensagem',
                  maxLines: 4,
                  validator: (val) => validateRequired(val, 'a mensagem'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar', style: TextStyle(color: AppColors.textHint)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  if (_currentUser == null) return;
                  try {
                    final notice = NoticeModel(
                      id: const Uuid().v4(),
                      title: titleController.text.trim(),
                      message: messageController.text.trim(),
                      managerId: _currentUser!.uid,
                      managerName: _currentUser!.name,
                      createdAt: DateTime.now(),
                    );
                    
                    await _firestoreService.addNotice(notice);
                    if (context.mounted) {
                      Navigator.pop(context);
                      showAppSnackBar(context, 'Aviso criado com sucesso!');
                    }
                  } catch (e) {
                    if (context.mounted) {
                      showAppSnackBar(context, 'Erro ao criar aviso', isError: true);
                    }
                  }
                }
              },
              child: const Text('Publicar'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteNotice(String id) async {
    final confirm = await showConfirmDialog(
      context,
      title: 'Excluir Aviso',
      message: 'Tem certeza que deseja excluir este aviso?',
      confirmText: 'Excluir',
    );

    if (confirm) {
      try {
        await _firestoreService.deleteNotice(id);
        if (mounted) showAppSnackBar(context, 'Aviso excluído.');
      } catch (e) {
        if (mounted) showAppSnackBar(context, 'Erro ao excluir.', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingUser) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Avisos da Equipe')),
        body: const Center(
          child: Text('Erro ao carregar usuário. Tente fazer login novamente.', style: TextStyle(color: AppColors.textSecondary)),
        ),
      );
    }

    final isManager = _currentUser!.isManager;
    final userId = _currentUser!.uid;
    final managerId = _currentUser!.managerId;
    final targetManagerId = isManager ? userId : (managerId.isNotEmpty ? managerId : 'sem_gerente');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Avisos da Equipe'),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: StreamBuilder<List<NoticeModel>>(
          stream: _firestoreService.noticesStream(targetManagerId),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              debugPrint('Erro no stream de avisos: ${snapshot.error}');
              return Center(
                child: Text(
                  'Erro ao carregar avisos.\n${snapshot.error}',
                  style: const TextStyle(color: AppColors.error),
                  textAlign: TextAlign.center,
                ),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final notices = snapshot.data ?? [];

            if (notices.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.campaign_outlined, size: 64, color: AppColors.textHint),
                    SizedBox(height: AppSpacing.md),
                    Text('Nenhum aviso no momento.', style: TextStyle(color: AppColors.textSecondary)),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: notices.length,
              itemBuilder: (context, index) {
                final notice = notices[index];
                return NoticeCard(
                  notice: notice,
                  onDelete: isManager ? () => _deleteNotice(notice.id) : null,
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: isManager 
        ? FloatingActionButton(
            onPressed: _showCreateNoticeDialog,
            child: const Icon(Icons.add_rounded),
          ) 
        : null,
    );
  }
}
