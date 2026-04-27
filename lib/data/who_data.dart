class WhoPoint {
  final double month;
  final double p3;
  final double p50;
  final double p97;
  const WhoPoint(this.month, this.p3, this.p50, this.p97);
}

class WhoData {
  // WHO 2006 Growth Standards – Ağırlık (kg) Erkek
  static const List<WhoPoint> weightBoys = [
    WhoPoint(0, 2.5, 3.3, 4.4), WhoPoint(1, 3.4, 4.5, 5.7),
    WhoPoint(2, 4.4, 5.6, 7.1), WhoPoint(3, 5.1, 6.4, 8.0),
    WhoPoint(4, 5.6, 7.0, 8.7), WhoPoint(5, 6.1, 7.5, 9.3),
    WhoPoint(6, 6.4, 7.9, 9.8), WhoPoint(7, 6.7, 8.3, 10.3),
    WhoPoint(8, 6.9, 8.6, 10.7), WhoPoint(9, 7.1, 8.9, 11.0),
    WhoPoint(10, 7.4, 9.2, 11.4), WhoPoint(11, 7.6, 9.4, 11.7),
    WhoPoint(12, 7.7, 9.6, 12.0), WhoPoint(15, 8.0, 10.3, 12.8),
    WhoPoint(18, 8.3, 10.9, 13.7), WhoPoint(21, 8.7, 11.3, 14.3),
    WhoPoint(24, 9.0, 11.5, 14.6), WhoPoint(30, 9.7, 12.5, 16.0),
    WhoPoint(36, 10.3, 13.3, 17.0), WhoPoint(42, 10.9, 14.1, 18.0),
    WhoPoint(48, 11.6, 15.2, 19.3), WhoPoint(54, 12.2, 16.0, 20.4),
    WhoPoint(60, 12.9, 16.9, 21.5),
  ];

  // WHO 2006 – Ağırlık (kg) Kız
  static const List<WhoPoint> weightGirls = [
    WhoPoint(0, 2.4, 3.2, 4.2), WhoPoint(1, 3.2, 4.2, 5.5),
    WhoPoint(2, 3.9, 5.1, 6.6), WhoPoint(3, 4.5, 5.8, 7.5),
    WhoPoint(4, 5.0, 6.4, 8.2), WhoPoint(5, 5.4, 6.9, 8.8),
    WhoPoint(6, 5.7, 7.3, 9.3), WhoPoint(7, 6.0, 7.6, 9.8),
    WhoPoint(8, 6.3, 7.9, 10.2), WhoPoint(9, 6.5, 8.2, 10.5),
    WhoPoint(10, 6.7, 8.5, 10.9), WhoPoint(11, 6.9, 8.7, 11.2),
    WhoPoint(12, 7.1, 8.9, 11.5), WhoPoint(15, 7.6, 9.6, 12.4),
    WhoPoint(18, 7.8, 10.2, 13.2), WhoPoint(21, 8.2, 10.7, 13.8),
    WhoPoint(24, 8.4, 11.0, 14.4), WhoPoint(30, 9.1, 11.8, 15.7),
    WhoPoint(36, 9.8, 12.8, 16.8), WhoPoint(42, 10.4, 13.6, 18.0),
    WhoPoint(48, 11.0, 14.4, 19.1), WhoPoint(54, 11.6, 15.2, 20.4),
    WhoPoint(60, 12.2, 16.1, 21.8),
  ];

  // WHO 2006 – Boy (cm) Erkek
  static const List<WhoPoint> heightBoys = [
    WhoPoint(0, 46.1, 49.9, 53.7), WhoPoint(1, 50.8, 54.7, 58.6),
    WhoPoint(2, 54.4, 58.4, 62.4), WhoPoint(3, 57.3, 61.4, 65.5),
    WhoPoint(4, 59.7, 63.9, 68.0), WhoPoint(5, 61.7, 65.9, 70.1),
    WhoPoint(6, 63.3, 67.6, 71.9), WhoPoint(7, 64.8, 69.2, 73.5),
    WhoPoint(8, 66.2, 70.6, 75.0), WhoPoint(9, 67.5, 72.0, 76.5),
    WhoPoint(10, 68.7, 73.3, 77.9), WhoPoint(11, 69.9, 74.5, 79.2),
    WhoPoint(12, 71.0, 75.7, 80.5), WhoPoint(15, 74.0, 79.1, 84.2),
    WhoPoint(18, 76.0, 82.3, 88.7), WhoPoint(21, 78.4, 83.7, 90.6),
    WhoPoint(24, 81.0, 87.1, 93.4), WhoPoint(30, 86.4, 91.9, 97.5),
    WhoPoint(36, 88.7, 96.1, 103.6), WhoPoint(42, 92.2, 99.9, 107.6),
    WhoPoint(48, 95.6, 103.5, 111.7), WhoPoint(54, 98.8, 107.0, 115.4),
    WhoPoint(60, 102.3, 110.7, 119.4),
  ];

  // WHO 2006 – Boy (cm) Kız
  static const List<WhoPoint> heightGirls = [
    WhoPoint(0, 45.6, 49.1, 52.9), WhoPoint(1, 50.0, 53.7, 57.4),
    WhoPoint(2, 53.2, 57.1, 61.1), WhoPoint(3, 55.8, 59.8, 63.8),
    WhoPoint(4, 57.8, 62.1, 66.3), WhoPoint(5, 59.6, 64.0, 68.5),
    WhoPoint(6, 61.2, 65.7, 70.3), WhoPoint(7, 62.7, 67.3, 72.0),
    WhoPoint(8, 64.0, 68.7, 73.5), WhoPoint(9, 65.4, 70.1, 75.0),
    WhoPoint(10, 66.6, 71.5, 76.5), WhoPoint(11, 67.8, 72.8, 77.8),
    WhoPoint(12, 68.9, 74.0, 79.2), WhoPoint(15, 72.0, 77.5, 83.1),
    WhoPoint(18, 73.9, 80.7, 87.7), WhoPoint(21, 76.5, 83.0, 89.8),
    WhoPoint(24, 78.4, 85.7, 92.9), WhoPoint(30, 83.1, 89.6, 96.3),
    WhoPoint(36, 85.7, 94.1, 102.7), WhoPoint(42, 89.4, 97.6, 106.3),
    WhoPoint(48, 92.6, 100.7, 110.0), WhoPoint(54, 95.9, 104.2, 113.5),
    WhoPoint(60, 99.0, 107.6, 117.1),
  ];

  // WHO 2006 – Baş Çevresi (cm) Erkek
  static const List<WhoPoint> headBoys = [
    WhoPoint(0, 32.1, 34.5, 36.9), WhoPoint(1, 35.1, 37.9, 40.7),
    WhoPoint(2, 37.0, 39.7, 42.5), WhoPoint(3, 38.3, 41.0, 43.8),
    WhoPoint(4, 39.4, 42.0, 44.8), WhoPoint(5, 40.2, 42.9, 45.6),
    WhoPoint(6, 40.9, 43.6, 46.4), WhoPoint(7, 41.5, 44.2, 47.0),
    WhoPoint(8, 42.0, 44.8, 47.6), WhoPoint(9, 42.5, 45.2, 48.1),
    WhoPoint(10, 42.9, 45.7, 48.6), WhoPoint(11, 43.2, 46.1, 49.0),
    WhoPoint(12, 43.5, 46.4, 49.3), WhoPoint(15, 44.3, 47.2, 50.2),
    WhoPoint(18, 44.8, 47.8, 50.9), WhoPoint(21, 45.3, 48.3, 51.5),
    WhoPoint(24, 45.7, 48.7, 51.9), WhoPoint(30, 46.3, 49.3, 52.5),
    WhoPoint(36, 46.8, 49.8, 52.9), WhoPoint(42, 47.1, 50.2, 53.4),
    WhoPoint(48, 47.4, 50.5, 53.7), WhoPoint(54, 47.7, 50.8, 54.0),
    WhoPoint(60, 47.9, 51.1, 54.4),
  ];

  // WHO 2006 – Baş Çevresi (cm) Kız
  static const List<WhoPoint> headGirls = [
    WhoPoint(0, 31.7, 33.9, 36.1), WhoPoint(1, 34.3, 36.6, 38.9),
    WhoPoint(2, 36.0, 38.3, 40.7), WhoPoint(3, 37.2, 39.5, 41.9),
    WhoPoint(4, 38.1, 40.4, 42.9), WhoPoint(5, 38.9, 41.2, 43.6),
    WhoPoint(6, 39.5, 41.9, 44.4), WhoPoint(7, 40.1, 42.5, 45.0),
    WhoPoint(8, 40.6, 43.0, 45.5), WhoPoint(9, 41.0, 43.5, 46.0),
    WhoPoint(10, 41.4, 43.9, 46.4), WhoPoint(11, 41.7, 44.2, 46.8),
    WhoPoint(12, 42.0, 44.5, 47.2), WhoPoint(15, 42.7, 45.2, 47.8),
    WhoPoint(18, 43.2, 45.7, 48.5), WhoPoint(21, 43.6, 46.2, 49.0),
    WhoPoint(24, 44.0, 46.6, 49.4), WhoPoint(30, 44.5, 47.2, 50.0),
    WhoPoint(36, 45.0, 47.6, 50.5), WhoPoint(42, 45.4, 48.0, 51.0),
    WhoPoint(48, 45.7, 48.4, 51.4), WhoPoint(54, 46.0, 48.7, 51.7),
    WhoPoint(60, 46.3, 49.0, 52.0),
  ];

  static double ageInMonths(DateTime birthDate, DateTime measureDate) {
    final diff = measureDate.difference(birthDate).inDays;
    return (diff / 30.44).clamp(0, 60);
  }

  static List<WhoPoint> weight(bool isBoy) =>
      isBoy ? weightBoys : weightGirls;
  static List<WhoPoint> height(bool isBoy) =>
      isBoy ? heightBoys : heightGirls;
  static List<WhoPoint> head(bool isBoy) =>
      isBoy ? headBoys : headGirls;
}
