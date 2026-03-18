import 'dart:convert';
import 'package:http/http.dart' as http;


class ApiService {
  static const String _baseUrl = 'https://api.freecurrencyapi.com/v1/latest';
  static const String _apiKey = 'fca_live_GPQ4YNxZWSHO1mJooLkERgAsh6ochGszWUOHPphj';

  Future<double> fetchRate(String base, String target) async {
    final response = await http.get(
      Uri.parse('$_baseUrl?apikey=$_apiKey&base_currency=$base&currencies=$target'),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return (json['data'][target] as num).toDouble();
    } else {
      throw Exception('Failed to load rates');
    }
  }
}