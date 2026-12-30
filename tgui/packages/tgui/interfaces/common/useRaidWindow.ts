import { useEffect } from 'react';

/** Shows the browser that covers the map. Its screens skip Window, which would move and resize it. */
export function useRaidWindow(focus = false) {
  useEffect(() => {
    document.body.style.zoom = '';
    Byond.winset('mapwindow.raid_menu', {
      'is-visible': true,
      ...(focus && { focus }),
    });
    Byond.sendMessage('visible');
  }, []);
}
