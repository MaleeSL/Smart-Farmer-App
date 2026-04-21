import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class WeatherData {
  final String locationName;
  final double temperature;
  final double windSpeed;
  final int weatherCode;
  final double humidity;
  final List<Map<String, dynamic>> forecast;

  WeatherData({
    required this.locationName,
    required this.temperature,
    required this.windSpeed,
    required this.weatherCode,
    required this.humidity,
    required this.forecast,
  });
}

class WeatherService {
  Future<Position> getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.denied) {
        throw Exception('Location permission denied.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permission permanently denied.');
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  Future<WeatherData> getWeatherByCurrentLocation() async {
    final position = await getCurrentPosition();

    String placeName = 'Current Location';

    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        if (p.locality != null && p.locality!.isNotEmpty) {
          placeName = p.locality!;
        } else if (p.subAdministrativeArea != null &&
            p.subAdministrativeArea!.isNotEmpty) {
          placeName = p.subAdministrativeArea!;
        }
      }
    } catch (_) {}

    return _fetchWeather(
      latitude: position.latitude,
      longitude: position.longitude,
      locationName: placeName,
    );
  }

  Future<WeatherData> getWeatherBySearch(String cityName) async {
    final url = Uri.parse(
      'https://geocoding-api.open-meteo.com/v1/search?name=$cityName&count=1',
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to search location');
    }

    final data = jsonDecode(response.body);

    if (data['results'] == null || data['results'].isEmpty) {
      throw Exception('Location not found');
    }

    final result = data['results'][0];
    final lat = (result['latitude'] as num).toDouble();
    final lon = (result['longitude'] as num).toDouble();
    final name = result['name'] ?? cityName;

    return _fetchWeather(
      latitude: lat,
      longitude: lon,
      locationName: name,
    );
  }

  Future<WeatherData> _fetchWeather({
    required double latitude,
    required double longitude,
    required String locationName,
  }) async {
    final url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=$latitude'
      '&longitude=$longitude'
      '&current=temperature_2m,weather_code,wind_speed_10m,relative_humidity_2m'
      '&daily=weather_code,temperature_2m_max,temperature_2m_min'
      '&timezone=auto'
      '&forecast_days=7',
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch weather');
    }

    final data = jsonDecode(response.body);

    final current = data['current'];
    final daily = data['daily'];

    final List<Map<String, dynamic>> forecast = [];

    for (int i = 0; i < daily['time'].length; i++) {
      forecast.add({
        'day': daily['time'][i],
        'weatherCode': daily['weather_code'][i],
        'max': (daily['temperature_2m_max'][i] as num).toDouble(),
        'min': (daily['temperature_2m_min'][i] as num).toDouble(),
      });
    }

    return WeatherData(
      locationName: locationName,
      temperature: (current['temperature_2m'] as num).toDouble(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      weatherCode: current['weather_code'] as int,
      humidity: (current['relative_humidity_2m'] as num).toDouble(),
      forecast: forecast,
    );
  }

  String getWeatherLabel(int code) {
    if (code == 0) return 'Clear Sky';
    if (code == 1 || code == 2 || code == 3) return 'Partly Cloudy';
    if (code == 45 || code == 48) return 'Fog';
    if (code >= 51 && code <= 67) return 'Rain';
    if (code >= 71 && code <= 77) return 'Snow';
    if (code >= 80 && code <= 82) return 'Showers';
    if (code >= 95) return 'Thunderstorm';
    return 'Unknown';
  }

  IconData getWeatherIcon(int code) {
    if (code == 0) return Icons.wb_sunny;
    if (code == 1 || code == 2 || code == 3) return Icons.cloud;
    if (code == 45 || code == 48) return Icons.foggy;
    if (code >= 51 && code <= 67) return Icons.beach_access;
    if (code >= 71 && code <= 77) return Icons.ac_unit;
    if (code >= 80 && code <= 82) return Icons.grain;
    if (code >= 95) return Icons.thunderstorm;
    return Icons.cloud_queue;
  }

  String formatDay(String isoDate) {
    final date = DateTime.parse(isoDate);
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[date.weekday - 1];
  }

  String getSmartTip(int weatherCode) {
    final condition = getWeatherLabel(weatherCode);

    if (condition.contains('Rain') || condition.contains('Showers')) {
      return 'Rain expected. Delay pesticide spraying and protect harvested crops.';
    } else if (condition.contains('Clear')) {
      return 'Good day for irrigation planning and field inspection.';
    } else if (condition.contains('Thunderstorm')) {
      return 'Avoid field work during storms and secure equipment.';
    } else if (condition.contains('Fog')) {
      return 'Low visibility expected. Delay early transport and field spraying.';
    } else {
      return 'Weather looks stable for normal farm work.';
    }
  }
}