-- Optional authored difficulty; unlabelled content stays valid but is not used
-- in difficulty-specific workshops. This migration does not classify old data.
UPDATE content_schemas
SET schema = jsonb_set(schema, '{properties,difficulty}',
  '{"type":"integer","enum":[1,2,3]}'::jsonb, true)
WHERE kind IN ('single_choice', 'true_false', 'fill_blank', 'flashcard', 'matching');

-- Canonical blank choices: the answer comes from blanks[0].answers,
-- distractors contain only editorially verified alternatives.
UPDATE content_schemas
SET schema = jsonb_set(schema, '{properties,distractors}',
  '{"type":"array","items":{"type":"string","minLength":1},"uniqueItems":true}'::jsonb, true)
WHERE kind = 'fill_blank';
