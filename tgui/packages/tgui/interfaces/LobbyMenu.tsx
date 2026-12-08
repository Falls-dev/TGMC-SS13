import { Box, Button, Section, Stack } from 'tgui-core/components';
import { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type LobbyMenuData = {
  character_name: string;
  round_start: BooleanLike;
  readied: BooleanLike;
  late_join_enabled: BooleanLike;
};

export const LobbyMenu = () => {
  const { act, data } = useBackend<LobbyMenuData>();
  const roundStart = !!data.round_start;
  const readied = !!data.readied;

  return (
    <Window fitted scrollbars={false}>
      <Window.Content className="LobbyScreen" fitted scrollable={false}>
        <Box className="LobbyScreen__shade" />
        <Stack
          vertical
          align="center"
          justify="center"
          height="100%"
          width="100%"
        >
          <Stack.Item>
            <Section className="LobbyScreen__panel">
              <Stack vertical align="center">
                <Stack.Item>
                  <Box className="LobbyScreen__eyebrow">
                    TERRAGOV MARINE CORPS
                  </Box>
                </Stack.Item>
                <Stack.Item>
                  <Box className="LobbyScreen__title">TACTICAL COMMAND</Box>
                </Stack.Item>
                <Stack.Item>
                  <Box className="LobbyScreen__subtitle">
                    Welcome, {data.character_name || 'Marine'}
                  </Box>
                </Stack.Item>
                <Stack.Item>
                  <Box className="LobbyScreen__status">
                    {roundStart ? 'AWAITING DEPLOYMENT' : 'OPERATION IN PROGRESS'}
                  </Box>
                </Stack.Item>
                <Stack.Item>
                  <Box className="LobbyScreen__divider" />
                </Stack.Item>
                <Stack.Item>
                  <Box className="LobbyScreen__actions">
                    <Button
                      fluid
                      icon="book-open"
                      onClick={() => act('lore')}
                    >
                      Lore &amp; Guides
                    </Button>
                    <Button
                      fluid
                      icon="id-card"
                      onClick={() => act('preferences')}
                    >
                      Character Setup
                    </Button>
                    {roundStart ? (
                      <Button
                        fluid
                        icon={readied ? 'check' : 'clock'}
                        selected={readied}
                        onClick={() => act(readied ? 'unready' : 'ready')}
                      >
                        {readied ? 'Ready — withdraw' : 'Ready for deployment'}
                      </Button>
                    ) : (
                      <>
                        <Button
                          fluid
                          icon="users"
                          disabled={!data.late_join_enabled}
                          tooltip="Open the role selector. Available roles depend on the round."
                          onClick={() => act('late_join')}
                        >
                          Select a Deployment Role
                        </Button>
                        <Button
                          fluid
                          icon="list"
                          onClick={() => act('manifest')}
                        >
                          Crew Manifest
                        </Button>
                        <Button
                          fluid
                          icon="users"
                          onClick={() => act('hiveleaders')}
                        >
                          Hive Roster
                        </Button>
                      </>
                    )}
                    <Button
                      fluid
                      icon="eye"
                      onClick={() => act('observe')}
                    >
                      Observe
                    </Button>
                  </Box>
                </Stack.Item>
                <Stack.Item>
                  <Box className="LobbyScreen__footer">
                    TGMC // PERSONNEL & DEPLOYMENT INTERFACE
                  </Box>
                </Stack.Item>
              </Stack>
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
