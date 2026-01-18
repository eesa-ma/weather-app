import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:weather_app/additional_info_item.dart';
import 'package:weather_app/hourly_forecast_item.dart';
import 'package:http/http.dart' as http;
import 'package:weather_app/secret_api_key.dart';
import 'package:intl/intl.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final List<String> cities = [
    'Ernakulam',
    'Chennai',
    'Dubai',
    'Delhi',
    'Patna',
  ];
  late String cityName = 'Ernakulam';
  Future<Map<String, dynamic>> getCurrentWeather() async {
    try {
      final result = await http.get(
        Uri.parse(
          'https://api.openweathermap.org/data/2.5/forecast?q=$cityName&APPID=$openWeatherAPIKey',
        ),
      );

      final data = jsonDecode(result.body);

      if (data['cod'] != '200') {
        throw 'Unexpected error occured';
      }

      return data;
    } catch (e) {
      throw e.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //APP BAR
      appBar: AppBar(
        title:
            // Text(
            //   cityName,
            //   style: const TextStyle(fontWeight: FontWeight.bold),
            // ),
            DropdownButton<String>(
              value: cityName,
              underline: Container(),
              icon: Icon(Icons.arrow_drop_down),
              items: cities.map<DropdownMenuItem<String>>((String city) {
                return DropdownMenuItem<String>(value: city, child: Text(city));
              }).toList(),
              onChanged: (String? newCity) {
                setState(() {
                  cityName = newCity ?? cityName;
                });
              },
            ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              setState(() {});
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
        leading: Icon(Icons.location_city),
      ),
      body: FutureBuilder(
        future: getCurrentWeather(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: const CircularProgressIndicator.adaptive());
          }

          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          final data = snapshot.data!;

          final currentWeatherData = data['list'][0];
          final currentTemp = currentWeatherData['main']['temp'] - 273.15;
          final currentSky = currentWeatherData['weather'][0]['main'];
          final humidity = currentWeatherData['main']['humidity'].toString();
          final pressure = currentWeatherData['main']['pressure'].toString();
          final windSpeed = currentWeatherData['wind']['speed'].toString();

          // if (snapshot.hasData) {}

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //main card
                SizedBox(
                  // making the card to take max
                  width: double.infinity,
                  child: Card(
                    elevation: 5,
                    // color: Colors.white.withValues(alpha: 0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Padding(
                          padding: EdgeInsets.all(15.0),
                          child: Column(
                            spacing: 16,
                            children: [
                              Text(
                                '${currentTemp.toStringAsFixed(2)} °C',
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              Icon(
                                currentSky == 'Clouds' || currentSky == 'Rain'
                                    ? Icons.cloud
                                    : Icons.sunny,
                                size: 64,
                              ),
                              Text(currentSky, style: TextStyle(fontSize: 20)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                //weather forecast cards
                Text(
                  'Hourly Forecast',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                //scroll list using SingleChildScrollView()
                // SingleChildScrollView(
                //   scrollDirection: Axis.horizontal,
                //   child: Row(
                //     children: [
                //       for (int i = 0; i < 5; i++)
                //         HourlyforecastItem(
                //           time:
                //               '${DateTime.fromMillisecondsSinceEpoch(data['list'][i + 1]['dt'] * 1000).hour.toString()}:00',
                //           icon:
                //               data['list'][i + 1]['weather'][0]['main'] ==
                //                       'Clouds' ||
                //                   data['list'][i + 1]['weather'][0]['main'] ==
                //                       'Rain'
                //               ? Icons.cloud
                //               : Icons.sunny,
                //           temperature:
                //               '${(data['list'][i + 1]['main']['temp'] - 273.15).toStringAsFixed(2)} °C',
                //         ),
                //     ],
                //   ),
                // ),

                //scroll list using ListView.builder()
                //using 'intl' package for date formatting
                SizedBox(
                  height: 120,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: 5,
                    itemBuilder: (context, index) {
                      //final time = data['list'][index + 1]['dt'] * 1000;
                      //data['list'][index + 1]['dt'] * 1000.toString(),
                      final hourlyForecast = data['list'][index + 1];
                      final hourlySky = hourlyForecast['weather'][0]['main'];
                      final hourlyTemperature =
                          '${(hourlyForecast['main']['temp'] - 273.15).toStringAsFixed(2)} °C';
                      final time = DateTime.parse(hourlyForecast['dt_txt']);
                      return HourlyforecastItem(
                        time: DateFormat.j().format(time),
                        icon: hourlySky == 'Clouds' || hourlySky == 'Rain'
                            ? Icons.cloud
                            : Icons.sunny,
                        temperature: hourlyTemperature,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                //Additional cards
                Text(
                  'Additional Information',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    AdditionalInfoItem(
                      icon: Icons.water_drop,
                      label: 'Humidity',
                      value: '$humidity %',
                    ),
                    AdditionalInfoItem(
                      icon: Icons.air,
                      label: 'windspeed',
                      value: '$windSpeed km/h',
                    ),
                    AdditionalInfoItem(
                      icon: Icons.beach_access,
                      label: 'pressure',
                      value: '$pressure hPa',
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
