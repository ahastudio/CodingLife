import { fireEvent, render, screen } from '@testing-library/react';
import Dial, { MAX } from './Dial';

const find = (root: ParentNode, selector: string) => {
  const el = root.querySelector(selector);
  if (!el) throw new Error(`${selector} not found`);
  return el;
};

const setup = (remaining: number) => {
  const onChange = vi.fn();
  const { container } = render(
    <Dial remaining={remaining} onChange={onChange} />,
  );
  const svg = find(container, 'svg') as SVGSVGElement;
  svg.getBoundingClientRect = () =>
    ({ left: 0, top: 0, width: 100, height: 100 }) as DOMRect;
  svg.setPointerCapture = vi.fn();
  svg.hasPointerCapture = vi.fn(() => true);

  return { svg, onChange, container };
};

const down = (svg: Element, x: number, y: number) =>
  fireEvent.pointerDown(svg, { clientX: x, clientY: y, pointerId: 1 });

const move = (svg: Element, x: number, y: number) =>
  fireEvent.pointerMove(svg, { clientX: x, clientY: y, pointerId: 1 });

const path = (remaining: number) =>
  find(setup(remaining).container, 'path').getAttribute('d');

describe('Dial', () => {
  context('다이얼을 누르면', () => {
    it('3시 방향은 15분, 6시 방향은 30분, 9시 방향은 45분', () => {
      const { svg, onChange } = setup(0);

      down(svg, 100, 50);
      down(svg, 50, 100);
      down(svg, 0, 50);

      expect(onChange.mock.calls.map((args: number[]) => args[0])).toEqual([
        900, 1800, 2700,
      ]);
    });

    context('12시 방향이면', () => {
      it('이전 값이 작으면 0분', () => {
        const { svg, onChange } = setup(60);

        down(svg, 50, 0);

        expect(onChange).toHaveBeenCalledWith(0);
      });

      it('이전 값이 크면 60분', () => {
        const { svg, onChange } = setup(MAX - 60);

        down(svg, 50, 0);

        expect(onChange).toHaveBeenCalledWith(MAX);
      });
    });

    context('12시 직전이면', () => {
      it('이전 값이 크면 60분 쪽으로 감는다', () => {
        const { svg, onChange } = setup(MAX - 120);

        down(svg, 49, 0);

        expect(onChange).toHaveBeenCalledWith(MAX);
      });

      it('이전 값이 작으면 0분으로 되돌린다', () => {
        const { svg, onChange } = setup(120);

        down(svg, 49, 0);

        expect(onChange).toHaveBeenCalledWith(0);
      });
    });

    context('12시 직후이면', () => {
      it('이전 값이 작으면 0분', () => {
        const { svg, onChange } = setup(120);

        down(svg, 51, 0);

        expect(onChange).toHaveBeenCalledWith(0);
      });
    });
  });

  context('포인터를 움직이면', () => {
    it('드래그 중일 때 이동을 반영한다', () => {
      const { svg, onChange } = setup(0);

      move(svg, 100, 50);

      expect(onChange).toHaveBeenCalledWith(900);
    });

    it('드래그 중이 아니면 무시한다', () => {
      const { svg, onChange } = setup(0);
      svg.hasPointerCapture = vi.fn(() => false);

      move(svg, 50, 100);

      expect(onChange).not.toHaveBeenCalled();
    });
  });

  context('부채꼴을 그릴 때', () => {
    it('남은 시간이 없으면 그리지 않는다', () => {
      expect(path(0)).toBe('');
    });

    it('30분 이하는 작은 호로 그린다', () => {
      expect(path(600)).toMatch(/A \S+ \S+ 0 0 1/);
    });

    it('30분 초과는 큰 호로 그린다', () => {
      expect(path(2400)).toMatch(/A \S+ \S+ 0 1 1/);
    });

    it('60분이면 원 전체를 채운다', () => {
      expect(path(MAX)).toMatch(/A \S+ \S+ 0 1 1/);
    });
  });

  context('접근성', () => {
    it('슬라이더로 현재 분을 알린다', () => {
      setup(90);

      const slider = screen.getByRole('slider', { name: '타이머 시간' });

      expect(slider).toHaveAttribute('aria-valuemin', '0');
      expect(slider).toHaveAttribute('aria-valuemax', '60');
      expect(slider).toHaveAttribute('aria-valuenow', '2');
      expect(slider).toHaveAttribute('aria-valuetext', '2분');
      expect(slider).toHaveAttribute('tabindex', '0');
    });

    context('키보드로 조작하면', () => {
      it.each([
        ['ArrowRight', 600, 660],
        ['ArrowUp', 600, 660],
        ['ArrowLeft', 600, 540],
        ['ArrowDown', 600, 540],
        ['Home', 600, 0],
        ['End', 600, MAX],
        ['ArrowLeft', 0, 0],
        ['ArrowRight', MAX, MAX],
      ])('%s 키는 %i초를 %i초로 바꾼다', (key, from, to) => {
        const { svg, onChange } = setup(from);

        fireEvent.keyDown(svg, { key });

        expect(onChange).toHaveBeenCalledWith(to);
      });

      it('다른 키는 무시한다', () => {
        const { svg, onChange } = setup(600);

        fireEvent.keyDown(svg, { key: 'a' });

        expect(onChange).not.toHaveBeenCalled();
      });
    });
  });
});
