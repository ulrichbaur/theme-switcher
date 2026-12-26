# {{name}}: rendered by `theme apply`. Edit templates/mako.conf.tpl.
# Included by mako's config, which sets the layout and timeouts. It ends in a
# criteria section, so the include has to come after mako's global options.
background-color={{ui.bg_dim}}
text-color={{ui.fg}}
border-color={{chrome.accent}}
progress-color=over {{ui.bg_p1}}

[urgency=critical]
border-color={{diag.error}}
