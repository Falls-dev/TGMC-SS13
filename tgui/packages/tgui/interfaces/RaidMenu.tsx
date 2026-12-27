import { useEffect } from 'react';
import type { BooleanLike } from 'tgui-core/react';

import { resolveAsset } from '../assets';
import { useBackend } from '../backend';
import { Layout } from '../layouts';

type Crew = {
  id: string;
  assigned: number;
  selected: BooleanLike;
  reason: string | null;
};

type Data = {
  character: string;
  server: string;
  ground: string;
  ship: string;
  credits: number;
  reputation: number;
  stash: number;
  name: string;
  mode: string;
  extraction: BooleanLike;
  playing: BooleanLike;
  can_play: BooleanLike;
  time: string | number;
  ready: BooleanLike;
  ready_count: number;
  online: number;
  selecting: BooleanLike;
  crews: Crew[];
};

const CREW_INFO: Record<string, { role: string; duty: string; image: string }> =
  {
    Kestrel: {
      role: 'Инженер',
      duty: 'Чинит, строит и вскрывает проходы.',
      image: 'raid_kestrel.png',
    },
    Jackal: {
      role: 'Медик',
      duty: 'Лечит раненых и ставит на ноги.',
      image: 'raid_jackal.png',
    },
  };

function raidStatus({ extraction, playing, can_play, time }: Data) {
  if (playing) {
    return extraction ? `Рейд идёт, осталось ${time}` : `Раунд длится ${time}`;
  }
  if (!can_play) {
    return extraction ? 'Рейд недоступен' : 'Раунд окончен';
  }
  const left = Number(time);
  return left > 0
    ? `Начало через ${Math.floor(left / 60)}:${String(left % 60).padStart(2, '0')}`
    : 'Начало отложено';
}

function MenuItem(props: { label: string; action: string; gap?: boolean }) {
  const { act } = useBackend<Data>();
  return (
    <button
      type="button"
      className={`RaidMenu__item${props.gap ? ' RaidMenu__item--gap' : ''}`}
      onClick={() => act(props.action)}
    >
      {props.label}
    </button>
  );
}

function MainMenu() {
  const { act, data } = useBackend<Data>();
  return (
    <nav className="RaidMenu__nav">
      <button
        type="button"
        className="RaidMenu__item RaidMenu__item--play"
        disabled={!data.can_play}
        onClick={() => act('play')}
      >
        {data.extraction ? 'В рейд' : data.playing ? 'В игру' : 'Готов'}{' '}
        <small>{raidStatus(data)}</small>
      </button>
      {!!data.ready && (
        <MenuItem label="Отменить готовность" action="unready" />
      )}
      <MenuItem label="Персонаж" action="character" />
      <MenuItem label="Наблюдать" action="observe" />
      <MenuItem label="Экипаж" action="manifest" gap />
      {!data.extraction && (
        <MenuItem label="Ксеноморфы" action="xeno_manifest" />
      )}
      <MenuItem label="Предыстория" action="lore" />
      <MenuItem label="Изменения" action="changelog" />
      <MenuItem label="Опросы" action="polls" />
      <MenuItem label="Выход" action="quit" gap />
    </nav>
  );
}

function CharacterSelect() {
  const { act, data } = useBackend<Data>();
  return (
    <div className="RaidMenu__select">
      <h2>Выберите персонажа</h2>
      <p>После высадки сменить отряд до конца раунда нельзя.</p>
      <div className="RaidMenu__cards">
        {data.crews.map((crew) => {
          const info = CREW_INFO[crew.id];
          return (
            <button
              type="button"
              key={crew.id}
              className="RaidMenu__card"
              disabled={!!crew.reason || !data.can_play}
              aria-pressed={!!crew.selected}
              onClick={() => act('select', { crew: crew.id })}
              style={{
                backgroundImage: `linear-gradient(transparent 40%, #000 95%), url("${resolveAsset(info.image)}")`,
              }}
            >
              <b>{crew.id}</b>
              <span>
                {info.role}, в отряде: {crew.assigned}
              </span>
              <small>{crew.reason || info.duty}</small>
            </button>
          );
        })}
      </div>
      <MenuItem label="Назад" action="back" />
    </div>
  );
}

function Fact(props: { label: string; value: string | number }) {
  return (
    <span>
      {props.label} <b>{props.value}</b>
    </span>
  );
}

export function RaidMenu() {
  const { data } = useBackend<Data>();
  const crew = data.crews.find(({ selected }) => selected);

  // Embedded in the map, so it skips Window, which would move and resize it.
  useEffect(() => {
    document.body.style.zoom = '';
    Byond.winset('mapwindow.raid_menu', { 'is-visible': true });
    Byond.sendMessage('visible');
  }, []);

  return (
    <Layout className="RaidMenu">
      <div className="RaidMenu__scene">
        <img src={resolveAsset('raid_hangar.png')} alt="" />
        {!data.selecting && (
          <img
            className="RaidMenu__character"
            src={`data:image/png;base64,${data.character}`}
            alt={data.name}
          />
        )}
      </div>
      <div
        className={`RaidMenu__shade${data.selecting ? ' RaidMenu__shade--full' : ''}`}
      />
      <header className="RaidMenu__title">
        <h1>{data.mode}</h1>
        {!!data.extraction && <p>Операция «Эвакуация»</p>}
      </header>
      <div className="RaidMenu__name">
        <b>{data.name}</b>
        {!!data.extraction && (
          <span>
            {crew
              ? `${crew.id}, ${CREW_INFO[crew.id].role}`
              : 'Отряд не выбран'}
          </span>
        )}
        {!!data.ready && <span>Готов</span>}
        {!!data.extraction && (
          <span>
            Кредиты {data.credits}, репутация {data.reputation}, в схроне{' '}
            {data.stash}
          </span>
        )}
      </div>
      {data.selecting ? <CharacterSelect /> : <MainMenu />}
      <footer className="RaidMenu__footer">
        <Fact label="Сервер" value={data.server} />
        <Fact label="Онлайн" value={data.online} />
        {!data.playing && <Fact label="Готовы" value={data.ready_count} />}
        <Fact label="Зона высадки" value={data.ground} />
        <Fact label="Корабль" value={data.ship} />
      </footer>
    </Layout>
  );
}
