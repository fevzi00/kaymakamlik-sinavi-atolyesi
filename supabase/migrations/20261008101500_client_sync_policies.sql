-- Releases are public static content packages. Learning events are private and
-- may only be inserted by the authenticated owner (including an anonymous
-- Supabase user that later upgrades to a full account).
CREATE POLICY "Public can read published release metadata"
ON content_releases FOR SELECT TO anon, authenticated
USING (published_at IS NOT NULL);

CREATE POLICY "Users can insert their own learning events"
ON learning_events FOR INSERT TO authenticated
WITH CHECK ((SELECT auth.uid()) = user_id);
