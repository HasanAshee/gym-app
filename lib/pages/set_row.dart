import 'package:flutter/material.dart';
import '../models/models.dart';

class SetRow extends StatefulWidget {
  final int index; 
  final ExerciseSet set; 
  final Function(ExerciseSet) onUpdate; 

  const SetRow({
    super.key,
    required this.index,
    required this.set,
    required this.onUpdate,
  });

  @override
  State<SetRow> createState() => _SetRowState();
}

class _SetRowState extends State<SetRow> {
  late TextEditingController weightCtrl;
  late TextEditingController repsCtrl;

  @override
  void initState() {
    super.initState();
    weightCtrl = TextEditingController(text: widget.set.weight.toString());
    repsCtrl = TextEditingController(text: widget.set.reps.toString());
  }

  @override
  void dispose() {
    weightCtrl.dispose();
    repsCtrl.dispose();
    super.dispose();
  }
  void _notifyChange() {
    final updatedSet = ExerciseSet(
      id: widget.set.id,
      weight: double.tryParse(weightCtrl.text) ?? 0.0,
      reps: int.tryParse(repsCtrl.text) ?? 0,
      isCompleted: widget.set.isCompleted,
    );
    widget.onUpdate(updatedSet);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      color: widget.set.isCompleted ? Colors.green.withOpacity(0.1) : null,
      child: Row(
        children: [
          Expanded(child: Center(child: Text('#${widget.index + 1}'))),
          
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextField(
                controller: weightCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                textAlign: TextAlign.center,
                decoration: const InputDecoration(border: InputBorder.none),
                onChanged: (_) => _notifyChange(),
              ),
            ),
          ),

          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextField(
                controller: repsCtrl,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(border: InputBorder.none),
                onChanged: (_) => _notifyChange(),
              ),
            ),
          ),

          Expanded(
            child: Center(
              child: Checkbox(
                value: widget.set.isCompleted,
                activeColor: Colors.green,
                onChanged: (val) {
                  final updatedSet = ExerciseSet(
                    id: widget.set.id,
                    weight: widget.set.weight,
                    reps: widget.set.reps,
                    isCompleted: val ?? false,
                  );
                  widget.onUpdate(updatedSet);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}