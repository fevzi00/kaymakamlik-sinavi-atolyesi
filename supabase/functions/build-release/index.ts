import "jsr:@supabase/functions-js/edge-runtime.d.ts"
import { createClient } from 'npm:@supabase/supabase-js@2'
import pako from 'npm:pako@2'

const supabaseUrl = Deno.env.get('SUPABASE_URL') ?? ''
const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
const supabase = createClient(supabaseUrl, supabaseServiceKey)

Deno.serve(async (req) => {
  try {
    const { release_id } = await req.json()
    if (!release_id) throw new Error("release_id is required")

    // Fetch the release metadata
    const { data: release, error: releaseError } = await supabase
      .from('content_releases')
      .select('*, exams(code)')
      .eq('id', release_id)
      .single()
      
    if (releaseError || !release) throw releaseError || new Error("Release not found")

    // Fetch approved content belonging to this release's exam. The package sent
    // to a device is deliberately a complete, exam-scoped snapshot.
    const { data: versions, error: versionsError } = await supabase
      .from('content_versions')
      .select(`
        object_id,
        kind,
        payload,
        content_objects!inner(
          node_id,
          curriculum_nodes!inner(
            curriculum_versions!inner(exam_id)
          )
        )
      `)
      .eq('status', 'approved')
      
    if (versionsError) throw versionsError

    const taskKinds = new Set(['single_choice', 'true_false', 'fill_blank', 'matching', 'flashcard'])
    const items = (versions ?? [])
      .filter((version: any) =>
        version.content_objects.curriculum_nodes.curriculum_versions.exam_id === release.exam_id,
      )
      .map((version: any) => ({
        id: version.object_id,
        object_type: taskKinds.has(version.kind) ? 'task' : 'item',
        kind: version.kind.replace(/^task_/, ''),
        payload: version.payload,
      }))

    const snapshot = {
      exam: release.exams.code,
      version_tag: release.version_tag,
      items,
    }

    // Compress to .json.gz
    const jsonString = JSON.stringify(snapshot)
    const compressed = pako.gzip(jsonString)

    // Wait, Deno native CompressionStream might be better but pako is fine
    // Upload to Supabase Storage
    // We need to create 'releases' bucket first via migration, but I removed the migration
    // Let's create it via admin client if not exists
    const { data: buckets } = await supabase.storage.listBuckets()
    if (!buckets?.find(b => b.name === 'releases')) {
      await supabase.storage.createBucket('releases', { public: true })
    }

    const filename = `snapshot-${release.version_tag}.json.gz`
    
    const { error: uploadError } = await supabase.storage
      .from('releases')
      .upload(filename, compressed, {
        contentType: 'application/gzip',
        upsert: true
      })

    if (uploadError) throw uploadError

    // Also update the manifest with the file URL and size
    const manifest = {
      ...release.manifest,
      file_url: `${supabaseUrl}/storage/v1/object/public/releases/${filename}`,
      size_bytes: compressed.length
    }

    await supabase
      .from('content_releases')
      .update({ manifest })
      .eq('id', release_id)

    return new Response(JSON.stringify({ success: true, file: filename }), {
      headers: { "Content-Type": "application/json" },
    })
  } catch (error) {
    console.error(error)
    return new Response(JSON.stringify({ error: error.message }), { status: 400 })
  }
})
