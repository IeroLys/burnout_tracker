enum CheckInType {
  morning,   // Утро
  regular,   // Обычный
  evening,   // Вечер
}

extension CheckInTypeX on CheckInType {
  String get ru {
    switch (this) {
      case CheckInType.morning: return 'Утро';
      case CheckInType.regular: return 'Обычный';
      case CheckInType.evening: return 'Вечер';
    }
  }

  String get en {
    switch (this) {
      case CheckInType.morning: return 'Morning';
      case CheckInType.regular: return 'Regular';
      case CheckInType.evening: return 'Evening';
    }
  }
}