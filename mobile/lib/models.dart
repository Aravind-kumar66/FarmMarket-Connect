class MarketPrice {
  final int? id;
  final String market;
  final String district;
  final String state;
  final String commodity;
  final String arrivalDate;
  final num? minPrice;
  final num? maxPrice;
  final num? modalPrice;
  final String? priceUnit;
  final String? unitStatus;
  final String? verificationStatus;
  final String? variety;
  final String? grade;

  const MarketPrice({
    this.id,
    required this.market,
    required this.district,
    required this.state,
    required this.commodity,
    required this.arrivalDate,
    this.minPrice,
    this.maxPrice,
    this.modalPrice,
    this.priceUnit,
    this.unitStatus,
    this.verificationStatus,
    this.variety,
    this.grade,
  });

  factory MarketPrice.fromJson(Map<String, dynamic> json) {
    num? readNumber(dynamic value) {
      if (value == null) return null;
      if (value is num) return value;
      return num.tryParse(value.toString());
    }

    return MarketPrice(
      id: int.tryParse((json['id'] ?? '').toString()),
      market: (json['market'] ?? '').toString(),
      district: (json['district'] ?? '').toString(),
      state: (json['state'] ?? '').toString(),
      commodity: (json['commodity'] ?? '').toString(),
      arrivalDate: (json['arrival_date'] ?? '').toString(),
      minPrice: readNumber(json['min_price']),
      maxPrice: readNumber(json['max_price']),
      modalPrice: readNumber(json['modal_price']),
      priceUnit: json['price_unit']?.toString(),
      unitStatus: json['price_unit_status']?.toString(),
      verificationStatus: json['source_verification_status']?.toString(),
      variety: json['variety']?.toString(),
      grade: json['grade']?.toString(),
    );
  }
}
