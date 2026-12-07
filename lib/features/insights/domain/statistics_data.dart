import 'package:kasku/ml/balance_forecaster.dart';
import 'package:kasku/ml/category.dart';

class StatisticsData {
  const StatisticsData({
    required this.categorySpending,
    required this.cumulativeSpending,
    required this.projectedSpending,
    required this.cycleStart,
    required this.runOutDate,
    required this.forecastStatus,
    required this.monthlyAllowanceRp,
    required this.maximumAmountRp,
    required this.maximumDayIndex,
    required this.hasTransactions,
  });

  final List<CategorySpending> categorySpending;
  final List<CumulativeSpendingPoint> cumulativeSpending;
  final List<CumulativeSpendingPoint> projectedSpending;
  final DateTime cycleStart;
  final DateTime? runOutDate;
  final ForecastStatus forecastStatus;
  final int monthlyAllowanceRp;
  final int maximumAmountRp;
  final int maximumDayIndex;
  final bool hasTransactions;
}

class CategorySpending {
  const CategorySpending({required this.category, required this.amountRp});

  final Category category;
  final int amountRp;
}

class CumulativeSpendingPoint {
  const CumulativeSpendingPoint({
    required this.dayIndex,
    required this.amountRp,
  });

  final int dayIndex;
  final int amountRp;
}
