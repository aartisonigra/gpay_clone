class BankAccount {
  final String bankName;
  final String accountNumber;
  final String ifsc;

  BankAccount({
    required this.bankName,
    required this.accountNumber,
    required this.ifsc,
  });
}

List<BankAccount> myBankAccounts = [
  BankAccount(bankName: "SBI", accountNumber: "XXXX 1234", ifsc: "SBIN000123"),
  BankAccount(bankName: "HDFC", accountNumber: "XXXX 5678", ifsc: "HDFC000456"),
];
