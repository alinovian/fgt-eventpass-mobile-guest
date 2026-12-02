import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/event_model.dart';
import '../../../../core/constants/api_constants.dart';

/// Abstract interface for remote event data operations
abstract class EventRemoteDataSource {
  Future<List<EventModel>> getEvents();
  Future<EventModel> getEventById(int id);

  Future<void> joinEvent({
    required String token,
    required String fullName,
    required String email,
    required String phone,
    required String affiliation,
    required File photo,
    required int userID,
    String? faceEmbedding,
    int? categoryId,
  });
  Future<EventModel?> getEventByToken(String token);
}

/// Implementation of EventRemoteDataSource using HTTP client
class EventRemoteDataSourceImpl implements EventRemoteDataSource {
  final http.Client client;
  final SharedPreferences sharedPreferences;

  EventRemoteDataSourceImpl({
    required this.client,
    required this.sharedPreferences,
  });

  /// Retrieves authorization headers with Bearer token
  Future<Map<String, String>> _getHeaders() async {
    final token = sharedPreferences.getString('CACHED_AUTH_TOKEN');
    final headers = Map<String, String>.from(ApiConstants.defaultHeaders);
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  @override
  Future<EventModel?> getEventByToken(String token) async {
    try {
      final headers = await _getHeaders();
      final url = Uri.parse(
        '${ApiConstants.baseUrl}${ApiConstants.eventsEndpoint}?token=$token',
      );

      final response = await client.get(url, headers: headers);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        List<dynamic> events = [];
        if (responseData is List) {
          events = responseData;
        } else if (responseData is Map && responseData.containsKey('data')) {
          // If backend returns object with data field (list or single object)
          if (responseData['data'] is List) {
            events = responseData['data'];
          } else if (responseData['data'] is Map) {
            // single object
            return EventModel.fromJson(responseData['data']);
          }
        }

        if (events.isNotEmpty) {
          return EventModel.fromJson(events.first);
        }
        return null;
      } else {
        throw Exception('Failed to verify token: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  /// Retrieves all events for authenticated user from remote API
  @override
  Future<List<EventModel>> getEvents() async {
    try {
      final headers = await _getHeaders();
      // Get userID from SharedPreferences
      final userDataJson = sharedPreferences.getString('CACHED_USER_DATA');
      int? userID;

      if (userDataJson != null) {
        final userData = json.decode(userDataJson);
        // Ensure userID is converted to int
        final id = userData['id'];
        userID = id is int ? id : int.tryParse(id.toString());
      }

      // Build URL with userID parameter for JOINED events endpoint
      final url = userID != null
          ? Uri.parse(
              '${ApiConstants.baseUrl}${ApiConstants.joinedEventsEndpoint}?userID=$userID',
            )
          : Uri.parse(
              '${ApiConstants.baseUrl}${ApiConstants.joinedEventsEndpoint}',
            );

      final response = await client.get(url, headers: headers);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        // Handle both array response and object with data property
        if (responseData is List) {
          return responseData
              .map((event) => EventModel.fromJson(event))
              .toList();
        } else if (responseData is Map && responseData.containsKey('data')) {
          final List<dynamic> jsonData = responseData['data'];
          return jsonData.map((event) => EventModel.fromJson(event)).toList();
        } else {
          return [];
        }
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      } else {
        throw Exception('Failed to load events: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  /// Retrieves a specific event by ID from remote API
  @override
  Future<EventModel> getEventById(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await client.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.eventsEndpoint}/$id'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return EventModel.fromJson(jsonData['data']);
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      } else {
        throw Exception('Failed to load event: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  @override
  Future<void> joinEvent({
    required String token,
    required String fullName,
    required String email,
    required String phone,
    required String affiliation,
    required File photo,
    required int userID,
    String? faceEmbedding,
    int? categoryId,
  }) async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse(
        '${ApiConstants.baseUrl}${ApiConstants.eventsEndpoint}/join',
      );

      var request = http.MultipartRequest('POST', uri);
      request.headers.addAll(headers);

      request.fields['token'] = token;
      request.fields['fullName'] = fullName;
      request.fields['email'] = email;
      request.fields['phone'] = phone;
      request.fields['affiliation'] = affiliation;
      request.fields['userID'] = userID.toString();

      if (faceEmbedding != null) {
        request.fields['faceEmbedding'] = faceEmbedding;
      }

      if (categoryId != null) {
        request.fields['categoryID'] = categoryId.toString();
      }

      if (photo.existsSync()) {
        request.files.add(
          await http.MultipartFile.fromPath('photo', photo.path),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201) {
        return;
      } else {
        final respBody = jsonDecode(response.body);
        final message = respBody['messages'] != null
            ? respBody['messages'].toString()
            : respBody['message'] ?? 'Failed to join event';
        throw Exception(message);
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
