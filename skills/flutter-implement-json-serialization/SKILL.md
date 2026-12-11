---
name: flutter-implement-json-serialization
description: Create model classes with `fromJson` and `toJson` methods using `dart:convert`. Use when manually mapping JSON keys to class properties for simple data structures.
---
# Serializing JSON Manually in Flutter

## Contents
- [Core Guidelines](#core-guidelines)
- [Workflow: Implementing a Serializable Model](#workflow-implementing-a-serializable-model)
- [Workflow: Fetching and Parsing JSON](#workflow-fetching-and-parsing-json)
- [Examples](#examples)

## Core Guidelines

- **Import `dart:convert`**: Utilize Flutter's built-in `dart:convert` library for manual JSON encoding (`jsonEncode`) and decoding (`jsonDecode`).
- **Enforce Type Safety**: Always cast the `dynamic` result of `jsonDecode()` to the expected type, typically `Map<String, dynamic>` for objects or `List<dynamic>` for arrays.
- **Encapsulate Serialization Logic**: Define plain model classes containing properties corresponding to the JSON structure. Implement a `fromJson` factory constructor and a `toJson` method within the model.
- **Handle Background Parsing**: If parsing large JSON documents (execution time > 16ms), offload the parsing logic to a separate isolate using Flutter's `compute()` function to prevent UI jank.
- **Document the Model**: Give the class, every field, the constructor, `fromJson`, and `toJson` a Dartdoc comment (`///`). Describe the expected JSON structure in the class documentation.
- **Declare Every Type**: Declare an explicit type for every variable, including locals inside functions and closures (`final http.Response response = ...`). Use collection literals with type arguments (`<String, String>{...}`).
- **Throw Exceptions on Failure**: When handling HTTP responses, throw an exception if the status code is not successful (e.g., not 200 OK or 201 Created). Do not return `null`.

## Workflow: Implementing a Serializable Model

Use this checklist to implement manual JSON serialization for a data model.

**Task Progress:**
- [ ] Define the plain model class with `final` properties.
- [ ] Implement the `factory fromJson(Map<String, dynamic> json)` constructor.
- [ ] Implement the `Map<String, dynamic> toJson()` method.
- [ ] Write unit tests for both serialization methods.
- [ ] Run validator -> review type mismatch errors -> fix casting logic.

1. **Define the Model**: Create a class with properties matching the JSON keys.
2. **Implement `fromJson`**: Extract values from the `Map` and cast them to the appropriate Dart types. Use pattern matching or explicit casting.
3. **Implement `toJson`**: Return a `Map<String, dynamic>` mapping the class properties back to their JSON string keys.
4. **Validate**: Execute unit tests to ensure type safety, autocompletion, and compile-time exception handling function correctly.

## Workflow: Fetching and Parsing JSON

Use this conditional workflow when retrieving and parsing JSON from a network request.

**Task Progress:**
- [ ] Execute the HTTP request.
- [ ] Validate the response status code.
- [ ] Determine parsing strategy (Synchronous vs. Isolate).
- [ ] Decode and map the JSON to the model.

1. **Execute Request**: Use the `http` package to perform the network call.
2. **Validate Response**: 
   - If `response.statusCode == 200` (or 201 for POST), proceed to parsing.
   - If the status code indicates failure, throw an `Exception`.
3. **Determine Parsing Strategy**:
   - If parsing a **small payload** (e.g., a single object), parse synchronously on the main thread.
   - If parsing a **large payload** (e.g., an array of thousands of objects), use `compute(parseFunction, response.body)` to parse in a background isolate.
4. **Decode and Map**: Pass the decoded JSON to your model's `fromJson` constructor.

## Examples

Each class is in its own file. Every declaration has a Dartdoc comment, and every variable has an explicit type.

### Model (`lib/models/user.dart`)

```dart
/// A user account returned by the API.
///
/// Expected JSON structure:
///
/// ```json
/// {
///   "id": 1,
///   "name": "Ada Lovelace",
///   "email": "ada@example.com"
/// }
/// ```
class User {
  /// Creates a user with the given [id], [name], and [email].
  const new({
    required this.id,
    required this.name,
    required this.email,
  });

  /// Creates a user from the decoded JSON object [json].
  ///
  /// Throws a [FormatException] if a required key is missing or has the wrong type.
  factory fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'id': int id,
        'name': String name,
        'email': String email,
      } =>
        User(id: id, name: name, email: email),
      _ => throw const FormatException('Failed to parse User from JSON.'),
    };
  }

  /// The unique identifier of the user.
  final int id;

  /// The display name of the user.
  final String name;

  /// The email address of the user.
  final String email;

  /// Converts this user to a JSON-encodable map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'email': email,
    };
  }
}
```

### Service (`lib/services/user_service.dart`)

````dart
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/user.dart';

/// Fetches users from the REST API.
///
/// Parses a single object synchronously and a large list in a background isolate.
class UserService {
  /// Creates a service that sends its requests with [client].
  const new(this.client);

  /// The HTTP client used for all requests. Tests can pass a fake client.
  final http.Client client;

  /// The headers sent with every request.
  static const Map<String, String> _headers = <String, String>{'Accept': 'application/json'};

  /// Fetches the user with the given [userId].
  ///
  /// The payload is small, so it is parsed on the main isolate.
  ///
  /// Throws an [http.ClientException] if the response status is not 200.
  Future<User> fetchUser(int userId) async {
    final Uri uri = Uri.parse('https://api.example.com/users/$userId');
    final http.Response response = await client.get(uri, headers: _headers);

    if (response.statusCode != 200) {
      throw http.ClientException('Failed to load user. Status: ${response.statusCode}', uri);
    }

    // Decode returns dynamic, so cast it to the expected type.
    final Map<String, dynamic> jsonMap = jsonDecode(response.body) as Map<String, dynamic>;

    return User.fromJson(jsonMap);
  }

  /// Fetches all users.
  ///
  /// The payload can be large, so it is parsed in a background isolate.
  ///
  /// Throws an [http.ClientException] if the response status is not 200.
  Future<List<User>> fetchUsers() async {
    final Uri uri = Uri.parse('https://api.example.com/users');
    final http.Response response = await client.get(uri, headers: _headers);

    if (response.statusCode != 200) {
      throw http.ClientException('Failed to load users. Status: ${response.statusCode}', uri);
    }

    final List<User> users = await compute(parseUsers, response.body);

    return users;
  }

  /// Parses a JSON array of users from [responseBody].
  ///
  /// This is static because [compute] can only run a top-level function or a static method.
  static List<User> parseUsers(String responseBody) {
    final List<Map<String, dynamic>> parsed = (jsonDecode(responseBody) as List<dynamic>).cast<Map<String, dynamic>>();

    return parsed.map<User>(User.fromJson).toList();
  }
}
````
