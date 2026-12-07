import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/ml/balance_forecaster.dart';
import 'package:kasku/ml/category.dart';

class CategorySummary {
  const CategorySummary({
    required this.category,
    required this.usedRp,
    required this.budgetRp,
    required this.transactionCount,
    required this.dailyAverageRp,
    required this.lastSpentAt,
  });

  final Category category;
  final int usedRp;
  final int budgetRp;
  final int transactionCount;
  final int dailyAverageRp;
  final DateTime? lastSpentAt;
}

class HomeSummary {
  const HomeSummary({
    required this.monthlyAllowanceRp,
    required this.remainingRp,
    required this.spentTodayRp,
    required this.averageDailySpendRp,
    required this.categories,
    required this.latestTransactions,
    required this.forecast,
  });

  final int monthlyAllowanceRp;
  final int remainingRp;
  final int spentTodayRp;
  final int averageDailySpendRp;
  final List<CategorySummary> categories;
  final List<Transaction> latestTransactions;
  final Forecast forecast;
}
