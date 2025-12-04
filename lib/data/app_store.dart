// lib/data/app_store.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/recipe.dart';

class Filters {
  final bool vegOnly;
  final String? cuisine;
  final int? maxMinutes;
  const Filters({this.vegOnly = false, this.cuisine, this.maxMinutes});

  Filters copyWith({bool? vegOnly, String? cuisine, int? maxMinutes}) =>
      Filters(
        vegOnly: vegOnly ?? this.vegOnly,
        cuisine: cuisine ?? this.cuisine,
        maxMinutes: maxMinutes ?? this.maxMinutes,
      );
}

class AppStore {
  static final AppStore I = AppStore._();
  AppStore._() { _init(); }

  final feed = ValueNotifier<List<Recipe>>([]);
  final savedIds = ValueNotifier<List<String>>([]);
  final myIds = ValueNotifier<List<String>>([]);
  final filters = ValueNotifier(const Filters());

  DatabaseReference get _db => FirebaseDatabase.instance.ref();
  User? get _user => FirebaseAuth.instance.currentUser;

  StreamSubscription<DatabaseEvent>? _recipesSub;
  StreamSubscription<DatabaseEvent>? _userSub;

  void _init() {
    // Reset & reattach when auth state changes
    FirebaseAuth.instance.authStateChanges().listen((u) {
      _detach();
      feed.value = [];
      savedIds.value = [];
      myIds.value = [];
      if (u != null) _attach();
    });
  }

  void _attach() {
    _recipesSub = _db.child('recipes').onValue.listen((e) {
      final data = e.snapshot.value;
      final out = <Recipe>[];
      if (data is Map) {
        data.forEach((k, v) {
          final m = Map<String, dynamic>.from(v as Map);
          out.add(Recipe.fromMap({...m, 'id': k}));
        });
      }
      feed.value = out;
    });

    final uid = _user?.uid;
    if (uid == null) return;

    _userSub = _db.child('users/$uid').onValue.listen((e) {
      final m = (e.snapshot.value as Map?) ?? {};
      savedIds.value = List<String>.from(m['savedIds'] ?? const []);
      myIds.value   = List<String>.from(m['myIds'] ?? const []);
    });
  }

  void _detach() {
    _recipesSub?.cancel();
    _userSub?.cancel();
    _recipesSub = null;
    _userSub = null;
  }

  List<Recipe> get filteredFeed {
    final f = filters.value;
    return feed.value.where((r) {
      if (f.vegOnly && !r.vegetarian) return false;
      if ((f.cuisine ?? '').isNotEmpty && r.cuisine != f.cuisine) return false;
      if (f.maxMinutes != null && r.prepMinutes > f.maxMinutes!) return false;
      return true;
    }).toList();
  }

  void setFilters(Filters f) => filters.value = f;

  //  Writes
  Future<void> addRecipe(Recipe r) async {
    final uid = _user?.uid ?? 'anon';
    final ref = _db.child('recipes').push();
    final value = r.copyWith(id: ref.key ?? '', createdByUid: uid).toMap()
      ..remove('id');
    await ref.set(value);
    await _db.child('users/$uid/myIds').runTransaction((data) {
      final list = (data as List?)?.map((e) => e.toString()).toList() ?? <String>[];
      if (!list.contains(ref.key)) list.add(ref.key!);
      return Transaction.success(list);
    });
  }

  Future<void> save(Recipe r) async {
    final uid = _user?.uid;
    if (uid == null || r.id.isEmpty) return;
    await _db.child('users/$uid/savedIds').runTransaction((data) {
      final list = (data as List?)?.map((e) => e.toString()).toList() ?? <String>[];
      if (!list.contains(r.id)) list.add(r.id);
      return Transaction.success(list);
    });
  }


  Future<void> swipeRight(Recipe r) async {
    // Treat "like" as "save"
    await save(r);
  }

  Future<void> swipeLeft(Recipe r) async {

  }


  String newId() {
    return _db.child('recipes').push().key ??
        'r${DateTime.now().microsecondsSinceEpoch}';
  }
}