---
name: documentation-standards-dart
description: Documentation standards for Dart and Flutter code (.dart files). Use when writing, editing, or reviewing Dart code: Dartdoc /// comments for classes, services, controllers, constructors, fields, and methods, file header comments, algorithm explanations, exception class documentation, and documented test suites. Do not use for TypeScript, JavaScript, or SQL.
inclusion: auto
---

# Dart and Flutter Documentation Standards

These standards apply to Dart code. The general requirements (what must be documented, the review checklist) are in `documentation-standards.md`.

## Dartdoc Comments

Use Dartdoc format with triple slashes (`///`) for all public and private entities. The examples follow the Flutter coding standards: state lives in a controller and changes through `setState()`, services hold no screen state, every variable has an explicit type, constructors use the primary-constructor syntax (`const new(...)`), and nothing is `dynamic`.

```dart
/// Sends task requests to the backend and returns typed results.
///
/// This service is the only class that talks to the backend about tasks, so
/// controllers never call the API directly. It holds no screen state. The
/// controller that calls it owns the state and decides how to show failures.
class TaskService {
  /// Creates a service that sends its requests with [apiClient].
  ///
  /// The [apiClient] must be initialized before it is passed to this
  /// constructor.
  const new(this.apiClient);

  /// The client used for backend communication.
  ///
  /// This client handles all HTTP requests to the backend and manages
  /// authentication, retries, and error handling.
  final ApiClient apiClient;

  /// Fetches all tasks for the signed-in user, newest first.
  ///
  /// Returns a [Future<List<Task>>] that completes with the tasks sorted by
  /// creation date with the most recently created task first.
  ///
  /// Throws:
  /// * [NetworkException] if backend communication fails
  Future<List<Task>> fetchTasks() async {
    // Implementation details...
  }

  /// Creates a new task with the given [title].
  ///
  /// Parameters:
  /// * [title] - Short description of the task
  /// * [projectId] - Optional ID of the project that the task belongs to
  ///
  /// Returns a [Future<Task>] that completes with the stored task.
  ///
  /// Throws:
  /// * [ValidationException] if the title is empty or too long
  /// * [NetworkException] if backend communication fails
  /// * [QuotaException] if the user has reached their task limit
  Future<Task> createTask(
    String title, {
    String? projectId,
  }) async {
    // Implementation details...
  }
}
```

State lives in a controller and changes through `setState()`. The controller extends `State` for its route, owns every value the screen displays, and calls a stateless service for data:

```dart
/// Holds the state of the task list screen and handles the user's actions.
///
/// This controller loads the tasks when the screen opens, adds a task when the
/// user submits one, and records any failure so that the view can show it. It
/// owns all of the screen's state. The view only reads these values.
class TaskListController extends State<TaskListRoute> {
  /// The tasks shown on the screen, newest first.
  ///
  /// Replaced, never modified in place, so that each change goes through
  /// [setState].
  List<Task> tasks = <Task>[];

  /// Whether a request to the backend is in progress.
  ///
  /// The view shows a loading indicator and disables the submit button while
  /// this is true, which prevents duplicate requests.
  bool isLoading = false;

  /// The failure from the most recent request, or null if it succeeded.
  ///
  /// The view maps this error's code to a localized message. Cleared when the
  /// next request starts.
  TaskException? error;

  @override
  void initState() {
    super.initState();

    // Start loading without waiting, because initState cannot be async.
    unawaited(_loadTasks());
  }

  /// Loads the user's tasks and stores them in [tasks].
  ///
  /// Sets [isLoading] while the request runs and records any failure in
  /// [error].
  Future<void> _loadTasks() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final List<Task> loadedTasks = await widget.taskService.fetchTasks();

      if (!mounted) {
        return;
      }

      setState(() {
        tasks = loadedTasks;
        isLoading = false;
      });
    } on TaskException catch (exception) {
      if (!mounted) {
        return;
      }

      setState(() {
        error = exception;
        isLoading = false;
      });
    }
  }

  /// Creates a task from the title the user submitted and adds it to [tasks].
  ///
  /// Parameter [title] is the text the user entered. A failure is recorded in
  /// [error] and leaves [tasks] unchanged.
  Future<void> onTaskSubmitted(String title) async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final Task createdTask = await widget.taskService.createTask(title);

      if (!mounted) {
        return;
      }

      setState(() {
        tasks = <Task>[createdTask, ...tasks];
        isLoading = false;
      });
    } on TaskException catch (exception) {
      if (!mounted) {
        return;
      }

      setState(() {
        error = exception;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) => TaskListView(this);
}
```

## File-Level Documentation

Every source file must begin with a comprehensive header. In Dart, write it as regular `//` comments above the imports. A `///` comment there is a Dartdoc comment that documents nothing, and the analyzer reports it as a dangling library doc comment (`dangling_library_doc_comments`). A `///` header is valid only when it is attached to a `library;` directive, and the Flutter coding standards use that directive only in files that declare `part` files.

```dart
// Task Service Module
//
// This module contains the service that manages tasks within the app. It
// handles the complete task lifecycle from creation through completion and
// removal.
//
// Key Components:
// * TaskService - Main service class
// * TaskStatus - The states that a task moves through
// * TaskException - Error types and handling
```

## Complex Algorithm Documentation

For any non-trivial logic, provide detailed explanations:

```dart
/// Calculates the optimal grid layout for task tiles.
///
/// This algorithm balances several competing factors:
/// 1. Minimum tile width for readability (200px)
/// 2. Maximum screen utilization
/// 3. Consistent spacing between tiles
/// 4. Responsive behavior across screen sizes
///
/// The calculation works as follows:
/// 1. Subtract fixed margins from available width
/// 2. Calculate maximum possible columns based on minimum tile width
/// 3. Account for spacing between tiles in the calculation
/// 4. Ensure at least one column is always shown
/// 5. Apply breakpoint-based constraints for better UX
///
/// Performance: O(1) - constant time calculation
///
/// Parameters:
/// * [availableWidth] - Total width available for the grid
/// * [tileSpacing] - Spacing between individual tiles
///
/// Returns the optimal number of columns for the current screen size.
int calculateOptimalColumns(double availableWidth, double tileSpacing) {
  const double minTileWidth = 200;
  const double marginWidth = 32; // 16px on each side

  // Step 1: Calculate usable width after margins
  final double usableWidth = availableWidth - marginWidth;

  // Step 2: Calculate theoretical maximum columns
  // Formula: (usableWidth + spacing) / (minTileWidth + spacing)
  // The +spacing accounts for the fact that we need spacing after each tile
  // except the last one, but this simplifies the calculation
  final double theoreticalColumns = (usableWidth + tileSpacing) / (minTileWidth + tileSpacing);

  // Step 3: Apply practical constraints
  final int maxColumns = theoreticalColumns.floor();
  final int constrainedColumns = math.max(1, maxColumns);

  // Step 4: Apply responsive breakpoints for better UX
  if (availableWidth < 600) {
    return math.min(constrainedColumns, 2);
  }

  if (availableWidth < 1200) {
    return math.min(constrainedColumns, 3);
  }

  // Maximum 4 columns for readability
  return math.min(constrainedColumns, 4);
}
```

## Error Documentation Standards

All error types must be thoroughly documented:

```dart
/// Base class for all task-related errors in the system.
///
/// This hierarchy provides structured error handling with consistent error
/// codes, developer-facing messages, and debugging information. All errors
/// include context for logging. Views turn the error code into a localized
/// message for the user.
abstract class TaskException implements Exception {
  /// Creates a task error.
  ///
  /// Parameters:
  /// * [message] - Developer-facing description of the error
  /// * [code] - Unique error identifier for programmatic handling
  /// * [cause] - Optional underlying exception that caused this error
  /// * [context] - Additional debugging information
  const new(
    this.message,
    this.code, {
    this.cause,
    this.context = const <String, Object?>{},
  });

  /// Developer-facing description of what went wrong.
  ///
  /// This message is for logs and debugging. It is not shown to users, because
  /// user-facing text must be localized. The view maps [code] to a localized
  /// string instead.
  final String message;

  /// Unique error code for programmatic error handling.
  ///
  /// Format: "TASK_CATEGORY_SPECIFIC" (e.g., "TASK_VALIDATION_MISSING_TITLE")
  /// Used by error tracking systems and automated recovery logic.
  final String code;

  /// Optional underlying cause of this error.
  ///
  /// When this error wraps another exception, the original exception is
  /// preserved here for debugging and logging purposes.
  final Object? cause;

  /// Additional context information for debugging.
  ///
  /// May include request IDs, user IDs, timestamps, or other relevant data
  /// that helps with troubleshooting and error analysis.
  final Map<String, Object?> context;

  @override
  String toString() => 'TaskException($code): $message';
}

/// Error thrown when user input fails validation requirements.
///
/// This error indicates that the user's request cannot be processed due to
/// missing, invalid, or malformed input data. The view uses the error's code
/// and [field] to show a localized message that guides the user toward
/// providing correct input.
///
/// Common scenarios:
/// * Missing required fields in task requests
/// * Invalid format for user input (e.g., a title that is too long)
/// * Input that violates business rules or constraints
///
/// Recovery: User should correct the input and retry the operation.
class ValidationException extends TaskException {
  /// Creates a validation error for a specific field and value.
  ///
  /// Parameters:
  /// * [message] - Developer-facing description of the validation failure
  /// * [field] - Name of the field that failed validation
  /// * [invalidValue] - The value that was rejected
  /// * [context] - Additional debugging information
  const new(
    String message, {
    this.field,
    this.invalidValue,
    super.context,
  }) : super(
         message,
         'TASK_VALIDATION_FAILED',
       );

  /// Creates a validation error for a missing required field.
  ///
  /// Parameter [field] is the name of the missing field. Returns a
  /// [ValidationException] with the appropriate message and code.
  factory missingField(String field) {
    return ValidationException(
      'The $field field is required but was not provided.',
      field: field,
      context: <String, Object?>{'errorType': 'missing_field'},
    );
  }

  /// Creates a validation error for an invalid field format.
  ///
  /// Parameters:
  /// * [field] - Name of the field with invalid format
  /// * [expectedFormat] - Description of the expected format
  /// * [actualValue] - The invalid value that was provided
  ///
  /// Returns a [ValidationException] with a format-specific message.
  factory invalidFormat(
    String field,
    String expectedFormat,
    Object? actualValue,
  ) {
    return ValidationException(
      'The $field field must be in $expectedFormat format.',
      field: field,
      invalidValue: actualValue,
      context: <String, Object?>{
        'errorType': 'invalid_format',
        'expectedFormat': expectedFormat,
      },
    );
  }

  /// The specific field or input that failed validation.
  ///
  /// Used by views to highlight problematic fields and provide targeted error
  /// feedback to users.
  final String? field;

  /// The value that failed validation.
  ///
  /// Included for debugging purposes but should not be displayed to users, as
  /// it may contain sensitive information.
  final Object? invalidValue;
}
```

## Testing Documentation Standards

All tests must include comprehensive documentation. The Dartdoc comment on `main()` also gives the exact command that runs the file, so that it can be pasted into a terminal.

```dart
/// Test suite for [TaskService] functionality.
///
/// This test suite covers the public methods and edge cases of the TaskService
/// class, ensuring reliable behavior across different scenarios and error
/// conditions. The service holds no state, so each test checks what the
/// service returns or throws.
///
/// Test Categories:
/// * Fetching tasks
/// * Task creation workflow
/// * Error handling and recovery
///
/// Mock Dependencies:
/// * MockApiClient - Simulates backend API responses
///
/// Run with:
///
/// ```bash
/// flutter test test/services/task_service_test.dart
/// ```
void main() {
  group('TaskService', () {
    late TaskService service;
    late MockApiClient mockApiClient;

    /// Set up test dependencies and the service instance.
    ///
    /// Creates a fresh mock for each test to ensure isolation and prevent test
    /// interference. The mock is configured with default successful responses
    /// unless overridden in specific tests.
    setUp(() {
      mockApiClient = MockApiClient();

      // Configure default successful responses
      when(mockApiClient.fetchTasks()).thenAnswer((_) async => <Task>[]);

      service = TaskService(mockApiClient);
    });

    group('fetchTasks', () {
      /// Verifies that the service returns the tasks sent by the backend.
      ///
      /// This test confirms that the service passes the backend's tasks to the
      /// caller unchanged.
      test('should return the tasks from the backend', () async {
        // Arrange: Set up a response with one task
        final Task task = Task(
          id: 'task_123',
          title: 'Water the plants',
          status: TaskStatus.open,
          createdAt: DateTime.now(),
        );

        when(mockApiClient.fetchTasks()).thenAnswer((_) async => <Task>[task]);

        // Act: Fetch the tasks
        final List<Task> result = await service.fetchTasks();

        // Assert: Verify that the task was returned
        expect(result, equals(<Task>[task]));
      });
    });

    group('createTask', () {
      /// Tests successful task creation with a valid title.
      ///
      /// This test verifies the complete happy path workflow:
      /// 1. The title is validated
      /// 2. The backend API is called with the correct parameters
      /// 3. The stored task is returned
      test('should create a task with a valid title', () async {
        // Arrange: Set up a successful API response
        final Task expectedTask = Task(
          id: 'task_123',
          title: 'Water the plants',
          status: TaskStatus.open,
          createdAt: DateTime.now(),
        );

        when(mockApiClient.createTask(any)).thenAnswer((_) async => expectedTask);

        // Act: Create the task
        final Task result = await service.createTask('Water the plants');

        // Assert: Verify the result and the API call
        expect(result, equals(expectedTask));
        verify(mockApiClient.createTask('Water the plants')).called(1);
      });

      /// Tests error handling when the backend API fails.
      ///
      /// This test ensures that a network failure reaches the caller as the
      /// appropriate error type, so that the controller can record it.
      test('should throw a NetworkException when the API fails', () async {
        // Arrange: Configure the API to fail
        when(mockApiClient.createTask(any)).thenThrow(const NetworkException('Backend service unavailable'));

        // Act and assert: Attempt to create a task
        await expectLater(
          service.createTask('Water the plants'),
          throwsA(isA<NetworkException>()),
        );
      });
    });
  });
}
```
