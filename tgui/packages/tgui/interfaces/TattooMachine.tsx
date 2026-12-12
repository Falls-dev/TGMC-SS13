import { useState } from 'react';
import { Button, Section } from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type TattooData = {
  label: string;
  cells: { x: number; y: number; color: string }[];
  design: number[];
  inks: string[];
  pickedInk: number;
  pickNumber: number;
};

export const TattooMachine = () => {
  const { act, data } = useBackend<TattooData>();
  const { cells, inks, label } = data;
  const [design, setDesign] = useState(data.design);
  const [brush, setBrush] = useState({ ink: 1, pickNumber: 0 });
  const ink = brush.pickNumber === data.pickNumber ? brush.ink : data.pickedInk;
  const setInk = (ink: number) =>
    setBrush({ ink, pickNumber: data.pickNumber });
  const left = Math.min(...cells.map((cell) => cell.x));
  const right = Math.max(...cells.map((cell) => cell.x));
  const top = Math.max(...cells.map((cell) => cell.y));
  const bottom = Math.min(...cells.map((cell) => cell.y));
  const scale = Math.min(20, Math.floor(300 / (top - bottom + 1)));
  const paint = (index: number) =>
    setDesign((previous) =>
      previous.map((value, i) => (i === index ? ink : value)),
    );

  return (
    <Window width={450} height={490}>
      <Window.Content scrollable>
        <Section title={label}>
          <div
            style={{
              position: 'relative',
              background: '#333',
              width: (right - left + 1) * scale,
              height: (top - bottom + 1) * scale,
              margin: '0 auto',
              userSelect: 'none',
            }}
          >
            {cells.map((cell, i) => (
              <button
                type="button"
                key={`${cell.x},${cell.y}`}
                title={`Pixel ${cell.x}, ${cell.y}`}
                onMouseDown={(event) => {
                  if (event.button === 0) {
                    paint(i);
                  }
                }}
                onMouseEnter={(event) => {
                  if (event.buttons === 1) {
                    paint(i);
                  }
                }}
                onClick={(event) => {
                  if (!event.detail) {
                    paint(i);
                  }
                }}
                style={{
                  position: 'absolute',
                  left: (cell.x - left) * scale,
                  top: (top - cell.y) * scale,
                  width: scale,
                  height: scale,
                  padding: 0,
                  border: '1px solid rgba(0,0,0,0.12)',
                  background: inks[design[i] - 1] || cell.color,
                  cursor: 'crosshair',
                }}
              />
            ))}
          </div>
        </Section>
        <Section title="Ink">
          {inks.map((color, i) => (
            <Button
              key={color}
              tooltip={color}
              backgroundColor={color}
              icon={ink === i + 1 ? 'check' : 'pen'}
              onClick={() => setInk(i + 1)}
            />
          ))}
          <Button icon="palette" onClick={() => act('pick_color')}>
            Custom color
          </Button>
          <Button selected={!ink} onClick={() => setInk(0)}>
            Eraser
          </Button>
        </Section>
        <Button icon="check" onClick={() => act('apply', { design })}>
          Apply tattoo
        </Button>
      </Window.Content>
    </Window>
  );
};
