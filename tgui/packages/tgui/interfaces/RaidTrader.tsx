import { useState } from 'react';
import { Box, Button, Section, Stack, Tabs } from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type Squad = {
  members: { name: string; status: string; leader: number }[];
  guests: { name: string; ref: string; asked: number }[];
  ready: number;
  size: number;
};

type Data = {
  squad: Squad;
  credits: number;
  rep: number;
  crew: string;
  thresholds: number[];
  stock: { name: string; price: number; tier: number; index: number }[];
  stash: {
    name: string;
    salvage: number;
    empty: number;
    rounds?: number;
  }[];
  capacity: number;
  occupied: number;
  held?: string;
  ref?: string;
  value: number;
  canStore: number;
  contract: string;
  combat: string;
  kills: number;
  goal: number;
  bounty: number;
  reward: number;
  canDeliver: number;
};

function SquadSection() {
  const { act, data } = useBackend<Data>();
  const { members = [], guests = [], size = 0 } = data.squad || {};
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

export function RaidTrader() {
  const { act, data } = useBackend<Data>();
  const [tier, setTier] = useState(1);
  const stash = tier === 0;
  const required = data.thresholds?.[tier - 1] ?? 0;
  const goods = { ref: data.ref };
  const items = data.stash || [];

  return (
    <Window width={640} height={690}>
      <Window.Content scrollable>
        <Section
          title={`${data.crew} crew`}
          buttons={
            <Button
              icon="rocket"
              color={data.squad?.ready ? 'average' : 'good'}
              onClick={() => act('deploy')}
            >
              {data.squad?.ready
                ? 'Отменить готовность'
                : data.squad?.members.length
                  ? 'Готов к высадке'
                  : 'Deploy to Big Red'}
            </Button>
          }
        >
          <Box bold color="gold" fontSize="1.25em">
            {data.credits} credits · Reputation {data.rep}
          </Box>
          <Box color="label" mt={0.5}>
            Carry only what you can risk. Stashed gear stays aboard.
          </Box>
        </Section>
        <SquadSection />
        <Section
          title="Recovery contract"
          buttons={
            <Button
              icon="file-contract"
              disabled={!data.canDeliver}
              onClick={() => act('deliver', goods)}
            >
              Deliver
            </Button>
          }
        >
          Return salvaged <b>{data.contract}</b> for {data.reward} credits and 1
          reputation. Delivery also scores for your crew.
        </Section>
        <Section
          title={`Combat contract · ${data.kills}/${data.goal}`}
          buttons={
            <Button
              icon="crosshairs"
              disabled={data.kills < data.goal}
              onClick={() => act('claim')}
            >
              Claim
            </Button>
          }
        >
          <b>{data.combat}</b> · {data.bounty} credits and 1 reputation.
        </Section>
        <Section
          title="Other hand"
          buttons={
            <>
              <Button disabled={!data.value} onClick={() => act('sell', goods)}>
                {data.value ? `Sell for ${data.value} cr` : 'Sell'}
              </Button>
              <Button
                icon="box"
                disabled={!data.canStore || items.length >= data.capacity}
                onClick={() => act('deposit', goods)}
              >
                Store
              </Button>
            </>
          }
        >
          {data.held ||
            'Hold an item in your inactive hand to sell or store it.'}
          {!!data.held && !data.canStore && (
            <Box color="label">
              Quest items cannot be stored. Check for armed explosives,
              occupants or externally connected ammunition. Filled bags and
              modified weapons are supported.
            </Box>
          )}
        </Section>
        <Tabs>
          {data.thresholds?.map((rep, i) => (
            <Tabs.Tab
              key={i}
              selected={tier === i + 1}
              onClick={() => setTier(i + 1)}
            >
              Tier {i + 1}
              {rep > data.rep ? ` (Rep ${rep})` : ''}
            </Tabs.Tab>
          ))}
          <Tabs.Tab selected={stash} onClick={() => setTier(0)}>
            Personal stash ({items.length}/{data.capacity})
          </Tabs.Tab>
        </Tabs>
        <Section>
          {!!data.occupied && (
            <Box color="average" mb={1}>
              Free your active hand to receive equipment.
            </Box>
          )}
          {stash && !items.length && 'Your stash is empty.'}
          {stash
            ? items.map((item, index) => (
                <Stack key={index} align="center" mb={0.5}>
                  <Stack.Item grow color={item.salvage ? 'gold' : 'white'}>
                    {item.name}
                    {!!item.empty && ' (unloaded)'}
                    {typeof item.rounds === 'number' &&
                      ` (${item.rounds} rounds)`}
                    {!!item.salvage && ' · Salvage'}
                  </Stack.Item>
                  <Stack.Item>
                    <Button
                      disabled={!!data.occupied}
                      onClick={() => act('withdraw', { index: index + 1 })}
                    >
                      Withdraw
                    </Button>
                  </Stack.Item>
                </Stack>
              ))
            : data.stock
                ?.filter((item) => item.tier === tier)
                .map((item) => (
                  <Stack key={item.index} align="center" mb={0.5}>
                    <Stack.Item grow>{item.name}</Stack.Item>
                    <Stack.Item>
                      <Button
                        width="9em"
                        textAlign="center"
                        disabled={
                          !!data.occupied ||
                          item.price > data.credits ||
                          required > data.rep
                        }
                        onClick={() => act('buy', { index: item.index })}
                      >
                        {required > data.rep
                          ? `${item.price} cr · Locked`
                          : `Buy · ${item.price} cr`}
                      </Button>
                    </Stack.Item>
                  </Stack>
                ))}
        </Section>
      </Window.Content>
    </Window>
  );
}
