# cloud-7

Michael Gogins

22 December 2026

[GNU Lesser General Public License, version 2.1](LICENSE)

[https://github.com/gogins/cloud-7](https://github.com/gogins/cloud-7)

cloud-7 is a static Web application for algorithmic music composition. One HTML page holds a list of pieces, a prompt editor, a Csound editor, Csound 7, CsoundAC, Strudel, a shader canvas, and a piano roll, along with commands for saving generated MIDI and soundfiles. The same page runs in a Web browser served either locally or from GitHub Pages, or in NW.js. The layout is the same on a computer and a phone.

cloud-7 can take dictation or typing for a prompt, send the prompt to a large language model, and return the result as a new version of a piece. This works on every platform. The model can write, run, and debug Csound, JavaScript, WebGL, and Strudel.

cloud-7 can also be used without artificial intelligence, like any other Csound front end.

Submit bug reports or suggestions to [https://github.com/gogins/cloud-7/issues](https://github.com/gogins/cloud-7/issues).

## Getting Started

Start by opening the page, then apply Settings, including the pieces store.

### 1. Open the page

Use one of these three ways.

#### GitHub Pages

Open [https://gogins.github.io/cloud-7/](https://gogins.github.io/cloud-7/) on a computer, a phone, or another device. On GitHub Pages, pieces are kept in the GitHub repository. See Store and synchronize pieces.

#### Local browser

To use cloud-7 in a browser on your own computer, install it in either of these ways:

* Clone [https://github.com/gogins/cloud-7](https://github.com/gogins/cloud-7) onto your computer.
* [Download the repository as a ZIP file](https://github.com/gogins/cloud-7/archive/refs/heads/main.zip) and unzip it.

Then, in the directory containing `cloud-7.html`, start:

```
python3 server.py
```

The page is at http://127.0.0.1:8765/. A local server sends `/` and `/index.html` there.

The browser uses `@csound/browser`. CsoundAC, Ace, Three.js, and the other page libraries load from `deps/`.

#### NW.js

NW.js runs the same `cloud-7.html` as a desktop window. When `csound.node` is available, cloud-7 uses native Csound 7. Native Csound can load opcode plugins and VST plugins. If `csound.node` is not found, the page falls back to `@csound/browser` and writes that in the log.

On a computer, open a terminal in the cloud-7 root directory, the directory that contains `package.json` and `cloud-7.html`, and start NW.js on the real path of that directory:

```
/Applications/nwjs.app/Contents/MacOS/nwjs "$(pwd -P)"
```

`package.json` opens `cloud-7.html` from that directory. `NODE_PATH` must include the directory that contains `csound.node`.

NW.js keeps its own settings copy in its application support directory. On a computer running macOS that file is `~/Library/Application Support/cloud-7/cloud-7-settings.json`. That window does not share IndexedDB with the browser or with GitHub Pages.

NW.js can use **Local** or **GitHub**. **Local** writes pieces, MIDI, and soundfiles in the cloud-7 directory from the page. **GitHub** uses the repository and token in Settings. `python3 server.py` is for **Local** in a browser.

### 2. Apply Settings

Open **Settings**. Fill in the fields that this session needs, then click **Apply**.

**Apply** writes the settings into IndexedDB on that device, and writes `cloud-7.json` with those settings except the API key and the GitHub token. The API key and the GitHub token stay in that IndexedDB copy. Paste them once on each device. The local page, `https://gogins.github.io/cloud-7/`, and NW.js keep separate copies. If the IndexedDB copy is missing, the page reads `cloud-7.json` and leaves the API key and the GitHub token empty. NW.js also reads and writes `cloud-7-settings.json` in its application support directory.

To use artificial intelligence, paste an Anthropic API key into **API key**. The page saves it in IndexedDB on that device and does not write it into `cloud-7.json`. NW.js also keeps that key in its own settings file. If the API key or GitHub token is empty after the first NW.js launch, paste them once in **Settings** and click **Apply**.

**Open MIDI with** and **Open soundfile with** name the helpers that the **MIDI** and **Soundfile** buttons use. **Prompt preamble** edits `cloud-7-preamble.md`.

### 3. Store and synchronize pieces

**Settings** has **Pieces store**: **Local** or **GitHub**. This choice is available in the browser and in NW.js. The piece list shows only the chosen store. Switching stores reloads the list. It does not copy pieces from one store to the other.

**Local** keeps each piece in the directory that serves the page, beside `cloud-7.html`. The current file is `<title>/<title>.csd`. Choose **Local**, then click **Apply**. In a browser, **Local** needs `python3 server.py`. In NW.js, the page writes that directory itself. GitHub Pages cannot write that directory.

**GitHub** keeps pieces in a GitHub repository. The public `gogins/cloud-7` repository is the application. The local page, GitHub Pages, and NW.js can all load and save pieces in the pieces repository.

Do this once:

1. On GitHub, create a private repository for the pieces. An empty repository is fine.
2. Open [https://github.com/settings/personal-access-tokens/new](https://github.com/settings/personal-access-tokens/new) and create a fine-grained personal access token.
3. Give the token access only to that private repository.
4. Set **Contents** to Read and write. GitHub adds **Metadata** Read with it.
5. Copy the token. GitHub shows it once. The token begins with `github_pat_`.
6. Open cloud-7, then **Settings**.
7. Set **Pieces store** to **GitHub**.
8. Enter the repository as `owner/name`.
9. Paste the token into **GitHub token**.
10. Click **Apply**. The token stays in IndexedDB on that device and is not written into `cloud-7.json`.

Do this on each device, including the phone:

1. Open the same cloud-7 page, either locally or at [https://gogins.github.io/cloud-7/](https://gogins.github.io/cloud-7/).
2. Open **Settings**.
3. Set **Pieces store** to **GitHub**.
4. Enter the same repository and the same token.
5. Click **Apply**.

To put a new piece on GitHub:

1. Open **Pieces**.
2. Click **New**.
3. Enter a title and click **Create**. The page writes `<title>/<title>.csd` to the repository.
4. Edit the piece, then click **Save**. **Save** updates that same file on GitHub.

There is no separate push command. **New**, **Save**, **New version**, **Open**, and **Delete** write to the repository. The other device shows the piece when the page loads, or when you open **Pieces**.

To share the pieces with another person, add that person as a collaborator on the private repository. That person then enters the same repository and a token that can write to it.

## Usage

Open the page. GitHub Pages opens it from the site root. NW.js opens the same file as an application window.

Each piece is a directory in the chosen store. The current file is `<title>/<title>.csd`. **New** asks for a title and creates that file. **New version** copies the current text to `<title>.<number>.csd`, using the next higher number, and replaces `<title>.csd`. **Open** saves the chosen `.csd` as `<title>/<title>.csd`, and archives the current file first when that title is already there. **Save** writes the current file. **Save as** writes a new title. **Delete** removes the selected piece's directory and everything in it, clears the editors, and refreshes the piece list.

The piece list shows the current files in the chosen store. Opening **Pieces**, applying settings, or loading the page reads that store again. A GitHub read reports the piece title, and the version number when the file is numbered, until the files arrive. While pieces are coming from GitHub, the status bar and the piece list name the piece being read and the repository, such as `gogins/cloud-7`. The prompt preamble in `cloud-7-preamble.md` is copied into place once if that file is missing. After that, the file is the preamble. If the file is removed, the page copies the embedded text again.

Choose a piece, then **Play**. The button becomes **Pause** and resumes from there. **Stop** ends the performance, and the next **Play** starts from the beginning. In the browser, Csound plays through Web Audio. In NW.js with `csound.node`, Csound plays through the native audio device, and the log says **Csound.node**. **Record** writes `<title>.wav`. **Play** also writes `<title>.mid`. **MIDI** and **Soundfile** open those files with the helpers in Settings.

**Prompt** sends the preamble, the prompt, and the current piece to Claude. The API key is an Anthropic key and stays in IndexedDB. **Send** archives the current file, replaces it with the reply, and opens the editor. **Undo** puts the newest numbered file back. The prompt editor wraps lines. Both the prompt and the piece editor have a **Speech** button that dictates into that editor.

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

The shader canvas sits behind the other overlays and does not take focus. Until a piece supplies its own shader, the canvas shows a moving green field so the overlay is visible. The **Shader** checkbox in Controls shows or hides it.

**Pieces** is the list of current files, with no title of its own. While GitHub is being read, that list names the piece being fetched, and the version number when the file is numbered. **Settings** holds **Pieces store**, the MIDI helper, the soundfile helper, the API key, the GitHub repository, the GitHub token, **Prompt preamble**, and **Apply**. The API key and the GitHub token stay in IndexedDB on that device. Prompt preamble edits `cloud-7-preamble.md`.

**Edit** and **Prompt** use the Ace editor in `deps/ace/`. **Strudel** uses `@strudel/repl`. Its pattern can play through Csound. **Score** is a piano-roll view of the `CsScore` notes, drawn with the Three.js copy in `deps/three/`. The roll is created when **Score** opens. Drag to orbit, the wheel zooms, and the right button pans. A note belongs on the roll when every `i` statement uses p4 as a pitch-class (`8.00` is middle C) or every `i` statement uses p4 as a MIDI key.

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
