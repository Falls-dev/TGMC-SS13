import { type PointerEvent, useRef, useState } from 'react';
import { Button } from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type Data = {
  wheels: number;
  solved: number;
  tries: number;
  marks: { value: number; turn: number }[];
  /** Seconds until a jammed lock works again. */
  blocked: number;
};

const wrap = (value: number) => ((value % 100) + 100) % 100;

/** Point on the dial face for a number, zero is at the top. */
function point(value: number, radius: number) {
  const angle = (value / 100) * 2 * Math.PI;
  return { x: Math.sin(angle) * radius, y: -Math.cos(angle) * radius };
}

export function RaidSafe() {
  const { act, data } = useBackend<Data>();
  const { wheels, solved, tries, marks, blocked } = data;
  const [value, setValue] = useState(0);
  const dragged = useRef<number | null>(null);
  const last = marks[marks.length - 1];
  const jammed = tries === 0;

  /** Number under the pointer, counted from the center of the dial. */
  function pointed(event: PointerEvent<SVGSVGElement>) {
    const box = event.currentTarget.getBoundingClientRect();
    const x = event.clientX - box.left - box.width / 2;
    const y = event.clientY - box.top - box.height / 2;
    return (Math.atan2(x, -y) / (2 * Math.PI)) * 100;
  }

  let status = 'Наберите число и поверните ручку.';
  if (jammed) {
    status = `Замок заклинило. Подождите ${blocked} с.`;
  } else if (last) {
    status = `На числе ${last.value} ручка подалась на ${last.turn}%.`;
  } else if (solved) {
    status = 'Щелчок. Диск встал на место, ищите следующее число.';
  }

  return (
    <Window width={400} height={590}>
      <Window.Content>
        <div className="RaidSafe">
          <div className="RaidSafe__top">
            <span>
              Диск {Math.min(solved + 1, wheels)} из {wheels}
            </span>
            <span>Попыток: {tries}</span>
          </div>
          <svg
            viewBox="-110 -110 220 220"
            role="img"
            aria-label={`Диск на числе ${value}`}
            onPointerDown={(event) => {
              event.currentTarget.setPointerCapture(event.pointerId);
              dragged.current = value + pointed(event);
            }}
            onPointerMove={(event) => {
              if (dragged.current !== null) {
                setValue(wrap(Math.round(dragged.current - pointed(event))));
              }
            }}
            onPointerUp={() => {
              dragged.current = null;
            }}
            onPointerCancel={() => {
              dragged.current = null;
            }}
            onWheel={(event) => setValue(wrap(value + Math.sign(event.deltaY)))}
          >
            <circle className="RaidSafe__rim" r={106} />
            <g transform={`rotate(${-value * 3.6})`}>
              <circle className="RaidSafe__face" r={92} />
              {Array.from({ length: 100 }, (_, number) => {
                const outer = point(number, 90);
                const inner = point(number, number % 5 ? 85 : 80);
                return (
                  <line
                    key={number}
                    x1={outer.x}
                    y1={outer.y}
                    x2={inner.x}
                    y2={inner.y}
                  />
                );
              })}
              {Array.from({ length: 10 }, (_, index) => (
                <text
                  key={index}
                  y={-66}
                  transform={`rotate(${index * 36})`}
                  textAnchor="middle"
                >
                  {index * 10}
                </text>
              ))}
              {marks.map((mark, index) => (
                <circle
                  key={index}
                  className="RaidSafe__mark"
                  cx={point(mark.value, 99).x}
                  cy={point(mark.value, 99).y}
                  r={4}
                />
              ))}
            </g>
            <path className="RaidSafe__pointer" d="M-6 -109 L6 -109 L0 -94 Z" />
            <g
              className="RaidSafe__handle"
              style={{ transform: `rotate(${(last?.turn || 0) * 0.9}deg)` }}
            >
              <circle r={14} />
              <rect x={-44} y={-6} width={88} height={12} rx={6} />
            </g>
          </svg>
          <div className="RaidSafe__number">
            <Button onClick={() => setValue(wrap(value - 5))}>−5</Button>
            <Button onClick={() => setValue(wrap(value - 1))}>−1</Button>
            <strong>{value}</strong>
            <Button onClick={() => setValue(wrap(value + 1))}>+1</Button>
            <Button onClick={() => setValue(wrap(value + 5))}>+5</Button>
          </div>
          <Button
            fluid
            textAlign="center"
            fontSize="1.2em"
            disabled={jammed}
            onClick={() => act('try', { value })}
          >
            Повернуть ручку
          </Button>
          <p role="status">{status}</p>
          <small>
            Чем ближе число, тем дальше идёт ручка. Промахи тратят попытки,
            после последней сработает тревога и числа сменятся.
          </small>
          {marks.length > 0 && (
            <div className="RaidSafe__tried">
              {marks.map((mark, index) => (
                <button
                  type="button"
                  key={index}
                  title="Вернуть диск на это число"
                  onClick={() => setValue(mark.value)}
                >
                  {mark.value}: {mark.turn}%
                </button>
              ))}
            </div>
          )}
        </div>
      </Window.Content>
    </Window>
  );
}
