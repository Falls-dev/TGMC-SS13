import { perf } from 'common/perf';
import { ReactNode } from 'react';
import { flushSync } from 'react-dom';
import { createRoot, Root } from 'react-dom/client';

import { createLogger } from './logging';

const logger = createLogger('renderer');

let reactRoot: Root;
let initialRender: string | boolean = true;
let suspended = false;

// These functions are used purely for profiling.
export function resumeRenderer() {
  initialRender = initialRender || 'resumed';
  suspended = false;
}

export function suspendRenderer() {
  suspended = true;
}

enum Render {
  Start = 'render/start',
  Finish = 'render/finish',
}

export function render(component: ReactNode) {
  perf.mark(Render.Start);
  // Start rendering
  if (!reactRoot) {
    const element = document.getElementById('react-root');
    reactRoot = createRoot(element!);
  }

  // A resume can arrive before React renders the suspension, and then the
  // reused window is never shown again. So commit the suspension right away.
  if (suspended) {
    flushSync(() => reactRoot.render(component));
  } else {
    reactRoot.render(component);
  }

  perf.mark(Render.Finish);
  if (suspended) {
    return;
  }

  // Report rendering time
  if (process.env.NODE_ENV !== 'production') {
    if (initialRender === 'resumed') {
      logger.log('rendered in', perf.measure(Render.Start, Render.Finish));
    } else if (initialRender) {
      logger.debug('serving from:', location.href);
      logger.debug('bundle entered in', perf.measure('inception', 'init'));
      logger.debug('initialized in', perf.measure('init', Render.Start));
      logger.log('rendered in', perf.measure(Render.Start, Render.Finish));
      logger.log('fully loaded in', perf.measure('inception', Render.Finish));
    } else {
      logger.debug('rendered in', perf.measure(Render.Start, Render.Finish));
    }
  }

  if (initialRender) {
    initialRender = false;
  }
}
