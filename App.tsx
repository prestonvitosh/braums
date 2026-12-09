import { useEffect, useRef, useState, type FormEvent } from 'react'
import { supabase } from './utils/supabase'
import './style.css'

type Quiz = { id: string; title: string; description: string | null }
type Game = {
  session_id: string
  round_id: string
  quiz_id?: string
  question_text: string
  time_limit: number
  ends_at: string
  question_number: number
  total_questions: number
  total_points: number
  round_status: 'playing' | 'correct' | 'incorrect' | 'timeout'
  submitted_answer?: string | null
  answer_text?: string | null
  points_awarded?: number
}
type GameResponse = Game & { is_complete?: boolean }
type AnswerResponse = {
  status: 'correct' | 'incorrect' | 'timeout' | 'invalid' | 'closed'
  message?: string
  submitted_answer?: string
  answer_text?: string | null
  points_awarded?: number
  total_points?: number
}

const ACTIVE_SESSION_KEY = 'braums-continents-session'

export default function App() {
  const [quizzes, setQuizzes] = useState<Quiz[]>([])
  const [selectedQuiz, setSelectedQuiz] = useState<Quiz | null>(null)
  const [game, setGame] = useState<Game | null>(null)
  const [remaining, setRemaining] = useState(0)
  const [answer, setAnswer] = useState('')
  const [invalidAnswer, setInvalidAnswer] = useState('')
  const answerInputRef = useRef<HTMLInputElement>(null)
  const [score, setScore] = useState(0)
  const [starting, setStarting] = useState(false)
  const [submitting, setSubmitting] = useState(false)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')
  const [completed, setCompleted] = useState(false)
  const [finalScore, setFinalScore] = useState(0)
  const resultRef = useRef<HTMLDivElement>(null)

  useEffect(() => {
    let active = true
    async function loadQuizzes() {
      if (!supabase) {
        setError('Supabase is not configured. Add your project URL and publishable key to .env.')
        setLoading(false)
        return
      }
      const { data, error } = await supabase.from('quizzes').select('id, title, description').order('title')
      if (!active) return
      if (error) {
        setError(error.message)
      } else {
        const loadedQuizzes = data ?? []
        setQuizzes(loadedQuizzes)
        const savedSessionId = window.localStorage.getItem(ACTIVE_SESSION_KEY)
        if (savedSessionId) {
          const { data: restoredData, error: restoreError } = await supabase.rpc('get_krillion_game', { p_session_id: savedSessionId })
          if (!active) return
          const restored = restoredData as GameResponse | null
          const quiz = restored?.quiz_id ? loadedQuizzes.find(item => item.id === restored.quiz_id) : loadedQuizzes[0]
          if (restoreError || !restored || !quiz) {
            window.localStorage.removeItem(ACTIVE_SESSION_KEY)
          } else if (restored.is_complete) {
            window.localStorage.removeItem(ACTIVE_SESSION_KEY)
            setCompleted(true)
            setFinalScore(restored.total_points)
          } else {
            setSelectedQuiz(quiz)
            setGame(restored)
            setScore(restored.total_points)
          }
        }
      }
      setLoading(false)
    }
    loadQuizzes()
    return () => { active = false }
  }, [])

  useEffect(() => {
    if (!game || game.round_status !== 'playing') return
    const update = () => {
      const seconds = Math.max(0, Math.ceil((new Date(game.ends_at).getTime() - Date.now()) / 1000))
      setRemaining(seconds)
    }
    update()
    const timer = window.setInterval(update, 200)
    return () => window.clearInterval(timer)
  }, [game])

  // When the server deadline is reached, ask the server to close the round.
  useEffect(() => {
    if (!supabase || !game || game.round_status !== 'playing' || remaining !== 0 || new Date(game.ends_at).getTime() > Date.now()) return
    let active = true
    supabase.rpc('get_krillion_game', { p_session_id: game.session_id }).then(({ data, error }) => {
      if (!active || error || !data) return
      const restored = data as GameResponse
      if (!restored.is_complete) {
        setGame(restored)
        setScore(restored.total_points)
      }
    })
    return () => { active = false }
  }, [game, remaining])

  // A higher point value creates a deeper result well, then the page scrolls to its bottom.
  useEffect(() => {
    if (game && game.round_status !== 'playing') {
      resultRef.current?.scrollIntoView({ behavior: 'smooth', block: 'end' })
    }
  }, [game?.round_status, game?.points_awarded])

  async function startQuiz(quiz: Quiz) {
    if (!supabase) return
    setStarting(true)
    setError('')
    const { data, error } = await supabase.rpc('start_krillion_game', { p_quiz_id: quiz.id })
    if (error) {
      setError(error.message)
    } else {
      const newGame = data as Game
      window.localStorage.setItem(ACTIVE_SESSION_KEY, newGame.session_id)
      setSelectedQuiz(quiz)
      setGame(newGame)
      setRemaining(newGame.time_limit)
      setScore(0)
      setAnswer('')
      setCompleted(false)
      setFinalScore(0)
    }
    setStarting(false)
  }

  async function submitAnswer(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    if (!supabase || !game || !answer.trim() || remaining <= 0 || submitting || game.round_status !== 'playing') return
    setSubmitting(true)
    const submitted = answer.trim()
    setInvalidAnswer('')
    const { data, error } = await supabase.rpc('submit_krillion_answer', {
      p_session_id: game.session_id,
      p_answer: submitted
    })
    if (error) {
      setError(error.message)
    } else {
      const result = data as AnswerResponse
      if (result.status === 'correct' || result.status === 'incorrect' || result.status === 'timeout') {
        const points = result.points_awarded ?? 0
        setGame(current => current ? {
          ...current,
          round_status: result.status as Game['round_status'],
          submitted_answer: result.submitted_answer ?? submitted,
          answer_text: result.answer_text ?? null,
          points_awarded: points
        } : current)
        if (typeof result.total_points === 'number') setScore(result.total_points)
        setAnswer('')
        setInvalidAnswer('')
      } else if (result.status === 'invalid') {
        setInvalidAnswer(submitted)
        answerInputRef.current?.animate(
          [
            { transform: 'translateX(0)', borderColor: '#c83f36', backgroundColor: '#fff0ed' },
            { transform: 'translateX(-7px)' },
            { transform: 'translateX(7px)' },
            { transform: 'translateX(-5px)' },
            { transform: 'translateX(5px)' },
            { transform: 'translateX(0)', borderColor: '#c83f36', backgroundColor: '#fff0ed' }
          ],
          { duration: 380, easing: 'ease-in-out' }
        )
      } else {
        setError(result.message || 'Could not submit that answer.')
      }
    }
    setSubmitting(false)
  }

  async function nextQuestion() {
    if (!supabase || !game || game.round_status === 'playing' || starting) return
    setStarting(true)
    const { data, error } = await supabase.rpc('next_krillion_question', { p_session_id: game.session_id })
    if (error) {
      setError(error.message)
    } else {
      const next = data as GameResponse
      if (next.is_complete) {
        setFinalScore(next.total_points)
        setCompleted(true)
        setGame(null)
        setSelectedQuiz(null)
        window.localStorage.removeItem(ACTIVE_SESSION_KEY)
      } else {
        setGame(next)
        setRemaining(next.time_limit)
        setAnswer('')
        setError('')
        window.scrollTo({ top: 0, behavior: 'smooth' })
      }
    }
    setStarting(false)
  }

  function backToQuizzes() {
    window.localStorage.removeItem(ACTIVE_SESSION_KEY)
    setGame(null)
    setSelectedQuiz(null)
    setCompleted(false)
    setError('')
  }

  return (
    <main className="page-shell">
      <header className="topbar"><a className="wordmark" href="/">BRAUMS<span>QUIZ</span></a><span className="topbar-note">THE QUICK-THINKING QUIZ</span></header>
      {game && selectedQuiz ? (
        <section className="game-screen krillion-screen">
          <button className="back-button" type="button" onClick={backToQuizzes}>← ALL GAMES</button>
          <div className="eyebrow"><span className="live-dot" /> CONTINENTS CHALLENGE</div>
          <h1 className="game-title">{selectedQuiz.title}</h1>
          <div className="round-progress"><span>QUESTION {game.question_number} OF {game.total_questions}</span><span>{score} TOTAL POINTS</span></div>
          <div className="game-stats">
            <div className="stat-card"><span>TIME LEFT</span><strong className={remaining <= 5 ? 'urgent' : ''}>{game.round_status === 'playing' ? `${remaining}s` : '—'}</strong></div>
            <div className="stat-card"><span>THIS ANSWER</span><strong>{game.round_status === 'playing' ? '…' : `+${game.points_awarded ?? 0}`}</strong></div>
          </div>
          <div className="game-question">
            <div className="preview-meta"><span>YOUR QUESTION</span><span>ONE ANSWER · 30 SECONDS</span></div>
            <h2>{game.question_text}</h2>
            <p>Give one country. A rare answer takes you deeper and earns more points.</p>
            <form className="answer-form" onSubmit={submitAnswer}>
              <input ref={answerInputRef} autoFocus autoComplete="off" className={invalidAnswer ? 'answer-invalid' : ''} value={answer} onChange={e => { setAnswer(e.target.value); setInvalidAnswer('') }} placeholder="Your one answer…" disabled={game.round_status !== 'playing' || remaining === 0 || submitting} aria-invalid={Boolean(invalidAnswer)} aria-describedby={invalidAnswer ? 'answer-error' : undefined} />
              <button className="submit-button" type="submit" disabled={game.round_status !== 'playing' || remaining === 0 || submitting || !answer.trim()}>{submitting ? 'CHECKING…' : 'LOCK ANSWER ↗'}</button>
            </form>
            <div className={`feedback${invalidAnswer ? ' feedback-error' : ''}`} aria-live="polite">{invalidAnswer ? <span id="answer-error">“{invalidAnswer}” not found. Try another answer.</span> : game.round_status === 'playing' ? 'You only get one answer for this question.' : game.round_status === 'correct' ? 'Accepted! Your answer scored.' : game.round_status === 'timeout' ? 'Time is up. No answer was locked in.' : 'That answer was not accepted. This question is over.'}</div>
          </div>
          {game.round_status !== 'playing' && (
            <div
              className="dive-stage"
              style={{ minHeight: `${220 + Math.min(game.points_awarded ?? 0, 100) * 7}px` }}
            >
              <div className="dive-depth-label">DESCENDING · {game.points_awarded ?? 0} POINTS</div>
              <div className="dive-result" ref={resultRef}>
                <span className="dive-kicker">YOUR RESULT</span>
                <strong>{game.points_awarded ?? 0} POINTS</strong>
                {game.submitted_answer && <p>Your answer: <b>{game.submitted_answer}</b></p>}
                {game.round_status === 'correct' && game.answer_text && <p className="accepted-answer">Accepted as {game.answer_text}.</p>}
                {game.round_status === 'incorrect' && <p>Not on the answer list. No points this round.</p>}
                {game.round_status === 'timeout' && <p>The clock ran out. No points this round.</p>}
                <button className="submit-button" onClick={nextQuestion} disabled={starting}>
                  {starting ? 'LOADING…' : game.question_number === game.total_questions ? 'FINISH GAME ↗' : 'NEXT QUESTION ↗'}
                </button>
              </div>
            </div>
          )}
          {error && <p className="error-message">{error}</p>}
        </section>
      ) : completed ? (
        <section className="game-screen completion-screen">
          <div className="eyebrow"><span className="live-dot" /> CHALLENGE COMPLETE</div>
          <h1 className="game-title">You went deep.</h1>
          <div className="finished-card"><span>FINAL SCORE</span><strong>{finalScore} points</strong><p>You completed all six continent questions.</p><button className="submit-button" onClick={backToQuizzes}>BACK TO GAMES ↗</button></div>
        </section>
      ) : (
        <>
          <section className="hero"><div className="eyebrow"><span className="live-dot" /> THINK FAST. KNOW MORE.</div><h1>How much do<br />you <em>really</em> know?</h1><p className="hero-copy">Race the clock, enter your answers, and earn more points for the ones nobody else thinks of.</p><a className="scroll-link" href="#quizzes">PICK A GAME <span>↓</span></a></section>
          <section className="quiz-section" id="quizzes">
            <div className="section-heading"><div><div className="eyebrow">STEP INTO THE HOT SEAT</div><h2>Choose your game</h2></div><span className="section-index">01 / GAMES</span></div>
            {loading ? <p className="status-message">Loading games…</p> : error ? <div className="status-card"><strong>Almost ready.</strong><p>{error}</p></div> : quizzes.length === 0 ? <div className="status-card"><strong>No games yet.</strong><p>Add a game to Supabase and it will appear here.</p></div> : (
              <div className="quiz-grid">{quizzes.map((quiz, index) => <article className="quiz-card" key={quiz.id}><div className="quiz-card-top"><span>GAME {String(index + 1).padStart(2, '0')}</span><span>↗</span></div><h3>{quiz.title}</h3><p>{quiz.description || 'A race against the clock. How deep can you go?'}</p><button className="start-button" type="button" onClick={() => startQuiz(quiz)} disabled={starting}>{starting ? 'STARTING…' : 'START GAME'} <span>→</span></button></article>)}</div>
            )}
            {error && !loading && <p className="error-message">{error}</p>}
          </section>
        </>
      )}
      <footer><span>BRAUMS QUIZ</span><span>BUILT FOR THE CURIOUS.</span></footer>
    </main>
  )
}
