import { useEffect, useState } from 'react';
import { supabase } from './supabaseClient';
import type { Session } from '@supabase/supabase-js';
import type { SyntheticEvent } from 'react';

export default function AdminPanel({ session }: { session: Session }) {
  const [items, setItems] = useState<{ id: string; kind: string; status: string; payload: unknown }[]>([]);
  const [statement, setStatement] = useState('');
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    fetchItems();
  }, []);

  async function fetchItems() {
    const { data, error } = await supabase
      .from('content_versions')
      .select('*, content_objects!inner(node_id)')
      .order('created_at', { ascending: false });
    
    if (error) console.error(error);
    else setItems(data || []);
  }

  async function handleCreateFact(e: SyntheticEvent) {
    e.preventDefault();
    setLoading(true);

    try {
      // 1. We need a node_id and an exam_id. We'll hardcode one for v0 or create it if missing.
      // Let's call an edge function or just do it in steps.
      // For simplicity in v0, let's fetch any curriculum node, if none, create one.
      let { data: nodes } = await supabase.from('curriculum_nodes').select('id').limit(1);
      
      let nodeId;
      if (!nodes || nodes.length === 0) {
        // Create exam, curriculum_version, curriculum_node
        const { data: exam } = await supabase.from('exams').insert({ code: 'kaymakam_2025', name: 'Kaymakamlık' }).select('id').single();
        if (!exam) throw new Error('Exam could not be created');
        const { data: cv } = await supabase.from('curriculum_versions').insert({ exam_id: exam.id, version_tag: 'v1', status: 'draft' }).select('id').single();
        if (!cv) throw new Error('Curriculum could not be created');
        const { data: node } = await supabase.from('curriculum_nodes').insert({ version_id: cv.id, code: 'HUK', title: 'Hukuk', level: 1 }).select('id').single();
        if (!node) throw new Error('Node could not be created');
        nodeId = node.id;
      } else {
        nodeId = nodes[0].id;
      }

      // 2. Create content_object
      const { data: obj } = await supabase.from('content_objects').insert({ node_id: nodeId }).select('id').single();
      if (!obj) throw new Error('Content object could not be created');

      // 3. Create content_version (Fact)
      const payload = {
        statement,
        prompt: statement, // simple default
        aliases: []
      };

      const { error } = await supabase.from('content_versions').insert({
        object_id: obj.id,
        kind: 'fact',
        payload,
        status: 'approved',
        author_id: session.user.id
      });

      if (error) throw error;
      setStatement('');
      fetchItems();
    } catch (err) {
      alert(String(err));
    } finally {
      setLoading(false);
    }
  }

  const [fillBlankText, setFillBlankText] = useState('');

  async function handleCreateFillBlank(e: SyntheticEvent) {
    e.preventDefault();
    setLoading(true);

    try {
      let { data: nodes } = await supabase.from('curriculum_nodes').select('id').limit(1);
      if (!nodes || nodes.length === 0) throw new Error("Curriculum node missing");
      const nodeId = nodes[0].id;

      const { data: obj } = await supabase.from('content_objects').insert({ node_id: nodeId }).select('id').single();
      if (!obj) throw new Error('Content object could not be created');

      // For this v0 admin, we extract text inside [] as blanks
      const regex = /\[(.*?)\]/g;
      let match;
      const blanks = [];
      while ((match = regex.exec(fillBlankText)) !== null) {
        blanks.push(match[1]); // The text inside the brackets is the correct answer
      }

      // Convert [answer] to ____________ for the text field
      const parsedText = fillBlankText.replace(/\[.*?\]/g, '___');

      const payload = {
        template: parsedText,
        blanks: blanks.map(answer => ({ answers: [answer] })),
      };

      const { error } = await supabase.from('content_versions').insert({
        object_id: obj.id,
        kind: 'fill_blank',
        payload,
        status: 'approved',
        author_id: session.user.id
      });

      if (error) throw error;
      setFillBlankText('');
      fetchItems();
    } catch (err) {
      alert(String(err));
    } finally {
      setLoading(false);
    }
  }

  async function handlePublish() {
    setLoading(true);
    try {
      // 1. Get exam id
      const { data: exams } = await supabase.from('exams').select('id').limit(1);
      if (!exams || exams.length === 0) throw new Error("No exam found");
      const examId = exams[0].id;

      // 2. Call RPC to publish release
      const versionTag = 'v' + Date.now();
      const { error: rpcError, data: releaseId } = await supabase.rpc('publish_release', {
        p_exam_id: examId,
        p_version_tag: versionTag
      });
      if (rpcError) throw rpcError;

      // 3. Call edge function to build gzip package
      const { error: funcError } = await supabase.functions.invoke('build-release', {
        body: { release_id: releaseId }
      });
      
      if (funcError) throw funcError;
      alert(`Release package built: ${versionTag}`);

    } catch (err) {
      alert(String(err));
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="p-8 max-w-5xl mx-auto">
      <div className="flex justify-between items-center mb-8">
        <h1 className="text-3xl font-bold">Content Admin v0</h1>
        <button onClick={() => supabase.auth.signOut()} className="text-gray-600 hover:underline">Sign Out</button>
      </div>

      <div className="grid grid-cols-3 gap-8">
        <div className="col-span-1">
          <form onSubmit={handleCreateFact} className="bg-gray-50 p-6 rounded shadow-sm">
            <h2 className="text-xl font-bold mb-4">Add New Fact</h2>
            <div className="mb-4">
              <label className="block text-sm font-medium text-gray-700 mb-1">Statement</label>
              <textarea
                className="w-full p-2 border rounded resize-none h-32"
                value={statement}
                onChange={e => setStatement(e.target.value)}
                required
                placeholder="e.g. Vali ilin genel idaresinden sorumludur."
              ></textarea>
            </div>
            <button disabled={loading} type="submit" className="w-full bg-green-600 text-white p-2 rounded hover:bg-green-700 disabled:opacity-50">
              {loading ? 'Saving...' : 'Save as Approved'}
            </button>
          </form>

          <form onSubmit={handleCreateFillBlank} className="mt-8 bg-gray-50 p-6 rounded shadow-sm">
            <h2 className="text-xl font-bold mb-4">Add Fill-in-the-Blank</h2>
            <div className="mb-4">
              <label className="block text-sm font-medium text-gray-700 mb-1">Sentence (use [brackets] for blanks)</label>
              <textarea
                className="w-full p-2 border rounded resize-none h-32"
                value={fillBlankText}
                onChange={e => setFillBlankText(e.target.value)}
                required
                placeholder="e.g. Vali, ilin [genel idaresinden] sorumludur."
              ></textarea>
            </div>
            <button disabled={loading} type="submit" className="w-full bg-green-600 text-white p-2 rounded hover:bg-green-700 disabled:opacity-50">
              {loading ? 'Saving...' : 'Save as Approved'}
            </button>
          </form>

          <div className="mt-8 bg-blue-50 p-6 rounded shadow-sm">
            <h2 className="text-xl font-bold mb-4">Publish & Release</h2>
            <p className="text-sm text-gray-600 mb-4">Takes all 'approved' versions and creates a new release package.</p>
            <button disabled={loading} onClick={handlePublish} className="w-full bg-blue-600 text-white p-2 rounded hover:bg-blue-700 disabled:opacity-50">
              {loading ? 'Publishing...' : 'Publish New Release'}
            </button>
          </div>
        </div>

        <div className="col-span-2">
          <h2 className="text-2xl font-bold mb-4">Content Versions</h2>
          <div className="bg-white border rounded shadow-sm">
            <table className="w-full text-left border-collapse">
              <thead>
                <tr className="bg-gray-100">
                  <th className="p-3 border-b">Type</th>
                  <th className="p-3 border-b">Status</th>
                  <th className="p-3 border-b">Content</th>
                </tr>
              </thead>
              <tbody>
                {items.map(item => (
                  <tr key={item.id} className="hover:bg-gray-50">
                    <td className="p-3 border-b"><span className="bg-gray-200 px-2 py-1 rounded text-xs uppercase font-bold">{item.kind}</span></td>
                    <td className="p-3 border-b"><span className="text-green-600 text-sm">{item.status}</span></td>
                    <td className="p-3 border-b truncate max-w-xs">{JSON.stringify(item.payload)}</td>
                  </tr>
                ))}
                {items.length === 0 && (
                  <tr><td colSpan={3} className="p-4 text-center text-gray-500">No content found</td></tr>
                )}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  );
}
