const BEEP_FREQUENCY_HZ = 880;
const BEEP_DURATION_SEC = 0.15;
const BEEP_OFFSETS_SEC = [0, 0.3, 0.6];

let sharedContext: AudioContext | undefined;

function audioContext() {
  sharedContext ??= new AudioContext();

  return sharedContext;
}

function wakeUp(ctx: AudioContext) {
  if (ctx.state === 'suspended') void ctx.resume();
}

function scheduleBeep(ctx: AudioContext, offset: number) {
  const start = ctx.currentTime + offset;
  const oscillator = ctx.createOscillator();
  oscillator.frequency.value = BEEP_FREQUENCY_HZ;
  oscillator.connect(ctx.destination);
  oscillator.start(start);
  oscillator.stop(start + BEEP_DURATION_SEC);
}

export function beep() {
  const ctx = audioContext();
  wakeUp(ctx);
  BEEP_OFFSETS_SEC.forEach((offset) => {
    scheduleBeep(ctx, offset);
  });
}
