import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/drink.dart';
import '../models/saved_recipe.dart';

const _categories = [
  {'id': 'alcoholic', 'label': '🍹 Cocktail'},
  {'id': 'mocktail', 'label': '🥤 Mocktail'},
  {'id': 'milk', 'label': '🥛 Milk-based'},
  {'id': 'soda', 'label': '🫧 Soda-based'},
  {'id': 'hot', 'label': '☕ Hot Drink'},
  {'id': 'any', 'label': '🎲 Surprise Me'},
];

const _vibes = [
  {'id': 'refreshing', 'label': '❄️ Refreshing'},
  {'id': 'strong', 'label': '💪 Strong'},
  {'id': 'sweet', 'label': '🍬 Sweet'},
  {'id': 'citrusy', 'label': '🍋 Citrusy'},
];

const kQuickAdd = [
  'Vodka', 'Rum', 'Whiskey', 'Gin', 'Tequila', 'Beer', 'Wine',
  'Milk', 'Lemon', 'Lime', 'Orange Juice', 'Soda Water', 'Tonic Water',
  'Mint', 'Ice', 'Sugar Syrup', 'Honey', 'Ginger Beer', 'Cola',
  'Coconut Milk', 'Coffee', 'Tea', 'Cream', 'Grenadine',
];

List<Map<String, String>> get kCategories =>
    _categories.map((e) => Map<String, String>.from(e)).toList();

List<Map<String, String>> get kVibes =>
    _vibes.map((e) => Map<String, String>.from(e)).toList();

class BarBrainProvider extends ChangeNotifier {
  static const _apiKeyPref      = 'bb_api_key';
  static const _myBarPref       = 'bb_my_bar';
  static const _savedPref       = 'bb_saved';
  static const _tasteCatsPref   = 'bb_taste_cats';
  static const _tasteVibesPref  = 'bb_taste_vibes';
  static const _tasteSetPref    = 'bb_taste_set';

  // ── Mix state ────────────────────────────────────────────────────────────
  List<String> _ingredients = [];
  String? _selectedCategory;
  String? _selectedVibe;
  Drink? _currentDrink;
  bool _isLoading = false;
  String? _error;
  final List<HistoryItem> _history = [];
  String _apiKey = '';

  // ── My Bar ────────────────────────────────────────────────────────────────
  final List<String> _myBar = [];

  // ── Saved recipes ─────────────────────────────────────────────────────────
  final List<SavedRecipe> _savedRecipes = [];

  // ── Taste profile & recommendations ───────────────────────────────────────
  List<String> _tasteCats  = [];
  List<String> _tasteVibes = [];
  bool _tasteProfileSet    = false;
  List<Drink> _recommendations = [];
  bool _isLoadingRecs      = false;
  String? _recsError;

  // ── Navigation ────────────────────────────────────────────────────────────
  int _currentTab = 0;

  // ── Getters ───────────────────────────────────────────────────────────────
  List<String> get ingredients       => List.unmodifiable(_ingredients);
  String? get selectedCategory       => _selectedCategory;
  String? get selectedVibe           => _selectedVibe;
  Drink? get currentDrink            => _currentDrink;
  bool get isLoading                 => _isLoading;
  String? get error                  => _error;
  List<HistoryItem> get history      => List.unmodifiable(_history);
  String get apiKey                  => _apiKey;
  bool get hasApiKey                 => _apiKey.isNotEmpty;
  List<String> get myBar             => List.unmodifiable(_myBar);
  List<SavedRecipe> get savedRecipes => List.unmodifiable(_savedRecipes);
  List<String> get tasteCats         => List.unmodifiable(_tasteCats);
  List<String> get tasteVibes        => List.unmodifiable(_tasteVibes);
  bool get tasteProfileSet           => _tasteProfileSet;
  List<Drink> get recommendations    => List.unmodifiable(_recommendations);
  bool get isLoadingRecs             => _isLoadingRecs;
  String? get recsError              => _recsError;
  int get currentTab                 => _currentTab;

  BarBrainProvider() {
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    _apiKey = prefs.getString(_apiKeyPref) ?? '';

    final barJson = prefs.getStringList(_myBarPref);
    if (barJson != null) _myBar.addAll(barJson);

    final savedJson = prefs.getStringList(_savedPref);
    if (savedJson != null) {
      for (final s in savedJson) {
        try {
          _savedRecipes.add(SavedRecipe.fromJson(jsonDecode(s) as Map<String, dynamic>));
        } catch (_) {}
      }
    }

    _tasteCats      = prefs.getStringList(_tasteCatsPref)  ?? [];
    _tasteVibes     = prefs.getStringList(_tasteVibesPref) ?? [];
    _tasteProfileSet = prefs.getBool(_tasteSetPref) ?? false;

    notifyListeners();
  }

  // ── API key ───────────────────────────────────────────────────────────────

  Future<void> saveApiKey(String key) async {
    _apiKey = key.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_apiKeyPref, _apiKey);
    notifyListeners();
  }

  // ── Mix screen ────────────────────────────────────────────────────────────

  void addIngredient(String name) {
    final n = name.trim();
    if (n.isEmpty) return;
    if (_ingredients.any((i) => i.toLowerCase() == n.toLowerCase())) return;
    _ingredients.add(n);
    _error = null;
    notifyListeners();
  }

  void removeIngredient(String name) {
    _ingredients.remove(name);
    notifyListeners();
  }

  void toggleCategory(String id) {
    _selectedCategory = _selectedCategory == id ? null : id;
    notifyListeners();
  }

  void toggleVibe(String id) {
    _selectedVibe = _selectedVibe == id ? null : id;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<bool> generate() async {
    if (_ingredients.isEmpty) {
      _error = 'Add at least one ingredient first!';
      notifyListeners();
      return false;
    }
    if (!hasApiKey) return false;

    _isLoading = true;
    _error = null;
    _currentDrink = null;
    notifyListeners();

    try {
      final catLabel = _selectedCategory != null
          ? kCategories.firstWhere((c) => c['id'] == _selectedCategory)['label']
          : null;
      final vibeLabel = _selectedVibe != null
          ? kVibes.firstWhere((v) => v['id'] == _selectedVibe)['label']
          : null;

      final prompt = '''You are BarBrain, an expert mixologist AI. The user has these ingredients: ${_ingredients.join(', ')}.
${catLabel != null ? 'Preferred drink type: $catLabel' : 'Suggest any drink type that fits best.'}
${vibeLabel != null ? 'Preferred vibe: $vibeLabel' : ''}

RULES:
- ALWAYS suggest a drink — never say it is not possible
- Even if they only have water, suggest lemon water, infused water, or something creative
- Prioritize ingredients they have; mention 1-2 optional extras they COULD add
- Be creative but accurate

Respond ONLY with valid JSON (no markdown, no explanation) in this exact format:
{
  "name": "Drink Name",
  "category": "Cocktail|Mocktail|Milk-Based|Soda-Based|Hot Drink|Other",
  "tagline": "One punchy sentence about this drink",
  "description": "2-3 sentences describing taste and character",
  "ingredients": ["measured ingredient 1", "measured ingredient 2"],
  "steps": ["Step instruction 1", "Step instruction 2"],
  "bartender_tip": "One insider pro tip for best results",
  "emoji": "single emoji that best represents this drink visually",
  "color_a": "#hexcolor matching the drink primary color (e.g. amber for whiskey, red for cosmopolitan)",
  "color_b": "#hexcolor a complementary second color for gradient"
}''';

      final response = await http.post(
        Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash:generateContent?key=$_apiKey',
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.9,
            'maxOutputTokens': 1024,
          },
        }),
      );

      if (response.statusCode == 400) {
        _error = 'Invalid API key. Tap the key icon to update it.';
      } else if (response.statusCode == 429) {
        _error = 'Rate limited — wait a moment and try again.';
      } else if (response.statusCode != 200) {
        _error = 'API error (${response.statusCode}). Please try again.';
      } else {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final raw = (data['candidates'] as List)
            .first['content']['parts']
            .first['text'] as String;
        final cleaned = raw.replaceAll(RegExp(r'```json\s*|```'), '').trim();
        _currentDrink = Drink.fromJson(jsonDecode(cleaned) as Map<String, dynamic>);
        _history.insert(
          0,
          HistoryItem(
            name: _currentDrink!.name,
            ingredients: List<String>.from(_ingredients),
            category: _selectedCategory,
            vibe: _selectedVibe,
          ),
        );
        if (_history.length > 6) _history.removeLast();
      }
    } catch (_) {
      _error = 'Something went wrong. Please check your connection and try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return _error == null;
  }

  Future<void> regenFromHistory(HistoryItem item) async {
    _ingredients = List<String>.from(item.ingredients);
    _selectedCategory = item.category;
    _selectedVibe = item.vibe;
    notifyListeners();
    await generate();
  }

  // ── My Bar ────────────────────────────────────────────────────────────────

  bool isInMyBar(String name) =>
      _myBar.any((i) => i.toLowerCase() == name.toLowerCase());

  void addToMyBar(String name) {
    final n = name.trim();
    if (n.isEmpty || isInMyBar(n)) return;
    _myBar.add(n);
    _persistMyBar();
    notifyListeners();
  }

  void removeFromMyBar(String name) {
    _myBar.removeWhere((i) => i.toLowerCase() == name.toLowerCase());
    _persistMyBar();
    notifyListeners();
  }

  void loadMyBarToMixer() {
    for (final item in _myBar) {
      if (!_ingredients.any((i) => i.toLowerCase() == item.toLowerCase())) {
        _ingredients.add(item);
      }
    }
    notifyListeners();
  }

  Future<void> _persistMyBar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_myBarPref, _myBar);
  }

  // ── Saved recipes ─────────────────────────────────────────────────────────

  bool isSaved(String drinkName) =>
      _savedRecipes.any((r) => r.drink.name == drinkName);

  void toggleSaved(Drink drink) {
    final idx = _savedRecipes.indexWhere((r) => r.drink.name == drink.name);
    if (idx >= 0) {
      _savedRecipes.removeAt(idx);
    } else {
      _savedRecipes.insert(
        0,
        SavedRecipe(
          id: '${drink.name}_${DateTime.now().millisecondsSinceEpoch}',
          drink: drink,
          savedAt: DateTime.now(),
        ),
      );
    }
    _persistSaved();
    notifyListeners();
  }

  void removeSaved(String id) {
    _savedRecipes.removeWhere((r) => r.id == id);
    _persistSaved();
    notifyListeners();
  }

  Future<void> _persistSaved() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _savedPref,
      _savedRecipes.map((r) => jsonEncode(r.toJson())).toList(),
    );
  }

  // ── Dev reset ─────────────────────────────────────────────────────────────

  Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _apiKey          = '';
    _ingredients     = [];
    _selectedCategory = null;
    _selectedVibe    = null;
    _currentDrink    = null;
    _error           = null;
    _history.clear();
    _myBar.clear();
    _savedRecipes.clear();
    _tasteCats       = [];
    _tasteVibes      = [];
    _tasteProfileSet = false;
    _recommendations = [];
    _recsError       = null;
    _currentTab      = 0;
    notifyListeners();
  }

  // ── Taste profile ─────────────────────────────────────────────────────────

  Future<void> saveTasteProfile(List<String> cats, List<String> vibes) async {
    _tasteCats       = List<String>.from(cats);
    _tasteVibes      = List<String>.from(vibes);
    _tasteProfileSet = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_tasteCatsPref, _tasteCats);
    await prefs.setStringList(_tasteVibesPref, _tasteVibes);
    await prefs.setBool(_tasteSetPref, true);
    notifyListeners();
  }

  // ── Recommendations ───────────────────────────────────────────────────────

  Future<void> generateRecommendations() async {
    if (!hasApiKey) return;
    _isLoadingRecs = true;
    _recsError = null;
    notifyListeners();

    try {
      String ctx;
      if (_myBar.isNotEmpty) {
        ctx = 'Bar inventory: ${_myBar.join(', ')}.';
        if (_tasteCats.isNotEmpty) {
          final labels = _tasteCats
              .map((id) => kCategories.firstWhere(
                    (c) => c['id'] == id,
                    orElse: () => {'label': id},
                  )['label']!)
              .join(', ');
          ctx += '\nPreferred drink types: $labels.';
        }
        if (_tasteVibes.isNotEmpty) {
          final labels = _tasteVibes
              .map((id) => kVibes.firstWhere(
                    (v) => v['id'] == id,
                    orElse: () => {'label': id},
                  )['label']!)
              .join(', ');
          ctx += '\nPreferred vibes: $labels.';
        }
      } else {
        final catLabels = _tasteCats
            .map((id) => kCategories.firstWhere(
                  (c) => c['id'] == id,
                  orElse: () => {'label': id},
                )['label']!)
            .join(', ');
        final vibeLabels = _tasteVibes
            .map((id) => kVibes.firstWhere(
                  (v) => v['id'] == id,
                  orElse: () => {'label': id},
                )['label']!)
            .join(', ');
        ctx = 'No specific bar inventory.\n'
            'Preferred drink types: ${catLabels.isNotEmpty ? catLabels : "any"}.\n'
            'Preferred vibes: ${vibeLabels.isNotEmpty ? vibeLabels : "any"}.';
      }

      final prompt = '''You are BarBrain, an expert mixologist AI.
$ctx

Generate exactly 3 different drink recommendations suited to this person. Each should be distinct in style, ingredients, or character.

RULES:
- Always suggest something — be creative even with limited info
- If bar inventory is given, use those ingredients primarily
- Each drink must differ in type or character

Respond ONLY with a valid JSON array (no markdown, no explanation):
[
  {
    "name": "Drink Name",
    "category": "Cocktail|Mocktail|Milk-Based|Soda-Based|Hot Drink|Other",
    "tagline": "One punchy sentence about this drink",
    "description": "2-3 sentences describing taste and character",
    "ingredients": ["measured ingredient 1", "measured ingredient 2"],
    "steps": ["Step instruction 1", "Step instruction 2"],
    "bartender_tip": "One insider pro tip for best results",
    "emoji": "single emoji that best represents this drink visually",
    "color_a": "#hexcolor matching the drink primary color",
    "color_b": "#hexcolor a complementary second color for gradient"
  }
]''';

      final response = await http.post(
        Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash:generateContent?key=$_apiKey',
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.85,
            'maxOutputTokens': 2048,
          },
        }),
      );

      if (response.statusCode == 400) {
        _recsError = 'Invalid API key. Tap the key icon to update it.';
      } else if (response.statusCode == 429) {
        _recsError = 'Rate limited — wait a moment and try again.';
      } else if (response.statusCode != 200) {
        _recsError = 'API error (${response.statusCode}). Please try again.';
      } else {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final raw  = (data['candidates'] as List)
            .first['content']['parts']
            .first['text'] as String;
        final cleaned = raw.replaceAll(RegExp(r'```json\s*|```'), '').trim();
        final list = jsonDecode(cleaned) as List;
        _recommendations = list
            .map((e) => Drink.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      _recsError = 'Something went wrong. Please check your connection.';
    } finally {
      _isLoadingRecs = false;
      notifyListeners();
    }
  }

  // ── Bottle detection ──────────────────────────────────────────────────────

  Future<String?> detectBottle(List<int> imageBytes) async {
    if (!hasApiKey) return null;
    try {
      final b64 = base64Encode(imageBytes);
      final response = await http.post(
        Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash:generateContent?key=$_apiKey',
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {
                  'inline_data': {
                    'mime_type': 'image/jpeg',
                    'data': b64,
                  }
                },
                {
                  'text':
                      'Look at this image. Identify any drink bottle or beverage container visible. '
                      'Return ONLY the common ingredient/spirit name (e.g. "Vodka", "Dark Rum", "Gin", "Tonic Water", "Red Wine"). '
                      'No extra words, just the ingredient name. '
                      'If no drink bottle is visible or identifiable, return exactly: unknown'
                }
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.1,
            'maxOutputTokens': 30,
          },
        }),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final text = ((data['candidates'] as List).first['content']['parts'] as List)
            .first['text'] as String;
        final result = text.trim();
        if (result.toLowerCase().contains('unknown')) return null;
        return result;
      }
    } catch (_) {}
    return null;
  }

  // ── Navigation ────────────────────────────────────────────────────────────

  void setTab(int i) {
    if (_currentTab == i) return;
    _currentTab = i;
    notifyListeners();
  }
}
