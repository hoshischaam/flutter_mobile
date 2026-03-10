class BankAccountInfo {
  const BankAccountInfo({
    required this.bankCode,
    required this.bankName,
    required this.accountNumber,
    required this.accountHolderName,
  });

  final String bankCode;
  final String bankName;
  final String accountNumber;
  final String accountHolderName;

  BankAccountInfo copyWith({
    String? bankCode,
    String? bankName,
    String? accountNumber,
    String? accountHolderName,
  }) {
    return BankAccountInfo(
      bankCode: bankCode ?? this.bankCode,
      bankName: bankName ?? this.bankName,
      accountNumber: accountNumber ?? this.accountNumber,
      accountHolderName: accountHolderName ?? this.accountHolderName,
    );
  }
}
