# cloud-7

Michael Gogins

15 December 2026

[GNU Lesser General Public License, version 2.1](LICENSE)

[https://github.com/gogins/cloud-7](https://github.com/gogins/cloud-7)

A static web app for algorithmic composition that integrates artificial intelligence, Csound 7, CsoundAC, Strudel, graphics shaders, and MIDI in one page with a menu bar, overlays, and a status bar. 

A **piece** is a Csound `.csd` file that embeds dependencies such as JavaScript, WebGL, AI prompts, and other assets for reproducible rendering to Web Audio, MIDI file, or soundfile.

Pieces are stored in the user’s local filesystem. There is one **root directory**, and each piece has its own subdirectory. The current piece file is `<title>.csd`, with no version number. The root is the directory in Settings, and it defaults to `~/cloud-7`. **New** asks for the title and creates `<title>.csd`. **New version** copies that file to `<title>.<number>.csd`, using the next higher number, and the new text replaces `<title>.csd` in the editor and on disk. **Open** saves the chosen `.csd` as `<title>/<title>.csd`. If that title is already there, the current file is copied to the next number first.

The same static page is served locally or from GitHub Pages, and it works the same way on every platform. Layout, menus, overlays, and editing do not change between desktop, smartphone, and similar devices. The prompt and the text editor each have a microphone button. Dictation uses the browser’s speech recognition and is written into that editor. Piece files are ordinary files, so any copy or sync tool can be used to work on the same piece from those platforms.

## Menu bar

Clicking a menu button may toggle visibility of the associated overlay. Opening a submenu hides the other submenus. The button stays highlighted while its submenu or overlay is open.

| Item | Behavior |
| --- | --- |
| **Pieces** | Toggles the pieces list and a sub-menu: New, New version, Open, Save, Save as, Delete. The list has no title. Loading the page reads `<title>.csd` for each piece in the root. Open saves the chosen `.csd` as that current file. Save writes the current file. New version copies it to the next `<title>.<number>.csd` and replaces `<title>.csd`. Delete records the action |
| **Prompt** | Toggles the prompt overlay. Send sends the natural-language prompt and the current piece to Claude. The reply is a complete `.csd`: the current file is copied to the next numbered name, and the reply replaces `<title>.csd` in the editor and on disk. Undo puts the previous current file back. The API key is an Anthropic key and stays in local storage |
| **Edit** | Toggles the text editor overlay |
| **Play/Pause, Record, Stop** | Icons on the main menu, in place of a Render submenu. Play starts the selected piece in Csound and shows the pause icon; pause resumes from Play. The log is cleared when a performance starts, then lists Csound's runtime messages. Stop ends the performance and a later Play starts it from the beginning. Play and Record also write `<title>.mid` from the score notes. **MIDI** opens that file with the helper from Settings |
| **Score** | Toggles the 3D piano roll. Just before Play, each `i` statement in `CsScore` is drawn when p4 is pch in every note, or a MIDI key in every note. Real-time notes are left off the roll. Drag to orbit, the wheel zooms, and a cursor tracks the performance |
| **Strudel** | Toggles the Strudel overlay |
| **Log** | Toggles runtime messages |
| **Full screen** | Follows Log. Toggles full screen for the shader canvas and score display |
| **Settings** | Sits at the right, before About. Toggles the settings overlay |
| **About** | Toggles about |
| **Controls** | Rightmost, after About. Toggles a dat.gui popup with a Shader checkbox |

## Overlays

- **Shader** stays on the bottom, never takes focus, and shows through Prompt, Edit, Score, Log, About, and Strudel.
- The active overlay is on top, takes focus, and hides the other content overlays. Pieces and Settings stay up and resize whatever else is open.
- **List of pieces** (left sidebar, folding out, no title). Pieces and Settings take their own width so Prompt, Edit, Score, Strudel, Log, and About stay fully visible beside them.
- **Prompt** (text editor, windowshade pulling down, with Send).
- **Text editor** and **Prompt** use Ace, the same editor as cloud-5, so large files stay responsive. Ace is the copy in `deps/ace/`. Each of those editors has a microphone button. Search and Replace sit to the left of their fields. Strudel, Prompt, Edit, and Log share one border and margin, and that border stays while the overlay is visible.
- **Score** is a 3D piano roll on the overlay canvas, the same kind of view as cloud-5, drawn just before Play. Time is one axis, pitch another, and instrument the third. Drag orbits the score, the wheel zooms, and the right button pans. A cursor sits on middle C and tracks the performance. An `i` statement is a note when p1 is the instrument, p2 the start in seconds, and p3 the duration in seconds. Every note uses p4 as pch (`8.00` is middle C), or every note uses p4 as a MIDI key. The roll shows that score from the moment Play starts. Three.js and TrackballControls are the copies in `deps/three/`.
- **Strudel**. The overlay holds a `strudel-editor`. Its code uses the same 13px monospace as the piece and prompt editors, and it starts at the top of the overlay. `strudel`, `csound`, and `CsoundAC` are properties of the page global scope. CsoundAC is loaded from `deps/` beside the page.
- **Settings** (right sidebar, folding out):
  - Root directory
  - Open MIDI with: helper
  - Open soundfile with: helper
  - API key (Anthropic, used by Send)
  - **Apply** writes every setting into local storage. `cloud-7.json` receives the same values except the API key. The page reads local storage. If that copy is gone, it reads `cloud-7.json` for the other settings and leaves the API key empty. The pieces root defaults to `~/cloud-7`.
- **Runtime messages** (Csound and other). The log fills the same area as the text editor.

## Status bar

| Region | Content |
| --- | --- |
| Left | Title |
| Left | Last runtime message |
| Right | Time |
| Right | Stereo levels |

## Changes from cloud-5

Rather than a toolkit with “addons,” cloud-7 should be a **fixed web app** with a flexible layout and some extensibility. What used to be addons are now **embedded in the** `.csd` **file** and applied to one or more overlays.

dat.gui, `@strudel/repl`, and `@csound/browser` are fetched from the CDN the first time and thereafter served from the page cache (`sw.js`). CsoundAC stays a same-origin copy in `deps/`, Ace stays a same-origin copy in `deps/ace/`, and Three.js with TrackballControls stays a same-origin copy in `deps/three/`. **No changes should be made to the code of dependencies**; if that results in a roadblock, identify it.

## Development milestones (proposed)

1. **Shell UI (first milestone)** — One static HTML page (+ CSS modeled on cloud-5) with menu bar, overlay chrome (empty panels), and status bar. No Csound yet. Served locally or from GitHub Pages, the page works the same way on every platform.
2. **Editor + filesystem** — Open/save `.csd` against a chosen root; piece list sidebar; New piece / New version / Delete; settings in `cloud-7.json` on the local filesystem.
3. **Csound 7 play** — `@csound/browser`: Play/Pause/Stop; runtime log; status time and levels.
4. **MIDI** — Companion `.mid` from score notes; download required; optional in-page preview; the same “Open MIDI with” helper on every platform, whether the page is served locally or from GitHub Pages.
5. **Prompt + AI** — Prompt overlay, Send, Undo, and an API key field are in the page. The key is an Anthropic key kept in local storage. Send replaces the current `.csd` with the model reply.
6. **Self-contained pieces** — Pack/unpack deps (`CsFileB` and conventions for JS, prompts, samples); Record to soundfile; the same “Open soundfile with” helper on every platform.
7. **Score + Strudel + Shader** — Wire overlays; piece-embedded scripts drive them instead of cloud-5-style addons.
8. **Polish** — Csound, CsoundAC, Strudel, voice input, and the dependency cache are in the page. Still to do: confirm the same behavior on every platform for local and GitHub Pages hosting.

## Weaknesses, complexity, and simplifications

**Weaknesses / risks**

- **Self-contained** `.csd` **for everything** (JS, WebGL, samples, prompts) is ambitious; large samples and CDN-cached deps blur “one file = reproducible.” Prefer: runnable core in the `.csd`, optional cache of engine libs in the app’s storage—not inside every piece.
- **CDN then filesystem cache** without patching deps is good, but version pinning, offline-first, and CSP/CORS will need an explicit policy (lockfile of URLs + hashes).
- **“Open with” helpers** always use the same download-and-open action in the page, on every platform and for both local and GitHub Pages hosting. What the operating system does with the file after that handoff is outside the page.
- **Shader as always-on background** plus many overlays can hurt phone performance and battery; allow a “shader off” or static backdrop.
- **Strudel + Csound + MIDI clocks** in one page is historically the hardest integration; keep them optional and start with Csound+MIDI only.
- **Dual editing (Cursor + web)** needs boring on-disk layout and no hidden IndexedDB-only state for the piece itself. The pieces root is the directory in `cloud-7.json`; the piece text stays in the `.csd`.

**Excessive complexity to avoid**

- Recreating cloud-5’s addon/plugin architecture.
- Owning a Strudel submodule / marshal-into-`dist` build (cloud-5 pattern).
- Patching vendored dependency source.
- PWA/Tauri in v1.
- Multiple floating editors before one solid Edit + Prompt path works.

**Simplifications**

- Milestone 1 = **one HTML file** (inline or adjacent CSS) as the UI skeleton—agreed.
- Fixed menu; overlays show/hide only—no dynamic addon loading.
- Piece format: directory containing `<title>/<title>.csd` for the current version, and `<title>.<number>.csd` for each earlier version, plus a `.mid` when MIDI is written. Opening a `.csd` writes that file into the root as the current version. Prompts live in `<CsMeta prompt>`.
- Dependencies: the service worker caches the CDN scripts after the first load. CsoundAC is the copy in `deps/`. Ace is the copy in `deps/ace/`. Three.js and TrackballControls are the copies in `deps/three/`.
- Voice input: the prompt and the text editor each have a microphone button. Dictation uses the browser’s speech recognition and is written into that editor.

**Other suggestions**

- Keep **Cursor and the web UI** on the same directory of piece files.
- Use stylesheet tokens/classes close to cloud-5 so existing users recognize the chrome, but drop toolkit/addon APIs.
- Keep **Play, Record, and Stop** on the main menu; that loop matters more than Score/Strudel/Shader for daily composing.
- Document one reference `.csd` that embeds a prompt + tiny sample via `CsFileB` and proves round-trip in `@csound/browser` before promising full embedding.

## Related

See also [SIMPLER.md](./SIMPLER.md) for the earlier feasibility notes (static hosting, API keys, Syncthing, `CsFileB`, no paid server).
