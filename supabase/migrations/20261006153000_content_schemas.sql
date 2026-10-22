-- Store JSON schemas in the database for dynamic validation
CREATE TABLE content_schemas (
    kind TEXT PRIMARY KEY,
    schema JSONB NOT NULL
);

-- Insert schemas
INSERT INTO content_schemas (kind, schema) VALUES
('term', '{
  "type": "object",
  "properties": {
    "concept": { "type": "string", "minLength": 1 },
    "definition": { "type": "string", "minLength": 1 },
    "aliases": { "type": "array", "items": { "type": "string", "minLength": 1 } }
  },
  "required": ["concept", "definition"],
  "additionalProperties": false
}'::jsonb),
('fact', '{
  "type": "object",
  "properties": {
    "statement": { "type": "string", "minLength": 1 },
    "prompt": { "type": "string", "minLength": 1 },
    "aliases": { "type": "array", "items": { "type": "string", "minLength": 1 } }
  },
  "required": ["statement"],
  "additionalProperties": false
}'::jsonb),
('single_choice', '{
  "type": "object",
  "properties": {
    "stem": { "type": "string", "minLength": 1 },
    "options": {
      "type": "array",
      "items": {
        "type": "object",
        "properties": {
          "key": { "type": "string", "minLength": 1 },
          "text": { "type": "string", "minLength": 1 },
          "explanation": { "type": "string" }
        },
        "required": ["key", "text"]
      },
      "minItems": 2
    },
    "correct": { "type": "string", "minLength": 1 }
  },
  "required": ["stem", "options", "correct"],
  "additionalProperties": false
}'::jsonb),
('true_false', '{
  "type": "object",
  "properties": {
    "statement": { "type": "string", "minLength": 1 },
    "is_true": { "type": "boolean" },
    "why_false": { "type": "string", "minLength": 1 }
  },
  "required": ["statement", "is_true"],
  "additionalProperties": false
}'::jsonb);

-- Function to validate content_versions.payload against content_schemas
CREATE OR REPLACE FUNCTION validate_content_version_payload()
RETURNS TRIGGER AS $$
DECLARE
    schema_json JSONB;
    is_valid BOOLEAN;
BEGIN
    SELECT schema INTO schema_json FROM content_schemas WHERE kind = NEW.kind;
    
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Unknown content kind: %', NEW.kind;
    END IF;

    is_valid := jsonb_matches_schema(schema_json, NEW.payload);
    
    IF NOT is_valid THEN
        RAISE EXCEPTION 'Payload does not match JSON schema for kind: %', NEW.kind;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to run validation before insert or update
CREATE TRIGGER trg_validate_content_version_payload
BEFORE INSERT OR UPDATE ON content_versions
FOR EACH ROW
EXECUTE FUNCTION validate_content_version_payload();
