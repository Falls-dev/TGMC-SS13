import { useState } from 'react';
import {
  Box,
  Button,
  Icon,
  NoticeBox,
  Section,
  Stack,
  Tabs,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type Squad = {
  members: { name: string; status: string; leader: number }[];
  guests: { name: string; ref: string; asked: number }[];
  ready: number;
  size: number;
};

type Ship = {
  crew: string;
  squad: Squad;
  car: {
    owned: BooleanLike;
    price: number;
    ammo: number;
    rep: number;
    limit: number;
  };
  stash: {
    name: string;
    salvage: BooleanLike;
    empty: BooleanLike;
    rounds?: number;
  }[];
  capacity: number;
  canStore: BooleanLike;
  contract: string;
  combat: string;
  kills: number;
  goal: number;
  bounty: number;
  reward: number;
  canDeliver: BooleanLike;
};

type Quests = {
  done: number;
  total: number;
  active: BooleanLike;
  ready: BooleanLike;
  quest: {
    name: string;
    text: string;
    goals: { text: string; done: BooleanLike }[];
    rewards: string[];
    hidden: BooleanLike;
  } | null;
};

type Data = {
  portrait: string;
  name: string;
  role: string;
  farewell: string;
  credits: number;
  rep: number;
  thresholds: number[];
  stock: { name: string; price: number; tier: number; index: number }[];
  occupied: BooleanLike;
  held?: string;
  ref?: string;
  value: number;
  quests: Quests;
  /** Only the quartermaster has it. */
  ship?: Ship;
};

function Goods() {
  const { act, data } = useBackend<Data>();
  return (
    <>
      {data.thresholds.map((required, i) => {
        const items = data.stock.filter((item) => item.tier === i + 1);
        const locked = required > data.rep;
        return (
          !!items.length && (
            <Section
              key={i}
              title={`Уровень ${i + 1}${locked ? ` · нужна репутация ${required}` : ''}`}
            >
              {items.map((item) => (
                <Stack key={item.index} align="center" mb={0.5}>
                  <Stack.Item grow color={locked ? 'label' : 'white'}>
                    {item.name}
                  </Stack.Item>
                  <Stack.Item>
                    <Button
                      width="9em"
                      textAlign="center"
                      icon={locked ? 'lock' : undefined}
                      disabled={
                        !!data.occupied || item.price > data.credits || locked
                      }
                      onClick={() => act('buy', { index: item.index })}
                    >
                      {item.price} кр.
                    </Button>
                  </Stack.Item>
                </Stack>
              ))}
            </Section>
          )
        );
      })}
    </>
  );
}

function QuestSection() {
  const { act, data } = useBackend<Data>();
  const { done, total, active, ready, quest } = data.quests;
  return (
    <Section
      title={quest ? quest.name : 'Заданий нет'}
      buttons={
        quest &&
        (active ? (
          <Button
            icon="check"
            color="good"
            disabled={!ready}
            onClick={() => act('complete')}
          >
            Сдать задание
          </Button>
        ) : (
          <Button icon="handshake" onClick={() => act('accept')}>
            Взяться
          </Button>
        ))
      }
    >
      <Box fontSize="1.15em" mb={1}>
        {quest ? quest.text : data.farewell}
      </Box>
      {quest?.goals.map((goal) => (
        <Box key={goal.text} mb={0.5} color={goal.done ? 'good' : ''}>
          <Icon name={goal.done ? 'check-square' : 'square'} mr={1} />
          {goal.text}
        </Box>
      ))}
      {quest && (
        <Box mt={1} color="gold">
          Награда: {quest.rewards.join(', ')}
        </Box>
      )}
      {!!active && !!quest?.hidden && (
        <Box mt={1} color="label">
          Место поиска появится во вкладке Status после высадки. Если потеряете
          предмет, при следующей высадке он будет в другом месте.
        </Box>
      )}
      <Box mt={1} color="label">
        Выполнено заданий: {done} из {total}
      </Box>
    </Section>
  );
}

function SquadSection({ squad }: { squad: Squad }) {
  const { act } = useBackend();
  const { members, guests, size } = squad;
  return (
    <Section
      title={`Отряд · ${members.length || 1}/${size}`}
      buttons={
        !!members.length && (
          <Button
            icon="person-walking-arrow-right"
            onClick={() => act('leave')}
          >
            Выйти из отряда
          </Button>
        )
      }
    >
      <Box color="label" mb={0.5}>
        {members.length
          ? 'Высадка начнётся, когда будут готовы все, кто на корабле.'
          : 'Позовите товарищей по экипажу, чтобы высадиться вместе.'}
      </Box>
      {members.map((member) => (
        <Stack key={member.name} mb={0.5}>
          <Stack.Item grow>
            {member.name}
            {!!member.leader && ' (командир)'}
          </Stack.Item>
          <Stack.Item color={member.status === 'готов' ? 'good' : 'label'}>
            {member.status}
          </Stack.Item>
        </Stack>
      ))}
      {guests.map((guest) => (
        <Stack key={guest.ref} align="center" mb={0.5}>
          <Stack.Item grow>{guest.name}</Stack.Item>
          <Stack.Item>
            <Button
              icon="user-plus"
              disabled={!!guest.asked}
              onClick={() => act('invite', { ref: guest.ref })}
            >
              {guest.asked ? 'Приглашение отправлено' : 'Пригласить'}
            </Button>
          </Stack.Item>
        </Stack>
      ))}
    </Section>
  );
}

function Contracts({ ship }: { ship: Ship }) {
  const { act, data } = useBackend<Data>();
  return (
    <>
      <Section
        title="Контракт на добычу"
        buttons={
          <Button
            icon="file-contract"
            disabled={!ship.canDeliver}
            onClick={() => act('deliver', { ref: data.ref })}
          >
            Сдать
          </Button>
        }
      >
        Найдите в рейде <b>{ship.contract}</b> и возьмите во вторую руку.
        Награда: {ship.reward} кредитов и 1 репутация, экипаж получит очки.
      </Section>
      <Section
        title={`Боевой контракт · ${ship.kills}/${ship.goal}`}
        buttons={
          <Button
            icon="crosshairs"
            disabled={ship.kills < ship.goal}
            onClick={() => act('claim')}
          >
            Получить награду
          </Button>
        }
      >
        <b>{ship.combat}</b> · {ship.bounty} кредитов и 1 репутация.
      </Section>
    </>
  );
}

function Garage({ ship }: { ship: Ship }) {
  const { act, data } = useBackend<Data>();
  const { car } = ship;
  const locked = car.rep > data.rep;
  return (
    <Section title={`Техника${locked ? ` · нужна репутация ${car.rep}` : ''}`}>
      <Stack align="center" mb={0.5}>
        <Stack.Item grow color={locked ? 'label' : 'white'}>
          «Вартхог» с пулемётом и двумя запасными магазинами
        </Stack.Item>
        <Stack.Item>
          <Button
            width="9em"
            textAlign="center"
            icon={locked ? 'lock' : undefined}
            disabled={!!car.owned || car.price > data.credits || locked}
            onClick={() => act('buy_car')}
          >
            {car.owned ? 'Куплен' : `${car.price} кр.`}
          </Button>
        </Stack.Item>
      </Stack>
      <Stack align="center" mb={0.5}>
        <Stack.Item grow color={locked ? 'label' : 'white'}>
          Магазин к пулемёту «Вартхога»
        </Stack.Item>
        <Stack.Item>
          <Button
            width="9em"
            textAlign="center"
            icon={locked ? 'lock' : undefined}
            disabled={!!data.occupied || car.ammo > data.credits || locked}
            onClick={() => act('buy_car_ammo')}
          >
            {car.ammo} кр.
          </Button>
        </Stack.Item>
      </Stack>
      <Box color="label" mt={1}>
        {car.owned
          ? 'Машина ждёт. При следующей высадке вы и ваш отряд появитесь прямо в ней.'
          : 'Машины хватает на одну высадку: вы и ваш отряд появитесь прямо в ней.'}{' '}
        Перед эвакуацией из неё нужно выйти, она останется на земле. У экипажа
        может быть не больше {car.limit} машин одновременно.
      </Box>
    </Section>
  );
}

function Stash({ ship }: { ship: Ship }) {
  const { act, data } = useBackend<Data>();
  return (
    <Section>
      {!ship.stash.length && 'Склад пуст.'}
      {ship.stash.map((item, index) => (
        <Stack key={index} align="center" mb={0.5}>
          <Stack.Item grow color={item.salvage ? 'gold' : 'white'}>
            {item.name}
            {!!item.empty && ' (разряжено)'}
            {typeof item.rounds === 'number' && ` (патронов: ${item.rounds})`}
            {!!item.salvage && ' · добыча'}
          </Stack.Item>
          <Stack.Item>
            <Button
              disabled={!!data.occupied}
              onClick={() => act('withdraw', { index: index + 1 })}
            >
              Забрать
            </Button>
          </Stack.Item>
        </Stack>
      ))}
    </Section>
  );
}

export function RaidTrader() {
  const { act, data } = useBackend<Data>();
  const [tab, setTab] = useState('goods');
  const { quests, ship } = data;
  if (!quests) {
    return <Window width={640} height={690} />;
  }

  return (
    <Window width={640} height={690}>
      <Window.Content scrollable>
        <Section
          title={data.name}
          buttons={
            !!ship && (
              <Button icon="map" color="good" onClick={() => act('deploy')}>
                {ship.squad.ready ? 'Вы готовы к высадке' : 'К высадке'}
              </Button>
            )
          }
        >
          <Stack align="center">
            <Stack.Item>
              <img
                src={`data:image/png;base64,${data.portrait}`}
                alt=""
                width={96}
                height={96}
                style={{ imageRendering: 'pixelated' }}
              />
            </Stack.Item>
            <Stack.Item grow>
              <Box fontSize="1.15em">{data.role}</Box>
              <Box bold color="gold" fontSize="1.25em" mt={0.5}>
                {data.credits} кредитов · репутация {data.rep}
              </Box>
              {!!ship && (
                <Box color="label" mt={0.5}>
                  Экипаж {ship.crew}. Берите только то, что не жалко потерять.
                </Box>
              )}
            </Stack.Item>
          </Stack>
        </Section>
        <Section
          title="Вторая рука"
          buttons={
            <>
              <Button
                icon="coins"
                disabled={!data.value}
                onClick={() => act('sell', { ref: data.ref })}
              >
                {data.value ? `Продать за ${data.value} кр.` : 'Продать'}
              </Button>
              {!!ship && (
                <Button
                  icon="box"
                  disabled={
                    !ship.canStore || ship.stash.length >= ship.capacity
                  }
                  onClick={() => act('deposit', { ref: data.ref })}
                >
                  На склад
                </Button>
              )}
            </>
          }
        >
          {data.held ||
            `Возьмите предмет во вторую руку, чтобы продать его${ship ? ' или убрать на склад' : ''}.`}
          {!!data.held && !!ship && !ship.canStore && (
            <Box color="label">
              Этот предмет нельзя убрать на склад. Туда не берут предметы
              заданий и активированную взрывчатку.
            </Box>
          )}
        </Section>
        <Tabs>
          <Tabs.Tab
            icon="cart-shopping"
            selected={tab === 'goods'}
            onClick={() => setTab('goods')}
          >
            Товары
          </Tabs.Tab>
          <Tabs.Tab
            icon="scroll"
            color={quests.ready ? 'good' : undefined}
            selected={tab === 'quest'}
            onClick={() => setTab('quest')}
          >
            Задания ({quests.done}/{quests.total})
          </Tabs.Tab>
          {!!ship && (
            <>
              <Tabs.Tab
                icon="users"
                selected={tab === 'raid'}
                onClick={() => setTab('raid')}
              >
                Отряд и контракты
              </Tabs.Tab>
              <Tabs.Tab
                icon="truck-pickup"
                color={ship.car.owned ? 'good' : undefined}
                selected={tab === 'car'}
                onClick={() => setTab('car')}
              >
                Техника
              </Tabs.Tab>
              <Tabs.Tab
                icon="box"
                selected={tab === 'stash'}
                onClick={() => setTab('stash')}
              >
                Склад ({ship.stash.length}/{ship.capacity})
              </Tabs.Tab>
            </>
          )}
        </Tabs>
        {!!data.occupied && ['goods', 'car', 'stash'].includes(tab) && (
          <NoticeBox>Освободите активную руку, чтобы получить вещь.</NoticeBox>
        )}
        {tab === 'goods' && <Goods />}
        {tab === 'quest' && <QuestSection />}
        {!!ship && tab === 'raid' && (
          <>
            <SquadSection squad={ship.squad} />
            <Contracts ship={ship} />
          </>
        )}
        {!!ship && tab === 'car' && <Garage ship={ship} />}
        {!!ship && tab === 'stash' && <Stash ship={ship} />}
      </Window.Content>
    </Window>
  );
}
