class SavingsGoal {
  final String title;
  final double targetAmount;
  final double currentSaved;
  final String categoryToReduce;

  SavingsGoal({
    required this.title,
    required this.targetAmount,
    this.currentSaved = 0.0,
    required this.categoryToReduce,
  });
}