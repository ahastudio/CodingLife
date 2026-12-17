import { backend, onFinished, onTick } from './wails';

describe('wails', () => {
  const Start = vi.fn();
  const off = vi.fn();
  const EventsOn = vi.fn(() => off);

  beforeEach(() => {
    window.go = { main: { App: { Start } as never } };
    window.runtime = { EventsOn };
  });

  context('백엔드 메서드를 호출하면', () => {
    it('window.go.main.App에 위임한다', async () => {
      await backend.Start();

      expect(Start).toHaveBeenCalled();
    });
  });

  context('이벤트를 구독하면', () => {
    const callback = vi.fn();

    it('window.runtime.EventsOn에 위임하고 구독 해제 함수를 돌려준다', () => {
      expect(onTick(callback)).toBe(off);
      expect(onFinished(callback)).toBe(off);

      expect(EventsOn).toHaveBeenNthCalledWith(1, 'tick', callback);
      expect(EventsOn).toHaveBeenNthCalledWith(2, 'finished', callback);
    });
  });
});
