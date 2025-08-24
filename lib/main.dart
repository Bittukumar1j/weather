import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:lottie/lottie.dart';

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Weather App",
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const WeatherHomePage(),
    );
  }
}

class WeatherHomePage extends StatefulWidget {
  const WeatherHomePage({super.key});

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends State<WeatherHomePage> {
  final TextEditingController _controller = TextEditingController();
  String city = "London";
  Map<String, dynamic>? weatherData;
  bool isLoading = false;

  Future<void> fetchWeather(String cityName) async {
    setState(() {
      isLoading = true;
    });

    final url = Uri.parse(
        "https://api.openweathermap.org/data/2.5/weather?q=$cityName&appid=f35bdf2d43f6497f373d7b2396c9572e&units=metric");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      setState(() {
        weatherData = jsonDecode(response.body);
        isLoading = false;
      });
    } else {
      setState(() {
        weatherData = null;
        isLoading = false;
      });
    }
  }

  String getAnimation(String condition) {
    if (condition.contains("cloud")) {
      return "https://assets9.lottiefiles.com/packages/lf20_jmBauI.json";
    } else if (condition.contains("rain")) {
      return "https://assets2.lottiefiles.com/packages/lf20_jmBauI-rain.json";
    } else if (condition.contains("clear")) {
      return "https://assets9.lottiefiles.com/packages/lf20_jmBauI-sun.json";
    } else {
      return "https://assets2.lottiefiles.com/packages/lf20_jmBauI.json";
    }
  }

  @override
  void initState() {
    super.initState();
    fetchWeather(city);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🌦 Weather App"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Search Bar
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: "Enter city name",
                      filled: true,
                      fillColor: Colors.white24,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {
                    if (_controller.text.isNotEmpty) {
                      fetchWeather(_controller.text);
                      _controller.clear();
                    }
                  },
                  child: const Text("Search"),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Weather Data Section
            Expanded(
              child: Center(
                child: isLoading
                    ? const CircularProgressIndicator()
                    : weatherData == null
                    ? const Text("No data available")
                    : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Weather Animation
                    SizedBox(
                      height: 200,
                      child: Lottie.network(
                        getAnimation(
                          weatherData!['weather'][0]['description']
                              .toString()
                              .toLowerCase(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      "${weatherData!['name']}, ${weatherData!['sys']['country']}",
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "${weatherData!['main']['temp']}°C",
                      style: const TextStyle(
                          fontSize: 40, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      weatherData!['weather'][0]['description']
                          .toString()
                          .toUpperCase(),
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceEvenly,
                      children: [
                        Column(
                          children: [
                            const Icon(Icons.water_drop, size: 30),
                            Text(
                                "Humidity: ${weatherData!['main']['humidity']}%"),
                          ],
                        ),
                        Column(
                          children: [
                            const Icon(Icons.air, size: 30),
                            Text(
                                "Wind: ${weatherData!['wind']['speed']} m/s"),
                          ],
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
