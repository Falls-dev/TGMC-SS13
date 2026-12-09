import { describe, expect, it, vi } from 'vitest';

import { backendReducer, backendUpdate } from './backend';

vi.mock('./drag', () => ({ setupDrag: vi.fn() }));
vi.mock('./focus', () => ({ focusMap: vi.fn() }));
vi.mock('./renderer', () => ({
  resumeRenderer: vi.fn(),
  suspendRenderer: vi.fn(),
}));

describe('backend shared state', () => {
  it('drops old shared keys and preserves local state on a new snapshot', () => {
    const local = backendReducer(undefined, {
      type: 'backend/setLocalState',
      payload: { key: 'tab', nextState: 'settings' },
    });
    const first = backendReducer(
      local,
      backendUpdate({ shared: { open: 'true' } }),
    );
    const second = backendReducer(
      first,
      backendUpdate({ shared: { visible: 'false' } }),
    );

    expect(second.shared).toEqual({ visible: false });
    expect(second.local).toEqual({ tab: 'settings' });
  });
});
