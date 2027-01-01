# cloud-7

Michael Gogins

23 December 2026

[GNU Lesser General Public License, version 2.1](LICENSE)

[https://github.com/gogins/cloud-7](https://github.com/gogins/cloud-7)

cloud-7 is a static Web application for algorithmic music composition. One HTML page holds a list of pieces, a prompt editor, a Csound editor, Csound 7, CsoundAC, Strudel, a shader canvas, and a three-dimensional piano roll, along with commands for saving generated MIDI and soundfiles. The same page runs in a Web browser served either locally or from GitHub Pages, or in NW.js. The layout is the same on a computer or a phone.

cloud-7 can take dictation or typing for a prompt, send the prompt to a large language model, and return the result as a new version of a piece. This works on every platform. The model can write, run, and debug Csound, JavaScript, WebGL, and Strudel.

cloud-7 can also be used without artificial intelligence, like any other Csound front end.

Submit bug reports or suggestions to [https://github.com/gogins/cloud-7/issues](https://github.com/gogins/cloud-7/issues).

## Installation

### Local Files

A local Web server and NW.js both need the cloud-7 files on the computer.

1. Clone [https://github.com/gogins/cloud-7](https://github.com/gogins/cloud-7), or [download the repository as a ZIP file](https://github.com/gogins/cloud-7/archive/refs/heads/main.zip) and unzip it.
2. Keep `cloud-7.html`, `package.json`, `deps/`, and the other root files together. That directory is the cloud-7 root.

Choose one way to open cloud-7, then continue with Configuration.

### Web Server is GitHub Pages

1. Open [https://gogins.github.io/cloud-7.html](https://gogins.github.io/cloud-7.html) on a computer, a phone, or another device. The portal at [https://gogins.github.io/](https://gogins.github.io/) also opens cloud-7.
2. Continue with Configuration. On GitHub Pages, pieces are kept in a GitHub repository.

### Local Web Server

1. Install the files on a computer, as above.
2. In the cloud-7 root directory, start:

```
python3 server.py
```

3. Open [http://127.0.0.1:8765/](http://127.0.0.1:8765/). The server serves `index.html` at `/`.
4. Continue with Configuration.

The browser uses `@csound/browser`. CsoundAC, Ace, Three.js, and the other page libraries load from `deps/`. **Local** pieces need this server.

### NW.js

NW.js runs `cloud-7.html` as a desktop window. `package.json` in the cloud-7 root opens that file.

1. Install the files on a computer, as above.
2. Install [NW.js](https://nwjs.io/).
3. For native Csound, install Csound 7 and `csound.node`, then put the directory that contains `csound.node` on `NODE_PATH`. If `csound.node` is not found, cloud-7 uses `@csound/browser` and writes that in the log. Native Csound can load opcode plugins and VST plugins.
4. Open a terminal in the cloud-7 root directory.
5. Start NW.js on the real path of that directory. On macOS:

```
/Applications/nwjs.app/Contents/MacOS/nwjs "$(pwd -P)"
```

6. Continue with Configuration.

NW.js can use **Local** or **GitHub**. **Local** writes pieces, MIDI, and soundfiles in the cloud-7 root. NW.js keeps its own settings copy in `cloud-7-settings.json` in its application support directory. On a computer running macOS that file is `~/Library/Application Support/cloud-7/Default/cloud-7-settings.json`. That window does not share IndexedDB with the browser or with GitHub Pages.

## Configuration

Do this after the page is open. Repeat it on each device, because the local page, GitHub Pages, and NW.js keep separate settings copies.

1. Open **Settings**.
2. Set **Pieces store** to **Local** or **GitHub**.
3. If the store is **GitHub**, enter the repository as `owner/name` and paste the GitHub token. See GitHub store below.
4. To use artificial intelligence, paste an Anthropic API key into **API key**.
5. Set **Open MIDI with** and **Open soundfile with** to the helpers that the **MIDI** and **Soundfile** buttons should use.
6. If needed, open **Prompt preamble** and edit the preamble.
7. Click **Apply**.

**Apply** writes the settings into IndexedDB on that device, and writes `cloud-7.json` with those settings except the API key and the GitHub token. The API key and the GitHub token stay in that IndexedDB copy. If the IndexedDB copy is missing, the page reads `cloud-7.json` and leaves the API key and the GitHub token empty. NW.js also reads and writes `cloud-7-settings.json`.

The piece list shows only the chosen store. Switching stores reloads the list. It does not copy pieces from one store to the other.

### Local store

**Local** keeps each piece in the cloud-7 root, beside `cloud-7.html`. The current file is `<title>/<title>.csd`. Directories `deps`, `pieces`, and `attic` are not listed as pieces.

1. Set **Pieces store** to **Local**.
2. Click **Apply**.

In a browser, **Local** needs `python3 server.py`. In NW.js, the page writes that directory itself. GitHub Pages cannot write that directory.

### GitHub store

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

Do this on each later device, including the phone:

1. Open the same cloud-7 page, either locally or at [https://gogins.github.io/cloud-7.html](https://gogins.github.io/cloud-7.html).
2. Open **Settings**.
3. Set **Pieces store** to **GitHub**.
4. Enter the same repository and the same token.
5. Click **Apply**.

To share the pieces with another person, add that person as a collaborator on the private repository. That person then enters the same repository and a token that can write to it.

## Use

1. Open **Pieces** and choose a piece, or create one with **New**.
2. Edit the piece in **Edit**, or send a prompt from **Prompt**.
3. Click **Play** to hear it. **Play** also writes `<title>.mid`.
4. Click **Save** to keep the current text.

Each piece is a directory in the chosen store. The current file is `<title>/<title>.csd`. **New** asks for a title and creates that file. **New version** copies the current text to `<title>.<number>.csd`, using the next higher number, and replaces `<title>.csd`. **Open** saves the chosen `.csd` as `<title>/<title>.csd`, and archives the current file first when that title is already there. **Save** writes the current file. **Save as** writes a new title. **Delete** removes the selected piece's directory and everything in it, clears the editors, and refreshes the piece list.

To put a new piece in the chosen store:

1. Open **Pieces**.
2. Click **New**.
3. Enter a title and click **Create**. The page writes `<title>/<title>.csd`.
4. Edit the piece, then click **Save**.

There is no separate push command. **New**, **Save**, **New version**, **Open**, and **Delete** write to the chosen store. Another device using the same GitHub store shows the piece when the page loads, or when you open **Pieces**.

The piece list shows the current files in the chosen store. Opening **Pieces**, applying settings, or loading the page reads that store again. A GitHub read lists the piece files from the repository, then reads the opened piece. Numbered archives are read when **Undo** or a missing current file needs them. While GitHub is being read, the status bar and the piece list name the repository, such as `gogins/cloud-7`, and then the piece being opened. The prompt preamble in `cloud-7-preamble.md` is copied into place once if that file is missing. After that, the file is the preamble. If the file is removed, the page copies the embedded text again.

**Play** becomes **Pause** and resumes from there. **Stop** ends the performance, and the next **Play** starts from the beginning. The slider between the two menu bars shows the play position and can be moved to seek. Notes that began before the seek point are not heard. **Play** asks the phone to keep the screen on, and **Stop** releases that request. When the page becomes visible again, cloud-7 resumes the audio context. iPhone Safari still needs the screen to stay on; a wake lock is the page asking the phone not to sleep. When the piece has a `<CsMeta cloud7-score>` generator, Play, Record, and MIDI write the generated notes into `<CsScore>`, replacing whatever was there, and save the `.csd`. That saved score gets an `f 0` statement that keeps Csound running past the last notes, their releases, and the reverb tail, so the file can then be played with standalone Csound. Pieces do not need to compute that hold themselves. Live scores from a piece element are written into the performed `CsScore`. Strudel pieces, and pieces without a `<CsMeta cloud7-score>` element, keep their own duration, which may be indefinite. In the browser, Csound plays through Web Audio. In NW.js with `csound.node`, Csound plays through the native audio device, and the log says **Csound.node**. **Record** writes `<title>.wav`. **MIDI** and **Soundfile** open those files with the helpers in Settings.

**Prompt** sends the preamble, the prompt, and the current piece to Claude. The API key is an Anthropic key and stays in IndexedDB. **Send** first writes the prompt into `<CsMeta cloud7-prompt>` of the current `.csd` and saves that file, so the prompt can be recovered if the reply is not received. It then archives the current file, replaces it with the reply, and opens the editor. **Undo** puts the newest numbered file back. The prompt editor wraps lines. Both the prompt and the piece editor have a **Speech** button that dictates into that editor.

**Help** and **About** show this document.

## Menu

The menu is two rows, and both rows stay visible.

| Item | What it does |
| --- | --- |
| **Pieces** | Opens the piece list and the commands New, New version, Open, Save, Save as, and Delete |
| **Prompt** | Opens the prompt |
| **Edit** | Opens the piece editor, with Search and Replace |
| **Play** | Starts the piece in Csound. While it is playing, the button pauses and resumes. A generated or live score is written into `CsScore`. A `<CsMeta cloud7-score>` piece that is not a Strudel piece continues past the last notes and reverb tail. Play asks the phone to keep the screen on |
| **Record** | Starts the piece and writes `<title>.wav` |
| **Stop** | Ends the performance and releases the screen wake lock |
| **MIDI** | Opens `<title>.mid` with the MIDI helper |
| **Soundfile** | Opens `<title>.wav` with the soundfile helper |
| **Controls** | Opens the dat.gui popup at the right of the first row. Drag the left edge to make the popup wider so long channel names stay readable. **Save** writes the current control values and the current piece `.csd`. **Restore** puts back the last saved piece `.csd` and its control values |

| Item | What it does |
| --- | --- |
| **Score** | Opens the piano roll |
| **Strudel** | Opens the Strudel editor |
| **Log** | Opens the runtime messages. Play clears the log, then Csound's messages accumulate there |
| **Full screen** | Shows the display full screen |
| **Shader** | Shows or hides the shader canvas |
| **Settings** | Opens the settings sidebar |
| **Help** | Opens this document |
| **About** | Opens this document |

Opening one of Prompt, Edit, Score, Strudel, Log, About, Help, Pieces, or Settings hides the other content overlays. Controls is a popup of its own. Play, Record, and Stop close the overlays. The seek slider sits between the two menu bars.

## Overlays

The shader canvas sits behind the other overlays and does not take focus. Until a piece supplies its own shader, the canvas shows a moving green field so the overlay is visible. The **Shader** button on the lower menu shows or hides it.

**Pieces** is the list of current files, with no title of its own. While GitHub is being read, that list names the repository, and then the piece being opened. **Settings** holds **Pieces store**, the MIDI helper, the soundfile helper, the API key, the GitHub repository, the GitHub token, **Prompt preamble**, and **Apply**. The API key and the GitHub token stay in IndexedDB on that device. Prompt preamble edits `cloud-7-preamble.md`.

**Edit** and **Prompt** use the Ace editor in `deps/ace/`. **Strudel** uses `@strudel/repl`. Its pattern can play through Csound. **Score** is a piano-roll view of the `CsScore` notes, drawn with the Three.js copy in `deps/three/`. The roll is created when **Score** opens. Drag to orbit, the wheel zooms, and the right button pans. Double-click the roll to return immediately to the original fitted view. A note belongs on the roll when every `i` statement uses p4 as a pitch-class (`8.00` is middle C) or every `i` statement uses p4 as a MIDI key.

## Inside a Piece

These `<CsMeta cloud7-...>` elements are read from the current file:

| Element | Role |
| --- | --- |
| `cloud7-shader`, `cloud7-vertex` | Fragment and vertex sources for the shader canvas |
| `cloud7-controls` | Rows for the Controls popup. Save writes the current values into these rows and saves the piece. Restore puts back the last saved `.csd`. Opening the piece restores the saved values |
| `cloud7-strudel` | The Strudel pattern. Play does not add a finite performance hold |
| `cloud7-score` | Code that generates the score. Play, Record, and MIDI write that score into `CsScore`, replacing its previous contents, and save the piece. Unless the piece is also a Strudel piece, performance then continues past the last notes and reverb tail |
| `cloud7-score-realtime` | JavaScript that writes score events to the performing `csound` object during Play. It does not generate or replace `CsScore`. Play keeps Csound running so the performance can continue indefinitely |
| `cloud7-element` | A custom element and its script, for a piece with its own graphics. A live score from that element is written into the performed `CsScore` |
| `cloud7-prompt` | The prompt stored with the piece. **Send** writes it before the request goes out |
| `cloud7-sample` | Reads the shader image and turns it into notes |
| `cloud7-before`, `cloud7-after` | Hooks around Play |

A controls row is `folder Name`, a slider `name min max value`, a button `button method Label`, or a choice `choice name current option option`. Trichord Space draws on the shader canvas. Its commands stay on a bar across the top of that canvas, and each command has a tooltip. Selecting a chord plays it.

Additional `<CsMeta cloud7-...>` elements may be developed in the future.

## Status bar

| Region | Content |
| --- | --- |
| Left | Title |
| Left | Last runtime message |
| Right | Time |
| Right | Stereo levels |

## Tests

`tests/studio.html` opens cloud-7 and checks the piece list, editor, settings, and, for the Local store, Play and Stop. `node tests/run.mjs` runs that page in Chrome and in NW.js, once with Local pieces and once with GitHub pieces. GitHub tests read `CLOUD7_GITHUB_REPO` and `CLOUD7_GITHUB_TOKEN`, or the NW.js settings file. They list and open pieces. They do not Play a GitHub piece, because Play can write the generated score back to the repository.
