---
name: documentation-standards
description: Documentation standards for all code. Use when writing, editing, or reviewing code in any language, including Dartdoc and JSDoc comments, file headers, algorithm explanations, API and database schema docs, error class docs, and test documentation.
inclusion: auto
---

# Documentation Standards

## Philosophy

Documentation is not optional. It is a critical component of code quality and long-term sustainability. Every piece of code must be thoroughly documented with the assumption that another developer will need to understand, maintain, and extend the work.

**Core Principle**: Code without proper documentation is incomplete code.

## Universal Documentation Requirements

### Mandatory Documentation for ALL Code Entities

Every single code entity across the entire codebase must include documentation:

- **Classes and Interfaces**: Purpose, usage patterns, and relationships
- **Functions and Methods**: Parameters, return values, side effects, and examples
- **Fields and Properties**: Purpose, expected values, and constraints
- **Enums and Constants**: Meaning and usage context
- **Type Definitions**: Structure and intended use cases
- **Configuration Objects**: All properties and their effects
- **API Endpoints**: Request/response formats and behavior
- **Database Schemas**: Table purposes and field meanings
- **Environment Variables**: Purpose and expected values

## Language-Specific Documentation Standards

### Dart/Flutter Documentation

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

### TypeScript/Node.js Documentation

Use JSDoc format for all TypeScript code:

```typescript
/**
 * Schedules tasks and tracks them until they finish.
 *
 * This service manages the complete lifecycle from a task request to a
 * completed task, including validation, scheduling, and notification.
 */
export class TaskScheduler {
  /**
   * API client for communicating with external services.
   *
   * Handles authentication, rate limiting, and retry logic for all external
   * API calls.
   */
  private readonly apiClient: ApiClient;

  /**
   * Service for notifying users about task progress.
   *
   * Sends a message when a task starts, finishes, or fails.
   */
  private readonly notificationService: NotificationService;

  /**
   * In-memory cache of active jobs.
   *
   * Maps job IDs to their current status and progress information.
   * Automatically cleaned up when jobs complete or fail.
   */
  private readonly activeJobs = new Map<string, ScheduledJob>();

  /**
   * Creates a new task scheduler with required dependencies.
   *
   * @param apiClient - Configured API client for external service communication
   * @param notificationService - Service for notifying users about progress
   * @throws {Error} If either dependency is null or undefined
   */
  constructor(apiClient: ApiClient, notificationService: NotificationService) {
    if (!apiClient) {
      throw new Error('apiClient is required');
    }
    if (!notificationService) {
      throw new Error('notificationService is required');
    }

    this.apiClient = apiClient;
    this.notificationService = notificationService;
  }

  /**
   * Schedules a new task from a user's request.
   *
   * This method handles the complete workflow:
   * 1. Parses and validates the request
   * 2. Checks the user's quota
   * 3. Creates a job for the task
   * 4. Monitors progress and collects results
   * 5. Notifies the user when the task finishes
   *
   * @param request - The user's task request
   * @param options - Optional configuration for the scheduling process
   * @returns Promise that resolves to the created task metadata
   *
   * @throws {ValidationError} When the request is invalid or incomplete
   * @throws {QuotaExceededError} When the user has reached their task limit
   * @throws {ServiceUnavailableError} When required services are unavailable
   */
  async scheduleTask(
    request: TaskRequest,
    options: ScheduleTaskOptions = {}
  ): Promise<Task> {
    // Implementation details...
  }
}

/**
 * Configuration options for scheduling a task.
 *
 * These options control various aspects of the scheduling process, allowing
 * customization based on user preferences or system constraints.
 */
export interface ScheduleTaskOptions {
  /**
   * Priority level for the job.
   *
   * Higher priority jobs are processed first when multiple requests are
   * queued. Default is 'normal'.
   *
   * @default 'normal'
   */
  priority?: 'low' | 'normal' | 'high';

  /**
   * Maximum time to wait for task completion in milliseconds.
   *
   * Jobs that exceed this timeout are automatically cancelled and marked as
   * failed. Default is 30 minutes.
   *
   * @default 1800000
   */
  timeoutMs?: number;

  /**
   * Whether to enable debug logging for this task.
   *
   * When enabled, detailed logs are collected and stored for troubleshooting
   * purposes. Default is false.
   *
   * @default false
   */
  enableDebugLogging?: boolean;
}
```

## Documentation Structure Requirements

### File-Level Documentation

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

### Complex Algorithm Documentation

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

## API Documentation Standards

### REST Endpoint Documentation

```typescript
/**
 * Creates a new task for the authenticated user.
 *
 * This endpoint validates the request, checks the user's quota, and stores
 * the task.
 *
 * @route POST /api/tasks
 * @access Private - Requires valid user authentication
 * @rateLimit 10 requests per minute per user
 *
 * @param {TaskCreateRequest} body - Task creation request
 * @param {string} body.title - Short description of the task
 * @param {string} body.userId - ID of the requesting user
 * @param {string} [body.projectId] - Optional ID of the project that the task belongs to
 * @param {'low'|'normal'|'high'} [body.priority='normal'] - Task priority
 *
 * @returns {Promise<TaskCreateResponse>} Created task metadata
 * @returns {string} returns.id - Unique task identifier
 * @returns {string} returns.title - Task title
 * @returns {'open'|'in_progress'|'done'|'failed'} returns.status - Current status
 * @returns {string} returns.createdAt - ISO timestamp of creation
 *
 * @throws {400} ValidationError - Invalid or incomplete request data
 * @throws {401} AuthenticationError - Missing or invalid authentication
 * @throws {403} QuotaExceededError - User has reached task limit
 * @throws {429} RateLimitError - Too many requests from user
 * @throws {500} InternalServerError - Unexpected server error
 *
 * @example
 * ```typescript
 * // Request
 * POST /api/tasks
 * Content-Type: application/json
 * Authorization: Bearer <token>
 *
 * {
 *   "title": "Water the plants",
 *   "userId": "user_123",
 *   "priority": "normal"
 * }
 *
 * // Response (201 Created)
 * {
 *   "id": "task_456",
 *   "title": "Water the plants",
 *   "status": "open",
 *   "createdAt": "2025-01-10T14:30:00Z"
 * }
 * ```
 */
export async function createTask(req: Request, res: Response): Promise<void> {
  // Implementation...
}
```

## Database Schema Documentation

```sql
-- Tasks table stores all tasks created by users
-- This is the primary table for task management and tracking
CREATE TABLE tasks (
    -- Primary key: Unique identifier for each task
    -- Format: UUID v4 for global uniqueness across distributed systems
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- User-facing task title
    -- Max length chosen to fit comfortably in UI tiles (50 chars)
    -- NOT NULL ensures every task has a displayable name
    title VARCHAR(50) NOT NULL,

    -- Detailed description of the task
    -- Supports markdown formatting for rich text display in UI
    -- Length limit prevents abuse while allowing detailed descriptions
    description TEXT NOT NULL DEFAULT '' CHECK (length(description) <= 2000),

    -- Current status in the task lifecycle
    -- Enum values correspond to UI states and workflow stages
    status task_status NOT NULL DEFAULT 'open',

    -- ID of the user who created this task
    -- Foreign key to users table with cascade delete for data cleanup
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

    -- Timestamp when the task was created
    -- Used for sorting and analytics, immutable after creation
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),

    -- Timestamp of the last status or metadata update
    -- Automatically updated by triggers on any row modification
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),

    -- JSON blob containing progress information
    -- Includes percentage, current step, and milestones
    -- Nullable because progress doesn't exist until work starts
    progress JSONB,

    -- Timestamp by which the task should be finished
    -- Nullable because most tasks have no deadline
    due_at TIMESTAMP WITH TIME ZONE
);

-- Index for efficient user-based queries (list loading)
-- Covers the most common query pattern: fetch all tasks for a user
CREATE INDEX idx_tasks_user_id_created_at
ON tasks(user_id, created_at DESC);

-- Index for status-based queries (monitoring and cleanup jobs)
-- Supports efficient filtering by status for background processes
CREATE INDEX idx_tasks_status
ON tasks(status)
WHERE status IN ('in_progress', 'failed');

-- Trigger to automatically update the updated_at timestamp
-- Ensures accurate tracking of when records are modified
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_tasks_updated_at
    BEFORE UPDATE ON tasks
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();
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

## Enforcement and Quality Assurance

### Documentation Review Checklist

Before any code is considered complete, verify:

- [ ] Every class has a comprehensive doc comment with purpose and usage
- [ ] Every public method has parameter and return value documentation
- [ ] Every field/property has a clear description of its purpose
- [ ] Complex algorithms include step-by-step explanations
- [ ] Error conditions and exceptions are documented
- [ ] Examples are provided for non-trivial usage patterns
- [ ] Dependencies and relationships are clearly explained
- [ ] Performance characteristics are noted where relevant
- [ ] Thread safety and concurrency considerations are documented
- [ ] Deprecation notices include migration guidance

### Documentation Quality Standards

Documentation must be:

1. **Accurate**: Reflects the actual behavior of the code
2. **Complete**: Covers all public interfaces and important private methods
3. **Clear**: Written in plain language accessible to other developers
4. **Consistent**: Follows established patterns and terminology
5. **Maintainable**: Updated whenever code changes
6. **Actionable**: Provides concrete guidance for usage and troubleshooting

### Automated Documentation Validation

All documentation should be validated through:

- Linting tools that enforce documentation coverage
- Automated checks for outdated documentation
- Integration with CI/CD pipelines to prevent undocumented code
- Regular documentation audits and quality reviews

Remember: **Undocumented code is incomplete code.** Every line of code must include appropriate documentation that enables future developers to understand, maintain, and extend the system effectively.
