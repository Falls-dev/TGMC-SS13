import {
  Box,
  Button,
  ByondUi,
  Icon,
  NoticeBox,
  ProgressBar,
  Section,
  Stack,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type Equipment = {
  location: string;
  integrity: number;
  maxIntegrity: number;
};

type Generator = Equipment & {
  id: number;
  status:
    | 'Online'
    | 'Offline'
    | 'Starting'
    | 'Critical'
    | 'Corrupted'
    | 'Destroyed';
  repair: string | null;
  mode: 'Full' | 'Standby' | null;
  timer: string | null;
  cooldown: string | null;
};

type Platform = Equipment & {
  ref: string;
  weapon: string | null;
  active: BooleanLike;
  rounds: number;
  capacity: number;
  reload: number;
  repair: string | null;
};

type Data = {
  source?: string;
  radius: number;
  standby: BooleanLike;
  reserve: BooleanLike;
  runtime: string | null;
  charge: number | null;
  sensors: number;
  generators: Generator[];
  platforms?: Platform[];
  mapRef: string;
  selected: string | null;
};

export const FobTerminal = () => {
  const { data } = useBackend<Data>();
  const { source, generators, platforms = [], selected, mapRef } = data;
  const active = platforms.filter((platform) => platform.active);
  const camera = active.find((platform) => platform.ref === selected);

  return (
    <Window width={940} height={680} theme="ntos">
      <Window.Content>
        <Stack vertical fill>
          <Stack.Item>
            {source ? (
              <PowerStatus />
            ) : (
              <NoticeBox danger>
                ADS grid offline. Only generator diagnostics are available.
              </NoticeBox>
            )}
          </Stack.Item>
          <Stack.Item grow>
            <Stack fill>
              <Stack.Item grow>
                <Stack vertical fill>
                  <Stack.Item height={source ? '172px' : '100%'}>
                    <Section fill scrollable title="Backup generators">
                      {!generators.length && 'No generators on this level.'}
                      {generators.map((generator) => (
                        <GeneratorRow
                          key={generator.id}
                          generator={generator}
                        />
                      ))}
                    </Section>
                  </Stack.Item>
                  {source && (
                    <Stack.Item grow>
                      <Section
                        fill
                        scrollable
                        title={`Platforms · ${active.length}/${platforms.length} active`}
                      >
                        {!platforms.length && 'No platforms deployed in range.'}
                        {platforms.map((platform) => (
                          <PlatformRow key={platform.ref} platform={platform} />
                        ))}
                      </Section>
                    </Stack.Item>
                  )}
                </Stack>
              </Stack.Item>
              {source && (
                <Stack.Item width="500px">
                  <Section
                    fill
                    title="Platform camera"
                    buttons={
                      <Box color={camera ? 'good' : 'label'}>
                        <Icon name="circle" mr={1} />
                        {camera ? 'LIVE' : 'NO SIGNAL'}
                      </Box>
                    }
                  >
                    <Box mb={1}>
                      {camera?.location ||
                        (active.length
                          ? 'Select a platform camera to view its feed.'
                          : 'Cameras require a powered platform with a weapon.')}
                    </Box>
                    <ByondUi
                      height="480px"
                      width="100%"
                      params={{ id: mapRef, type: 'map' }}
                    />
                  </Section>
                </Stack.Item>
              )}
            </Stack>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

const PowerStatus = () => {
  const { data } = useBackend<Data>();
  const { source, standby, reserve, runtime, charge, radius, sensors } = data;
  const mode = standby ? 'Standby' : reserve ? 'Stored power' : 'Full power';
  return (
    <Section>
      <Stack align="center">
        <Stack.Item grow>
          <Box bold mb={0.5}>
            <Icon name="bolt" mr={1} color="yellow" />
            {source}
          </Box>
          <Box color="label">
            {radius ? `${radius}-tile radius` : 'Level-wide coverage'} · Sensors
            online: {sensors}
          </Box>
        </Stack.Item>
        <Stack.Item bold color={standby || reserve ? 'average' : 'good'}>
          {mode}
        </Stack.Item>
        <Stack.Item width="260px">
          {charge !== null ? (
            <ProgressBar value={charge} color={charge < 0.2 ? 'bad' : 'teal'}>
              {Math.round(charge * 100)}% · {runtime} remaining
            </ProgressBar>
          ) : (
            <Box textAlign="center" color="label">
              Continuous supply
            </Box>
          )}
        </Stack.Item>
      </Stack>
    </Section>
  );
};

const statusColor = {
  Online: 'good',
  Offline: 'label',
  Starting: 'average',
  Critical: 'bad',
  Corrupted: 'purple',
  Destroyed: 'bad',
};

const GeneratorRow = ({ generator }: { generator: Generator }) => {
  const { id, status, mode, timer, location, integrity, maxIntegrity } =
    generator;
  return (
    <Box mb={1}>
      <Stack align="center">
        <Stack.Item bold>UE-11 #{id}</Stack.Item>
        <Stack.Item grow color={statusColor[status]}>
          {status}
          {mode && ` · ${mode}`}
          {timer && ` · ${timer}`}
        </Stack.Item>
        <Stack.Item>
          {integrity}/{maxIntegrity} HP
        </Stack.Item>
      </Stack>
      <Box color="label">{location}</Box>
      {generator.cooldown && (
        <Box color="average">Full power cooldown: {generator.cooldown}</Box>
      )}
      {generator.repair && <Box color="average">{generator.repair}</Box>}
    </Box>
  );
};

const PlatformRow = ({ platform }: { platform: Platform }) => {
  const { data, act } = useBackend<Data>();
  const {
    weapon,
    active,
    integrity,
    maxIntegrity,
    rounds,
    capacity,
    reload,
    repair,
  } = platform;
  const selected = data.selected === platform.ref;
  return (
    <Box mb={1.5}>
      <Stack align="center">
        <Stack.Item grow bold>
          {weapon || 'Empty platform'}
        </Stack.Item>
        <Stack.Item>
          <Button
            icon="video"
            disabled={!active}
            selected={selected}
            onClick={() =>
              act('camera', { ref: selected ? null : platform.ref })
            }
          >
            {selected ? 'Disconnect' : 'Camera'}
          </Button>
        </Stack.Item>
      </Stack>
      <Box color="label" mb={0.5}>
        {platform.location}
      </Box>
      <Stack>
        <Stack.Item grow>
          <ProgressBar
            value={integrity / maxIntegrity}
            color={integrity < maxIntegrity / 3 ? 'bad' : 'good'}
          >
            {integrity}/{maxIntegrity} HP
          </ProgressBar>
        </Stack.Item>
        {weapon && (
          <Stack.Item grow>
            <ProgressBar value={rounds / capacity} color="blue">
              {reload
                ? `Reloading · ${reload}s`
                : `${rounds}/${capacity} rounds`}
            </ProgressBar>
          </Stack.Item>
        )}
      </Stack>
      {repair ? (
        <Box color="bad">Critical damage · Next tool: {repair}</Box>
      ) : (
        <Box color={active ? 'good' : 'label'}>
          {active ? 'Online' : weapon ? 'Offline' : 'No module installed'}
        </Box>
      )}
    </Box>
  );
};
