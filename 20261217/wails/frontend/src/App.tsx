import { useEffect, useState } from 'react';
import { beep } from './beep';
import Dial from './Dial';
import { backend, onFinished, onTick, type TimerState } from './wails';

const format = (remaining: number) => {
  const s = Math.ceil(remaining);
  const mm = String(Math.floor(s / 60)).padStart(2, '0');
  const ss = String(s % 60).padStart(2, '0');
  return `${mm}:${ss}`;
};

export default function App() {
  const [state, setState] = useState<TimerState>({
    remaining: 0,
    running: false,
  });

  useEffect(() => {
    void backend.State().then(setState);
    const offTick = onTick(setState);
    const offFinished = onFinished(beep);
    return () => {
      offTick();
      offFinished();
    };
  }, []);

  const toggle = () => {
    void (state.running ? backend.Pause() : backend.Start());
  };

  return (
    <main className="flex min-h-screen flex-col items-center justify-center gap-4 bg-slate-800 p-6 text-white">
      <Dial
        remaining={state.remaining}
        onChange={(seconds) => {
          setState({ remaining: seconds, running: false });
          void backend.Set(seconds);
        }}
      />
      <div className="text-5xl font-light tabular-nums">
        {format(state.remaining)}
      </div>
      <div className="flex gap-3">
        <button
          onClick={toggle}
          className="rounded-xl bg-red-600 px-6 py-2.5 active:opacity-70"
        >
          {state.running ? '일시정지' : '시작'}
        </button>
        <button
          onClick={() => {
            void backend.Reset();
          }}
          className="rounded-xl bg-slate-600 px-6 py-2.5 active:opacity-70"
        >
          초기화
        </button>
      </div>
    </main>
  );
}
