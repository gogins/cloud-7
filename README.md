# cloud-7

Michael Gogins

15 December 2026

[GNU Lesser General Public License, version 2.1](LICENSE)

[https://github.com/gogins/cloud-7](https://github.com/gogins/cloud-7)

cloud-7 is a static page for algorithmic composition. One page holds the piece list, the prompt, the editor, Csound 7, CsoundAC, Strudel, a shader canvas, a piano roll, MIDI, and a soundfile. The same page is served locally or from GitHub Pages, and the layout is the same on a computer and a phone.

## Getting Started

Open `cloud-7.html`. A local server sends `/` and `/index.html` there. GitHub Pages opens the same page from the site root.

The pieces root is the directory in Settings. It defaults to `~/cloud-7`. **Apply** writes the settings into local storage, and writes `cloud-7.json` with those settings except the API key. When local storage is empty, the page reads `cloud-7.json` and leaves the API key empty.

Each piece is a directory in that root. The current file is `<title>/<title>.csd`. **New** asks for a title and creates that file. **New version** copies the current text to `<title>.<number>.csd`, using the next higher number, and replaces `<title>.csd`. **Open** saves the chosen `.csd` as `<title>/<title>.csd`, and archives the current file first when that title is already there. **Save** writes the current file. **Save as** writes a new title. **Delete** records the action in the log.

Five pieces are carried in the page: Cloud Music No. 1, Parametric Lindenmayer, Droner, Cloud Music No. 14, and Trichord Space. A missing piece is copied into the root once. After that, the file on disk is the piece, and a new version replaces that file. If the current file is removed, the page copies the embedded text again. The prompt preamble in `cloud-7-preamble.md` follows the same rule.

Choose a piece, then **Play**. The button becomes **Pause** and resumes from there. **Stop** ends the performance, and the next **Play** starts from the beginning. **Record** writes `<title>.wav`. Play also writes `<title>.mid`. **MIDI** and **Soundfile** open those files with the helpers in Settings.

**Prompt** sends the preamble, the prompt, and the current piece to Claude. The API key is an Anthropic key and stays in local storage. **Send** archives the current file, replaces it with the reply, and opens the editor. **Undo** puts the newest numbered file back. The prompt editor wraps lines. Both the prompt and the piece editor have a **Speech** button that dictates into that editor.

**Help** shows this document. **About** shows the piece's `<CsLicense>` text, and is empty when that element is missing or blank.

## Menu

The menu is two rows, and both rows stay visible.

| Item | What it does |
| --- | --- |
| **Pieces** | Opens the piece list and the row New, New version, Open, Save, Save as, Delete |
| **Prompt** | Opens the prompt |
| **Edit** | Opens the piece editor, with Search and Replace |
| **Play** | Starts the piece in Csound. While it is playing, the button pauses and resumes |
| **Record** | Starts the piece and writes `<title>.wav` |
| **Stop** | Ends the performance |
| **MIDI** | Opens `<title>.mid` with the MIDI helper |
| **Soundfile** | Opens `<title>.wav` with the soundfile helper |
| **Controls** | Opens the dat.gui popup at the right of the first row |

| Item | What it does |
| --- | --- |
| **Score** | Opens the piano roll |
| **Strudel** | Opens the Strudel editor |
| **Log** | Opens the runtime messages. Play clears the log, then Csound's messages accumulate there |
| **Full screen** | Shows the display full screen |
| **Settings** | Opens the settings sidebar |
| **Help** | Opens this document |
| **About** | Opens the piece license |

Opening one of Prompt, Edit, Score, Strudel, Log, About, Help, Pieces, or Settings hides the other content overlays. Controls is a popup of its own. Play, Record, and Stop close the overlays.

## Overlays

The shader canvas sits behind the other overlays and does not take focus. The **Shader** checkbox in Controls shows or hides it.

**Pieces** is the list of current files, with no title of its own. **Settings** holds the root directory, the MIDI helper, the soundfile helper, the API key, **Prompt preamble**, and **Apply**. Prompt preamble edits `cloud-7-preamble.md`.

**Edit** and **Prompt** use the Ace editor in `deps/ace/`. **Strudel** uses `@strudel/repl`. Its pattern can play through Csound. **Score** is a piano-roll view of the `CsScore` notes, drawn with the Three.js copy in `deps/three/`. Drag to orbit, the wheel zooms, and the right button pans. A note belongs on the roll when every `i` statement uses p4 as a pitch-class (`8.00` is middle C) or every `i` statement uses p4 as a MIDI key.

## Inside a piece

`<CsLicense>` is the About text. These `<CsMeta>` elements are read from the current file:

| Element | Role |
| --- | --- |
| `shader`, `vertex` | Fragment and vertex sources for the shader canvas |
| `controls` | Rows for the Controls popup |
| `strudel` | The Strudel pattern |
| `score` | Code that replaces `CsScore` when Play starts |
| `prompt` | The prompt stored with the piece |
| `sample` | Reads the shader image and turns it into notes |
| `element` | A custom element and its script, for a piece with its own graphics |
| `before`, `after` | Hooks around Play |

A controls row is `folder Name`, a slider `name min max value`, a button `button method Label`, or a choice `choice name current option option`. Trichord Space draws on the shader canvas. Its commands stay on a bar across the top of that canvas, and each command has a tooltip. Selecting a chord plays it.

## Status bar

| Region | Content |
| --- | --- |
| Left | Title |
| Left | Last runtime message |
| Right | Time |
| Right | Stereo levels |

## Design

The page is one HTML file. Pieces stay ordinary files in the root, so the same directory can be edited from Cursor and from the page. dat.gui, `@strudel/repl`, and `@csound/browser` are loaded from the CDN on first use and then from the page cache. CsoundAC, PLSystem, Ace, and Three.js are the copies in `deps/`. Those dependency copies are left unchanged.
