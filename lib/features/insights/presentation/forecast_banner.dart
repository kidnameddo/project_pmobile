import 'package:material_ui/material_ui.dart';
import 'package:kasku/ml/balance_forecaster.dart';
import 'package:kasku/features/insights/presentation/forecast_presentation.dart';
import 'package:kasku/ui/widgets/info_banner.dart';

class ForecastBanner extends StatelessWidget {
  const ForecastBanner({
    super.key,
    required this.forecast,
    required this.onClose,
  });

  final Forecast forecast;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => InfoBanner(
    tone: forecastTagTone(forecast.status),
    tag: forecastStatusLabel(forecast.status),
    message: forecastMessage(forecast),
    onClose: onClose,
  );
}
