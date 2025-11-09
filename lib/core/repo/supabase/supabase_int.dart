import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:task_manager_project/core/models/profile/profile_model.dart';
import 'package:task_manager_project/core/models/task_comment/task_comment_model.dart';

class SupabaseIntegration {
  late SupabaseClient _supabase;

  SupabaseIntegration({required SupabaseClient supabase}) {
    _supabase = supabase;
  }

  login() {
    _supabase.auth.signInWithPassword(password: "password");

    return {};
  }

  signup(String email, String password, String fullName, String role) async {
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName, 'role': role},
    );
  }

  logout() {}

  checkAuth({required String token}) {
    _supabase.auth.signInAnonymously();
  }

  Future<List<Map<String, dynamic>>> fetchEmployeeTasks(String userId) async {
    final response = await _supabase
        .from('tasks')
        .select()
        .eq('assigned_to', userId)
        .neq('status', 'cancelled')
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<List<Map<String, dynamic>>> fetchManagerTasks(String managerId) async {
    final response = await _supabase
        .from('tasks')
        .select()
        .eq('created_by', managerId)
        .neq('status', 'cancelled')
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<Map<String, dynamic>?> fetchTaskById(String taskId) async {
    try {
      final response = await _supabase
          .from('tasks')
          .select()
          .eq('id', taskId)
          .maybeSingle();
      return response;
    } catch (e) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> fetchUpdatedTasks() async {
    final currentId = _supabase.auth.currentUser?.id;
    if (currentId == null) return ([]);
    final rows = await _supabase
        .from('tasks')
        .select('id, title, status, updated_at, created_by, assigned_to')
        .eq('created_by', currentId)
        .not('updated_at', 'is', null)
        .neq('status', 'cancelled')
        .order('updated_at', ascending: false);

    return rows;
  }

  Future<Map<String, dynamic>?> fetchEmployeeNameById(String employeeId) async {
    try {
      final response = await _supabase
          .from('profiles')
          .select('full_name')
          .eq('id', employeeId)
          .maybeSingle();
      return response;
    } catch (e) {
      return null;
    }
  }

  Future<Profile?> getProfileById(String userId) async {
    try {
      final response = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();
      return ProfileMapper.fromMap(response);
    } catch (e) {
      return null;
    }
  }

  Future<void> createTask({
    required String title,
    required String? description,
    required String? priority,
    required String dueDate,
    required String createdBy,
    required String assignedTo,
  }) async {
    await _supabase.from('tasks').insert({
      'title': title,
      'description': description,
      'priority': priority,
      'due_date': dueDate,
      'created_by': createdBy,
      'assigned_to': assignedTo,
      'updated_at': null,
      'completed_at': null,
    });
  }

  Future<void> updateTask({
    required String taskId,
    required String title,
    required String? description,
    required String? priority,
    required String dueDate,
    required String assignedTo,
  }) async {
    await _supabase
        .from('tasks')
        .update({
          'title': title,
          'description': description,
          'priority': priority,
          'due_date': dueDate,
          'assigned_to': assignedTo,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', taskId);
  }

  String? getCurrentUserId() {
    return _supabase.auth.currentUser?.id;
  }

  Future<Profile?> getCurrentUserProfile() async {
    final currentUserId = getCurrentUserId();
    if (currentUserId == null) {
      return null;
    }

    try {
      final response = await _supabase
          .from('profiles')
          .select()
          .eq('id', currentUserId)
          .single();

      return ProfileMapper.fromMap(response);
    } catch (e) {
      return null;
    }
  }

  Future<String?> getCurrentUserFullName() async {
    final profile = await getCurrentUserProfile();
    return profile?.fullName;
  }

  Future<void> addComment({
    required String taskId,
    required String comment,
  }) async {
    final currentUserId = getCurrentUserId();
    if (currentUserId == null) {
      throw Exception('User not authenticated');
    }

    await _supabase.from('task_comments').insert({
      'task_id': taskId,
      'user_id': currentUserId,
      'comment': comment,
    });
  }

  Future<List<Map<String, dynamic>>> fetchTaskComments(String taskId) async {
    final response = await _supabase
        .from('task_comments')
        .select()
        .eq('task_id', taskId)
        .order('created_at');
    return List<Map<String, dynamic>>.from(response);
  }

  Stream<List<Map<String, dynamic>>> streamTaskComments(String taskId) {
    return _supabase
        .from('task_comments')
        .stream(primaryKey: ['id'])
        .eq('task_id', taskId)
        .order('created_at');
  }

  Future<void> updateTaskStatus({
    required String taskId,
    required String status,
  }) async {
    await _supabase
        .from('tasks')
        .update({
          'status': status,
          'updated_at': DateTime.now().toIso8601String(),
          if (status == 'completed')
            'completed_at': DateTime.now().toIso8601String(),
        })
        .eq('id', taskId);
  }

  Future<void> deleteTask(String taskId) async {
    await _supabase
        .from('tasks')
        .update({
          'status': 'cancelled',
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', taskId);
  }

  Future<List<Profile>> fetchAllEmployees() async {
    final response = await _supabase
        .from('profiles')
        .select()
        .eq('role', 'employee')
        .order('full_name');
    return response.map((item) => ProfileMapper.fromMap(item)).toList();
  }

  Stream<List<Map<String, dynamic>>> streamEmployeeTasks(String userId) {
    return _supabase
        .from('tasks')
        .stream(primaryKey: ['id'])
        .eq('assigned_to', userId)
        .asyncMap((data) async {
          final list = data as List;
          return list
              .where((task) => (task as Map<String, dynamic>)['status'] != 'cancelled')
              .toList()
              .cast<Map<String, dynamic>>();
        });
  }

  Stream<List<Map<String, dynamic>>> streamManagerTasks(String managerId) {
    return _supabase
        .from('tasks')
        .stream(primaryKey: ['id'])
        .eq('created_by', managerId)
        .asyncMap((data) async {
          final list = data as List;
          return list
              .where((task) => (task as Map<String, dynamic>)['status'] != 'cancelled')
              .toList()
              .cast<Map<String, dynamic>>();
        });
  }
}
