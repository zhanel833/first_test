import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String today = DateTime.now().toString().split(' ')[0];

    return Scaffold(
      appBar: AppBar(
        title: const Text('О приложении'),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Информация о приложении
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Информация о приложении',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text('Это приложение создано как тест.'),
                    Text('Сегодня: $today'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // График заработка
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Заработок по дням',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 20),
                    Container(
                      height: 300,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: 15000,
                          minY: 0,
                          barTouchData: BarTouchData(
                            enabled: true,
                            touchTooltipData: BarTouchTooltipData(
                              tooltipBgColor: Colors.blueGrey,
                              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                String weekDay = _getWeekDay(group.x);
                                return BarTooltipItem(
                                  '$weekDay\n',
                                  TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                  children: <TextSpan>[
                                    TextSpan(
                                      text: '${rod.toY.round()} ₽',
                                      style: TextStyle(
                                        color: Colors.yellow,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          titlesData: FlTitlesData(
                            show: true,
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (double value, TitleMeta meta) {
                                  return Text(
                                    _getWeekDayShort(value.toInt()),
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  );
                                },
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 60,
                                getTitlesWidget: (double value, TitleMeta meta) {
                                  if (value == 0) {
                                    return Text('0');
                                  } else if (value % 5000 == 0) {
                                    return Text('${(value / 1000).toInt()}k');
                                  }
                                  return Text('');
                                },
                              ),
                            ),
                            rightTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          borderData: FlBorderData(
                            show: true,
                            border: Border.all(
                              color: Colors.grey[300]!,
                              width: 1,
                            ),
                          ),
                          barGroups: _generateBarGroups(),
                          gridData: FlGridData(
                            show: true,
                            drawHorizontalLine: true,
                            drawVerticalLine: false,
                            horizontalInterval: 2500,
                            getDrawingHorizontalLine: (value) {
                              return FlLine(
                                color: Colors.grey[200],
                                strokeWidth: 1,
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Статистика
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Статистика за неделю',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    _buildStatRow('Общий заработок:', '${_getTotalEarnings()} ₽'),
                    _buildStatRow('Средний заработок в день:', '${_getAverageEarnings()} ₽'),
                    _buildStatRow('Лучший день:', _getBestDay()),
                    _buildStatRow('Худший день:', _getWorstDay()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Генерация данных для графика (примерные данные заработка за неделю)
  List<BarChartGroupData> _generateBarGroups() {
    final earnings = [8500, 12000, 6500, 9500, 14200, 11000, 7800]; // Пн-Вс

    return earnings.asMap().entries.map((entry) {
      return BarChartGroupData(
        x: entry.key,
        barRods: [
          BarChartRodData(
            toY: entry.value.toDouble(),
            color: _getBarColor(entry.value),
            width: 20,
            borderRadius: BorderRadius.circular(4),
            borderSide: BorderSide(
              color: Colors.white,
              width: 1,
            ),
          ),
        ],
      );
    }).toList();
  }

  // Получение цвета столбца в зависимости от суммы
  Color _getBarColor(int earnings) {
    if (earnings >= 12000) {
      return Colors.green;
    } else if (earnings >= 9000) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  // Получение названия дня недели
  String _getWeekDay(int day) {
    const days = ['Понедельник', 'Вторник', 'Среда', 'Четверг', 'Пятница', 'Суббота', 'Воскресенье'];
    return days[day];
  }

  // Получение сокращенного названия дня недели
  String _getWeekDayShort(int day) {
    const days = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
    return days[day];
  }

  // Расчет общего заработка
  int _getTotalEarnings() {
    final earnings = [8500, 12000, 6500, 9500, 14200, 11000, 7800];
    return earnings.reduce((a, b) => a + b);
  }

  // Расчет среднего заработка
  int _getAverageEarnings() {
    return (_getTotalEarnings() / 7).round();
  }

  // Получение лучшего дня
  String _getBestDay() {
    final earnings = [8500, 12000, 6500, 9500, 14200, 11000, 7800];
    int maxIndex = earnings.indexOf(earnings.reduce((a, b) => a > b ? a : b));
    return '${_getWeekDay(maxIndex)} (${earnings[maxIndex]} ₽)';
  }

  // Получение худшего дня
  String _getWorstDay() {
    final earnings = [8500, 12000, 6500, 9500, 14200, 11000, 7800];
    int minIndex = earnings.indexOf(earnings.reduce((a, b) => a < b ? a : b));
    return '${_getWeekDay(minIndex)} (${earnings[minIndex]} ₽)';
  }

  // Виджет для строки статистики
  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}