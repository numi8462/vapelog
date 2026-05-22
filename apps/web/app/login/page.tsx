import { signInWithKakao } from './actions'

export default function LoginPage() {
  return (
    <main className="min-h-screen flex flex-col items-center justify-center px-5">
      <div className="w-full max-w-sm flex flex-col items-center gap-8">
        <div className="text-center">
          <h1 className="text-[28px] font-semibold" style={{ color: 'var(--text-primary)' }}>
            VapeLog
          </h1>
          <p className="mt-2 text-[15px]" style={{ color: 'var(--text-secondary)' }}>
            전담 액상 리뷰 & 기기 관리
          </p>
        </div>

        <form action={signInWithKakao} className="w-full">
          <button
            type="submit"
            className="w-full h-11 rounded-xl text-[15px] font-medium flex items-center justify-center gap-2"
            style={{ backgroundColor: '#FEE500', color: '#191919' }}
          >
            카카오로 시작하기
          </button>
        </form>
      </div>
    </main>
  )
}
