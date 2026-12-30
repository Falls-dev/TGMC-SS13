import { useRef, useState } from 'react';

import { resolveAsset } from '../assets';
import { useBackend } from '../backend';
import { Layout } from '../layouts';
import { useRaidWindow } from './common/useRaidWindow';

type Data = { evacuated: string[] };

export function RaidEnding() {
  const { act, data } = useBackend<Data>();
  const [ended, setEnded] = useState(false);
  const started = useRef(false);

  useRaidWindow(true);

  return (
    <Layout className="RaidEnding">
      {ended ? (
        <main>
          <h1>Спасены</h1>
          {data.evacuated.length ? (
            <ul>
              {data.evacuated.map((name, index) => (
                <li key={index}>{name}</li>
              ))}
            </ul>
          ) : (
            <p>«Нормандия» улетела пустой</p>
          )}
        </main>
      ) : (
        <video
          autoPlay
          muted
          src={resolveAsset('raid_ending.mp4')}
          onPlaying={() => {
            // Fires again after buffering, the music must not start over.
            if (!started.current) {
              started.current = true;
              act('playing');
            }
          }}
          onEnded={() => setEnded(true)}
          onError={() => setEnded(true)}
        />
      )}
      <button type="button" onClick={() => act('close')}>
        {ended ? 'Закрыть' : 'Пропустить'}
      </button>
    </Layout>
  );
}
