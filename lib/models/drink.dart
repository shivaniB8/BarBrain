class Drink {
  final String name;
  final String category;
  final String tagline;
  final String description;
  final List<String> ingredients;
  final List<String> steps;
  final String bartenderTip;
  final String emoji;
  final String colorA;
  final String colorB;

  Drink({
    required this.name,
    required this.category,
    required this.tagline,
    required this.description,
    required this.ingredients,
    required this.steps,
    required this.bartenderTip,
    this.emoji  = '🍸',
    this.colorA = '#C9A84C',
    this.colorB = '#8B6914',
  });

  factory Drink.fromJson(Map<String, dynamic> json) => Drink(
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
      );
}

class HistoryItem {
  final String name;
  final List<String> ingredients;
  final String? category;
  final String? vibe;

  HistoryItem({
    required this.name,
    required this.ingredients,
    this.category,
    this.vibe,
  });
}
