// CAVA – retrieve-context Edge Function
// Generates an embedding for the user's query and performs
// cosine similarity search over the knowledge_base table.

import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

serve(async (req: Request) => {
  // CORS preflight
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const { query } = await req.json()

    if (!query || typeof query !== 'string') {
      return new Response(JSON.stringify({ context: '' }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    // 1. Generate embedding via OpenAI
    const embeddingRes = await fetch('https://api.openai.com/v1/embeddings', {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${Deno.env.get('OPENAI_API_KEY')}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        input: query,
        model: 'text-embedding-ada-002',
      }),
    })

    if (!embeddingRes.ok) {
      console.error('OpenAI embedding error:', await embeddingRes.text())
      return new Response(JSON.stringify({ context: '' }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    const embeddingData = await embeddingRes.json()
    const embedding = embeddingData.data[0].embedding as number[]

    // 2. Search knowledge base via pgvector
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
    )

    const { data: matches, error } = await supabase.rpc('match_knowledge', {
      query_embedding: embedding,
      match_threshold: 0.72,
      match_count: 3,
    })

    if (error) {
      console.error('pgvector search error:', error)
      return new Response(JSON.stringify({ context: '' }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    // 3. Assemble context string
    const context = (matches as Array<{ title: string; content: string; similarity: number }>)
      .map(m => `[${m.title}]\n${m.content}`)
      .join('\n\n---\n\n')

    return new Response(
      JSON.stringify({ context, sourceCount: matches?.length ?? 0 }),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    )
  } catch (err) {
    console.error('retrieve-context error:', err)
    return new Response(
      JSON.stringify({ context: '' }),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    )
  }
})
