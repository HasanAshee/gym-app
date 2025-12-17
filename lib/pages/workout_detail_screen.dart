import 'package:flutter/material.dart';
import '../models/models.dart';
import '../pages/workout_screen.dart';

class WorkoutDetailScreen extends StatelessWidget {
  final Map<String, dynamic> workoutData;
  final String workoutId;

  const WorkoutDetailScreen({
    super.key,
    required this.workoutData,
    required this.workoutId,
  });

  @override
  Widget build(BuildContext context) {
    final title = workoutData['title'] ?? 'Entrenamiento';
    final exercises = (workoutData['exercises'] as List?) ?? [];
    
    final dateString = workoutData['date'] ?? DateTime.now().toIso8601String();
    final date = DateTime.parse(dateString);
    final formattedDate = "${date.day}/${date.month}/${date.year}";

    return Scaffold(
      appBar: AppBar(
        title: Text(formattedDate),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final workoutObject = Workout.fromMap(workoutData, workoutId);

          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => WorkoutScreen(initialWorkout: workoutObject),
            ),
            (route) => false,
          );
        },
        icon: const Icon(Icons.fitness_center),
        label: const Text("Entrenar esta Rutina"),
        backgroundColor: Colors.blueAccent,
      ),
      
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            width: double.infinity,
            color: Colors.grey[900],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blueAccent),
                ),
                Text(
                  "${exercises.length} Ejercicios completados",
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: exercises.length,
              itemBuilder: (context, index) {
                final exercise = exercises[index] as Map<String, dynamic>;
                final name = exercise['name'] ?? 'Ejercicio';
                final sets = (exercise['sets'] as List?) ?? [];

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const Divider(),
                        Table(
                          columnWidths: const {
                            0: FlexColumnWidth(1), 
                            1: FlexColumnWidth(2), 
                            2: FlexColumnWidth(2), 
                          },
                          children: [
                            const TableRow(children: [
                              Padding(padding: EdgeInsets.all(4), child: Text('#', style: TextStyle(color: Colors.grey))),
                              Padding(padding: EdgeInsets.all(4), child: Center(child: Text('KG', style: TextStyle(color: Colors.grey)))),
                              Padding(padding: EdgeInsets.all(4), child: Center(child: Text('REPS', style: TextStyle(color: Colors.grey)))),
                            ]),
                            ...sets.map((s) {
                              final setMap = s as Map<String, dynamic>;
                              return TableRow(children: [
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Text("#${setMap['id']}"),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Center(child: Text("${setMap['weight']}")),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Center(child: Text("${setMap['reps']}")),
                                ),
                              ]);
                            }).toList(),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}