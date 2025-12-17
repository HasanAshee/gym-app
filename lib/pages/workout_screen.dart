import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gymapp/pages/history_screen.dart';
import 'package:gymapp/pages/progress_screen.dart';
import 'dart:async';
import 'package:gymapp/pages/set_row.dart';
import '../models/models.dart';

class WorkoutScreen extends StatefulWidget {
  final Workout? initialWorkout; 

  const WorkoutScreen({super.key, this.initialWorkout});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  late Workout workout;

  Timer? _timer;
  int _secondsRemaining = 0;
  bool _isTimerRunning = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void startRestTimer({int seconds = 90}) {
    _timer?.cancel();
    
    setState(() {
      _secondsRemaining = seconds;
      _isTimerRunning = true;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_secondsRemaining > 0) {
          _secondsRemaining--;
        } else {
          _stopTimer(); 
        }
      });
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() {
      _isTimerRunning = false;
    });
  }
  
  String get _formattedTime {
    final minutes = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  void initState() {
    super.initState();

    if (widget.initialWorkout != null) {
      final old = widget.initialWorkout!;
      
      workout = Workout(
        id: DateTime.now().toIso8601String(), 
        title: old.title,                     
        date: DateTime.now(),                 
        exercises: old.exercises.map((ex) {
          return Exercise(
            id: DateTime.now().toString() + ex.name, 
            name: ex.name,
            notes: ex.notes,
            sets: ex.sets.map((s) => ExerciseSet(
              id: s.id,
              weight: s.weight,
              reps: s.reps,
              isCompleted: false,
            )).toList(),
          );
        }).toList(),
      );
    } else {
      workout = Workout(
        id: DateTime.now().toIso8601String(),
        title: 'Nueva Rutina',
        date: DateTime.now(),
        exercises: [],
      );
    }
  }

  void _addNewExercise() {
    String newExerciseName = "";

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Nuevo Ejercicio"),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(hintText: "Ej: Press Militar"),
          onChanged: (value) {
            newExerciseName = value;
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar"),
          ),
          FilledButton(
            onPressed: () {
              if (newExerciseName.isNotEmpty) {
                setState(() {
                  workout.exercises.add(Exercise(
                    id: DateTime.now().toString(),
                    name: newExerciseName,
                    sets: [
                      ExerciseSet(id: 1, weight: 0, reps: 0, isCompleted: false),
                    ],
                  ));
                });
                Navigator.pop(context); 
              }
            },
            child: const Text("Agregar"),
          ),
        ],
      ),
    );
  }

  Future<void> _finishWorkout() async {
    
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: No hay usuario logueado')),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (c) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final workoutData = workout.toMap();
      
      final dataToSave = {
        ...workoutData,
        'userId': user.uid,
      };
      
      await FirebaseFirestore.instance.collection('history').add(dataToSave);
      // --------------------------------------------------------

      if (context.mounted) {
        Navigator.pop(context); 
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Entrenamiento guardado! ☁️'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void handleSetToggle(int exerciseIndex, int setIndex, bool? value) {
    setState(() {
      final oldSet = workout.exercises[exerciseIndex].sets[setIndex];
      workout.exercises[exerciseIndex].sets[setIndex] = ExerciseSet(
        id: oldSet.id, 
        weight: oldSet.weight, 
        reps: oldSet.reps, 
        isCompleted: value ?? false
      );

      if (value == true) {
        FocusScope.of(context).unfocus(); 
        
        startRestTimer(seconds: 60);
      }
    });
  }

  void handleAddSet(int exerciseIndex) {
    setState(() {
      final exercise = workout.exercises[exerciseIndex];
      
      double newWeight = 0;
      int newReps = 0;
      int newId = 1;

      if (exercise.sets.isNotEmpty) {
        final lastSet = exercise.sets.last;
        newWeight = lastSet.weight;
        newReps = lastSet.reps;
        newId = lastSet.id + 1;
      }

      exercise.sets.add(ExerciseSet(
        id: newId,
        weight: newWeight,
        reps: newReps,
        isCompleted: false,
      ));
    });
  }

  void _editTitle() {
    String newTitle = workout.title;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Nombre de la Rutina"),
        content: TextField(
          autofocus: true,
          controller: TextEditingController(text: workout.title),
          decoration: const InputDecoration(hintText: "Ej: Día de Pierna"),
          onChanged: (value) {
            newTitle = value;
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar"),
          ),
          FilledButton(
            onPressed: () {
              setState(() {
                workout = Workout(
                  id: workout.id,
                  title: newTitle.isEmpty ? "Sin Nombre" : newTitle,
                  date: workout.date,
                  exercises: workout.exercises,
                );
              });
              Navigator.pop(context);
            },
            child: const Text("Guardar"),
          ),
        ],
      ),
    );
  }

  void handleDeleteSet(int exerciseIndex, int setIndex) {
    setState(() {
      workout.exercises[exerciseIndex].sets.removeAt(setIndex);
    });
  }

  void handleSetUpdate(int exerciseIndex, int setIndex, ExerciseSet newSet) {
    setState(() {
      workout.exercises[exerciseIndex].sets[setIndex] = newSet;

      if (newSet.isCompleted) {
        FocusScope.of(context).unfocus(); 
        startRestTimer(seconds: 60);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.logout),
          tooltip: "Cerrar Sesión",
          onPressed: () async {
            await FirebaseAuth.instance.signOut();
          },
        ),
       title: InkWell(
          onTap: _editTitle,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(workout.title),
                const SizedBox(width: 8),
                const Icon(Icons.edit, size: 16, color: Colors.white54),
              ],
            ),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.timer_outlined)),
          
          IconButton(
            icon: const Icon(Icons.show_chart),
            onPressed: () {
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => const ProgressScreen()),
              );
            },
          ),

          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => const HistoryScreen()),
              );
            },
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.only(bottom: 100),
        itemCount: workout.exercises.length + 1,
        itemBuilder: (context, index) {
          if (index == workout.exercises.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              child: ElevatedButton(
                onPressed: _finishWorkout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "TERMINAR RUTINA",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            );
          }

          final exercise = workout.exercises[index];
          return ExerciseCard(
            exercise: exercise,
            onSetUpdate: (setIndex, newSet) => handleSetUpdate(index, setIndex, newSet),
            onAddSet: () => handleAddSet(index),
            onDeleteSet: (setIndex) => handleDeleteSet(index, setIndex),
          );
        },
      ),

      bottomSheet: _isTimerRunning ? Container(
        color: const Color(0xFF1A1A1A),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.timer, color: Colors.blueAccent),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Descanso",
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Text(
                  _formattedTime,
                  style: const TextStyle(
                    color: Colors.white, 
                    fontSize: 20, 
                    fontWeight: FontWeight.bold
                  ),
                ),
              ],
            ),
            const Spacer(),
            IconButton(
              onPressed: () => setState(() => _secondsRemaining += 30),
              icon: const Icon(Icons.add_circle_outline, color: Colors.white),
            ),
            IconButton(
              onPressed: _stopTimer,
              icon: const Icon(Icons.close, color: Colors.redAccent),
            ),
          ],
        ),
      ) : null,
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewExercise,
        child: const Icon(Icons.add),
        tooltip: "Agregar Ejercicio",
      ),
    );
  }
}


class ExerciseCard extends StatelessWidget {
  final Exercise exercise;
  final Function(int setIndex, ExerciseSet newSet) onSetUpdate;
  final VoidCallback onAddSet;
  final Function(int setIndex) onDeleteSet;

  const ExerciseCard({
    super.key,
    required this.exercise,
    required this.onSetUpdate,
    required this.onAddSet,
    required this.onDeleteSet,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(exercise.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
              ],
            ),
            const Divider(),
          
            const Row(
              children: [
                Expanded(child: Center(child: Text('SET'))),
                Expanded(child: Center(child: Text('KG'))),
                Expanded(child: Center(child: Text('REPS'))),
                Expanded(child: Center(child: Text('LISTO'))),
              ],
            ),
            const SizedBox(height: 8),

            ...exercise.sets.asMap().entries.map((entry) {
            int setIndex = entry.key;
            var set = entry.value;

            return Dismissible(
              key: ValueKey('${exercise.id}_${set.id}'), 
              
              direction: DismissDirection.endToStart,
            
              background: Container(
                color: Colors.red,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              
              onDismissed: (direction) {
                onDeleteSet(setIndex);
              },

              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: SetRow(
                  index: setIndex,
                  set: set,
                  onUpdate: (updatedSet) => onSetUpdate(setIndex, updatedSet),
                ),
              ),
            );
            }).toList(),

            Padding(
              padding: const EdgeInsets.only(top: 10.0),
              child: SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: onAddSet,
                  icon: const Icon(Icons.add),
                  label: const Text("Agregar Serie"),
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.grey[850],
                    foregroundColor: Colors.blueAccent,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

