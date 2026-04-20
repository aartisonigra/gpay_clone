class Reward {
  final String id;
  final double amount;
  bool isScratched;

  Reward({required this.id, required this.amount, this.isScratched = false});
}