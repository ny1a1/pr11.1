import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';

class ApiService {
  final String baseUrl = "http://10.0.2.2:5000";
  final Duration timeoutDuration = const Duration(seconds: 10);

  /// ============================
  /// GET ALL USERS
  /// ============================
  Future<List<User>> getUsers() async {
    try {
      final response = await http
          .get(
        Uri.parse('$baseUrl/users'),
        headers: {'Accept': 'application/json'},
      )
          .timeout(timeoutDuration);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((e) => User.fromJson(e)).toList();
      } else {
        throw Exception(
            'Failed to load users (${response.statusCode})');
      }
    } on TimeoutException {
      throw Exception('Connection timeout');
    } catch (e) {
      throw Exception('Error loading users: $e');
    }
  }

  /// ============================
  /// GET USER BY ID
  /// ============================
  Future<User> getUser(int id) async {
    try {
      final response = await http
          .get(
        Uri.parse('$baseUrl/users/$id'),
        headers: {'Accept': 'application/json'},
      )
          .timeout(timeoutDuration);

      if (response.statusCode == 200) {
        return User.fromJson(json.decode(response.body));
      } else {
        throw Exception(
            'User not found (${response.statusCode})');
      }
    } on TimeoutException {
      throw Exception('Connection timeout');
    } catch (e) {
      throw Exception('Error loading user: $e');
    }
  }

  /// ============================
  /// CREATE USER (POST)
  /// ============================
  Future<User> createUser(User user) async {
    final response = await http
        .post(
      Uri.parse('$baseUrl/users'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(user.toJson()),
    )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 201 || response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create user (${response.statusCode})');
    }
  }

  /// ============================
  /// UPDATE USER (PUT)
  /// ============================
  Future<User> updateUser(User user) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/users/${user.id}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(user.toJson()),
      ).timeout(timeoutDuration);

      if (response.statusCode == 200) {
        return User.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to update user (${response.statusCode})');
      }
    } on TimeoutException {
      throw Exception('Connection timeout');
    } catch (e) {
      throw Exception('Error updating user: $e');
    }
  }

  /// ============================
  /// DELETE USER
  /// ============================
  Future<void> deleteUser(int id) async {
    try {
      final response = await http
          .delete(
        Uri.parse('$baseUrl/users/$id'),
      )
          .timeout(timeoutDuration);

      if (response.statusCode != 200 &&
          response.statusCode != 204) {
        throw Exception(
            'Failed to delete user (${response.statusCode})');
      }
    } on TimeoutException {
      throw Exception('Connection timeout');
    } catch (e) {
      throw Exception('Error deleting user: $e');
    }
  }
}