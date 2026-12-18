class WalletTransaction {
  final String id;
  final String title;
  final String time;
  final double amount;
  final bool isCredit;

  const WalletTransaction({
    required this.id,
    required this.title,
    required this.time,
    required this.amount,
    required this.isCredit,
  });

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    final rawAmount = double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0;
    final isCredit = json['is_credit'] ?? json['type'] == 'credit' ?? rawAmount >= 0;

    return WalletTransaction(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? 'Transaction',
      time: json['time'] ?? json['created_at'] ?? '',
      amount: rawAmount.abs(),
      isCredit: isCredit,
    );
  }
}

class DriverWalletModel {
  final double availableBalance;
  final double pendingBalance;
  final List<WalletTransaction> transactions;

  const DriverWalletModel({
    required this.availableBalance,
    required this.pendingBalance,
    required this.transactions,
  });

  factory DriverWalletModel.fromJson(Map<String, dynamic> json) {
    var rawTx = json['transactions'] as List?;
    List<WalletTransaction> txList = rawTx != null
        ? rawTx.map((e) => WalletTransaction.fromJson(e)).toList()
        : [];

    return DriverWalletModel(
      availableBalance: double.tryParse(json['available_balance']?.toString() ?? json['balance']?.toString() ?? '0') ?? 0.0,
      pendingBalance: double.tryParse(json['pending_balance']?.toString() ?? '0') ?? 0.0,
      transactions: txList,
    );
  }
}
