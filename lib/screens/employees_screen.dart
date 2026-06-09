/// Tela de Funcionários (Gerente).
///
/// Lista todos os funcionários cadastrados pelo gerente logado.
/// Permite adicionar, editar e excluir.
library;

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/employee_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/employee_tile.dart';

class EmployeesScreen extends StatefulWidget {
  const EmployeesScreen({super.key});

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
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
      if (mounted) setState(() => _isLoadingUser = false);
    }
  }

  Future<void> _showEmployeeDialog([EmployeeModel? employee]) async {
    if (_currentUser == null || !_currentUser!.isManager) {
      showAppSnackBar(context, 'Apenas gerentes podem adicionar funcionários.', isError: true);
      return;
    }

    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: employee?.name);
    final roleController = TextEditingController(text: employee?.role);
    final phoneController = TextEditingController(text: employee?.phone);
    final emailController = TextEditingController(text: employee?.email);

    final isEditing = employee != null;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? 'Editar Funcionário' : 'Novo Funcionário'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomTextField(
                  controller: nameController,
                  label: 'Nome completo',
                  validator: validateName,
                ),
                const SizedBox(height: AppSpacing.md),
                CustomTextField(
                  controller: roleController,
                  label: 'Cargo (ex: Garçom, Cozinheiro)',
                  validator: (val) => validateRequired(val, 'o cargo'),
                ),
                const SizedBox(height: AppSpacing.md),
                CustomTextField(
                  controller: phoneController,
                  label: 'Telefone',
                  keyboardType: TextInputType.phone,
                  validator: validatePhone,
                ),
                const SizedBox(height: AppSpacing.md),
                CustomTextField(
                  controller: emailController,
                  label: 'E-mail',
                  keyboardType: TextInputType.emailAddress,
                  validator: validateEmail,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar', style: TextStyle(color: AppColors.textHint)),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                try {
                  if (isEditing) {
                    final updated = employee.copyWith(
                      name: nameController.text.trim(),
                      role: roleController.text.trim(),
                      phone: phoneController.text.trim(),
                      email: emailController.text.trim(),
                    );
                    await _firestoreService.updateEmployee(updated);
                  } else {
                    final newEmployee = EmployeeModel(
                      id: const Uuid().v4(),
                      name: nameController.text.trim(),
                      role: roleController.text.trim(),
                      phone: phoneController.text.trim(),
                      email: emailController.text.trim(),
                      managerId: _currentUser!.uid,
                      createdAt: DateTime.now(),
                    );
                    await _firestoreService.addEmployee(newEmployee);
                  }
                  if (context.mounted) Navigator.pop(context, true);
                } catch (e) {
                  debugPrint('Erro ao salvar funcionário: $e');
                  if (context.mounted) showAppSnackBar(context, 'Erro ao salvar: $e', isError: true);
                }
              }
            },
            child: Text(isEditing ? 'Salvar' : 'Adicionar'),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      showAppSnackBar(
        context, 
        isEditing ? 'Funcionário atualizado!' : 'Funcionário adicionado!'
      );
    }
  }

  Future<void> _deleteEmployee(EmployeeModel employee) async {
    final confirm = await showConfirmDialog(
      context,
      title: 'Excluir Funcionário',
      message: 'Tem certeza que deseja excluir ${employee.name}?\nEsta ação não pode ser desfeita.',
      confirmText: 'Excluir',
    );

    if (confirm) {
      try {
        await _firestoreService.deleteEmployee(employee.id);
        if (mounted) showAppSnackBar(context, 'Funcionário excluído.');
      } catch (e) {
        debugPrint('Erro ao excluir funcionário: $e');
        if (mounted) showAppSnackBar(context, 'Erro ao excluir: $e', isError: true);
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
        appBar: AppBar(title: const Text('Equipe')),
        body: const Center(
          child: Text('Erro ao carregar usuário. Tente fazer login novamente.', style: TextStyle(color: AppColors.textSecondary)),
        ),
      );
    }

    if (!_currentUser!.isManager) {
      return Scaffold(
        appBar: AppBar(title: const Text('Equipe')),
        body: const Center(
          child: Text('Acesso negado. Apenas gerentes podem visualizar esta tela.', style: TextStyle(color: AppColors.error)),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Equipe'),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: StreamBuilder<List<EmployeeModel>>(
          stream: _firestoreService.employeesStream(_currentUser!.uid),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final employees = snapshot.data ?? [];

            if (employees.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.people_outline_rounded, size: 64, color: AppColors.textHint),
                    const SizedBox(height: AppSpacing.md),
                    const Text(
                      'Nenhum funcionário cadastrado.',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    ElevatedButton.icon(
                      onPressed: () => _showEmployeeDialog(),
                      icon: const Icon(Icons.add),
                      label: const Text('Adicionar Funcionário'),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: employees.length,
              itemBuilder: (context, index) {
                final emp = employees[index];
                return EmployeeTile(
                  employee: emp,
                  onEdit: () => _showEmployeeDialog(emp),
                  onDelete: () => _deleteEmployee(emp),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEmployeeDialog(),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}
