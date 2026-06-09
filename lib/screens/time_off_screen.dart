/// Tela de Pedidos de Folga.
///
/// Funcionário: Pode solicitar folga e ver status dos seus pedidos.
/// Gerente: Vê lista de pedidos pendentes e pode aprovar ou recusar.
library;

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/time_off_request_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/custom_text_field.dart';

class TimeOffScreen extends StatefulWidget {
  const TimeOffScreen({super.key});

  @override
  State<TimeOffScreen> createState() => _TimeOffScreenState();
}

class _TimeOffScreenState extends State<TimeOffScreen> {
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

  Future<void> _showRequestDialog() async {
    final formKey = GlobalKey<FormState>();
    final reasonController = TextEditingController();
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Solicitar Folga'),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Data desejada', style: TextStyle(color: AppColors.textPrimary)),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                          selectableDayPredicate: (DateTime val) {
                            return val.weekday != DateTime.sunday; // Domingo já é folga
                          },
                        );
                        if (picked != null) {
                          setStateDialog(() => selectedDate = picked);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(formatDateWithDay(selectedDate)),
                            const Icon(Icons.calendar_today, size: 18),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    CustomTextField(
                      controller: reasonController,
                      label: 'Motivo',
                      validator: (val) => validateRequired(val, 'o motivo'),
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
                      try {
                        final request = TimeOffRequestModel(
                          id: const Uuid().v4(),
                          employeeId: _currentUser!.uid,
                          employeeName: _currentUser!.name,
                          date: selectedDate,
                          reason: reasonController.text.trim(),
                          status: 'pendente',
                          managerId: _currentUser!.managerId,
                          createdAt: DateTime.now(),
                        );
                        
                        await _firestoreService.addTimeOffRequest(request);
                        if (context.mounted) {
                          Navigator.pop(context);
                          showAppSnackBar(context, 'Folga solicitada!');
                        }
                      } catch (e) {
                        if (context.mounted) {
                          showAppSnackBar(context, 'Erro ao solicitar folga', isError: true);
                        }
                      }
                    }
                  },
                  child: const Text('Solicitar'),
                ),
              ],
            );
          }
        );
      },
    );
  }

  Future<void> _updateStatus(String id, String status) async {
    try {
      await _firestoreService.updateTimeOffStatus(id, status);
      if (mounted) showAppSnackBar(context, 'Status atualizado!');
    } catch (e) {
      if (mounted) showAppSnackBar(context, 'Erro ao atualizar', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingUser) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Folgas')),
        body: const Center(
          child: Text('Erro ao carregar os dados do usuário. Tente sair e entrar novamente.', style: TextStyle(color: AppColors.textSecondary)),
        ),
      );
    }

    final isManager = _currentUser!.isManager;

    return Scaffold(
      appBar: AppBar(
        title: Text(isManager ? 'Pedidos de Folga' : 'Minhas Folgas'),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: StreamBuilder<List<TimeOffRequestModel>>(
          stream: isManager 
              ? _firestoreService.timeOffRequestsStream(_currentUser!.uid)
              : _firestoreService.myTimeOffRequestsStream(_currentUser!.uid),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final requests = snapshot.data ?? [];

            if (requests.isEmpty) {
              return const Center(
                child: Text('Nenhum pedido de folga.', style: TextStyle(color: AppColors.textSecondary)),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: requests.length,
              itemBuilder: (context, index) {
                final req = requests[index];
                return _buildRequestCard(req, isManager);
              },
            );
          },
        ),
      ),
      floatingActionButton: !isManager 
        ? FloatingActionButton.extended(
            onPressed: _showRequestDialog,
            icon: const Icon(Icons.add),
            label: const Text('Solicitar Folga'),
          ) 
        : null,
    );
  }

  Widget _buildRequestCard(TimeOffRequestModel req, bool isManager) {
    Color statusColor;
    IconData statusIcon;
    String statusText;

    if (req.isApproved) {
      statusColor = AppColors.success;
      statusIcon = Icons.check_circle_rounded;
      statusText = 'Aprovado';
    } else if (req.isDenied) {
      statusColor = AppColors.error;
      statusIcon = Icons.cancel_rounded;
      statusText = 'Recusado';
    } else {
      statusColor = AppColors.warning;
      statusIcon = Icons.access_time_filled_rounded;
      statusText = 'Pendente';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: statusColor.withAlpha(50)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                formatDateWithDay(req.date),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withAlpha(20),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Row(
                  children: [
                    Icon(statusIcon, size: 14, color: statusColor),
                    const SizedBox(width: 4),
                    Text(
                      statusText,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: statusColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (isManager) ...[
            Text('Funcionário: ${req.employeeName}', style: const TextStyle(color: AppColors.textPrimary)),
            const SizedBox(height: 4),
          ],
          Text('Motivo: ${req.reason}', style: const TextStyle(color: AppColors.textSecondary)),
          
          if (isManager && req.isPending) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _updateStatus(req.id, 'recusado'),
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
                    child: const Text('Recusar'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _updateStatus(req.id, 'aprovado'),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                    child: const Text('Aprovar'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
