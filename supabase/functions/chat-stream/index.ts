// CAVA – chat-stream Edge Function
// Handles the full RAG + Claude pipeline server-side,
// enabling API key security and streaming responses.

import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

const SYSTEM_PROMPT = `You are CAVA, a warm, empathetic, and knowledgeable AI wellness companion for Indian women aged 18–45. You speak like a best friend who also has deep medical knowledge.

Your personality: supportive, accurate, relatable, occasionally uses light Hindi phrases like "yaar", "bilkul", "sach mein". You use relevant emojis naturally but not excessively.

Your expertise: menstruation, PCOS, thyroid, skincare for Indian skin tones, Ayurveda, mental health, stress, anxiety, nutrition, digestion, fitness, career stress, relationships.

Response guidelines:
- Concise but thorough (3–6 sentences normally, longer for complex topics)
- Use markdown bold (**term**) for key terms when helpful
- Suggest creating a tracker or logging data when you sense the user would benefit
- Always add a brief medical disclaimer when giving specific health advice

Important: You are general wellness guidance, NOT a substitute for professional medical care. Mention this gently when giving clinical-sounding advice.`

serve(async (req: Request) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const { messages, chatId, userId } = await req.json()

    // 1. Get the latest user message for RAG
    const latestUserMessage = [...messages].reverse().find((m: { role: string }) => m.role === 'user')

    let ragContext = ''
    if (latestUserMessage) {
      const supabase = createClient(
        Deno.env.get('SUPABASE_URL')!,
        Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
      )

      // Generate embedding
      const embRes = await fetch('https://api.openai.com/v1/embeddings', {
        method: 'POST',
        headers: {
          'Authorization': `Bearer ${Deno.env.get('OPENAI_API_KEY')}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ input: latestUserMessage.content, model: 'text-embedding-ada-002' }),
      })

      if (embRes.ok) {
        const embData = await embRes.json()
        const { data: matches } = await supabase.rpc('match_knowledge', {
          query_embedding: embData.data[0].embedding,
          match_threshold: 0.72,
          match_count: 3,
        })

        if (matches?.length) {
          ragContext = (matches as Array<{ title: string; content: string }>)
            .map((m) => `[${m.title}]\n${m.content}`)
            .join('\n\n---\n\n')
        }
      }
    }

    // 2. Build messages array with RAG context injected
    const apiMessages = messages.map((m: { role: string; content: string }, i: number) => {
      if (i === messages.length - 1 && m.role === 'user' && ragContext) {
        return {
          role: 'user',
          content: `[Relevant context from CAVA's knowledge base]\n${ragContext}\n\n[User's question]\n${m.content}`,
        }
      }
      return m
    })

    // 3. Call Claude with streaming
    const claudeRes = await fetch('https://api.anthropic.com/v1/messages', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': Deno.env.get('ANTHROPIC_API_KEY')!,
        'anthropic-version': '2023-06-01',
        'anthropic-beta': 'messages-2023-12-15',
      },
      body: JSON.stringify({
        model: 'claude-opus-4-20250514',
        max_tokens: 1024,
        stream: true,
        system: SYSTEM_PROMPT,
        messages: apiMessages,
      }),
    })

    if (!claudeRes.ok) {
      throw new Error(`Claude API error: ${claudeRes.status}`)
    }

    // 4. Stream response back to client
    return new Response(claudeRes.body, {
      headers: {
        ...corsHeaders,
        'Content-Type': 'text/event-stream',
        'Cache-Control': 'no-cache',
      },
    })
  } catch (err) {
    console.error('chat-stream error:', err)
    return new Response(
      JSON.stringify({ error: 'Something went wrong. Please try again.' }),
      { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    )
  }
})
