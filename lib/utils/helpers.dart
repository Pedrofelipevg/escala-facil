/// Funções auxiliares: formatação de data/hora e validações.
library;

import 'package:intl/intl.dart';
import 'package:flutter/material.dart';

// ──────────────────────────────────────────────
// Formatação de Data e Hora
// ──────────────────────────────────────────────

/// Formata uma data para exibição no formato brasileiro (dd/MM/yyyy).
String formatDate(DateTime date) {
  return DateFormat('dd/MM/yyyy', 'pt_BR').format(date);
}

/// Formata uma data com dia da semana (ex: "Seg, 15/01/2025").
String formatDateWithDay(DateTime date) {
  final dayOfWeek = DateFormat('E', 'pt_BR').format(date);
  final formattedDate = DateFormat('dd/MM/yyyy', 'pt_BR').format(date);
  return '$dayOfWeek, $formattedDate';
}

/// Formata um TimeOfDay para exibição (ex: "08:00").
String formatTime(TimeOfDay time) {
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

/// Formata um intervalo de horário (ex: "08:00 - 17:00").
String formatTimeRange(TimeOfDay start, TimeOfDay end) {
  return '${formatTime(start)} - ${formatTime(end)}';
}

/// Retorna uma data legível relativa (ex: "Hoje", "Amanhã", ou a data formatada).
String formatRelativeDate(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(date.year, date.month, date.day);
  final diff = target.difference(today).inDays;

  if (diff == 0) return 'Hoje';
  if (diff == 1) return 'Amanhã';
  if (diff == -1) return 'Ontem';
  return formatDateWithDay(date);
}

// ──────────────────────────────────────────────
// Validações
// ──────────────────────────────────────────────

/// Valida um endereço de e-mail.
String? validateEmail(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Informe o e-mail';
  }
  final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  if (!emailRegex.hasMatch(value.trim())) {
    return 'E-mail inválido';
  }
  return null;
}

/// Valida uma senha (mínimo 6 caracteres).
String? validatePassword(String? value) {
  if (value == null || value.isEmpty) {
    return 'Informe a senha';
  }
  if (value.length < 6) {
    return 'A senha deve ter pelo menos 6 caracteres';
  }
  return null;
}

/// Valida um nome (não pode estar vazio).
String? validateName(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Informe o nome';
  }
  if (value.trim().length < 2) {
    return 'Nome deve ter pelo menos 2 caracteres';
  }
  return null;
}

/// Valida um telefone (formato brasileiro).
String? validatePhone(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Informe o telefone';
  }
  // Aceita formatos como (11) 99999-9999 ou 11999999999
  final digits = value.replaceAll(RegExp(r'[^\d]'), '');
  if (digits.length < 10 || digits.length > 11) {
    return 'Telefone inválido';
  }
  return null;
}

/// Valida um campo obrigatório genérico.
String? validateRequired(String? value, String fieldName) {
  if (value == null || value.trim().isEmpty) {
    return 'Informe $fieldName';
  }
  return null;
}

// ──────────────────────────────────────────────
// Utilitários de UI
// ──────────────────────────────────────────────

/// Mostra um SnackBar com mensagem.
void showAppSnackBar(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
      duration: const Duration(seconds: 3),
    ),
  );
}

/// Mostra um diálogo de confirmação.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmText = 'Confirmar',
  String cancelText = 'Cancelar',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(cancelText),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmText),
        ),
      ],
    ),
  );
  return result ?? false;
}
