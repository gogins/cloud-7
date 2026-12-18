# cloud-7

Michael Gogins

15 December 2026

[GNU Lesser General Public License, version 2.1](LICENSE)

[https://github.com/gogins/cloud-7](https://github.com/gogins/cloud-7)

cloud-7 is a static Web application for algorithmic music composition. One HTML page holds the piece list, a prompt editor, a Csound editor, the Csound 7 library, the CsoundAC library, Strudel, a shader canvas, and a piano roll, along with commands for saving generated MIDI and soundfiles. The same page is served locally or from GitHub Pages, and the layout is the same on a computer and a phone.

cloud-7 can take dictation or typing for a prompt, send the prompt to a large language model, and return the result as a new version of a piece. This works on every platform. The model can write, run, and debug Csound, JavaScript, WebGL, and Strudel.

Submit bug reports or suggestions to [https://github.com/gogins/cloud-7/issues](https://github.com/gogins/cloud-7/issues).

## Getting Started

### Remote

You can run cloud-7 at [https://gogins.github.io/cloud-7/](https://gogins.github.io/cloud-7/) on the MacBook and on the phone. Piece files stay on those devices. See File Synchronization.

### Local

To use cloud-7 on your own computer, install it in either of these ways:

* Clone [https://github.com/gogins/cloud-7](https://github.com/gogins/cloud-7) onto your computer.
* [Download the repository as a ZIP file](https://github.com/gogins/cloud-7/archive/refs/heads/main.zip) and unzip it.

Then, in the directory containing cloud-7.html, start:

```
python3 server.py
```

The page is at http://127.0.0.1:8765/. This server writes each piece into the pieces root. Make sure the fields in **Settings** are correct.

### Artificial Intelligence

You can use cloud-7 without using artificial intelligence at all. 

However, using AI adds enormous power. To use artificial intelligence, you need an Anthropic API account. Paste your API key into the API key field in **Settings**. The page saves it in your browser's local storage and does not write it into `cloud-7.json`.

### File Synchronization

GitHub Pages serves the page. The piece files are in the Dropbox folder `/cloud-7`. Chrome on Android cannot see the Dropbox app, so the page talks to Dropbox directly. Work on one piece on one device at a time.

1. On the Mac, that folder is `~/Dropbox/cloud-7`. Each piece is a directory, and the current file is `<title>/<title>.csd`.
2. Create a Dropbox app at [https://www.dropbox.com/developers/apps](https://www.dropbox.com/developers/apps). Choose Scoped access and Full Dropbox. Under Permissions, turn on `files.metadata.read`, `files.content.read`, and `files.content.write`.
3. In the app settings, add the redirect URI `https://gogins.github.io/cloud-7/cloud-7.html`.
4. On the phone, and on the Mac when you use the public page, open [https://gogins.github.io/cloud-7/cloud-7.html](https://gogins.github.io/cloud-7/cloud-7.html). In **Settings**, paste the App key, tap **Connect Dropbox**, and allow access. Do this once on each device.
5. **Open** lists the pieces in that Dropbox folder. **Save** writes the current file back. Dropbox updates the Mac.

## Usage

Open `cloud-7.html`. A local server sends `/` and `/index.html` there. GitHub Pages opens the same page from the site root.

The pieces root is the directory in Settings. It defaults to `~/cloud-7`. **Apply** writes your settings into local storage, and writes `cloud-7.json` with those settings except the API key. If your browser has no saved settings, the page reads `cloud-7.json` and leaves the API key empty.

Each piece is a directory in that root. The current file is `<title>/<title>.csd`. **New** asks for a title and creates that file. **New version** copies the current text to `<title>.<number>.csd`, using the next higher number, and replaces `<title>.csd`. **Open** saves the chosen `.csd` as `<title>/<title>.csd`, and archives the current file first when that title is already there. **Save** writes the current file. **Save as** writes a new title. **Delete** removes the selected piece's directory and everything in it, clears the editors, and refreshes the piece list.

Five pieces are carried in the page: Cloud Music No. 1, Parametric Lindenmayer, Droner, Cloud Music No. 14, and Trichord Space. A missing piece is copied into the root once. After that, the file on disk is the piece, and a new version replaces that file. If the current file is removed, the page copies the embedded text again. The prompt preamble in `cloud-7-preamble.md` follows the same rule.

Choose a piece, then **Play**. The button becomes **Pause** and resumes from there. **Stop** ends the performance, and the next **Play** starts from the beginning. **Record** writes `<title>.wav`. **Play** also writes `<title>.mid`. **MIDI** and **Soundfile** open those files with the helpers in Settings.

**Prompt** sends the preamble, the prompt, and the current piece to Claude. The API key is an Anthropic key and stays in local storage. **Send** archives the current file, replaces it with the reply, and opens the editor. **Undo** puts the newest numbered file back. The prompt editor wraps lines. Both the prompt and the piece editor have a **Speech** button that dictates into that editor.

**Help** and **About** show this document.

## Menu

The menu is two rows, and both rows stay visible.

| Item | What it does |
| --- | --- |
| **Pieces** | Opens the piece list and the commands New, New version, Open, Save, Save as, and Delete |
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
| **About** | Opens this document |

Opening one of Prompt, Edit, Score, Strudel, Log, About, Help, Pieces, or Settings hides the other content overlays. Controls is a popup of its own. Play, Record, and Stop close the overlays.

## Overlays

The shader canvas sits behind the other overlays and does not take focus. The **Shader** checkbox in Controls shows or hides it.

**Pieces** is the list of current files, with no title of its own. **Settings** holds the root directory, the MIDI helper, the soundfile helper, the API key, the Dropbox app key, **Connect Dropbox**, **Prompt preamble**, and **Apply**. The API key and the Dropbox connection stay in local storage. Prompt preamble edits `cloud-7-preamble.md`.

**Edit** and **Prompt** use the Ace editor in `deps/ace/`. **Strudel** uses `@strudel/repl`. Its pattern can play through Csound. **Score** is a piano-roll view of the `CsScore` notes, drawn with the Three.js copy in `deps/three/`. Drag to orbit, the wheel zooms, and the right button pans. A note belongs on the roll when every `i` statement uses p4 as a pitch-class (`8.00` is middle C) or every `i` statement uses p4 as a MIDI key.

## Inside a Piece

These `<CsMeta>` elements are read from the current file:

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

Additional `<CsMeta>` elements may be developed in the future.

## Status bar

| Region | Content |
| --- | --- |
| Left | Title |
| Left | Last runtime message |
| Right | Time |
| Right | Stereo levels |

