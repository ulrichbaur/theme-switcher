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
    plus-style = "{{vcs.added}}" "{{diff.add}}"
    plus-emph-style = syntax bold
    minus-style = "{{vcs.removed}}" "{{diff.delete}}"
    minus-emph-style = syntax bold
    line-numbers-minus-style = "{{vcs.removed}}"
    line-numbers-plus-style = "{{vcs.added}}"
    line-numbers-zero-style = "{{syn.comment}}"
