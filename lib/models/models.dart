class ExerciseSet {
  final int id;
  final double weight;
  final int reps;
  final bool isCompleted;

  ExerciseSet({
    required this.id,
    required this.weight,
    required this.reps,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'weight': weight,
      'reps': reps,
      'isCompleted': isCompleted,
    };
  }

  factory ExerciseSet.fromMap(Map<String, dynamic> map) {
    return ExerciseSet(
      id: map['id'] ?? 1,
      weight: (map['weight'] as num?)?.toDouble() ?? 0.0, 
      reps: map['reps'] ?? 0,
      isCompleted: map['isCompleted'] ?? false,
    );
  }
}

class Exercise {
  final String id;
  final String name;
  final String? notes;
  final List<ExerciseSet> sets;

  Exercise({
    required this.id,
    required this.name,
    this.notes,
    required this.sets,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'notes': notes,
      'sets': sets.map((s) => s.toMap()).toList(),
    };
  }

  factory Exercise.fromMap(Map<String, dynamic> map) {
    return Exercise(
      id: map['id'] ?? '',
      name: map['name'] ?? 'Sin nombre',
      notes: map['notes'],
      sets: (map['sets'] as List<dynamic>?)
          ?.map((x) => ExerciseSet.fromMap(x))
          .toList() ?? [],
    );
  }
}

class Workout {
  final String id;
  final String title;
  final DateTime date;
  final List<Exercise> exercises;

  Workout({
    required this.id,
    required this.title,
    required this.date,
    required this.exercises,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'date': date.toIso8601String(),
      'exercises': exercises.map((e) => e.toMap()).toList(),
    };
  }

  factory Workout.fromMap(Map<String, dynamic> map, String id) {
    return Workout(
      id: id,
      title: map['title'] ?? 'Rutina',
      date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
      exercises: (map['exercises'] as List<dynamic>?)
          ?.map((x) => Exercise.fromMap(x))
          .toList() ?? [],
    );
  }
}