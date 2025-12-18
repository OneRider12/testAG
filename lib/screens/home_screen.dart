import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/firebase_service.dart';
import '../services/weather_service.dart';
import '../models/todo.dart';
import '../models/transaction.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Todo> _todayTodos = [];
  double _totalBalance = 0.0;
  bool _isBalanceVisible = false;

  // Weather state
  Map<String, dynamic>? _weatherData;
  bool _isLoadingWeather = true;
  String _weatherError = '';

  final FirebaseService _firebaseService = FirebaseService();

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  void _loadWeather() async {
    try {
      final weatherService = WeatherService();
      final data = await weatherService.getCurrentWeather();

      if (mounted) {
        setState(() {
          _weatherData = data;
          _isLoadingWeather = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _weatherError = e.toString();
          _isLoadingWeather = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('> HOME_MENU'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildWeatherCard(),
              const SizedBox(height: 24),
              StreamBuilder<List<Transaction>>(
                stream: _firebaseService.getTransactions(),
                builder: (context, snapshot) {
                  double balance = 0.0;
                  if (snapshot.hasData) {
                    balance = snapshot.data!.fold(0.0, (sum, item) {
                      return sum +
                          (item.isExpense ? -item.amount : item.amount);
                    });
                  }
                  return _buildMenuButton(
                    context,
                    title: '[1] MONEY MANAGER',
                    icon: Icons.attach_money,
                    route: '/money_manager',
                    content: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        const Text(
                          'Balance: ',
                          style: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                        Text(
                          _isBalanceVisible
                              ? NumberFormat.currency(symbol: '฿')
                                  .format(balance)
                              : '***',
                          style: TextStyle(
                            color: balance >= 0
                                ? Theme.of(context).colorScheme.primary
                                : Colors.red,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: Icon(
                            _isBalanceVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                            size: 16,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            setState(() {
                              _isBalanceVisible = !_isBalanceVisible;
                            });
                          },
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    iconColor: Colors.greenAccent,
                  );
                },
              ),
              const SizedBox(height: 24),
              StreamBuilder<List<Todo>>(
                stream: _firebaseService.getTodos(),
                builder: (context, snapshot) {
                  List<Todo> todayTodos = [];
                  if (snapshot.hasData) {
                    final now = DateTime.now();
                    final today = DateTime(now.year, now.month, now.day);
                    todayTodos = snapshot.data!.where((todo) {
                      final todoDate = DateTime(
                          todo.date.year, todo.date.month, todo.date.day);
                      return todoDate.isAtSameMomentAs(today) &&
                          !todo.isCompleted;
                    }).toList();
                  }
                  return _buildMenuButton(
                    context,
                    title: '[2] CALENDAR & TO-DO',
                    icon: Icons.calendar_today,
                    route: '/calendar_todo',
                    content: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (todayTodos.isEmpty)
                          const Text(
                            'No tasks for today',
                            style: TextStyle(color: Colors.grey, fontSize: 14),
                          )
                        else
                          ...todayTodos.take(3).map((todo) => Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 2.0),
                                child: Text(
                                  '- [${DateFormat('HH:mm').format(todo.date)}] ${todo.title}',
                                  style: const TextStyle(
                                      color: Colors.grey, fontSize: 14),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              )),
                        if (todayTodos.length > 3)
                          Text(
                            '...and ${todayTodos.length - 3} more',
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 12),
                          ),
                      ],
                    ),
                    iconColor: Colors.purpleAccent,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeatherCard() {
    return InkWell(
      onTap: () {
        setState(() {
          _isLoadingWeather = true;
          _weatherError = '';
        });
        _loadWeather();
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Icon(Icons.cloud, size: 32, color: Colors.cyanAccent),
                const SizedBox(width: 12),
                const Text(
                  '[0] WEATHER',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(
              color:
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
              thickness: 1,
              indent: 32,
              endIndent: 32,
            ),
            const SizedBox(height: 12),
            if (_isLoadingWeather)
              const Center(child: CircularProgressIndicator())
            else if (_weatherError.isNotEmpty)
              Center(
                child: Text(
                  _weatherError.contains('denied')
                      ? 'No Location/Weather Permission.'
                      : 'Error: $_weatherError',
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              )
            else if (_weatherData != null)
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Icon(Icons.thermostat, color: Colors.orange),
                          const SizedBox(height: 4),
                          Text(
                            '${_weatherData!['current']['temperature_2m']}°C',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Icon(Icons.water_drop, color: Colors.blue),
                          const SizedBox(height: 4),
                          Text(
                            '${_weatherData!['current']['relative_humidity_2m']}%',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    WeatherService().getWeatherDescription(
                        _weatherData!['current']['weather_code']),
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              )
            else
              const Center(child: Text('No Data')),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuButton(BuildContext context,
      {required String title,
      required IconData icon,
      required String route,
      required Widget content,
      required Color iconColor}) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, route).then((_) => _loadData()),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Icon(icon, size: 32, color: iconColor),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(
              color:
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
              thickness: 1,
              indent: 32,
              endIndent: 32,
            ),
            const SizedBox(height: 12),
            content,
          ],
        ),
      ),
    );
  }
}
