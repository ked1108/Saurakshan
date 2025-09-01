import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:saurakshan/utils/misc.dart';
import 'package:saurakshan/utils/weather.dart';
import 'package:saurakshan/widgets/key_val.dart';

class WeatherScreen extends StatefulWidget {
  @override
  _WeatherScreenState createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  Future<Map<String, dynamic>?>? _weatherData;

  @override
  void initState() {
    super.initState();
    _weatherData = getTodaysForecast();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FutureBuilder<Map<String, dynamic>?>(
          future: _weatherData,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return WeatherWidget(weatherData: snapshot.data!);
            } else if (snapshot.hasError) {
              return Text('Error: ${snapshot.error}');
            }
            // Display loading indicator while waiting
            return const CircularProgressIndicator();
          },
        ),
      ),
    );
  }
}

class WeatherWidget extends StatelessWidget {
  final Map<String, dynamic> weatherData;

  const WeatherWidget({required this.weatherData});

  @override
  Widget build(BuildContext context) {
    // Extract relevant data
    final ThemeData theme = Theme.of(context);
    final todayForecast = weatherData['DailyForecasts'][0];
    final maxTemp = todayForecast['Temperature']['Maximum']['Value'];
    final minTemp = todayForecast['Temperature']['Minimum']['Value'];
    // final avgTemp = todayForecast['Temperature']['Average']['Value'];
    final dayIcon = todayForecast['Day']['Icon'];
    final formattedDayIcon = '$dayIcon'.padLeft(2, '0');
    final dayIconPhrase = todayForecast['Day']['IconPhrase'];
    final sunriseTime = todayForecast['Sun']['Rise'];
    final formatSunRise = formatTime(sunriseTime);
    final sunsetTime = todayForecast['Sun']['Set'];
    final formatSunSet = formatTime(sunsetTime);
    final uvIndex = todayForecast['AirAndPollen'][5]['Value'];
    final humidity = todayForecast['Day']['RelativeHumidity']['Average'];
    final chanceOfRain = todayForecast['Day']['RainProbability'];

    return Card(
        elevation: 8.0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
        color: theme.colorScheme.secondaryContainer.withOpacity(0.3),
        child: Container(
          // margin: EdgeInsets.all(10.0),
          height: 600,
          width: 350,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.network(
                      'https://developer.accuweather.com/sites/default/files/$formattedDayIcon-s.png',
                      scale: 0.5),
                  Text(dayIconPhrase, style: TextStyle(fontSize: 50.0)),
                  // Text('$avgTemp')
                ]),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  valueKeyWidget(maxTemp.toString(), "Max Temp", context),
                  valueKeyWidget(minTemp.toString(), "Min Temp", context)
                ],
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  valueKeyWidget(formatSunRise, "Sunrise", context),
                  valueKeyWidget(formatSunSet, "Sunset", context)
                ],
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  valueKeyWidget(uvIndex.toString(), "UVIndex", context),
                  valueKeyWidget(humidity.toString(), "Humidity", context)
                ],
              ),
              valueKeyWidget(chanceOfRain.toString()+"%", "Chance of Rain", context)
            ].map((row) => Padding(
              padding: const EdgeInsets.fromLTRB(8.0, 30.0, 8.0, 0.0), // Adjust padding as needed
              child: row,
              )).toList(),
          ),
        ));
  }
}
