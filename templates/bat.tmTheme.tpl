<?xml version="1.0" encoding="UTF-8"?>
<!-- {{name}}: rendered by `theme apply`. Edit templates/bat.tmTheme.tpl. -->
<!DOCTYPE plist PUBLIC "-//Apple Computer//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
  <dict>
    <key>name</key>
    <string>{{name}}</string>
    <key>settings</key>
    <array>
      <dict>
        <key>settings</key>
        <dict>
          <key>background</key>
          <string>{{ui.bg}}</string>
          <key>caret</key>
          <string>{{chrome.cursor}}</string>
          <key>foreground</key>
          <string>{{ui.fg}}</string>
          <key>invisibles</key>
          <string>{{ui.nontext}}</string>
          <key>lineHighlight</key>
          <string>{{ui.bg_p1}}</string>
          <key>selection</key>
          <string>{{ui.bg_search}}</string>
          <key>findHighlight</key>
          <string>{{ui.bg_search}}</string>
          <key>selectionBorder</key>
          <string>{{ui.bg_m3}}</string>
          <key>gutterForeground</key>
          <string>{{ui.nontext}}</string>
        </dict>
      </dict>
      <dict>
        <key>name</key>
        <string>Comment</string>
        <key>scope</key>
        <string>comment</string>
        <key>settings</key>
        <dict>
          <key>fontStyle</key>
          <string>italic</string>
          <key>foreground</key>
          <string>{{syn.comment}}</string>
        </dict>
      </dict>
      <dict>
        <key>name</key>
        <string>String, JSON value</string>
        <key>scope</key>
        <string>string, meta.structure.dictionary.value.json string.quoted.double.json</string>
        <key>settings</key>
        <dict>
          <key>foreground</key>
          <string>{{syn.string}}</string>
        </dict>
      </dict>
      <dict>
        <key>name</key>
        <string>Number</string>
        <key>scope</key>
        <string>constant.numeric</string>
        <key>settings</key>
        <dict>
          <key>foreground</key>
          <string>{{syn.number}}</string>
        </dict>
      </dict>
      <dict>
        <key>name</key>
        <string>Built-in constant, library variable</string>
        <key>scope</key>
        <string>constant.language, support.other.variable</string>
        <key>settings</key>
        <dict>
          <key>foreground</key>
          <string>{{syn.constant}}</string>
        </dict>
      </dict>
      <dict>
        <key>name</key>
        <string>Variable, user-defined constant, Ruby's @variable, tag attribute</string>
        <key>scope</key>
        <string>constant.character, constant.other, variable, variable.other.readwrite.instance, entity.other.attribute-name</string>
        <key>settings</key>
        <dict>
          <key>foreground</key>
          <string>{{syn.identifier}}</string>
        </dict>
      </dict>
      <dict>
        <key>name</key>
        <string>String interpolation, regular expressions</string>
        <key>scope</key>
        <string>constant.character.escaped, constant.character.escape, string source, string source.ruby, string.regexp</string>
        <key>settings</key>
        <dict>
          <key>foreground</key>
          <string>{{syn.regex}}</string>
        </dict>
      </dict>
      <dict>
        <key>name</key>
        <string>Keyword, JSON key</string>
        <key>scope</key>
        <string>keyword, meta.structure.dictionary.json string.quoted.double.json</string>
        <key>settings</key>
        <dict>
          <key>foreground</key>
          <string>{{syn.keyword}}</string>
        </dict>
      </dict>
      <dict>
        <key>name</key>
        <string>Storage</string>
        <key>scope</key>
        <string>storage, storage.type</string>
        <key>settings</key>
        <dict>
          <key>foreground</key>
          <string>{{syn.storage}}</string>
        </dict>
      </dict>
      <dict>
        <key>name</key>
        <string>Class name, inherited class, library class/type</string>
        <key>scope</key>
        <string>entity.name.class, entity.other.inherited-class, support.type, support.class</string>
        <key>settings</key>
        <dict>
          <key>foreground</key>
          <string>{{syn.type}}</string>
        </dict>
      </dict>
      <dict>
        <key>name</key>
        <string>Function name</string>
        <key>scope</key>
        <string>entity.name.function</string>
        <key>settings</key>
        <dict>
          <key>foreground</key>
          <string>{{syn.fun}}</string>
        </dict>
      </dict>
      <dict>
        <key>name</key>
        <string>Function argument</string>
        <key>scope</key>
        <string>variable.parameter</string>
        <key>settings</key>
        <dict>
          <key>foreground</key>
          <string>{{syn.parameter}}</string>
        </dict>
      </dict>
      <dict>
        <key>name</key>
        <string>Tag name, library function, library constant</string>
        <key>scope</key>
        <string>entity.name.tag, support.function, support.constant</string>
        <key>settings</key>
        <dict>
          <key>foreground</key>
          <string>{{syn.special1}}</string>
        </dict>
      </dict>
      <dict>
        <key>name</key>
        <string>Operator</string>
        <key>scope</key>
        <string>keyword.operator</string>
        <key>settings</key>
        <dict>
          <key>foreground</key>
          <string>{{syn.operator}}</string>
        </dict>
      </dict>
      <dict>
        <key>name</key>
        <string>Punctuation, JSON punctuation</string>
        <key>scope</key>
        <string>punctuation, punctuation.definition.string.begin.json - meta.structure.dictionary.value.json, punctuation.definition.string.end.json - meta.structure.dictionary.value.json</string>
        <key>settings</key>
        <dict>
          <key>foreground</key>
          <string>{{syn.punct}}</string>
        </dict>
      </dict>
      <dict>
        <key>name</key>
        <string>Preprocessor</string>
        <key>scope</key>
        <string>keyword.control.import, meta.preprocessor</string>
        <key>settings</key>
        <dict>
          <key>foreground</key>
          <string>{{syn.preproc}}</string>
        </dict>
      </dict>
      <dict>
        <key>name</key>
        <string>Invalid, escape characters</string>
        <key>scope</key>
        <string>invalid, constant.character.escape</string>
        <key>settings</key>
        <dict>
          <key>foreground</key>
          <string>{{syn.special3}}</string>
        </dict>
      </dict>
      <dict>
        <key>name</key>
        <string>Invalid deprecated</string>
        <key>scope</key>
        <string>invalid.deprecated</string>
        <key>settings</key>
        <dict>
          <key>foreground</key>
          <string>{{syn.deprecated}}</string>
        </dict>
      </dict>
      <dict>
        <key>name</key>
        <string>diff.header</string>
        <key>scope</key>
        <string>meta.diff, meta.diff.header</string>
        <key>settings</key>
        <dict>
          <key>foreground</key>
          <string>{{chrome.accent}}</string>
        </dict>
      </dict>
      <dict>
        <key>name</key>
        <string>diff.deleted</string>
        <key>scope</key>
        <string>markup.deleted</string>
        <key>settings</key>
        <dict>
          <key>background</key>
          <string>{{diff.delete}}</string>
        </dict>
      </dict>
      <dict>
        <key>name</key>
        <string>diff.inserted</string>
        <key>scope</key>
        <string>markup.inserted</string>
        <key>settings</key>
        <dict>
          <key>background</key>
          <string>{{diff.add}}</string>
        </dict>
      </dict>
      <dict>
        <key>name</key>
        <string>diff.changed</string>
        <key>scope</key>
        <string>markup.changed</string>
        <key>settings</key>
        <dict>
          <key>background</key>
          <string>{{diff.text}}</string>
        </dict>
      </dict>
      <dict>
        <key>name</key>
        <string>Find-in-files line number</string>
        <key>scope</key>
        <string>constant.numeric.line-number.find-in-files - match</string>
        <key>settings</key>
        <dict>
          <key>foreground</key>
          <string>{{ui.nontext}}</string>
        </dict>
      </dict>
      <dict>
        <key>name</key>
        <string>Filename</string>
        <key>scope</key>
        <string>entity.name.filename</string>
        <key>settings</key>
        <dict>
          <key>foreground</key>
          <string>{{ui.fg_dim}}</string>
        </dict>
      </dict>
      <dict>
        <key>name</key>
        <string>Error message</string>
        <key>scope</key>
        <string>message.error</string>
        <key>settings</key>
        <dict>
          <key>foreground</key>
          <string>{{diag.error}}</string>
        </dict>
      </dict>
    </array>
    <key>uuid</key>
    <string>592FC036-6BB7-4676-A2F5-2894D48C8E33</string>
    <key>colorSpaceName</key>
    <string>sRGB</string>
    <key>semanticClass</key>
    <string>theme.{{appearance}}.theme-switcher</string>
  </dict>
</plist>
