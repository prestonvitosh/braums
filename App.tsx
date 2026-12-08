import { useEffect, useState } from 'react'
import { supabase } from './utils/supabase'
import './style.css'

type Quiz = {
  id: string
  title: string
  description: string | null
}

export default function App() {
  const [quizzes, setQuizzes] = useState<Quiz[]>([])
  const [selectedQuiz, setSelectedQuiz] = useState<Quiz | null>(null)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')

  useEffect(() => {
    let active = true

    async function loadQuizzes() {
      if (!supabase) {
        setError('Supabase is not configured yet. Add your project URL and publishable key to a local .env file.')
        setLoading(false)
        return
      }

      const { data, error } = await supabase
        .from('quizzes')
        .select('id, title, description')
        .order('title')

      if (!active) return

      if (error) setError(error.message)
      else setQuizzes(data ?? [])
      setLoading(false)
    }

    loadQuizzes()
    return () => { active = false }
  }, [])

  return (
    <main className="page-shell">
      <header className="topbar">
        <a className="wordmark" href="/">BRAUMS<span>QUIZ</span></a>
        <span className="topbar-note">THE QUICK-THINKING QUIZ</span>
      </header>

      {selectedQuiz ? (
        <section className="challenge-preview">
          <button className="back-button" type="button" onClick={() => setSelectedQuiz(null)}>← ALL QUIZZES</button>
          <div className="eyebrow"><span className="live-dot" /> CHALLENGE PREVIEW</div>
          <h1>{selectedQuiz.title}</h1>
          <p className="hero-copy">{selectedQuiz.description || 'A race against the clock. How many can you get?'}</p>
          <div className="preview-card">
            <div className="preview-meta"><span>YOUR QUESTION</span><span>30 SECONDS</span></div>
            <h2>Name a country in Africa.</h2>
            <p>The playable round is not connected yet. This preview confirms the quiz opens correctly; answer checking and scoring still need to be connected securely.</p>
          </div>
        </section>
      ) : (
        <>
          <section className="hero">
            <div className="eyebrow"><span className="live-dot" /> THINK FAST. KNOW MORE.</div>
            <h1>How much do<br />you <em>really</em> know?</h1>
            <p className="hero-copy">Race the clock, enter your answers, and earn more points for the ones nobody else thinks of.</p>
            <a className="scroll-link" href="#quizzes">PICK A QUIZ <span>↓</span></a>
          </section>

          <section className="quiz-section" id="quizzes">
            <div className="section-heading">
              <div>
                <div className="eyebrow">STEP INTO THE HOT SEAT</div>
                <h2>Choose your challenge</h2>
              </div>
              <span className="section-index">01 / QUIZZES</span>
            </div>

            {loading ? (
              <p className="status-message">Loading quizzes…</p>
            ) : error ? (
              <div className="status-card">
                <strong>Almost ready.</strong>
                <p>{error}</p>
              </div>
            ) : quizzes.length === 0 ? (
              <div className="status-card">
                <strong>No quizzes yet.</strong>
                <p>Your Supabase connection is working. Add a quiz to the <code>quizzes</code> table and it will show up here.</p>
              </div>
            ) : (
              <div className="quiz-grid">
                {quizzes.map((quiz, index) => (
                  <article className="quiz-card" key={quiz.id}>
                    <div className="quiz-card-top"><span>CHALLENGE {String(index + 1).padStart(2, '0')}</span><span>↗</span></div>
                    <h3>{quiz.title}</h3>
                    <p>{quiz.description || 'A race against the clock. How many can you get?'}</p>
                    <button className="start-button" type="button" onClick={() => setSelectedQuiz(quiz)}>OPEN CHALLENGE <span>→</span></button>
                  </article>
                ))}
              </div>
            )}
          </section>
        </>
      )}

      <footer><span>BRAUMS QUIZ</span><span>BUILT FOR THE CURIOUS.</span></footer>
    </main>
  )
}
