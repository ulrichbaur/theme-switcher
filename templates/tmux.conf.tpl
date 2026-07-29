# {{name}}: rendered by `theme apply`. Edit templates/tmux.conf.tpl.
# Uses the pack accent consistently; no host-specific color dependency.

set -g status-style bg=default,fg={{ui.fg}}
set -g status-left-style fg={{ui.bg}},bg={{chrome.accent}}
set -g status-right-style fg={{ui.bg}},bg={{chrome.accent}}

set -g window-status-style fg={{term.8}},bg=default
set -g window-status-current-style fg={{ui.bg}},bg={{chrome.author}},bold
set -g window-status-activity-style fg={{chrome.accent}},bg=default,bold
set -g window-status-bell-style fg={{ui.bg}},bg={{chrome.accent}},bold

set -g message-style fg={{ui.bg}},bg={{chrome.accent_alt}},fill={{chrome.accent_alt}},bold
set -g message-command-style fg={{ui.bg}},bg={{chrome.accent_alt}},fill={{chrome.accent_alt}},bold
# choose-tree (including the session switcher) uses mode-style for its cursor
set -g mode-style fg={{ui.bg}},bg={{chrome.accent_alt}},bold

set -g pane-border-style fg={{term.8}}
set -g pane-active-border-style fg={{chrome.accent}}

set -g clock-mode-colour '{{chrome.accent}}'
