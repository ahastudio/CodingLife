export interface TimerState {
  remaining: number;
  running: boolean;
}

interface Backend {
  State: () => Promise<TimerState>;
  Set: (seconds: number) => Promise<void>;
  Start: () => Promise<void>;
  Pause: () => Promise<void>;
  Reset: () => Promise<void>;
}

interface Runtime {
  EventsOn: (name: string, callback: (data: never) => void) => () => void;
}

declare global {
  interface Window {
    go: { main: { App: Backend } };
    runtime: Runtime;
  }
}

export const backend: Backend = new Proxy({} as Backend, {
  get: (_, method: keyof Backend) => window.go.main.App[method],
});

export const onTick = (callback: (state: TimerState) => void) =>
  window.runtime.EventsOn('tick', callback);

export const onFinished = (callback: () => void) =>
  window.runtime.EventsOn('finished', callback);
