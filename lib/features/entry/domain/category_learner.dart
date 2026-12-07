import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/ml/category.dart';
import 'package:kasku/ml/naive_bayes_classifier.dart';

abstract interface class CategoryPredictor {
  Prediction predict(String text);
}

abstract interface class CategoryLearner {
  Future<void> learn(String text, Category category, {int weight = 1});

  Future<void> updateTransactionCategory(
    Transaction transaction,
    Category category,
  );

  Future<void> reset();
}
