import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  
  bool isLoading = true;
  List<Workout> allWorkouts = [];
  List<String> exerciseNames = [];
  String? selectedExercise;
  
  List<FlSpot> chartSpots = [];
  List<String> chartDates = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final snapshot = await FirebaseFirestore.instance
        .collection('history')
        .where('userId', isEqualTo: uid)
        .orderBy('date', descending: false)
        .get();

    List<Workout> loadedWorkouts = [];
    Set<String> uniqueNames = {};

    for (var doc in snapshot.docs) {
      final workout = Workout.fromMap(doc.data(), doc.id);
      loadedWorkouts.add(workout);

      for (var ex in workout.exercises) {
        uniqueNames.add(ex.name);
      }
    }

    setState(() {
      allWorkouts = loadedWorkouts;
      exerciseNames = uniqueNames.toList()..sort();
      if (exerciseNames.isNotEmpty) {
        selectedExercise = exerciseNames.first;
        _generateChartData();
      }
      isLoading = false;
    });
  }

  void _generateChartData() {
    if (selectedExercise == null) return;

    Map<String, double> dailyRecords = {};

    for (var workout in allWorkouts) {
      try {
        final exercise = workout.exercises.firstWhere(
          (e) => e.name == selectedExercise,
        );

        double sessionMax = 0;
        for (var set in exercise.sets) {
          if (set.isCompleted && set.weight > sessionMax) {
            sessionMax = set.weight;
          }
        }

        if (sessionMax > 0) {
          final date = workout.date;
          final dateKey = "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}";

          if (dailyRecords.containsKey(dateKey)) {
            if (sessionMax > dailyRecords[dateKey]!) {
              dailyRecords[dateKey] = sessionMax;
            }
          } else {
            dailyRecords[dateKey] = sessionMax;
          }
        }
      } catch (e) {
      }
    }

    List<FlSpot> spots = [];
    List<String> dates = [];
    int index = 0;

    dailyRecords.forEach((dateKey, maxWeight) {
      spots.add(FlSpot(index.toDouble(), maxWeight));
      dates.add(dateKey);
      index++;
    });

    setState(() {
      chartSpots = spots;
      chartDates = dates;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mi Progreso")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  DropdownButton<String>(
                    value: selectedExercise,
                    isExpanded: true,
                    hint: const Text("Selecciona un ejercicio"),
                    items: exerciseNames.map((name) {
                      return DropdownMenuItem(
                        value: name,
                        child: Text(name),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        selectedExercise = val;
                        _generateChartData();
                      });
                    },
                  ),
                  
                  const SizedBox(height: 30),

                  if (chartSpots.isNotEmpty)
                    Expanded(
                      child: LineChart(
                        LineChartData(
                          gridData: const FlGridData(show: true, drawVerticalLine: false),
                          
                          titlesData: FlTitlesData(
                            leftTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: true, reservedSize: 40),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  int index = value.toInt();
                                  if (index >= 0 && index < chartDates.length) {
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Text(
                                        chartDates[index],
                                        style: const TextStyle(fontSize: 10),
                                      ),
                                    );
                                  }
                                  return const Text('');
                                },
                              ),
                            ),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          ),
                          
                          borderData: FlBorderData(show: false),
                          
                          lineBarsData: [
                            LineChartBarData(
                              spots: chartSpots,
                              isCurved: true,
                              color: Colors.blueAccent,
                              barWidth: 4,
                              isStrokeCapRound: true,
                              dotData: const FlDotData(show: true),
                              belowBarData: BarAreaData(
                                show: true,
                                color: Colors.blueAccent.withOpacity(0.2),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    const Expanded(
                      child: Center(
                        child: Text("No hay datos suficientes para graficar este ejercicio."),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}