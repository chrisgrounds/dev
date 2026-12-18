import type { Register, ThemeSetArgs } from 'claude-code'

import { makeColors } from './make-colors.js'

// Colours taken from Rex's Neon Arcade theme. Rex's tertiary text (#656775)
// is too faint for body text here, so its secondary grey becomes text-muted.
const { theme, problems } = makeColors({
  label: 'Neon Arcade',
  only: 'dark',
  roles: {
    // Pin the filled-control shade (toggles, selected controls) to Rex's exact pink.
    accent: { seed: '#ff4fd8', stops: { 300: '#ff4fd8' }, fillShade: 300 },
    danger: '#ff5370',
    success: '#3ddc97',
    warning: '#ffd166',
    pro: '#c774ff',
  },
  dark: {
    gray: {
      anchors: {
        'surface-0': '#0d0d15',
        'surface-1': '#111118',
        'surface-2': '#14141b',
        'surface-3': '#1d1d25',
        'text-primary': '#d8dcf0',
        'text-secondary': '#a9acc0',
        'text-muted': '#85879a',
      },
    },
    git: { added: '#3ddc97', removed: '#ff5370', modified: '#ffd166', merged: '#c774ff', conflicting: '#ff4fd8' },
  },
})

// The sidebar, the send button (Claude's brand orange) and the text cursor
// use colours a theme can't set, so they keep the app's own.
const LOOK: ThemeSetArgs = { colors: theme }

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    const unpainted = problems.find(line => line.startsWith("Desktop won't paint"))

    if (unpainted !== undefined) {
      $.ui.toast(unpainted)
    }
    const set = await $.theme.set(LOOK)

    if (!set.isDrawn) {
      $.ui.status(set.reason)
    }

    return next(e)
  })
}
