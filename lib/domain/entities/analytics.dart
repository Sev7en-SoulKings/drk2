class Analytics {
  final String id;
  final String month; // Format: YYYY-MM
  final String juiceName;
  final double produced;
  final double sold;
  final double cost;
  final double revenue;

  Analytics({
    required this.id,
    required this.month,
    required this.juiceName,
    required this.produced,
    required this.sold,
    required this.cost,
    required this.revenue,
  });

  double get profit => revenue - cost;
  double get profitMargin => revenue > 0 ? (profit / revenue) * 100 : 0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'month': month,
      'juiceName': juiceName,
      'produced': produced,
      'sold': sold,
      'cost': cost,
      'revenue': revenue,
    };
  }

  factory Analytics.fromMap(Map<String, dynamic> map) {
    return Analytics(
      id: map['id'] as String? ?? '',
      month: map['month'] as String,
      juiceName: map['juiceName'] as String,
      produced: (map['produced'] as num).toDouble(),
      sold: (map['sold'] as num).toDouble(),
      cost: (map['cost'] as num).toDouble(),
      revenue: (map['revenue'] as num).toDouble(),
    );
  }

  Analytics copyWith({
    String? id,
    String? month,
    String? juiceName,
    double? produced,
    double? sold,
    double? cost,
    double? revenue,
  }) {
    return Analytics(
      id: id ?? this.id,
      month: month ?? this.month,
      juiceName: juiceName ?? this.juiceName,
      produced: produced ?? this.produced,
      sold: sold ?? this.sold,
      cost: cost ?? this.cost,
      revenue: revenue ?? this.revenue,
    );
  }
}

