# {{name}}: rendered by `theme apply`. Edit templates/tmux.conf.tpl.

set -g status-style bg=default,fg={{ui.fg}}
set -g status-left-style fg={{ui.bg}},bg={{chrome.accent}}
set -g status-right-style fg={{ui.bg}},bg={{chrome.accent}}

set -g window-status-style fg={{ui.fg}},bg={{ui.bg_p1}}
set -g window-status-current-style fg={{ui.bg}},bg={{chrome.accent_alt}},bold
set -g window-status-activity-style fg={{chrome.accent}},bg=default,bold
set -g window-status-bell-style fg={{ui.bg}},bg={{chrome.accent}},bold

set -g message-style fg={{chrome.accent}},bg={{ui.bg_p1}},fill={{ui.bg_p1}},bold
set -g message-command-style fg={{chrome.accent}},bg={{ui.bg_p1}},fill={{ui.bg_p1}},bold
# choose-tree (including the session switcher) uses mode-style for its cursor
set -g mode-style fg={{ui.bg}},bg={{chrome.accent_alt}},bold

set -g pane-border-style fg={{term.8}}
set -g pane-active-border-style fg={{chrome.accent}}

set -g clock-mode-colour '{{chrome.accent}}'

# Popups, menus and the choose-tree preview use tmux's theme colours. The pack
# sets the appearance, so they don't depend on what tmux detects.
# -q: older tmux versions don't have these options.
set -sq theme {{appearance}}
set -sq {{appearance}}-theme-black '{{ui.bg}}'
set -sq {{appearance}}-theme-white '{{ui.fg}}'
set -sq {{appearance}}-theme-dark-grey '{{ui.bg_p1}}'
set -sq {{appearance}}-theme-light-grey '{{term.8}}'
set -sq {{appearance}}-theme-red '{{term.1}}'
set -sq {{appearance}}-theme-green '{{term.2}}'
set -sq {{appearance}}-theme-yellow '{{term.3}}'
set -sq {{appearance}}-theme-blue '{{term.4}}'
set -sq {{appearance}}-theme-magenta '{{term.5}}'
set -sq {{appearance}}-theme-cyan '{{term.6}}'
