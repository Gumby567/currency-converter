class ExchangeRate {
  final Map<String, dynamic> data;

  ExchangeRate({required this.data});

  factory ExchangeRate.fromJson(Map<String, dynamic> jason) {
    return ExchangeRate(data: jason['data']);
  }

}