/// Serviço de integração com RevenueCat.
///
/// Integra o app com RevenueCat para assinatura Premium.
/// Também possui uma opção de cancelamento local apenas para teste.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../utils/constants.dart';

class RevenueCatService {
  static bool _initialized = false;

  /// Notificador usado para atualizar o selo Premium/Básico em todas as telas.
  static final ValueNotifier<bool> premiumNotifier = ValueNotifier<bool>(false);

  /// Usado apenas para teste.
  ///
  /// Quando true, força o app a tratar o usuário como Básico,
  /// mesmo que o RevenueCat ainda retorne uma compra ativa.
  static bool _forceBasicForTest = false;

  /// Inicializa o RevenueCat SDK.
  static Future<void> initialize() async {
    if (_initialized) return;

    try {
      if (kIsWeb) {
        debugPrint('RevenueCat: Não suportado na web. Ignorando inicialização.');
        return;
      }

      await Purchases.setLogLevel(LogLevel.debug);

      final apiKey = kReleaseMode
          ? AppStrings.revenueCatApiKeyAndroid
          : AppStrings.revenueCatApiKeyTest;

      final configuration = PurchasesConfiguration(apiKey);

      await Purchases.configure(configuration);
      _initialized = true;

      Purchases.addCustomerInfoUpdateListener((customerInfo) {
        if (_forceBasicForTest) {
          premiumNotifier.value = false;
          debugPrint('RevenueCat: Premium forçado como Básico para teste.');
          return;
        }

        final premium = customerInfo.entitlements.active
            .containsKey(AppStrings.revenueCatEntitlement);

        premiumNotifier.value = premium;

        debugPrint(
          'RevenueCat: Listener atualizou premium = $premium | ativos: ${customerInfo.entitlements.active.keys.join(', ')}',
        );
      });

      await refreshPremiumStatus();

      debugPrint('RevenueCat: Inicializado com sucesso.');
    } on PlatformException catch (e) {
      debugPrint('RevenueCat: Erro na inicialização - ${e.message}');
    }
  }

  /// Verifica se o usuário tem o entitlement Premium ativo.
  static Future<bool> isPremium() async {
    if (_forceBasicForTest) {
      premiumNotifier.value = false;
      debugPrint('RevenueCat: isPremium bloqueado por cancelamento de teste.');
      return false;
    }

    if (kIsWeb || !_initialized) {
      premiumNotifier.value = false;
      return false;
    }

    try {
      final customerInfo = await Purchases.getCustomerInfo();

      final premium = customerInfo.entitlements.active
          .containsKey(AppStrings.revenueCatEntitlement);

      premiumNotifier.value = premium;

      debugPrint(
        'RevenueCat: isPremium = $premium | ativos: ${customerInfo.entitlements.active.keys.join(', ')}',
      );

      return premium;
    } on PlatformException catch (e) {
      debugPrint('RevenueCat: Erro ao verificar premium - ${e.message}');
      return false;
    }
  }

  /// Atualiza manualmente o status Premium.
  static Future<bool> refreshPremiumStatus() async {
    final premium = await isPremium();
    premiumNotifier.value = premium;
    return premium;
  }

  /// Busca os pacotes de assinatura disponíveis.
  static Future<List<Package>> getPackages() async {
    if (kIsWeb || !_initialized) return [];

    try {
      final offerings = await Purchases.getOfferings();

      debugPrint('RevenueCat: Offering atual = ${offerings.current?.identifier}');
      debugPrint(
        'RevenueCat: Pacotes encontrados = ${offerings.current?.availablePackages.length ?? 0}',
      );

      if (offerings.current != null) {
        return offerings.current!.availablePackages;
      }

      return [];
    } on PlatformException catch (e) {
      debugPrint('RevenueCat: Erro ao buscar ofertas - ${e.message}');
      return [];
    }
  }

  /// Realiza a compra de um pacote.
  ///
  /// Retorna true se a compra liberar o entitlement Premium.
  static Future<bool> purchasePackage(Package package) async {
    if (kIsWeb || !_initialized) return false;

    try {
      final result = await Purchases.purchase(
        PurchaseParams.package(package),
      );

      final premium = result.customerInfo.entitlements.active
          .containsKey(AppStrings.revenueCatEntitlement);

      if (premium) {
        _forceBasicForTest = false;
      }

      premiumNotifier.value = premium;

      debugPrint(
        'RevenueCat: Compra finalizada. Premium = $premium | ativos: ${result.customerInfo.entitlements.active.keys.join(', ')}',
      );

      return premium;
    } on PlatformException catch (e) {
      final errorCode = PurchasesErrorHelper.getErrorCode(e);

      if (errorCode == PurchasesErrorCode.purchaseCancelledError) {
        debugPrint('RevenueCat: Compra cancelada pelo usuário.');
        return false;
      }

      debugPrint('RevenueCat: Erro na compra - ${e.message}');
      rethrow;
    }
  }

  /// Restaura compras anteriores.
  static Future<bool> restorePurchases() async {
    if (kIsWeb || !_initialized) return false;

    try {
      final customerInfo = await Purchases.restorePurchases();

      final premium = customerInfo.entitlements.active
          .containsKey(AppStrings.revenueCatEntitlement);

      if (premium) {
        _forceBasicForTest = false;
      }

      premiumNotifier.value = premium;

      debugPrint(
        'RevenueCat: Compras restauradas. Premium = $premium | ativos: ${customerInfo.entitlements.active.keys.join(', ')}',
      );

      return premium;
    } on PlatformException catch (e) {
      debugPrint('RevenueCat: Erro ao restaurar compras - ${e.message}');
      return false;
    }
  }

  /// Cancela o Premium apenas visualmente para teste.
  ///
  /// Isso NÃO cancela cobrança real no Google Play/App Store.
  /// Serve para simular o usuário voltando para o plano Básico.
  static Future<void> cancelPremiumForTest() async {
    _forceBasicForTest = true;
    premiumNotifier.value = false;

    debugPrint('RevenueCat: Premium cancelado localmente para teste.');
  }

  /// Remove o cancelamento de teste.
  ///
  /// Útil caso você queira voltar a ler o status real do RevenueCat.
  static Future<bool> enablePremiumCheckAgain() async {
    _forceBasicForTest = false;
    return refreshPremiumStatus();
  }

  /// Define o ID do usuário no RevenueCat.
  static Future<void> login(String userId) async {
    if (kIsWeb || !_initialized) return;

    try {
      await Purchases.logIn(userId);
      await refreshPremiumStatus();

      debugPrint('RevenueCat: Login como $userId');
    } on PlatformException catch (e) {
      debugPrint('RevenueCat: Erro no login - ${e.message}');
    }
  }

  /// Faz logout do RevenueCat.
  static Future<void> logout() async {
    if (kIsWeb || !_initialized) return;

    try {
      await Purchases.logOut();

      _forceBasicForTest = false;
      premiumNotifier.value = false;

      debugPrint('RevenueCat: Logout realizado.');
    } on PlatformException catch (e) {
      debugPrint('RevenueCat: Erro no logout - ${e.message}');
    }
  }
}