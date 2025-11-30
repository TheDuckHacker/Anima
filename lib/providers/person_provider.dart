import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miapp/models/person.dart';
import 'package:miapp/services/api_service.dart';

class PersonNotifier extends StateNotifier<Person?> {
  final ApiService _apiService = ApiService();

  PersonNotifier() : super(null);

  Future<void> loadPerson(int personId) async {
    try {
      final data = await _apiService.getPerson(personId);
      state = Person.fromJson(data);
    } catch (e) {
      debugPrint('Error loading person: $e');
      state = null;
    }
  }

  Future<bool> updatePersonPartial(
    int personId,
    Map<String, dynamic> partialData,
  ) async {
    try {
      await _apiService.updatePersonPartial(personId, partialData);
      // Recargar los datos actualizados
      await loadPerson(personId);
      return true;
    } catch (e) {
      debugPrint('Error updating person: $e');
      return false;
    }
  }

  void setPerson(Person person) {
    state = person;
  }

  void clear() {
    state = null;
  }
}

final personProvider = StateNotifierProvider<PersonNotifier, Person?>((ref) {
  return PersonNotifier();
});

