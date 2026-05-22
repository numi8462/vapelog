import { createClient } from '@/lib/supabase/server'
import { redirect } from 'next/navigation'
import { completeOnboarding } from './actions'

export default async function OnboardingPage() {
  const supabase = createClient()
  const { data: { user } } = await supabase.auth.getUser()

  if (!user) redirect('/login')

  const { data: profile } = await supabase
    .from('profiles')
    .select('onboarding_done')
    .eq('id', user.id)
    .single()

  if (profile?.onboarding_done) redirect('/')

  return (
    <main className="min-h-screen flex flex-col items-center justify-center px-5">
      <div className="w-full max-w-sm flex flex-col gap-8">
        <div>
          <h1 className="text-[28px] font-semibold" style={{ color: 'var(--text-primary)' }}>
            프로필 설정
          </h1>
          <p className="mt-2 text-[15px]" style={{ color: 'var(--text-secondary)' }}>
            VapeLog에서 사용할 닉네임을 입력해주세요
          </p>
        </div>

        <form action={completeOnboarding} className="flex flex-col gap-4">
          <div
            className="rounded-xl overflow-hidden"
            style={{ backgroundColor: 'var(--bg-tertiary)' }}
          >
            <input
              name="nickname"
              type="text"
              placeholder="닉네임"
              maxLength={20}
              required
              className="w-full h-11 px-4 text-[16px] bg-transparent outline-none"
              style={{ color: 'var(--text-primary)' }}
            />
          </div>

          <button
            type="submit"
            className="w-full h-11 rounded-xl text-[15px] font-medium"
            style={{ backgroundColor: 'var(--accent)', color: '#FFFFFF' }}
          >
            시작하기
          </button>
        </form>
      </div>
    </main>
  )
}
