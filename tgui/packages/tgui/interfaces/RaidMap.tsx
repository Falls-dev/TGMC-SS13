import { useEffect } from 'react';
import type { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Layout } from '../layouts';

type Data = {
  locations: { name: string; picture: string }[];
  selected: number;
  time: string;
  can_choose: BooleanLike;
  squad: {
    members: { name: string; status: string; leader: BooleanLike }[];
    ready: BooleanLike;
  };
};

const INFO: Record<
  string,
  { title: string; kind: string; text: string; exits: string }
> = {
  'Big Red': {
    title: 'Big Red',
    kind: 'Шахтёрская колония',
    text: 'Марсианская пыль, длинные улицы и плотная застройка. На дорогах вас видно издалека, в зданиях бой идёт в упор.',
    exits: 'на дорогах колонии',
  },
  LV624: {
    title: 'LV-624',
    kind: 'Колония в джунглях',
    text: 'Густые заросли, реки и пещеры вокруг станции «Лазарь». Легко спрятаться, легко попасть в засаду. Часто идёт дождь.',
    exits: 'на тропах в джунглях',
  },
};

export function RaidMap() {
  const { act, data } = useBackend<Data>();
  const { locations, selected, squad } = data;
  const current = locations[selected - 1];
  const info = INFO[current?.name];
  const members = squad?.members || [];

  // Embedded in the map, so it skips Window, which would move and resize it.
  useEffect(() => {
    document.body.style.zoom = '';
    Byond.winset('mapwindow.raid_menu', { 'is-visible': true });
    Byond.sendMessage('visible');
  }, []);

  return (
    <Layout className="RaidMap">
      <header>
        <h1>Выбор локации</h1>
        <p>
          До конца операции <b>{data.time}</b>
        </p>
      </header>
      <main>
        <div className="RaidMap__sector">
          {locations.map(({ name, picture }, index) => (
            <button
              type="button"
              key={name}
              className="RaidMap__location"
              aria-pressed={selected === index + 1}
              disabled={!data.can_choose && selected !== index + 1}
              onClick={() => act('choose', { index: index + 1 })}
            >
              {picture && (
                <img src={`data:image/png;base64,${picture}`} alt="" />
              )}
              <b>{INFO[name]?.title || name}</b>
            </button>
          ))}
        </div>
        <aside>
          <h2>{info?.title || current?.name}</h2>
          {info && (
            <>
              <p>{info.kind}</p>
              <p className="RaidMap__text">{info.text}</p>
            </>
          )}
          <dl>
            <dt>Противники</dt>
            <dd>Патрули SOM, Дикие, Сварщик</dd>
            <dt>Эвакуация</dt>
            <dd>Три маяка{info && ` ${info.exits}`}</dd>
          </dl>
          {!!members.length && (
            <>
              <h3>Отряд</h3>
              <ul>
                {members.map(({ name, status, leader }) => (
                  <li key={name}>
                    <span>
                      {name}
                      {!!leader && ' (командир)'}
                    </span>
                    <span data-ready={status === 'готов' || undefined}>
                      {status}
                    </span>
                  </li>
                ))}
              </ul>
              {!data.can_choose && <p>Локацию выбирает командир.</p>}
            </>
          )}
        </aside>
      </main>
      <footer>
        <button type="button" onClick={() => act('close')}>
          Назад
        </button>
        <button
          type="button"
          className="RaidMap__deploy"
          onClick={() => act('deploy')}
        >
          {!members.length
            ? 'Высадиться'
            : squad.ready
              ? 'Отменить готовность'
              : 'Готов к высадке'}
        </button>
      </footer>
    </Layout>
  );
}
