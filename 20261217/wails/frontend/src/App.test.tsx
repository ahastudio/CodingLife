import { act, fireEvent, render, screen } from '@testing-library/react';
import App from './App';
import type { TimerState } from './wails';

const backend = {
  State: vi.fn(),
  Set: vi.fn(),
  Start: vi.fn(),
  Pause: vi.fn(),
  Reset: vi.fn(),
};
const off = vi.fn();
const oscillators: { start: () => void }[] = [];
let tick: (s: TimerState) => void;
let finished: () => void;

beforeEach(() => {
  vi.clearAllMocks();
  SVGElement.prototype.setPointerCapture = vi.fn();
  SVGElement.prototype.hasPointerCapture = vi.fn(() => true);
  backend.State.mockResolvedValue({ remaining: 0, running: false });
  window.go = { main: { App: backend } };
  window.runtime = {
    EventsOn: vi.fn((name: string, cb: (data: never) => void) => {
      if (name === 'tick') tick = cb as typeof tick;
      else finished = cb as typeof finished;

      return off;
    }),
  };
  vi.stubGlobal(
    'AudioContext',
    class {
      currentTime = 0;
      destination = {};
      createOscillator() {
        const osc = {
          frequency: { value: 0 },
          connect: vi.fn(),
          start: vi.fn(),
          stop: vi.fn(),
        };
        oscillators.push(osc);

        return osc;
      }
    },
  );
});

const mount = async () => {
  const view = render(<App />);
  await screen.findByText('00:00');

  return view;
};

const dial = () => {
  const svg = document.querySelector('svg');
  if (!svg) throw new Error('dial not found');

  return svg;
};

const button = (name: string) => screen.getByRole('button', { name });

describe('타임타이머', () => {
  context('다이얼로 시간을 정하고 시작하면', () => {
    it('남은 시간이 줄어들고 끝나면 소리가 난다', async () => {
      await mount();
      dial().getBoundingClientRect = () =>
        ({ left: 0, top: 0, width: 100, height: 100 }) as DOMRect;

      fireEvent.pointerDown(dial(), {
        clientX: 100,
        clientY: 50,
        pointerId: 1,
      });

      expect(backend.Set).toHaveBeenCalledWith(900);
      expect(screen.getByText('15:00')).toBeInTheDocument();

      fireEvent.click(button('시작'));

      expect(backend.Start).toHaveBeenCalled();

      act(() => {
        tick({ remaining: 899.2, running: true });
      });

      expect(screen.getByText('15:00')).toBeInTheDocument();
      expect(button('일시정지')).toBeVisible();

      act(() => {
        tick({ remaining: 0, running: false });
      });
      act(() => {
        finished();
      });

      expect(oscillators).toHaveLength(3);
    });
  });

  context('실행 중일 때', () => {
    beforeEach(() => {
      backend.State.mockResolvedValue({ remaining: 60, running: true });
    });

    it('일시정지를 백엔드에 전달한다', async () => {
      render(<App />);

      fireEvent.click(await screen.findByRole('button', { name: '일시정지' }));

      expect(backend.Pause).toHaveBeenCalled();
    });

    it('초기화를 백엔드에 전달한다', async () => {
      render(<App />);
      await screen.findByRole('button', { name: '일시정지' });

      fireEvent.click(button('초기화'));

      expect(backend.Reset).toHaveBeenCalled();
    });
  });

  context('언마운트하면', () => {
    it('이벤트 구독을 해제한다', async () => {
      const { unmount } = await mount();

      unmount();

      expect(off).toHaveBeenCalledTimes(2);
    });
  });
});
