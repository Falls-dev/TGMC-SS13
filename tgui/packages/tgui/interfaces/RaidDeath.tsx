import { useEffect } from 'react';
import type { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Layout } from '../layouts';
import { type Item, ItemIcon } from './RaidInventory';

type Fighter = { name: string | null; crew?: string | null };

type Data = {
  name: string;
  killer:
    | (Fighter & { weapon?: string; distance?: number; zone?: string })
    | null;
  area: string;
  time: string;
  kills: Fighter[];
  lost: Item[];
  kept: Item[];
  value: number;
  /** Time left as text, 0 when ready, -1 when respawning is disabled. */
  respawn: string | number;
  body: BooleanLike;
};

const ZONES: Record<string, string> = {
  head: 'голова',
  eyes: 'глаза',
  mouth: 'лицо',
  chest: 'грудь',
  groin: 'пах',
  l_arm: 'левая рука',
  r_arm: 'правая рука',
  l_hand: 'левая кисть',
  r_hand: 'правая кисть',
  l_leg: 'левая нога',
  r_leg: 'правая нога',
  l_foot: 'левая ступня',
  r_foot: 'правая ступня',
};

function Items(props: { items: Item[]; empty: string }) {
  if (!props.items.length) {
    return <p>{props.empty}</p>;
  }
  return (
    <div className="RaidDeath__items">
      {props.items.map((item) => (
        <div key={item.ref} title={item.name}>
          <ItemIcon item={item} />
        </div>
      ))}
    </div>
  );
}

export function RaidDeath() {
  const { act, data } = useBackend<Data>();
  const { killer, kills, lost, kept, respawn } = data;

  useEffect(() => {
    // Embedded in the map, so it skips Window, which would move and resize it.
    document.body.style.zoom = '';
    Byond.winset('mapwindow.raid_menu', { 'is-visible': true, focus: true });
    Byond.sendMessage('visible');
  }, []);

  return (
    <Layout className="RaidDeath">
      <header>
        <h1>Вы погибли</h1>
        <p>
          {data.name}, {data.area}
        </p>
      </header>
      <main>
        <section>
          <h2>Кто убил</h2>
          <strong>{killer?.name || 'Причина не установлена'}</strong>
          <dl>
            {killer?.crew && (
              <>
                <dt>Сторона</dt>
                <dd>{killer.crew}</dd>
              </>
            )}
            {killer?.weapon && (
              <>
                <dt>Оружие</dt>
                <dd>{killer.weapon}</dd>
              </>
            )}
            {killer?.distance !== undefined && (
              <>
                <dt>Дистанция</dt>
                <dd>{killer.distance} м</dd>
              </>
            )}
            {killer?.zone && (
              <>
                <dt>Попадание</dt>
                <dd>{ZONES[killer.zone] || killer.zone}</dd>
              </>
            )}
            <dt>Время в рейде</dt>
            <dd>{data.time}</dd>
          </dl>
        </section>
        <section>
          <h2>Ваши убийства: {kills.length}</h2>
          {kills.length ? (
            <ol>
              {kills.map(({ name, crew }, index) => (
                <li key={index}>
                  {name} {crew && <small>{crew}</small>}
                </li>
              ))}
            </ol>
          ) : (
            <p>В этом рейде никого</p>
          )}
        </section>
        <section>
          <h2>Сохранено в контейнере</h2>
          <Items items={kept} empty="Защищённый контейнер был пуст" />
          <h2>Осталось на теле: {data.value} кр.</h2>
          <Items items={lost} empty="Ничего" />
        </section>
      </main>
      <footer>
        <button
          type="button"
          className="RaidDeath__main"
          disabled={respawn !== 0}
          onClick={() => act('respawn')}
        >
          В главное меню
          {respawn !== 0 && (
            <small>
              {respawn === -1 ? 'возрождение отключено' : `через ${respawn}`}
            </small>
          )}
        </button>
        {!!data.body && (
          <button type="button" onClick={() => act('ghost')}>
            Наблюдать за рейдом
          </button>
        )}
        <button type="button" onClick={() => act('close')}>
          {data.body ? 'Ждать помощи у тела' : 'Закрыть'}
        </button>
      </footer>
    </Layout>
  );
}
