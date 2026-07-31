// Presentation Layer - Search

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_flow/domain/entities.dart';
import 'package:habit_flow/data/providers/habit_provider.dart';

class SearchPage extends ConsumerStatefulWidget {
  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _searchController = TextEditingController();
  List<Habit> _allHabits = [];
  List<Habit> _filteredHabits = [];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _loadHabits();
  }

  Future<void> _loadHabits() async {
    final habits = await ref.read(habitRepositoryProvider).getAllHabits();
    setState(() {
      _allHabits = habits;
      _filteredHabits = habits;
    });
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredHabits = _allHabits.where((h) =>
          h.name.toLowerCase().contains(query) ||
          (h.tag?.toLowerCase().contains(query) ?? false)).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          decoration: InputDecoration(hintText: 'Search habits...'),
          autofocus: true,
        ),
      ),
      body: _filteredHabits.isEmpty
          ? Center(child: Text('No habits found'))
          : ListView.builder(
              itemCount: _filteredHabits.length,
              itemBuilder: (context, index) => HabitCard(habit: _filteredHabits[index]),
            ),
    );
  }
}