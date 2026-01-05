class MealModel {
  final String id;
  final String name;
  final String kcal;
  final String time;
  final String image;
  final String mealType;
  final String day;
  final bool isLocked;
  // New Fields
  final String fat;
  final String protein;
  final String carbs;
  final String description;

  MealModel({
    required this.id,
    required this.name,
    required this.kcal,
    required this.time,
    required this.image,
    required this.mealType,
    required this.day,
    required this.fat,
    required this.protein,
    required this.carbs,
    required this.description,
    this.isLocked = false,
  });

  factory MealModel.fromFirestore(var doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return MealModel(
      id: doc.id,
      name: data['name'] ?? '',
      kcal: data['kcal'] ?? '',
      time: data['time'] ?? '',
      image: data['image'] ?? '',
      mealType: data['mealType'] ?? 'Breakfast',
      day: data['day'] ?? '20',
      isLocked: data['isLocked'] ?? false,
      // Default values to prevent null errors
      fat: data['fat'] ?? '0 g',
      protein: data['protein'] ?? '0 g',
      carbs: data['carbs'] ?? '0 g',
      description: data['description'] ?? 'No description available.',
    );
  }
}