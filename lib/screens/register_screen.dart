/// Tela de Cadastro.
///
/// Permite que um novo usuário crie uma conta.
/// Solicita nome, e-mail, senha e tipo de usuário (Gerente ou Funcionário).
library;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../utils/routes.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/gradient_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  final _authService = AuthService();
  final _firestoreService = FirestoreService();

  bool _isLoading = false;
  bool _obscurePassword = true;
  String _selectedType = 'funcionario'; // Padrão

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String managerId = '';
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      // 1. Criar usuário no Firebase Auth (Auth deve ocorrer antes de ler dados do Firestore)
      final credential = await _authService.register(
        email: email,
        password: password,
      );

      var user = credential.user;
      
      // Se por algum motivo o currentUser não estiver pronto
      if (user == null) {
        user = await FirebaseAuth.instance.userChanges().first;
      }

      if (user != null) {
        debugPrint('Usuário criado no Auth com UID: ${user.uid}');

        // 2. Agora autenticado, verificar se é funcionário autorizado
        if (_selectedType == 'funcionario') {
          final employee = await _firestoreService.getEmployeeByEmail(email);
          
          if (employee == null) {
            // Reverte a criação caso não seja autorizado
            await user.delete();
            await _authService.signOut();
            
            if (mounted) {
              showAppSnackBar(
                context, 
                'E-mail não cadastrado por nenhum gerente. Peça para seu gerente adicioná-lo primeiro.', 
                isError: true,
              );
            }
            setState(() => _isLoading = false);
            return;
          }
          managerId = employee.managerId;
        }

        // 3. Salvar dados na coleção users/{uid}
        final userModel = UserModel(
          uid: user.uid,
          name: _nameController.text.trim(),
          email: email,
          type: _selectedType,
          managerId: managerId,
          createdAt: DateTime.now(),
        );

        debugPrint('Salvando documento de usuário em users/${user.uid}...');
        await _firestoreService.saveUser(userModel);

        if (!mounted) return;

        // 4. Redirecionar baseado no tipo
        if (userModel.isManager) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.managerDashboard,
            (route) => false,
          );
        } else {
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.employeeDashboard,
            (route) => false,
          );
        }
      } else {
        throw Exception("Falha ao obter dados do usuário recém criado no Firebase Auth.");
      }
    } catch (e) {
      debugPrint('Erro completo no cadastro: $e');
      if (!mounted) return;
      showAppSnackBar(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Criar Conta'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Junte-se ao EscalaFácil',
                        style: GoogleFonts.outfit(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      const Text(
                        'Preencha seus dados para começar',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      // Campo de Nome
                      CustomTextField(
                        controller: _nameController,
                        label: AppStrings.name,
                        prefixIcon: Icons.person_outline_rounded,
                        validator: validateName,
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Campo de E-mail
                      CustomTextField(
                        controller: _emailController,
                        label: AppStrings.email,
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: validateEmail,
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Campo de Senha
                      CustomTextField(
                        controller: _passwordController,
                        label: AppStrings.password,
                        prefixIcon: Icons.lock_outline_rounded,
                        obscureText: _obscurePassword,
                        validator: validatePassword,
                        suffixIcon: IconButton(
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: AppColors.textHint,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Tipo de Usuário (Dropdown)
                      DropdownButtonFormField<String>(
                        initialValue: _selectedType,
                        decoration: InputDecoration(
                          labelText: 'Tipo de conta',
                          prefixIcon: const Icon(
                            Icons.badge_outlined,
                            color: AppColors.primaryLight,
                            size: 22,
                          ),
                        ),
                        dropdownColor: AppColors.surfaceLight,
                        icon: const Icon(Icons.arrow_drop_down_rounded, color: AppColors.textHint),
                        items: const [
                          DropdownMenuItem(
                            value: 'funcionario',
                            child: Text('Sou Funcionário', style: TextStyle(color: AppColors.textPrimary)),
                          ),
                          DropdownMenuItem(
                            value: 'gerente',
                            child: Text('Sou Gerente', style: TextStyle(color: AppColors.textPrimary)),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedType = value);
                          }
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Botão de Cadastro
                      GradientButton(
                        text: AppStrings.register,
                        isLoading: _isLoading,
                        icon: Icons.person_add_rounded,
                        onPressed: _handleRegister,
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Link para Login
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            AppStrings.hasAccount,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: const Text(
                              AppStrings.login,
                              style: TextStyle(
                                color: AppColors.primaryLight,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
