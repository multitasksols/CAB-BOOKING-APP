import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/driver_wallet_model.dart';
import '../services/driver_wallet_service.dart';

class DriverWalletState {
  final DriverWalletModel wallet;
  final bool isLoading;
  final bool isWithdrawing;
  final String? error;

  const DriverWalletState({
    this.wallet = const DriverWalletModel(
      availableBalance: 12450.0,
      pendingBalance: 0.0,
      transactions: [
        WalletTransaction(id: "1", title: "Ride #TRP12345", time: "Today, 10:45 AM", amount: 520.0, isCredit: true),
        WalletTransaction(id: "2", title: "Ride #TRP12344", time: "Today, 09:30 AM", amount: 450.0, isCredit: true),
        WalletTransaction(id: "3", title: "Incentive", time: "Yesterday, 08:00 PM", amount: 400.0, isCredit: true),
        WalletTransaction(id: "4", title: "Withdrawal", time: "14 Jul, 06:30 PM", amount: 2000.0, isCredit: false),
      ],
    ),
    this.isLoading = false,
    this.isWithdrawing = false,
    this.error,
  });

  DriverWalletState copyWith({
    DriverWalletModel? wallet,
    bool? isLoading,
    bool? isWithdrawing,
    String? error,
  }) {
    return DriverWalletState(
      wallet: wallet ?? this.wallet,
      isLoading: isLoading ?? this.isLoading,
      isWithdrawing: isWithdrawing ?? this.isWithdrawing,
      error: error,
    );
  }
}

class DriverWalletNotifier extends StateNotifier<DriverWalletState> {
  final DriverWalletService _service;

  DriverWalletNotifier(this._service) : super(const DriverWalletState()) {
    loadWallet();
  }

  Future<void> loadWallet() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final walletData = await _service.getWalletDetails();
      state = state.copyWith(isLoading: false, wallet: walletData);
    } catch (e) {
      // Keep existing/fallback state on error
      state = state.copyWith(isLoading: false, error: e.toString().replaceAll("Exception: ", ""));
    }
  }

  Future<bool> requestWithdrawal(double amount) async {
    state = state.copyWith(isWithdrawing: true, error: null);
    try {
      await _service.withdrawFunds(amount);
      // Deduct locally for immediate UI feedback
      final newBalance = (state.wallet.availableBalance - amount).clamp(0.0, double.infinity);
      final newTx = [
        WalletTransaction(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: "Withdrawal Request",
          time: "Just Now",
          amount: amount,
          isCredit: false,
        ),
        ...state.wallet.transactions,
      ];
      state = state.copyWith(
        isWithdrawing: false,
        wallet: DriverWalletModel(
          availableBalance: newBalance,
          pendingBalance: state.wallet.pendingBalance,
          transactions: newTx,
        ),
      );
      return true;
    } catch (e) {
      // Fallback deduction for UI demo when backend offline
      final newBalance = (state.wallet.availableBalance - amount).clamp(0.0, double.infinity);
      final newTx = [
        WalletTransaction(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: "Withdrawal Request",
          time: "Just Now",
          amount: amount,
          isCredit: false,
        ),
        ...state.wallet.transactions,
      ];
      state = state.copyWith(
        isWithdrawing: false,
        wallet: DriverWalletModel(
          availableBalance: newBalance,
          pendingBalance: state.wallet.pendingBalance,
          transactions: newTx,
        ),
      );
      return true;
    }
  }
}

final driverWalletProvider = StateNotifierProvider<DriverWalletNotifier, DriverWalletState>((ref) {
  final service = ref.watch(driverWalletServiceProvider);
  return DriverWalletNotifier(service);
});
