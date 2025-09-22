import 'package:flutter/material.dart';
import 'package:first_test/service/unit_service.dart';
import 'package:first_test/screens/about_screen.dart';
import 'package:first_test/screens/settings_screen.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
class FirstScreen extends StatefulWidget {
   const  FirstScreen({super.key});
   @override
   State<FirstScreen> createState() => _FirstScreenState();
}

class _FirstScreenState extends State<FirstScreen>{
  final TextEditingController _textController = TextEditingController();
  final UnitService _unitService = UnitService();

  late String selectedUnit;
  late List<String> units;
  int _selectedIndex = 0;
  @override
  void initState() {
    super.initState();
    selectedUnit = _unitService.getDefaultUnit();
    units = _unitService.getUnits();
    _getFcmToken();
    _subscribeToTopic();
  }

  Future<void> _subscribeToTopic() async {
    await FirebaseMessaging.instance.subscribeToTopic('all_users');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('подписка на all_users')),
    );
    print('Подписались на тему: all_users');
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Выбери Единицы измерения'),leading: Builder(
        builder: (BuildContext context) {
          return IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          );
        },
      ),),
      bottomNavigationBar: BottomNavigationBar(currentIndex: _selectedIndex,
      onTap: _onItemTapped,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Главная'),
        BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Настройки'),
        BottomNavigationBarItem(icon: Icon(Icons.info), label: 'О приложении'),
      ],),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              child: Text('Меню', style: TextStyle(color: Colors.white)),
            ),
            ListTile(
              title: const Text('Настройки'),
              onTap: () {
                Navigator.pop(context); // закрываем Drawer
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SettingsScreen()),
                );
              },
            ),
            ListTile(
              title: const Text('О приложении'),
              onTap: () {
                Navigator.pop(context); // закрываем Drawer
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AboutScreen()),
                );
              },
            ),
          ],
        ),
      ),
      body:  _getCurrentBody(),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
  Widget _getCurrentBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildMainContent(); // твой текущий Column с TextField, Dropdown и т.д.
      case 1:
        return const SettingsScreen();
      case 2:
        return const AboutScreen();
      default:
        return FirstScreen();
    }
  }




  Widget _buildMainContent() {
    return Padding(

      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Текущий выбор:'),
          const SizedBox(height: 24),
          DropdownButtonFormField<String>(
            value: selectedUnit,
            decoration: const InputDecoration(
              labelText: 'Единица измерения',
              border: OutlineInputBorder(),
            ),
            items: units.map((unit) {
              return DropdownMenuItem<String>(
                value: unit,
                child: Text(unit),
              );
            }).toList(),
            onChanged: (newValue) {
              setState(() {
                selectedUnit = newValue!;
              });
            },
          ),
          const SizedBox(height: 24),

          TextField(
            decoration: const InputDecoration(
              labelText: "Введите текст",
              hintText: "Например: hello",
              border: OutlineInputBorder(),
            ),
            controller: _textController,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              print('Введено: ${_textController.text}, Выбрано: $selectedUnit');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Введено: ${_textController.text}, Выбрано: $selectedUnit'),
                ),
              );
            },
            child: const Text("Показать результат"),
          ),
          ElevatedButton(
            onPressed: _checkLocationPermission,
            child: const Text('Получить моё местоположение'),
          ),
        ],
      ),
    );
  }



  Future<void> _checkLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // Пользователь отказал
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Доступ к местоположению отклонён')),
        );
        return;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      // Пользователь отказал навсегда — нужно вручную в настройки
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Разрешите доступ в настройках устройства')),
      );
      return;
    }

    // Разрешение получено — можно получить координаты
    _getCurrentLocation();
  }


  Future<void> _getCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      print('Широта: ${position.latitude}, Долгота: ${position.longitude}');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Ваше местоположение:\n${position.latitude}, ${position.longitude}',
          ),
        ),
      );
    } catch (e) {
      print('Ошибка получения местоположения: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось получить местоположение')),
      );
    }
  }

  Future<void> _getFcmToken() async {
    NotificationSettings settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('Пользователь разрешил уведомления');
    } else {
      print('Пользователь запретил уведомления');
    }

    final fcmToken = await FirebaseMessaging.instance.getToken();
    if (fcmToken != null) {
      print('FCM Token: $fcmToken');
    }
  }


}