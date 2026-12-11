---
name: flutter-use-http-package
description: Use the `http` package to execute GET, POST, PUT, or DELETE requests. Use when you need to fetch from or send data to a REST API.
---
# Implementing Flutter Networking

## Contents
- [Configuration & Permissions](#configuration--permissions)
- [Request Execution & Response Handling](#request-execution--response-handling)
- [Background Parsing](#background-parsing)
- [Workflow: Executing Network Operations](#workflow-executing-network-operations)
- [Examples](#examples)

## Configuration & Permissions

Configure the environment and platform-specific permissions required for network access.

1. Add the `http` package dependency via the terminal:
   ```bash
   flutter pub add http
   ```
2. Import the package in your Dart files:
   ```dart
   import 'package:http/http.dart' as http;
   ```
3. Configure Android permissions by adding the Internet permission to `android/app/src/main/AndroidManifest.xml`:
   ```xml
   <uses-permission android:name="android.permission.INTERNET" />
   ```
4. Configure macOS entitlements by adding the network client key to both `macos/Runner/DebugProfile.entitlements` and `macos/Runner/Release.entitlements`:
   ```xml
   <key>com.apple.security.network.client</key>
   <true/>
   ```

## Request Execution & Response Handling

Execute HTTP operations and map responses to strongly typed Dart objects.

*   **URIs:** Always parse URL strings using `Uri.parse('your_url')`.
*   **Headers:** Inject authorization and content-type headers via the `headers` parameter map. Use `HttpHeaders.authorizationHeader` for auth tokens.
*   **Payloads:** For POST and PUT requests, encode the body using `jsonEncode()` from `dart:convert`.
*   **Status Validation:** Evaluate `response.statusCode`. Treat `200 OK` (GET/PUT/DELETE) and `201 CREATED` (POST) as success. 
*   **Error Handling:** Throw explicit exceptions for non-success status codes. Never return `null` on failure, as this prevents `FutureBuilder` from triggering its error state and causes infinite loading indicators.
*   **Deserialization:** Parse the raw string using `jsonDecode(response.body)` and map it to a custom Dart object using a factory constructor (e.g., `fromJson`).

## Background Parsing

Offload expensive JSON parsing to a separate Isolate to prevent UI jank (frame drops).

*   Import `package:flutter/foundation.dart`.
*   Use the `compute()` function to run the parsing logic in a background isolate.
*   Ensure the parsing function passed to `compute()` is a top-level function or a static method, as closures or instance methods cannot be passed across isolates.

## Workflow: Executing Network Operations

Use the following checklist to implement and validate network operations.

**Task Progress:**
- [ ] 1. Define the strongly typed Dart model with a `fromJson` factory constructor. Document every class, field, and method with Dartdoc comments, and declare an explicit type for every variable, including locals inside functions and closures.
- [ ] 2. Implement the network request method in a service class, returning a `Future<Model>`. Pass the service into the screen through a constructor parameter instead of creating it inside the widget.
- [ ] 3. Apply conditional logic based on the operation type:
  - **If fetching data (GET):** Append query parameters to the URI.
  - **If mutating data (POST/PUT):** Set `'Content-Type': 'application/json; charset=UTF-8'` and attach the `jsonEncode` body.
  - **If deleting data (DELETE):** Return an empty model instance on success (`200 OK`).
- [ ] 4. Validate the `statusCode` and throw an `Exception` on failure.
- [ ] 5. Store the `Future` in the screen's controller, created once in `initState`, and give it to a `FutureBuilder` in the view.
- [ ] 6. Handle `snapshot.hasData`, `snapshot.hasError`, and default to a `CircularProgressIndicator`. Take error text from the app's localized strings.
- [ ] 7. **Feedback Loop:** Run the app -> trigger the network request -> review console for unhandled exceptions -> fix parsing or permission errors.

## Examples

Fetching and parsing photos in the background, shown as a screen made of a model, a service, a route, a controller, and a view. Each class is in its own file, and every declaration has a Dartdoc comment.

### Localized strings (`lib/l10n/app_en.arb`)

```json
{
  "photoGalleryError": "Could not load photos: {error}",
  "@photoGalleryError": {
    "description": "Message shown in the photo gallery when loading the photos fails",
    "placeholders": {
      "error": {
        "type": "String",
        "description": "A description of what went wrong"
      }
    }
  }
}
```

### Model (`lib/models/photo.dart`)

```dart
/// A photo returned by the photos API.
///
/// Expected JSON structure:
///
/// ```json
/// {
///   "id": 1,
///   "title": "A title",
///   "thumbnailUrl": "https://example.com/1.png"
/// }
/// ```
class Photo {
  /// Creates a photo with the given [id], [title], and [thumbnailUrl].
  const new({
    required this.id,
    required this.title,
    required this.thumbnailUrl,
  });

  /// Creates a photo from the decoded JSON object [json].
  ///
  /// Throws a [FormatException] if a required key is missing or has the wrong type.
  factory fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'id': int id,
        'title': String title,
        'thumbnailUrl': String thumbnailUrl,
      } =>
        Photo(id: id, title: title, thumbnailUrl: thumbnailUrl),
      _ => throw const FormatException('Failed to parse Photo from JSON.'),
    };
  }

  /// The unique identifier of the photo.
  final int id;

  /// The title of the photo.
  final String title;

  /// The URL of the thumbnail image.
  final String thumbnailUrl;
}
```

### Service (`lib/services/photo_service.dart`)

```dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/photo.dart';

/// Fetches photos from the REST API.
class PhotoService {
  /// Creates a service that sends its requests with [client], authorized by [authToken].
  const new(this.client, {required this.authToken});

  /// The HTTP client used for all requests. Tests can pass a fake client.
  final http.Client client;

  /// The bearer token sent in the authorization header.
  final String authToken;

  /// Fetches the list of photos.
  ///
  /// The list is large, so it is parsed in a background isolate.
  ///
  /// Throws an [http.ClientException] if the response status is not 200.
  Future<List<Photo>> fetchPhotos() async {
    final Uri uri = Uri.parse('https://jsonplaceholder.typicode.com/photos');
    final http.Response response = await client.get(
      uri,
      headers: <String, String>{
        HttpHeaders.authorizationHeader: 'Bearer $authToken',
        HttpHeaders.acceptHeader: 'application/json',
      },
    );

    if (response.statusCode != 200) {
      throw http.ClientException('Failed to load photos. Status: ${response.statusCode}', uri);
    }

    // Offload heavy parsing to a background isolate.
    final List<Photo> photos = await compute(parsePhotos, response.body);

    return photos;
  }

  /// Parses a JSON array of photos from [responseBody].
  ///
  /// This is static because [compute] can only run a top-level function or a static method.
  static List<Photo> parsePhotos(String responseBody) {
    final List<Map<String, dynamic>> parsed = (jsonDecode(responseBody) as List<dynamic>).cast<Map<String, dynamic>>();

    return parsed.map<Photo>(Photo.fromJson).toList();
  }
}
```

### Route (`lib/screens/photo_gallery/photo_gallery_route.dart`)

```dart
import 'package:flutter/widgets.dart';

import '../../services/photo_service.dart';
import 'photo_gallery_controller.dart';

/// Entry point for the photo gallery screen.
class PhotoGalleryRoute extends StatefulWidget {
  /// Creates the photo gallery route, which loads photos with [photoService].
  const new({required this.photoService, super.key});

  /// The service used to load the photos.
  final PhotoService photoService;

  @override
  State<PhotoGalleryRoute> createState() => PhotoGalleryController();
}
```

### Controller (`lib/screens/photo_gallery/photo_gallery_controller.dart`)

```dart
import 'package:flutter/widgets.dart';

import '../../models/photo.dart';
import 'photo_gallery_route.dart';
import 'photo_gallery_view.dart';

/// Loads the photos for [PhotoGalleryRoute].
class PhotoGalleryController extends State<PhotoGalleryRoute> {
  /// The pending or completed request for the photos.
  late final Future<List<Photo>> photosFuture;

  @override
  void initState() {
    super.initState();

    // Create the Future once so that rebuilds do not fetch the photos again.
    photosFuture = widget.photoService.fetchPhotos();
  }

  @override
  Widget build(BuildContext context) => PhotoGalleryView(this);
}
```

### View (`lib/screens/photo_gallery/photo_gallery_view.dart`)

```dart
import 'package:material_ui/material_ui.dart';

import '../../l10n/context_l10n_extension.dart';
import '../../models/photo.dart';
import 'photo_gallery_controller.dart';

/// Shows the photos in a list, with a progress indicator while loading and a message on failure.
class PhotoGalleryView extends StatelessWidget {
  /// Creates the view for the given [state].
  const new(this.state, {super.key});

  /// The controller that owns the request for the photos.
  final PhotoGalleryController state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Photo>>(
        future: state.photosFuture,
        builder: (context, snapshot) {
          final List<Photo>? photos = snapshot.data;

          if (photos != null) {
            return ListView.builder(
              itemCount: photos.length,
              itemBuilder: (context, index) {
                final Photo photo = photos[index];

                return ListTile(
                  leading: Image.network(photo.thumbnailUrl),
                  title: Text(photo.title),
                );
              },
            );
          }

          if (snapshot.hasError) {
            return Center(child: Text(context.l10n.photoGalleryError(snapshot.error.toString())));
          }

          // Default loading state.
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
```
