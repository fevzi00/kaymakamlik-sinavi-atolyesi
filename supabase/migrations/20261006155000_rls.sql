-- 1. Allow authenticated users to insert exams, curriculum, content
CREATE POLICY "Enable insert for authenticated users" ON exams FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Enable select for authenticated users" ON exams FOR SELECT TO authenticated USING (true);

CREATE POLICY "Enable insert for authenticated users" ON curriculum_versions FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Enable select for authenticated users" ON curriculum_versions FOR SELECT TO authenticated USING (true);

CREATE POLICY "Enable insert for authenticated users" ON curriculum_nodes FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Enable select for authenticated users" ON curriculum_nodes FOR SELECT TO authenticated USING (true);

CREATE POLICY "Enable insert for authenticated users" ON content_objects FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Enable select for authenticated users" ON content_objects FOR SELECT TO authenticated USING (true);

CREATE POLICY "Enable insert for authenticated users" ON content_versions FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Enable select for authenticated users" ON content_versions FOR SELECT TO authenticated USING (true);

CREATE POLICY "Enable insert for authenticated users" ON content_releases FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Enable select for authenticated users" ON content_releases FOR SELECT TO authenticated USING (true);

-- Also allow update/delete if needed, but for v0 let's keep it simple
