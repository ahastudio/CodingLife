import type { KeyboardEvent, PointerEvent } from 'react';

const SIZE = 300;
const C = SIZE / 2;
const R = 130;
const WEDGE_R = R + 8;
export const MAX = 3600;

const point = (sec: number, r: number): [number, number] => {
  const a = (sec / MAX) * 2 * Math.PI;
  return [C + r * Math.sin(a), C - r * Math.cos(a)];
};

function wedgePath(remaining: number) {
  if (remaining <= 0) return '';
  if (remaining >= MAX - 0.001) {
    return `M ${C} ${C - WEDGE_R} A ${WEDGE_R} ${WEDGE_R} 0 1 1 ${C - 0.01} ${C - WEDGE_R} Z`;
  }
  const [x, y] = point(remaining, WEDGE_R);
  const large = remaining > MAX / 2 ? 1 : 0;
  return `M ${C} ${C} L ${C} ${C - WEDGE_R} A ${WEDGE_R} ${WEDGE_R} 0 ${large} 1 ${x} ${y} Z`;
}

function secondsAt(e: PointerEvent<SVGSVGElement>, current: number) {
  const box = e.currentTarget.getBoundingClientRect();
  const dx = e.clientX - (box.left + box.width / 2);
  const dy = e.clientY - (box.top + box.height / 2);
  let frac = Math.atan2(dx, -dy) / (2 * Math.PI);
  if (frac < 0) frac += 1;
  let min = Math.round(frac * 60);
  if (min === 0 && current > MAX / 2) min = 60;
  if (min === 60 && current < MAX / 2) min = 0;
  return min * 60;
}

const clamp = (seconds: number) => Math.min(Math.max(seconds, 0), MAX);

const keyTarget = (key: string, current: number): number | undefined =>
  ({
    ArrowRight: current + 60,
    ArrowUp: current + 60,
    ArrowLeft: current - 60,
    ArrowDown: current - 60,
    Home: 0,
    End: MAX,
  })[key];

const minutes = Array.from({ length: 60 }, (_, m) => m);

const marks = (
  <>
    {minutes.map((m) => {
      const major = m % 5 === 0;
      const [x1, y1] = point(m * 60, R + 10);
      const [x2, y2] = point(m * 60, R + (major ? -2 : 4));
      return (
        <line
          key={m}
          {...{ x1, y1, x2, y2 }}
          className="stroke-neutral-800"
          strokeWidth={major ? 3 : 1.5}
        />
      );
    })}
    {minutes
      .filter((m) => m % 5 === 0)
      .map((m) => {
        const [x, y] = point(m * 60, R - 16);
        return (
          <text
            key={m}
            {...{ x, y }}
            textAnchor="middle"
            dominantBaseline="central"
            className="fill-neutral-800 text-sm font-semibold"
          >
            {m}
          </text>
        );
      })}
  </>
);

interface Props {
  remaining: number;
  onChange: (seconds: number) => void;
}

export default function Dial({ remaining, onChange }: Props) {
  const minute = Math.round(remaining / 60);
  const handle = (e: PointerEvent<SVGSVGElement>) => {
    onChange(secondsAt(e, remaining));
  };

  return (
    <svg
      viewBox={`0 0 ${SIZE} ${SIZE}`}
      className="size-70 cursor-pointer touch-none"
      role="slider"
      aria-label="타이머 시간"
      aria-valuemin={0}
      aria-valuemax={60}
      aria-valuenow={minute}
      aria-valuetext={`${minute}분`}
      tabIndex={0}
      onKeyDown={(e: KeyboardEvent<SVGSVGElement>) => {
        const target = keyTarget(e.key, remaining);
        if (target === undefined) return;
        e.preventDefault();
        onChange(clamp(target));
      }}
      onPointerDown={(e) => {
        e.currentTarget.setPointerCapture(e.pointerId);
        handle(e);
      }}
      onPointerMove={(e) => {
        if (e.currentTarget.hasPointerCapture(e.pointerId)) handle(e);
      }}
    >
      <circle cx={C} cy={C} r={R + 12} className="fill-stone-100" />
      <path d={wedgePath(remaining)} className="fill-red-600" />
      {marks}
    </svg>
  );
}
