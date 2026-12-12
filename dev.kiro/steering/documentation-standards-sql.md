---
name: documentation-standards-sql
description: Documentation standards for SQL database schemas (.sql files, migrations, CREATE TABLE statements). Use when writing, editing, or reviewing SQL: -- comments for tables, columns, indexes, functions, and triggers. Do not use for Dart, Flutter, TypeScript, or JavaScript.
inclusion: auto
---

# SQL Documentation Standards

These standards apply to SQL schemas and migrations. The general requirements (what must be documented, the review checklist) are in `documentation-standards.md`.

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
