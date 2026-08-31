enum ActivityType {
  booster,
  drainer,
}

extension ActivityTypeX on ActivityType {
  String get ru => this == ActivityType.booster ? 'Бустер' : 'Дрейнер';
  String get en => this == ActivityType.booster ? 'Booster' : 'Drainer';
  String get symbol => this == ActivityType.booster ? '+' : '-';
}