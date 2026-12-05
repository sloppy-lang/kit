# Kit

What Gooey programs are drawn with, apart from the language's own `std/gooey`, and the text an editor of code holds: a library project with no program of its own. Its packages are:

| Package | What it has |
|---|---|
| `kit/theme` | The look: the sizes, motion and pieces the tools are drawn with, from the Desktop kit page of the `sloppy-gooey` Paper file |
| `kit/buffer` | Text being edited: lines, selections and undo, with each line's colours kept up to date |
| `kit/highlight` | Colours for code, a line at a time: Sloppy, SQL, Markdown, C, shell, JSON and TOML |
| `kit/behave` | Behaviour apart from any look: a popup's opening and closing, a group's one Tab stop, and a size a handle drags |

A program names this folder in its own `sloppy.scoop`, as `deps: { kit: "../sloppy-kit" }`, and imports what it uses, as `import kit/theme { Panel }` and `import kit/behave`.

## Behaviours

A behaviour is what a piece does, kept apart from how it looks, so a piece with a look of its own still opens, closes and takes the keyboard as the rest do. Each keeps its state on the element with `kept()`, so it needs nothing of the program's; a program that wants to set it, as a tab strip's open tab, does through the handle.

| Name | What it does |
|---|---|
| `popup(key)` | Whether it's open and what opened it: `toggle(from: it)` opens it from a press, `trigger()` is what to `Anchored(to:)`, and `watch(box)`, called each frame it's drawn with its own box, closes it on Escape or a press outside it and outside what opened it. When the keyboard opened it, closing gives the focus back to what did. `from(it)` names what opens it each frame, so `show()` can open it from elsewhere, as a shortcut does, and `justOpened()` says when to move the focus into it |
| `split(key, start, least, most)` | A size a handle changes, as a sidebar's width: `size()`, and `handle(it, across, sign)` called with the handle's interaction, which drags it, takes the arrow keys by 16 while focused, Home and End to its ends, and sets the resize pointer. `follow(size)` keeps it at a size worked out from the window until the handle moves it |
| `roving(count, key)` | One Tab stop for a group, as a toolbar, a tab strip or a list: `item(i, key)` is each item's interaction, and only the current item can have the focus. The arrow keys move within it, `across` or down, Home and End go to its ends, and with `loop` it goes round. A click makes an item current |

Gooey takes no key for moving the focus: a program binds Tab to `focusNext` and Shift+Tab to `focusPrevious` where nothing else wants them.

The look's pieces are built on them where they act. `Overlay(modal: true)` is Gooey's: while one is open, `focusNext` and `focusPrevious` stay inside it, and `modalShown()` tells what's under it to take no keys.

- **`TabStrip`** is one Tab stop at the active tab, with the arrow keys picking the next and the one before. Its row is as wide as the room it's given, however wide the window was, so tabs that don't fit scroll from the first frame, and the active one is kept in view whenever that room changes.
- **`Menu`** is no wider than 360 points or the window, and its labels and key hints are cut with "…" to fit rather than widening it.
- **Tooltips** show at once when the pointer comes to something else just after one was showing, as along a toolbar, and `TooltipBeside(to: it.id, text:)` puts one below what it names, or above where there's no room, kept in the window.

## The look

The Paper page is the spec, and `kit/theme` is that spec in code, so a tool's code reads as layout and the look comes from here. Surfaces lighten as they rise: the ground under a bar or a window, a panel for what floats over it, and raised for a menu. There's one hover, `COLOR_GLOW`, and one selection, the hairline's fill, which also marks the visible workspace and a bar module whose popup is open. The current item in a list whose items come and go, such as the audio device, has a check mark rather than a fill. A level is white on a hairline track. Blue, `COLOR_FOCUS`, is only for progress, a focused file list's selection and an unread dot.

The colours are Gooey's palette. The kit's four new ones, `COLOR_EDGE`, `COLOR_SHEEN`, `COLOR_GLOW` and `COLOR_FOCUS`, are palette slots 12 to 15 rather than constants here, because a palette slot is what a theme can reach. A program's own slots start at 32, so dbui, which uses 0x20 to 0x4A, can use the kit without a clash, and a theme it sets changes the kit's colours along with its own.

| Name | What it is |
|---|---|
| `PANEL_RADIUS`, `MENU_RADIUS`, `CONTROL_RADIUS`, `SMALL_RADIUS`, `TRACK_RADIUS` | 12 for panels, 10 for menus, 6 for rows, buttons, fields and chips, 4 for keycaps and small tiles, and 2 for tracks |
| `CONTROL` | 28: the height of anything that can be pressed, and an icon button's side |
| `PANEL_PAD` | 12, inside a panel's edge |
| `PANEL_SHADOW`, `SHADOW_TOP`, `SHADOW_SIDE`, `SHADOW_BOTTOM` | A panel's shadow, 0 12 32 at half black, and how far it reaches up, to each side and down, which the surface under the panel needs room for |
| `panelMotion(key, shown)` | In: a fade and an 8 point slide over about 150 ms. Out: a fade over about 100 ms. A panel is declared while its `alpha` is above 0, and nothing wakes once it's still |
| `Panel(width, height, pad, padX, gap, direction, alignX, alignY, border, shadow)` | Something floating: the panel's fill, a 1px edge inside it, the sheen along its top, and the shadow. A critical notification's edge is red, and a group's front card has a smaller shadow |
| `ListRow(it, selected, disabled, height, padX, gap)` | A row, 28 tall: the hover, the selection, and neither while disabled |
| `BarChip(it, open, width, padX, gap)` | A module on a bar, 24 tall: filled while what it opens is open, and the hover |
| `IconButton(icon, kind, selected, disabled, glyph, name, interaction)` | A 28 square button with a 16 point icon, outlined (the sheen inside the edge) or a ghost, with the hover, a press and `selected` lit |
| `TextButton(label, kind, disabled, danger, interaction)` | The same with words, in the body's 13, red for `danger`. Every control shows the keyboard's focus as an edge in `COLOR_FOCUS` |
| `Level(fraction, dim, danger)` | White on a hairline track, 4 tall, faint when `dim` and red for `danger` |
| `LevelSlider(value, dim, disabled, name)` | A level that can be set, 28 tall, with a 14 point thumb |
| `BigNumber(value, unit, color, unitColor)` | A number at 20 in the mono face, with its unit after it at 12 on its baseline |
| `LauncherRow(lit, height)` | A row in a launcher, 44 tall or the answer's 64, with the hover's glow while it's the row Enter acts on |
| `OverlayThumb(list, width, name)` | A scrollbar that floats over a `VirtualList`'s right edge, 6 wide and 3 in, with no track. It can be dragged from where it's taken, a press beside it brings it there, and it's lit under the pointer and while held |
| `SmallIconButton(icon, name, interaction)` | A ghost button 20 square with a 14 point icon, for a card's corner, such as a notification's close |
| `CountChip(count)` | A count in mono 11 on the hairline's fill, 16 tall, as a group of notifications has |
| `rowFill(hovered, selected)` | What's behind a row, a chip or a bare control |
| `Menu<T>`, `openMenu(items, x, y)`, `MenuView(menu)`, `menu.keys()`, `menu.take()` | The menu, generic over what an item does. It opens at the pointer and has the keyboard while open, and one-level submenus open beside their row with a safe triangle. Picking only says which item, through `take`. It's raised, with the edge, the sheen and a 0 8 24 shadow, radius 10 |
| `MenuItem<T>`, `menuItem(label, action, hint, icon, image, enabled, danger)`, `menuRule()`, `submenu(label, items, icon)` | Its rows: 28 tall with a 14 icon or picture, a key at the right in mono 11, and red for what can't be taken back |
| `menuReach(items)` | How much room a menu takes with any submenu open: its own size, how far down a submenu reaches, and the widest submenu. It's for a menu on a surface of its own, as Goobar's tray has |
| `Switch(on, name, disabled)` | The switch, 32 by 18: white with the ground's knob at the right while on, a hairline track with a grey knob at the left while off. Returns whether it was clicked |
| `Tooltip(text)`, `tooltipWidth(text)`, `TOOLTIP_DELAY`, `TOOLTIP_HEIGHT`, `TOOLTIP_ROOM`, `TOOLTIP_SHADOW` | A name and nothing else: raised, radius 6, 4 by 8 inside the edge, 12 in the text colour and a 0 4 12 shadow, after half a second's rest, on a surface that takes no input |
| `Spinner(size, color)` | Lucide's loader arc, turning a twelfth of the way twelve times a second, asking for frames only while it's drawn |
| `WifiParts(dot, arc1, arc2, arc3, size)`, `WifiStrength(bars, size, lit, track)` | Wi-Fi's dot and arcs, each in its own colour: a strength of 1 to 4 lit over the rest as a track, or one arc lit while connecting |
| `TooltipAt(x, y, text, hint, hintColor)` | The same inside a window, at a point in it: a name with a key or a figure after it, on the raised fill with the edge, radius 6, 4 by 8 inside, 12 for the name and mono 11 for the hint (faint for a key, `hintColor` for a figure), and a 0 4 12 shadow, kept inside the window. Declare it last, over everything |
| `Rest`, `Rest.new()`, `rest.on(key, hovered, after)` | Whether the pointer has rested on something for `after` seconds (0.5 by default), one thing at a time, asking for a frame at the moment it will have |
| `TabStrip(strip, tabs, active, height, least, surface, ground)`, `Strip.new()`, `TabLabel { key, label, detail, icon, marks, count, unsaved, tip }`, `TabMark { color, icon }`, `TabAct` | In `tabs.slop`: dbui's tabs, generic over what a tab is, as the Files — Tabs and navigation board draws them. The strip is 36 tall (`TAB_STRIP`) on `surface` (the raised fill by default), 16 in at each side, with the tabs on its floor 8 apart, up to 200 wide and down to 96. Past that the row scrolls and a chevron lists them all. The active tab is filled with `ground`, its top corners rounded by 10, with a 10 by 10 concave `Flare` at each side of its foot, so it's one shape with what's under the strip. The others are their names, muted, with the kit's hover as a pill inset 4 by 2, and × in a 20 slot that's always there. A tool gives each tab a name and a key that stays with it, and can say more: a second line in mono (`detail`, as a folder or a connection, which makes the tabs `TAB_TALL` in a strip of `TAB_STRIP_TALL`), an `icon` for its kind, `marks` (dots or small icons in a colour, as production's red), a red `count`, an `unsaved` dot that the × takes over under the pointer, and a `tip` said under it after a rest. Names shorten in the middle. It hears back `Pick`, `Close`, `Move`, `Add`, `ShowAll` and `Menu` (a right click), and `strip.hovered` is the key of the tab under the pointer. What's in a tab is `TabContent(tab, look)` unless a trailing block draws something else, as `TabStrip(strip, tabs, active, height: h) { tab, look => ... }`: anything, between the tab's edge and its × slot, given how the tab is (`TabLook`: how active, eased, whether hovered, and its ink), while the strip keeps the fill, the corners, the ×, picking, dragging, scrolling, the keyboard and the tip Everything eases with the one ease and rests when it arrives: switching, a new tab growing and a closed one shrinking (`strip.closed(tab, at)`), widths when there are more or fewer tabs, and a drag's neighbours sliding aside. `strip.isMoving()` says whether it's still moving, and `strip.gone()` is for when it's not drawn |
| `Flare(right, on, surface, ground)`, `Glide.new(key, start)`, `glide.toward(target)` | The active tab's corner, as wide as `on` makes it, and a value that eases to its target with the same ease, jumping there with reduced motion or in a replay |

### For a whole tool

| Name | What it is |
|---|---|
| `Dialog(key, title, choices, cancel, subject, detail, width, start)`, `choice(label, action, primary, danger)` | A question that has to be answered first: a modal panel over a scrim, 420 wide or the window less 16 each side, with a wrapping title, `subject` on its own line shortened in the middle for a name, a wrapping `detail`, and its choices at the end. The keyboard starts on choice `start`; Tab and the arrow keys stay among them; Esc or a press on the scrim is `cancel` |
| `Select(name, options, selected, width)` | One of a few: a button showing the chosen option, with a list that drops below it, or above where there's no room, at least as wide. Up or Down on it opens it too, and in the list the keyboard starts on the chosen one. More than eight scroll |
| `ActionRow(row, actions, key, kind, gap)`, `Actions.new()`, `action(icon, name, action, hint, enabled, selected)` | Icon buttons, as many as fit the room the row's given; the rest go into a menu behind "More". One Tab stop, with the arrow keys along it, and each name a tooltip |
| `Splitter(split, name, across, sign)` | A one-point line between panes, seven wide to the pointer, lit while it's hovered or dragged and in the focus colour while the keyboard's on it |
| `placeColumns(columns, width, gap)`, `Column { key, least, most, grow, keep }`, `columnOf(placed, key)` | Columns sharing a width, for a table's header and rows alike: the least wanted (`keep`) go first until the rest fit at their least, and what's over is shared by `grow` up to each one's most |
| `TextActionRow(row, actions, room, key, kind, gap)`, `textAction(label, action, enabled, danger)`, `textButtonWidth(label)` | `ActionRow` for words: text buttons, as many as fit in `room`, the rest behind "More" |
| `HintCard(to, title, body, most)` | A tooltip for more than a name, beside a box: a mono title, a line each, then a wrapping body, as wide as it needs up to `most` or the window |
| `FieldFrame(focused, width, height)` | The box a text field sits in: the ground's fill, with the focus colour's edge while the field has the keyboard |
| `MenuPreviewPanel(menu, previews)`, `MenuPreview { label, text, note }`, `menuItemTop(items, i)`, `menu.subBox()`, `MENU_ROW` | A panel beside an open submenu with the first lines of what the lit item would give, as Copy as shows each format; and where a menu's rows and submenu are, for what's drawn beside them |
| `oneLine(text)` | A name as one line shows it: a line break as "⏎", a tab as a space, any other control character as "�" |
| `sizeClass(width)`, `windowClass()`, `NARROW_BELOW`, `WIDE_FROM` | `Narrow` below 760, `Medium` below 1100, and `Wide`: for when a side panel becomes a rail, or there's room for a second |

Type is Geist: 13 for the body, 12 for secondary text, 11 in tracked capitals for a label, and 15 medium for a title. Numbers are JetBrains Mono, at 20 or 32 when they're the point. Those are Gooey's `Font`s unchanged, so the kit doesn't name them.

Only what Goobar, its OSD, Splat, the notification daemon and the file explorer use is here. The menu came with the explorer, its mechanics lifted from dbui's. The kit's tabs are lifted from dbui too, and dbui keeps its own menu and tabs for now. The switch, the tooltip and the spinner came with Goobar's network, Bluetooth and tray. The progress bar and keycap on the page aren't in the kit yet: they'll come with the first tool that needs them. Gooey's own `Button`, `Slider` and the rest keep their look, which other programs' pictures depend on, so the kit has its own controls.

Splat is drawn with it too. Its goo theme is a palette for the kit (`setPalette`) and a rounder panel, in desktop-apps' `splat/src/theme.slop`.

## Text

`kit/buffer` and `kit/highlight` draw nothing: they're text being edited and its colours, for an editor of code. sloppy-editor and dbui both use them.

- **`kit/buffer`:** the text, with nothing about the screen. It's a list of lines, so an edit only rewrites its own line, and finding a line is one step however big the file is. Only a change in the number of lines moves anything, and then only a pointer per line. Undo keeps what each edit changed, not copies. A file where every line ends in CRLF is kept that way. In any other file, a `\r` stays in its line as part of the text, so saving doesn't change what wasn't edited.
- **`kit/highlight`:** colours, a line at a time. `buffer` keeps the state each line starts in, worked out only as far down as something asks. After an edit, it redoes lines only until a state comes out unchanged. So typing `/*` at the top of a file costs one pass, the first time something below needs it.

What `kit/highlight` has:

```text
highlightLine(line, state)   a line's tokens, and the state the next line starts in
highlight(text, state)       a whole text's tokens, including its line breaks, starting from START unless it's told otherwise
START                        the state a Sloppy text starts in
stateFor(path, firstLine)    the state a file with that name starts in, or None if it has no colours
```

A `Token` is a `kind`, a byte offset `at` and a `length`. Tokens cover every byte in order, whatever the text is, so half-typed code is never an error. `kind` is one of `Plain`, `Keyword`, `TypeName`, `FunctionName`, `Field`, `Text`, `Interpolation`, `Number`, `Character`, `Comment`, `Operator`, `Punctuation` or `Invalid`.

- **Names:** a word's kind is guessed from its neighbours, since there's no parser here. Anything starting with a capital is a type, including components and variants. `x: int` in a parameter list looks like a field.
- **SQL:** a `.sql { ... }` or `schema { ... }` block is coloured as SQL, the same as a `.sql` file, by `sql.slop`: keywords, types, strings, comments and dollar quotes, over as many lines as they take. A `}` inside one of those doesn't end the block, and `${...}` is Sloppy, however long it is.
- **Other languages:** `.sql`, `.md`, `.c` and `.h`, `.sh`, `.bash` and `.zsh`, `.json` and `.toml`, and, with no extension, a `#!` first line containing `sh`. There's no setting: the file name decides, and `sloppy.scoop` plays no part.

A language is one `Frame` its text starts in, plus a method on `Scanner` that `scanLine` calls until the line is used up. The method moves `at` along and reports what it passed with `emit`. Anything that continues past a line is another frame on top, so a state stays one thing to compare, and one line's work stays one line's work. Adding a language takes that frame, that method, a line in `scanLine`'s `match`, one in `stateFor`, and one in `tests/highlight/fuzz.slop`'s list. The languages are for colour and stop at what's useful to see: C doesn't know about a string continued over a line, and shell doesn't know what `$(...)` holds.

To see it in any terminal: `sloppy run tests/highlight/demo.slop FILE`.

`test.sh` compares every token boundary and class with the compiler's real lexer, on every `.slop` file in the pinned sloppy-lang, and they agree. `tests/highlight/known_differences.tsv` lists any file that doesn't, with the reason, and it's empty. Keywords that only mean something in one place, such as `component`, `test`, `as` and `where`, are names to the lexer and keywords here. A keyword used as a field is the other way around.

## Using it

In the tool's `sloppy.scoop`:

```
deps: { kit: "../sloppy-kit" }
```

and in a file that uses it:

```slop
import kit/theme { Panel, ListRow, panelMotion }
import kit/behave { popup }
```

`deps` isn't transitive, so a tool that also uses `desktop` names both. Only what's `pub` in a package listed under `exports` in this project's `sloppy.scoop` can be imported.

## Tests

It builds with the sloppy-lang commit that `sloppy.pin` names. `./compiler.sh` puts that commit in `.sloppy/` and builds its compiler, which the tests use: run it once, and again after moving the pin.

`./test.sh` runs, under ASan and UBSan and with no display, the test blocks of `kit/theme`, `kit/behave`, `kit/buffer` and `kit/highlight`, and:

- `buffer/tests.slop`: the text, undo and colours, including random edits against the same edits on a plain string, all undone and redone, with the colours compared to working them out afresh.
- `highlight/tests.slop`: every kind, half-typed code and what a state tells apart, real `schema` and `db.sql` blocks line by line, and what each language makes of a sample.
- `tests/highlight/compare.slop` and `tests/highlight/dump_tokens`: the comparison with the lexer, including every keyword the compiler knows, so a new one fails until `isKeyword` has it. `dump_tokens` imports the compiler's package and changes nothing in it.
- `tests/highlight/fuzz.slop`: files cut at random bytes with bits of syntax dropped in, plus noise, in every language. It checks that tokens cover every byte, that going a line at a time gives the same result, and that redoing only the lines after an edit matches starting over.
- `tests/behave_test.slop`, which drives each behaviour with the keyboard and the pointer
- `tests/theme_test.slop`, the tab strip and menu at sizes that don't fit
- `tests/kit_ui_test.slop`, the dialog, select, action row and splitter
- `tests/pieces_test.slop`, the columns, `oneLine` and size classes

`tests/highlight/perf.slop`, not part of `test.sh`, times the highlighter on a file.

noobtube's `examples/kit` draws each piece in the states and at the sizes that test it, as frames on its board.
