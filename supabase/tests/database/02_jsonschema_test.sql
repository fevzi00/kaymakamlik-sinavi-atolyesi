BEGIN;

SELECT plan(1);

-- Spike S2: Test if pg_jsonschema is available and working
-- This proves we can validate our Content models via DB if needed

SELECT is(
  jsonb_matches_schema(
    '{"type": "object", "properties": {"a": {"type": "number"}}}',
    '{"a": 1}'
  ),
  true,
  'jsonb_matches_schema should return true for valid data'
);

SELECT * FROM finish();

ROLLBACK;
