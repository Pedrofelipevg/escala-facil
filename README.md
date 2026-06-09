# EscalaFácil

**EscalaFácil** é um aplicativo Flutter completo para gestão de escalas de trabalho, focado em pequenos negócios brasileiros como restaurantes, padarias e lojas. 

Este projeto foi inspirado no **HotSchedules**, trazendo uma interface moderna (glassmorphism, cores vibrantes, dark mode) e funcionalidades simplificadas.

## ✨ Funcionalidades

- **Autenticação:** Cadastro e Login de Gerentes e Funcionários.
- **Gestão de Equipe:** Gerentes podem adicionar, editar e remover funcionários.
- **Escalas:** Gerentes criam turnos e funcionários visualizam suas próprias escalas.
- **Folgas:** Funcionários solicitam folgas; gerentes aprovam ou recusam.
- **Mural de Avisos:** Comunicação rápida entre gerentes e equipe.
- **Área Premium:** Integração com RevenueCat para assinatura de recursos avançados.

## 🛠️ Tecnologias Utilizadas

- **Flutter / Dart**
- **Firebase Auth** (Login com E-mail e Senha)
- **Cloud Firestore** (Banco de Dados NoSQL)
- **RevenueCat** (Gestão de Assinaturas in-app via `purchases_flutter`)
- **Google Fonts & Shimmer** (UI / UX)

## 📁 Telas Implementadas

O app possui 11 telas principais:
1. `SplashScreen` - Animação de entrada
2. `LoginScreen` - Acesso ao sistema
3. `RegisterScreen` - Cadastro de novos usuários
4. `ManagerDashboard` - Resumo e ações para o gerente
5. `EmployeeDashboard` - Próximos turnos e ações para o funcionário
6. `EmployeesScreen` - Lista e CRUD de equipe
7. `CreateShiftScreen` - Agendamento de turno
8. `MyShiftsScreen` - Escala do funcionário logado
9. `TimeOffScreen` - Solicitação e gestão de folgas
10. `NoticesScreen` - Mural de recados
11. `PremiumScreen` - Benefícios e compras
12. `ProfileScreen` - Dados do usuário e logout

## 🚀 Como Rodar o Projeto

### 1. Pré-requisitos
- Flutter SDK (versão >= 3.11.5)
- Conta no Firebase Console
- Conta no RevenueCat

### 2. Configurar Firebase
O arquivo atual `lib/firebase_options.dart` é um placeholder. Para o app funcionar:
1. Crie um projeto no [Firebase Console](https://console.firebase.google.com).
2. Ative **Authentication** (Provedor: E-mail/Senha).
3. Ative **Firestore Database** (Crie em modo de teste).
4. No terminal, na raiz do projeto, execute:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
5. Selecione seu projeto Firebase. O comando irá sobrescrever `firebase_options.dart` com suas chaves reais.

### 3. Configurar RevenueCat
Para testar compras e assinaturas:
1. Crie um projeto no [RevenueCat](https://www.revenuecat.com/).
2. Adicione os aplicativos (Android/iOS) e cadastre as chaves das lojas (Play Store / App Store).
3. Crie um **Entitlement** chamado `premium`.
4. Crie uma **Offering** com pacotes.
5. No arquivo `lib/utils/constants.dart`, substitua:
   ```dart
   static const String revenueCatApiKeyAndroid = 'SUA_CHAVE_AQUI';
4. Execute o aplicativo no emulador ou dispositivo físico:
   ```bash
   flutter run
   ```

## 🧪 Como Testar as Funcionalidades
1. **Gerente:** Crie uma conta escolhendo o tipo "Sou Gerente".
2. No menu principal, vá em "Minha Equipe" e adicione um novo funcionário com um e-mail fictício (ex: `func@teste.com`).
3. Volte e crie alguns turnos para este funcionário na "Escala".
4. Adicione um aviso no "Mural".
5. Saia do aplicativo (Logout).
6. **Funcionário:** Vá na tela de registro e cadastre o funcionário com o **mesmo e-mail** (`func@teste.com`) e escolha o tipo "Sou Funcionário".
7. Acesse o "Minha Escala" e veja os turnos no calendário.
8. Peça uma folga em "Pedir Folga".
9. Faça login novamente como Gerente para Aprovar ou Recusar a folga.

## 🎬 Roteiro do Vídeo de Apresentação (Pitch)
1. **Apresentação (0-15s):** Olá, eu sou [Seu Nome] e apresento o EscalaFácil, a solução para a desorganização nas escalas de pequenos negócios.
2. **O Problema (15-30s):** Falar sobre a confusão do WhatsApp e planilhas de Excel e como donos de negócios no Brasil sofrem com isso inspirados pela falta do HotSchedules aqui.
3. **Solução e Demo - Parte Gerente (30-60s):** Mostrar o login do Gerente. Cadastrar um funcionário rapidamente, criar um turno para amanhã e mandar um aviso para a equipe.
4. **Solução e Demo - Parte Funcionário (60-90s):** Fazer login com o funcionário recém-criado. Mostrar o calendário de escalas, o aviso e pedir uma folga. Voltar rápido pro Gerente aprovando a folga.
5. **Tecnologias (90-110s):** Citar rapidamente que o back-end foi feito em Firestore (tempo real), Firebase Auth e assinatura Premium feita com RevenueCat.
6. **Conclusão (110-120s):** Agradecer e reforçar como a tecnologia e a interface bonita trazem profissionalismo aos pequenos negócios.

---
*Projeto acadêmico.*
