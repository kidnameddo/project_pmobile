class AppSettings {
  const AppSettings({
    required this.monthlyAllowanceRp,
    required this.cycleStartDay,
  }) : assert(cycleStartDay >= 1 && cycleStartDay <= 31);

  final int monthlyAllowanceRp;
  final int cycleStartDay;

  static const AppSettings defaults = AppSettings(
    monthlyAllowanceRp: 1500000,
    cycleStartDay: 1,
  );
}
