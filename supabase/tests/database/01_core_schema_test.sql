BEGIN;

SELECT plan(20);

-- 1. Check if tables exist
SELECT has_table('exams');
SELECT has_table('curriculum_versions');
SELECT has_table('curriculum_nodes');
SELECT has_table('sources');
SELECT has_table('content_objects');
SELECT has_table('content_versions');
SELECT has_table('content_links');
SELECT has_table('content_releases');
SELECT has_table('staff_roles');
SELECT has_table('audit_log');
SELECT has_table('learning_events');
SELECT has_table('user_unit_state');
SELECT has_table('study_sessions');
SELECT has_table('entitlements');
SELECT has_table('rc_events');

-- 2. Check primary keys
SELECT has_pk('exams');
SELECT has_pk('content_objects');
SELECT has_pk('learning_events');

-- 3. Check functions
SELECT has_function('has_role', ARRAY['text']);
SELECT has_function('has_active_entitlement', ARRAY['text']);

-- 4. Tests for RLS policies will be added when we define them.

SELECT * FROM finish();

ROLLBACK;
