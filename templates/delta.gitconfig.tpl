# {{name}}: rendered by `theme apply`. Edit templates/delta.gitconfig.tpl.
[delta]
    features = theme-switcher

[delta "theme-switcher"]
    dark = {{dark}}
    syntax-theme = theme-switcher
    line-numbers = true
    file-style = "{{chrome.accent}}"
    file-decoration-style = none
    hunk-header-decoration-style = "{{ui.bg_p1}}" box ul
    plus-style = syntax "{{diff.add}}"
    plus-emph-style = "{{vcs.added}}" "{{diff.add_emph}}"
    minus-style = syntax "{{diff.delete}}"
    minus-emph-style = "{{vcs.removed}}" "{{diff.delete_emph}}"
    line-numbers-minus-style = "{{vcs.removed}}"
    line-numbers-plus-style = "{{vcs.added}}"
    line-numbers-zero-style = "{{syn.comment}}"
