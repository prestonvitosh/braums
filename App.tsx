import { useEffect, useState, type FormEvent } from 'react'
import { supabase } from './utils/supabase'
import './style.css'

type Quiz = { id: string; title: string; description: string | null }
type Game = { session_id: string; question_text: string; time_limit: number; ends_at: string }
type RestoredGame = Game & { quiz_id: string; total_points: number }
type AnswerResult = { status: string; message?: string; points_awarded?: number; total_points?: number }

const ACTIVE_SESSION_KEY = 'braums-active-session'

export default function App() {
  const [quizzes, setQuizzes] = useState<Quiz[]>([])
  const [selectedQuiz, setSelectedQuiz] = useState<Quiz | null>(null)
  const [game, setGame] = useState<Game | null>(null)
  const [remaining, setRemaining] = useState(0)
  const [answer, setAnswer] = useState('')
  const [score, setScore] = useState(0)
  const [feedback, setFeedback] = useState('')
  const [starting, setStarting] = useState(false)
  const [submitting, setSubmitting] = useState(false)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')

  useEffect(() => {
    let active = true
    async function loadQuizzes() {
      if (!supabase) { setError('Supabase is not configured. Add your project URL and publishable key to .env.'); setLoading(false); return }
      const { data, error } = await supabase.from('quizzes').select('id, title, description').order('title')
      if (!active) return
      if (error) {
        setError(error.message)
      } else {
        const loadedQuizzes = data ?? []
        setQuizzes(loadedQuizzes)

        // Restore the same server-timed session after refresh or reopening the page.
        const savedSessionId = window.localStorage.getItem(ACTIVE_SESSION_KEY)
        if (savedSessionId) {
          const { data: restoredData, error: restoreError } = await supabase.rpc('get_quiz_session', { p_session_id: savedSessionId })
          if (!active) return
          const restored = restoredData as RestoredGame | null
          const quiz = restored ? loadedQuizzes.find(item => item.id === restored.quiz_id) : null
          if (restoreError || !restored || !quiz) {
            window.localStorage.removeItem(ACTIVE_SESSION_KEY)
          } else {
            setSelectedQuiz(quiz)
            setGame({
              session_id: restored.session_id,
              question_text: restored.question_text,
              time_limit: restored.time_limit,
              ends_at: restored.ends_at
            })
            setScore(restored.total_points)
            if (new Date(restored.ends_at).getTime() <= Date.now()) {
              setFeedback('Time is up! Your final score is shown below.')
            }
          }
        }
      }
      setLoading(false)
    }
    loadQuizzes()
    return () => { active = false }
  }, [])

  useEffect(() => {
    if (!game) return
    const update = () => {
      const seconds = Math.max(0, Math.ceil((new Date(game.ends_at).getTime() - Date.now()) / 1000))
      setRemaining(seconds)
      if (seconds === 0) setFeedback('Time is up! Your final score is shown below.')
    }
    update()
    const timer = window.setInterval(update, 200)
    return () => window.clearInterval(timer)
  }, [game])

  async function startQuiz(quiz: Quiz) {
    if (!supabase) return
    setStarting(true); setError('')
    const { data, error } = await supabase.rpc('start_quiz', { p_quiz_id: quiz.id })
    if (error) setError(error.message)
    else {
      const newGame = data as Game
      window.localStorage.setItem(ACTIVE_SESSION_KEY, newGame.session_id)
      setSelectedQuiz(quiz); setGame(newGame); setRemaining(newGame.time_limit)
      setScore(0); setAnswer(''); setFeedback('')
    }
    setStarting(false)
  }

  async function submitAnswer(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    if (!supabase || !game || !answer.trim() || remaining <= 0 || submitting) return
    setSubmitting(true)
    const submitted = answer
    setAnswer('')
    const { data, error } = await supabase.rpc('submit_quiz_answer', { p_session_id: game.session_id, p_answer: submitted })
    if (error) setFeedback(error.message)
    else {
      const result = data as AnswerResult
      if (typeof result.total_points === 'number') setScore(result.total_points)
      if (result.status === 'correct') setFeedback(`+${result.points_awarded} points — nice answer!`)
      else if (result.status === 'duplicate') setFeedback('You already got credit for that country.')
      else if (result.status === 'incorrect') setFeedback('Not on the list. Try another country.')
      else if (result.status === 'expired') setFeedback('Time is up! Your final score is shown below.')
      else setFeedback(result.message || 'Could not submit that answer.')
    }
    setSubmitting(false)
  }

  function backToQuizzes() {
    window.localStorage.removeItem(ACTIVE_SESSION_KEY)
    setGame(null); setSelectedQuiz(null); setFeedback(''); setError('')
  }

  return (
    <main className="page-shell">
      <header className="topbar"><a className="wordmark" href="/">BRAUMS<span>QUIZ</span></a><span className="topbar-note">THE QUICK-THINKING QUIZ</span></header>
      {game && selectedQuiz ? (
        <section className="game-screen">
          <button className="back-button" type="button" onClick={backToQuizzes}>← ALL QUIZZES</button>
          <div className="eyebrow"><span className="live-dot" /> NOW PLAYING</div>
          <h1 className="game-title">{selectedQuiz.title}</h1>
          <div className="game-stats">
            <div className="stat-card"><span>TIME LEFT</span><strong className={remaining <= 5 ? 'urgent' : ''}>{remaining}s</strong></div>
            <div className="stat-card"><span>YOUR SCORE</span><strong>{score}</strong></div>
          </div>
          <div className="game-question">
            <div className="preview-meta"><span>YOUR QUESTION</span><span>TYPE AN ANSWER BELOW</span></div>
            <h2>{game.question_text}</h2>
            <p>Submit as many different correct answers as you can before the clock runs out. Rarer answers are worth more.</p>
            <form className="answer-form" onSubmit={submitAnswer}>
              <input autoFocus autoComplete="off" value={answer} onChange={e => setAnswer(e.target.value)} placeholder="Type a country…" disabled={remaining === 0 || submitting} />
              <button className="submit-button" type="submit" disabled={remaining === 0 || submitting || !answer.trim()}>{submitting ? 'CHECKING…' : 'SUBMIT ↗'}</button>
            </form>
            <div className={feedback.startsWith('+') ? 'feedback success' : 'feedback'} aria-live="polite">{feedback || 'Your answers are checked instantly.'}</div>
          </div>
          {remaining === 0 && <div className="finished-card"><span>ROUND COMPLETE</span><strong>{score} points</strong><p>Well played. Start another round to try again.</p><button className="submit-button" onClick={() => startQuiz(selectedQuiz)} disabled={starting}>{starting ? 'STARTING…' : 'PLAY AGAIN ↗'}</button></div>}
          {error && <p className="error-message">{error}</p>}
        </section>
      ) : (
        <>
          <section className="hero"><div className="eyebrow"><span className="live-dot" /> THINK FAST. KNOW MORE.</div><h1>How much do<br />you <em>really</em> know?</h1><p className="hero-copy">Race the clock, enter your answers, and earn more points for the ones nobody else thinks of.</p><a className="scroll-link" href="#quizzes">PICK A QUIZ <span>↓</span></a></section>
          <section className="quiz-section" id="quizzes">
            <div className="section-heading"><div><div className="eyebrow">STEP INTO THE HOT SEAT</div><h2>Choose your challenge</h2></div><span className="section-index">01 / QUIZZES</span></div>
            {loading ? <p className="status-message">Loading quizzes…</p> : error ? <div className="status-card"><strong>Almost ready.</strong><p>{error}</p></div> : quizzes.length === 0 ? <div className="status-card"><strong>No quizzes yet.</strong><p>Your Supabase connection is working. Add a quiz to the <code>quizzes</code> table and it will show up here.</p></div> : (
              <div className="quiz-grid">{quizzes.map((quiz, index) => <article className="quiz-card" key={quiz.id}><div className="quiz-card-top"><span>CHALLENGE {String(index + 1).padStart(2, '0')}</span><span>↗</span></div><h3>{quiz.title}</h3><p>{quiz.description || 'A race against the clock. How many can you get?'}</p><button className="start-button" type="button" onClick={() => startQuiz(quiz)} disabled={starting}>{starting ? 'STARTING…' : 'START CHALLENGE'} <span>→</span></button></article>)}</div>
            )}
            {error && !loading && <p className="error-message">{error}</p>}
          </section>
        </>
      )}
      <footer><span>BRAUMS QUIZ</span><span>BUILT FOR THE CURIOUS.</span></footer>
    </main>
  )
}
