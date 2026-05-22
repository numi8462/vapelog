'use server'

import { createClient } from '@/lib/supabase/server'
import { redirect } from 'next/navigation'

export async function completeOnboarding(formData: FormData) {
  const nickname = (formData.get('nickname') as string)?.trim()
  if (!nickname) return

  const supabase = createClient()
  const { data: { user } } = await supabase.auth.getUser()
  if (!user) redirect('/login')

  await supabase
    .from('profiles')
    .update({ nickname, onboarding_done: true })
    .eq('id', user.id)

  redirect('/')
}
