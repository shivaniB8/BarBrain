import 'drink.dart';

class SavedRecipe {
  final String id;
  final Drink drink;
  final DateTime savedAt;

  SavedRecipe({required this.id, required this.drink, required this.savedAt});

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': drink.name,
        'category': drink.category,
        'tagline': drink.tagline,
        'description': drink.description,
        'ingredients': drink.ingredients,
        'steps': drink.steps,
        'bartender_tip': drink.bartenderTip,
        'emoji': drink.emoji,
        'color_a': drink.colorA,
        'color_b': drink.colorB,
        'saved_at': savedAt.toIso8601String(),
      };

  factory SavedRecipe.fromJson(Map<String, dynamic> json) => SavedRecipe(
        id: json['id'] as String,
        drink: Drink(
          name:         json['name']          as String? ?? '',
          category:     json['category']      as String? ?? '',
          tagline:      json['tagline']        as String? ?? '',
          description:  json['description']   as String? ?? '',
          ingredients:  List<String>.from(json['ingredients'] as List? ?? []),
          steps:        List<String>.from(json['steps']       as List? ?? []),
          bartenderTip: json['bartender_tip'] as String? ?? '',
          emoji:        json['emoji']         as String? ?? '🍸',
          colorA:       json['color_a']       as String? ?? '#C9A84C',
          colorB:       json['color_b']       as String? ?? '#8B6914',
        ),
        savedAt: DateTime.parse(json['saved_at'] as String),
      );
}
