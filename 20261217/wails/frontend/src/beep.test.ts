const loadBeep = async () => (await import('./beep')).beep;

describe('beep', () => {
  const contexts: FakeContext[] = [];

  class FakeContext {
    currentTime = 0;
    destination = {};
    state: AudioContextState = 'running';
    resume = vi.fn(() => Promise.resolve());
    oscillators: { start: ReturnType<typeof vi.fn> }[] = [];

    constructor() {
      contexts.push(this);
    }

    createOscillator() {
      const osc = {
        frequency: { value: 0 },
        connect: vi.fn(),
        start: vi.fn(),
        stop: vi.fn(),
      };
      this.oscillators.push(osc);

      return osc;
    }
  }

  beforeEach(() => {
    contexts.length = 0;
    vi.resetModules();
    vi.stubGlobal('AudioContext', FakeContext);
  });

  context('처음 호출하면', () => {
    it('삑 소리를 세 번 예약한다', async () => {
      const beep = await loadBeep();

      beep();

      expect(contexts[0]?.oscillators).toHaveLength(3);
    });
  });

  context('여러 번 호출하면', () => {
    it('AudioContext를 하나만 만들어 재사용한다', async () => {
      const beep = await loadBeep();

      beep();
      beep();

      expect(contexts).toHaveLength(1);
      expect(contexts[0]?.oscillators).toHaveLength(6);
    });
  });

  context('컨텍스트가 정지(suspended) 상태이면', () => {
    it('재개(resume)한 뒤 소리를 낸다', async () => {
      const beep = await loadBeep();
      beep();
      const [ctx] = contexts;
      ctx.state = 'suspended';

      beep();

      expect(ctx.resume).toHaveBeenCalledTimes(1);
    });
  });

  context('컨텍스트가 실행 중이면', () => {
    it('resume을 부르지 않는다', async () => {
      const beep = await loadBeep();

      beep();
      beep();

      expect(contexts[0]?.resume).not.toHaveBeenCalled();
    });
  });
});
