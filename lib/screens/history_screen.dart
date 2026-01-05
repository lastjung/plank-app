import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../models/workout.dart';

class HistoryScreen extends StatelessWidget {
  final DBService _dbService = DBService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('운동 기록', style: TextStyle(color: Colors.amber)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.amber),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder<List<Workout>>(
        future: _dbService.getWorkouts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: Colors.amber));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('기록이 없습니다.', style: TextStyle(color: Colors.grey, fontSize: 18)));
          }
          final workouts = snapshot.data!;
          return ListView.builder(
            itemCount: workouts.length,
            itemBuilder: (context, index) {
              final workout = workouts[index];
              return ListTile(
                leading: Icon(Icons.fitness_center, color: Colors.amber),
                title: Text('${workout.durationSeconds}초 플랭크', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                subtitle: Text(workout.dateTime, style: TextStyle(color: Colors.grey)),
                trailing: Text('#${workouts.length - index}', style: TextStyle(color: Colors.amber.withOpacity(0.5))),
              );
            },
          );
        },
      ),
    );
  }
}
