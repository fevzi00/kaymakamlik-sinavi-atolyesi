-- The mobile client consumes these task payloads through contracts/*.schema.json.
-- Keep the server-side guard broad enough to reject malformed authoring input
-- while allowing optional learning metadata (for example subject_id and source).
INSERT INTO content_schemas (kind, schema) VALUES
('fill_blank', '{
  "type": "object",
  "properties": {
    "template": { "type": "string", "minLength": 1 },
    "blanks": {
      "type": "array",
      "items": {
        "type": "object",
        "properties": {
          "answers": { "type": "array", "items": { "type": "string", "minLength": 1 }, "minItems": 1 },
          "tolerance": { "type": "boolean" }
        },
        "required": ["answers"],
        "additionalProperties": false
      },
      "minItems": 1
    }
  },
  "required": ["template", "blanks"],
  "additionalProperties": false
}'::jsonb),
('matching', '{
  "type": "object",
  "properties": {
    "prompt": { "type": "string" },
    "pairs": {
      "type": "array",
      "items": {
        "type": "object",
        "properties": {
          "left": { "type": "string", "minLength": 1 },
          "right": { "type": "string", "minLength": 1 }
        },
        "required": ["left", "right"],
        "additionalProperties": false
      },
      "minItems": 2
    },
    "extra_rights": { "type": "array", "items": { "type": "string", "minLength": 1 } }
  },
  "required": ["pairs"],
  "additionalProperties": false
}'::jsonb),
('flashcard', '{
  "type": "object",
  "properties": {
    "front": { "type": "string", "minLength": 1 },
    "back": { "type": "string", "minLength": 1 }
  },
  "required": ["front", "back"],
  "additionalProperties": false
}'::jsonb)
ON CONFLICT (kind) DO UPDATE SET schema = EXCLUDED.schema;
