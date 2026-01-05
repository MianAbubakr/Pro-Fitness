import 'package:cloud_firestore/cloud_firestore.dart';

class ExerciseModel {
  final String id;
  final String title;
  final String kcal;
  final String time;
  final String level;
  final String img;
  final String category;

  ExerciseModel({
    required this.id,
    required this.title,
    required this.kcal,
    required this.time,
    required this.level,
    required this.img,
    required this.category,
  });

  factory ExerciseModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return ExerciseModel(
      id: doc.id,
      title: data['title'] ?? '',
      kcal: data['kcal'] ?? '',
      time: data['time'] ?? '',
      level: data['level'] ?? 'Beginner',
      img: data['img'] ?? '',
      category: data['category'] ?? 'Cardio',
    );
  }
}