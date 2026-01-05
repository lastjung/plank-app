class Workout {
  final int? id;
  final String dateTime;
  final int durationSeconds;

  Workout({
    this.id,
    required this.dateTime,
    required this.durationSeconds,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'dateTime': dateTime,
      'durationSeconds': durationSeconds,
    };
  }

  factory Workout.fromMap(Map<String, dynamic> map) {
    return Workout(
      id: map['id'],
      dateTime: map['dateTime'],
      durationSeconds: map['durationSeconds'],
    );
  }
}
