import { type PointerEvent, useEffect, useRef, useState } from 'react';
import type { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Layout } from '../layouts';

export type Item = {
  ref: string;
  name: string;
  icon: string;
  size: number;
  count: number | null;
};

type Container = {
  ref: string;
  name: string;
  open: BooleanLike;
  slotted: BooleanLike;
  used: number;
  capacity: number;
  items: Item[];
  unseen: number;
};

type Body = {
  name: string;
  doll: string;
  slots: Record<string, Item>;
  containers: Record<string, Container>;
};

type Data = Body & {
  active_hand: string;
  loot: Container | null;
  corpse: (Body & { crew?: string | null }) | null;
  ground: Item[];
  quick: { key: string | null; item: Item | null }[];
};

/** Pressed key as BYOND names it, e.g. 4, ShiftE or Numpad1. */
function keyName(event: KeyboardEvent) {
  const mods = `${event.altKey ? 'Alt' : ''}${event.ctrlKey ? 'Ctrl' : ''}${event.shiftKey ? 'Shift' : ''}`;
  return mods + event.code.replace(/^(Digit|Key)/, '');
}

type Drag = { item: Item; x: number; y: number; moved: boolean };

type Grab = (item: Item, event: PointerEvent) => void;

const SLOT_NAMES: Record<string, string> = {
  ears: 'Наушник',
  head: 'Голова',
  mask: 'Лицо',
  eyes: 'Глаза',
  id: 'Жетон',
  suit: 'Броня',
  uniform: 'Одежда',
  gloves: 'Перчатки',
  shoes: 'Обувь',
  s_store: 'На броне',
  l_hand: 'Левая рука',
  r_hand: 'Правая рука',
  belt: 'Пояс',
  l_store: 'Левый карман',
  r_store: 'Правый карман',
  back: 'Спина',
};

const GEAR = [
  'ears',
  'head',
  'mask',
  'eyes',
  'id',
  'suit',
  'uniform',
  'gloves',
  'shoes',
  's_store',
];
const HANDS = ['r_hand', 'l_hand'];

// Containers built into clothes only get a row when they exist.
const CLOTHES = ['suit', 'uniform', 'head', 'shoes', 's_store'];
const BAGS = ['belt', 'l_store', 'r_store', 'back'];

const COLUMNS = 6;
const GROUND_CELLS = 48;
// Cells taken by an item in a container that is limited by size, width x height.
const SPANS = [
  [1, 1],
  [1, 1],
  [2, 1],
  [3, 1],
  [2, 2],
  [5, 1],
  [3, 2],
];

export function ItemIcon({ item }: { item: Item }) {
  return (
    <>
      <img src={`data:image/png;base64,${item.icon}`} alt="" />
      {item.count !== null && <small>{item.count}</small>}
    </>
  );
}

function ItemButton(props: { item: Item; grab: Grab; spans?: boolean }) {
  const { act, data } = useBackend<Data>();
  const { item, grab, spans } = props;
  const quick = data.quick.find((slot) => slot.item?.ref === item.ref);
  const [width, height] = (spans && SPANS[item.size]) || SPANS[0];
  return (
    <button
      type="button"
      className="RaidInventory__item"
      title={item.name}
      data-ref={item.ref}
      style={{ gridColumn: `span ${width}`, gridRow: `span ${height}` }}
      onPointerDown={(event) => grab(item, event)}
      onClick={(event) => {
        // Mouse clicks are handled on release, this is Enter or Space.
        if (!event.detail) {
          act('click', { ref: item.ref });
        }
      }}
    >
      <ItemIcon item={item} />
      <span>{item.name}</span>
      {quick && <kbd>{quick.key}</kbd>}
    </button>
  );
}

/** Slots of a searched body only give items away. */
function Slot(props: { id: string; grab: Grab; corpse?: Body }) {
  const { act, data } = useBackend<Data>();
  const { id, grab, corpse } = props;
  const item = (corpse || data).slots[id];
  return (
    <div
      className={`RaidInventory__slot RaidInventory__slot--${id}`}
      data-drop={corpse ? undefined : id}
      data-active={(!corpse && data.active_hand === id) || undefined}
    >
      <em>{SLOT_NAMES[id]}</em>
      {item ? (
        <ItemButton item={item} grab={grab} />
      ) : (
        !corpse && (
          <button
            type="button"
            aria-label={SLOT_NAMES[id]}
            onClick={() => act('slot', { slot: id })}
          />
        )
      )}
    </div>
  );
}

function Cells(props: {
  items: Item[];
  unseen?: number;
  free: number;
  columns: number;
  spans: boolean;
  grab: Grab;
}) {
  const { items, unseen = 0, free, columns, spans, grab } = props;
  return (
    <div
      className="RaidInventory__cells"
      style={{ gridTemplateColumns: `repeat(${columns}, var(--cell))` }}
    >
      {items.map((item) => (
        <ItemButton key={item.ref} item={item} grab={grab} spans={spans} />
      ))}
      {Array.from({ length: unseen }, (_, index) => (
        <b key={index} title="Не осмотрено">
          ?
        </b>
      ))}
      {Array.from({ length: Math.max(0, free) }, (_, index) => (
        <i key={index} />
      ))}
    </div>
  );
}

function ContainerGrid(props: {
  container: Container;
  grab: Grab;
  corpse?: boolean;
}) {
  const { container, grab, corpse } = props;
  const { ref, name, open, slotted, used, capacity, items, unseen } = container;
  return (
    <div
      className="RaidInventory__container"
      data-drop={corpse ? undefined : ref}
    >
      <h3>
        {name}{' '}
        {!!open && (
          <small>
            {used}/{capacity}
            {unseen > 0 && ', осмотр...'}
          </small>
        )}
      </h3>
      {open ? (
        <Cells
          items={items}
          unseen={unseen}
          free={capacity - used}
          columns={Math.min(COLUMNS, capacity)}
          spans={!slotted}
          grab={grab}
        />
      ) : (
        <p>
          {corpse
            ? 'Заперто. Заберите предмет целиком.'
            : 'Закрыто. Нажмите на предмет, чтобы открыть.'}
        </p>
      )}
    </div>
  );
}

function Corpse(props: { grab: Grab }) {
  const { act, data } = useBackend<Data>();
  const { grab } = props;
  const { corpse } = data;
  if (!corpse) {
    return null;
  }
  const { name, crew, doll, slots, containers } = corpse;
  return (
    <div className="RaidInventory__corpse">
      <h2>
        {name} {crew && <small>{crew}</small>}
        <button type="button" onClick={() => act('close_corpse')}>
          Закончить обыск
        </button>
      </h2>
      <div className="RaidInventory__doll">
        <img src={`data:image/png;base64,${doll}`} alt="" />
        {GEAR.map((id) => (
          <Slot key={id} id={id} grab={grab} corpse={corpse} />
        ))}
      </div>
      {CLOTHES.filter((id) => containers[id]).map((id) => (
        <ContainerGrid key={id} container={containers[id]} grab={grab} corpse />
      ))}
      {BAGS.filter((id) => slots[id]).map((id) => (
        <div key={id} className="RaidInventory__bag">
          <Slot id={id} grab={grab} corpse={corpse} />
          {containers[id] && (
            <ContainerGrid container={containers[id]} grab={grab} corpse />
          )}
        </div>
      ))}
    </div>
  );
}

function QuickSlots() {
  const { act, data } = useBackend<Data>();
  return (
    <footer>
      <p>
        Быстрый доступ: наведите на вещь и нажмите клавишу слота или перетащите
        её сюда. Повторное нажатие убирает вещь на место
      </p>
      {data.quick.map(({ key, item }, index) => (
        <button
          type="button"
          key={index}
          className="RaidInventory__quick"
          data-drop={`quick${index + 1}`}
          title={item ? `${item.name}. Нажмите, чтобы убрать` : 'Пусто'}
          onClick={() => item && act('bind', { slot: index + 1 })}
        >
          <kbd>{key || 'нет'}</kbd>
          {item && <ItemIcon item={item} />}
        </button>
      ))}
    </footer>
  );
}

export function RaidInventory() {
  const { act, data } = useBackend<Data>();
  const { containers, loot, corpse, ground } = data;
  const [drag, setDrag] = useState<Drag | null>(null);
  const dragRef = useRef<Drag | null>(null);
  const actRef = useRef(act);
  actRef.current = act;
  const quickRef = useRef(data.quick);
  quickRef.current = data.quick;

  function update(next: Drag | null) {
    dragRef.current = next;
    setDrag(next);
  }

  const grab: Grab = (item, event) => {
    if (event.button === 0 || event.button === 2) {
      update({ item, x: event.clientX, y: event.clientY, moved: false });
    }
  };

  useEffect(() => {
    // Embedded in the map, so it skips Window, which would move and resize it.
    document.body.style.zoom = '';
    Byond.winset('mapwindow.raid_menu', { 'is-visible': true, focus: true });
    Byond.sendMessage('visible');

    function onMove(event: globalThis.PointerEvent) {
      const held = dragRef.current;
      if (!held) {
        return;
      }
      if (!event.buttons) {
        update(null); // released outside of the window
        return;
      }
      const { clientX: x, clientY: y } = event;
      if (held.moved || Math.hypot(x - held.x, y - held.y) > 5) {
        update({ ...held, x, y, moved: true });
      }
    }

    function onUp(event: globalThis.PointerEvent) {
      const held = dragRef.current;
      if (!held) {
        return;
      }
      update(null);
      const { ref } = held.item;
      if (!held.moved) {
        actRef.current('click', {
          ref,
          right: event.button === 2,
          shift: event.shiftKey,
          ctrl: event.ctrlKey,
          alt: event.altKey,
        });
        return;
      }
      const target = document
        .elementFromPoint(event.clientX, event.clientY)
        ?.closest<HTMLElement>('[data-drop]');
      const drop = target?.dataset.drop;
      if (drop?.startsWith('quick')) {
        actRef.current('bind', { ref, slot: Number(drop.slice(5)) });
      } else if (drop) {
        actRef.current('move', { ref, to: drop });
      }
    }

    function onKey(event: KeyboardEvent) {
      if (event.key === 'Tab' || event.key === 'Escape') {
        event.preventDefault();
        actRef.current('close');
        return;
      }
      const slot = quickRef.current.findIndex(
        ({ key }) => key === keyName(event),
      );
      if (slot < 0) {
        return;
      }
      event.preventDefault(); // keeps the key from reaching the game
      const item =
        document.querySelector<HTMLElement>('[data-ref]:hover') ||
        document.activeElement?.closest<HTMLElement>('[data-ref]');
      if (item && !event.repeat) {
        actRef.current('bind', { ref: item.dataset.ref, slot: slot + 1 });
      }
    }

    function onMenu(event: Event) {
      event.preventDefault();
    }

    window.addEventListener('pointermove', onMove);
    window.addEventListener('pointerup', onUp);
    window.addEventListener('keydown', onKey, true);
    window.addEventListener('contextmenu', onMenu);
    return () => {
      window.removeEventListener('pointermove', onMove);
      window.removeEventListener('pointerup', onUp);
      window.removeEventListener('keydown', onKey, true);
      window.removeEventListener('contextmenu', onMenu);
    };
  }, []);

  const groundUsed = ground.reduce((sum, item) => {
    const [width, height] = SPANS[item.size] || SPANS[0];
    return sum + width * height;
  }, 0);

  return (
    <Layout className="RaidInventory">
      <header>
        <h1>Снаряжение</h1>
        <button type="button" onClick={() => act('close')}>
          Закрыть <small>Tab</small>
        </button>
      </header>
      <main data-corpse={!!corpse || undefined}>
        <section className="RaidInventory__gear">
          <h2>{data.name}</h2>
          <div className="RaidInventory__doll">
            <img src={`data:image/png;base64,${data.doll}`} alt="" />
            {[...GEAR, ...HANDS].map((id) => (
              <Slot key={id} id={id} grab={grab} />
            ))}
          </div>
        </section>
        <section>
          <h2>Контейнеры</h2>
          {CLOTHES.filter((id) => containers[id]).map((id) => (
            <ContainerGrid key={id} container={containers[id]} grab={grab} />
          ))}
          {BAGS.map((id) => (
            <div key={id} className="RaidInventory__bag">
              <Slot id={id} grab={grab} />
              {containers[id] && (
                <ContainerGrid container={containers[id]} grab={grab} />
              )}
            </div>
          ))}
          {containers.secure && (
            <div className="RaidInventory__secure">
              <ContainerGrid container={containers.secure} grab={grab} />
              <p>Вещи отсюда не теряются при смерти</p>
            </div>
          )}
        </section>
        <section>
          {corpse ? <Corpse grab={grab} /> : <h2>Добыча</h2>}
          {loot && (
            <>
              <ContainerGrid container={loot} grab={grab} />
              <button
                type="button"
                className="RaidInventory__close"
                onClick={() => act('close_loot')}
              >
                Закрыть контейнер
              </button>
            </>
          )}
          <div
            className="RaidInventory__container RaidInventory__container--ground"
            data-drop="ground"
          >
            <h3>На земле рядом</h3>
            <Cells
              items={ground}
              free={GROUND_CELLS - groundUsed}
              columns={COLUMNS}
              spans
              grab={grab}
            />
          </div>
        </section>
      </main>
      <QuickSlots />
      {drag?.moved && (
        <div
          className="RaidInventory__drag"
          style={{ left: drag.x, top: drag.y }}
        >
          <ItemIcon item={drag.item} />
        </div>
      )}
    </Layout>
  );
}
