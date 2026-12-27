import { Box, Button, Icon, Section, Stack } from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type Data = {
  portrait: string;
  done: number;
  total: number;
  active: BooleanLike;
  ready: BooleanLike;
  quest: {
    name: string;
    text: string;
    goals: { text: string; done: BooleanLike }[];
    rewards: string[];
  } | null;
};

export function RaidFixer() {
  const { act, data } = useBackend<Data>();
  const { portrait, done, total, active, ready, quest } = data;

  return (
    <Window width={520} height={430}>
      <Window.Content scrollable>
        <Section title="Сойка, посредница">
          <Stack>
            <Stack.Item>
              <img
                src={`data:image/png;base64,${portrait}`}
                alt=""
                width={96}
                height={96}
                style={{ imageRendering: 'pixelated' }}
              />
            </Stack.Item>
            <Stack.Item grow fontSize="1.15em">
              {quest
                ? quest.text
                : 'Больше ничего для тебя нет. Ты своё отработал сполна.'}
              <Box color="label" mt={1}>
                Выполнено заданий: {done} из {total}
              </Box>
            </Stack.Item>
          </Stack>
        </Section>
        {quest && (
          <Section
            title={quest.name}
            buttons={
              active ? (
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
              )
            }
          >
            {quest.goals.map((goal) => (
              <Box key={goal.text} mb={0.5} color={goal.done ? 'good' : ''}>
                <Icon name={goal.done ? 'check-square' : 'square'} mr={1} />
                {goal.text}
              </Box>
            ))}
            <Box mt={1} color="gold">
              Награда: {quest.rewards.join(', ')}
            </Box>
            {!!active && (
              <Box mt={1} color="label">
                Место поиска появится во вкладке Status после высадки. Если
                потеряете предмет, при следующей высадке он будет в другом
                месте.
              </Box>
            )}
          </Section>
        )}
      </Window.Content>
    </Window>
  );
}
