-- Function to publish a new release package
CREATE OR REPLACE FUNCTION publish_release(p_exam_id UUID, p_version_tag TEXT)
RETURNS UUID AS $$
DECLARE
    v_release_id UUID;
    v_manifest JSONB;
BEGIN
    -- Check if version tag already exists
    IF EXISTS (SELECT 1 FROM content_releases WHERE exam_id = p_exam_id AND version_tag = p_version_tag) THEN
        RAISE EXCEPTION 'Version tag % already exists for this exam', p_version_tag;
    END IF;

    -- Basic check: we only publish 'approved' content
    -- For Phase 1 MVP, we just collect all approved content_versions and put their IDs in the manifest
    -- The Edge function `build-release` will actually pull the payload and generate the .json.gz file.
    
    SELECT jsonb_build_object(
        'version_tag', p_version_tag,
        'approved_items_count', (SELECT count(*) FROM content_versions WHERE status = 'approved'),
        'timestamp', now()
    ) INTO v_manifest;

    INSERT INTO content_releases (exam_id, version_tag, manifest, published_at)
    VALUES (p_exam_id, p_version_tag, v_manifest, now())
    RETURNING id INTO v_release_id;

    RETURN v_release_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
