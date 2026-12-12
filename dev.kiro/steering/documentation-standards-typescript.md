---
name: documentation-standards-typescript
description: Documentation standards for TypeScript and Node.js code (.ts, .js files). Use when writing, editing, or reviewing TypeScript or JavaScript: JSDoc /** */ comments for classes, interfaces, options objects, and methods, and documentation of REST API endpoints. Do not use for Dart, Flutter, or SQL.
inclusion: auto
---

# TypeScript and Node.js Documentation Standards

These standards apply to TypeScript and Node.js code. The general requirements (what must be documented, the review checklist) are in `documentation-standards.md`.

## JSDoc Comments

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

## REST Endpoint Documentation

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
