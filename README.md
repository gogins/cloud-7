# cloud-7

A static web app for algorithmic composition that integrates artificial intelligence, Csound 7, CsoundAC, Strudel, graphics shaders, and MIDI in one page with a menu bar, overlays, and a status bar. The design should use a stylesheet similar to that of cloud-5.

A **piece** is a Csound `.csd` file that embeds dependencies such as JavaScript, WebGL, AI prompts, and other assets for reproducible rendering to Web Audio, MIDI, or soundfile.

Pieces are stored in the user’s local filesystem. There is one **root directory**, and each piece has its own subdirectory. The piece file is named `<title>.<version>.csd`. The root is the directory in Settings, and it defaults to `~/cloud-7`. **New** asks for the title and starts at version 1 in the editor. Later versions use the next number, and the highest number is the current version. **Open** saves the chosen `.csd` into that root as `<title>/<title>.<version>.csd`. A new title starts at version 1. If that title is already there, the next number is used.

The same static page is served locally or from GitHub Pages, and it works the same way on every platform. Layout, menus, overlays, and editing do not change between desktop, smartphone, and similar devices. The prompt and the text editor each have a microphone button. Dictation uses the browser’s speech recognition and is written into that editor. Piece files are ordinary files, so any copy or sync tool can be used to work on the same piece from those platforms.

## Menu bar

Clicking a menu button may toggle visibility of the associated overlay. Opening a submenu hides the other submenus. The button stays highlighted while its submenu or overlay is open. Where the browser allows a shortcut, it is shown on the button: Option-Command-N New, Command-O Open, Command-S Save, Shift-Command-S Save as, Option-Command-V New version, Space Play/Pause, Escape and Command-period Stop, Command-comma Settings, Command-F Search, and Option-Command-F Replace. On other platforms Control stands in for Command and Alt for Option. Space and Escape keep their usual meaning while a text field is being edited.

| Item | Behavior |
| --- | --- |
| **Pieces** | Toggles the pieces list and a sub-menu: New, New version, Open, Save, Save as, Delete. The list has no title. Loading the page reads the current version of each piece in the root. Open saves the chosen `.csd` into that root. Save writes the current file. New version writes the next `<title>.<version>.csd` and keeps the earlier file. Delete records the action |
| **Prompt** | Toggles the prompt overlay. Send writes the prompt into `<CsMeta prompt>` of the open piece and saves the next `.csd` version. Earlier versions stay as they are. Send does not call a model yet |
| **Edit** | Toggles the text editor overlay |
| **Render** | Toggles a sub-menu bar: Play/Pause, Record, MIDI, Stop. Play starts the selected piece in Csound, pauses it, and starts it again after it stops. The log is cleared when a performance starts, then lists Csound's runtime messages. Stop ends the performance and a later Play starts it from the beginning. Record and MIDI update the status line |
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
  - **Apply** replaces `settings.json` on the local filesystem. Loading the page reads that file. The pieces root is the directory in that file, and it defaults to `~/cloud-7`.
- **Runtime messages** (Csound and other). The log fills the same area as the text editor.

## Status bar

| Region | Content |
| --- | --- |
| Left | Title |
| Left | Last runtime message |
| Right | Time |
| Right | Stereo levels |

## Changes from cloud-5

Rather than a toolkit with “addons,” cloud-7 should be a **fixed web app** with a flexible layout and some extensibility. What used to be addons are now **embedded in the `.csd` file** and applied to one or more overlays.

dat.gui, `@strudel/repl`, and `@csound/browser` are fetched from the CDN the first time and thereafter served from the page cache (`sw.js`). CsoundAC stays a same-origin copy in `deps/`, Ace stays a same-origin copy in `deps/ace/`, and Three.js with TrackballControls stays a same-origin copy in `deps/three/`. **No changes should be made to the code of dependencies**; if that results in a roadblock, identify it.

## Development milestones (proposed)

1. **Shell UI (first milestone)** — One static HTML page (+ CSS modeled on cloud-5) with menu bar, overlay chrome (empty panels), and status bar. No Csound yet. Served locally or from GitHub Pages, the page works the same way on every platform.
2. **Editor + filesystem** — Open/save `.csd` against a chosen root; piece list sidebar; New piece / New version / Delete; settings in `settings.json` on the local filesystem.
3. **Csound 7 play** — `@csound/browser`: Play/Pause/Stop; runtime log; status time and levels.
4. **MIDI** — Companion `.mid` from score notes; download required; optional in-page preview; the same “Open MIDI with” helper on every platform, whether the page is served locally or from GitHub Pages.
5. **Prompt + AI** — Prompt overlay and Send are in the page. Still to do: an API key in `settings.json`, and applying the model reply into the `.csd`.
6. **Self-contained pieces** — Pack/unpack deps (`CsFileB` and conventions for JS, prompts, samples); Record to soundfile; the same “Open soundfile with” helper on every platform.
7. **Score + Strudel + Shader** — Wire overlays; piece-embedded scripts drive them instead of cloud-5-style addons.
8. **Polish** — Csound, CsoundAC, Strudel, voice input, and the dependency cache are in the page. Still to do: confirm the same behavior on every platform for local and GitHub Pages hosting.

## Weaknesses, complexity, and simplifications

**Weaknesses / risks**

- **Self-contained `.csd` for everything** (JS, WebGL, samples, prompts) is ambitious; large samples and CDN-cached deps blur “one file = reproducible.” Prefer: runnable core in the `.csd`, optional cache of engine libs in the app’s storage—not inside every piece.
- **CDN then filesystem cache** without patching deps is good, but version pinning, offline-first, and CSP/CORS will need an explicit policy (lockfile of URLs + hashes).
- **“Open with” helpers** always use the same download-and-open action in the page, on every platform and for both local and GitHub Pages hosting. What the operating system does with the file after that handoff is outside the page.
- **Shader as always-on background** plus many overlays can hurt phone performance and battery; allow a “shader off” or static backdrop.
- **Strudel + Csound + MIDI clocks** in one page is historically the hardest integration; keep them optional and start with Csound+MIDI only.
- **Dual editing (Cursor + web)** needs boring on-disk layout and no hidden IndexedDB-only state for the piece itself. The pieces root is the directory in `settings.json`; the piece text stays in the `.csd`.

**Excessive complexity to avoid**

- Recreating cloud-5’s addon/plugin architecture.
- Owning a Strudel submodule / marshal-into-`dist` build (cloud-5 pattern).
- Patching vendored dependency source.
- PWA/Tauri in v1.
- Multiple floating editors before one solid Edit + Prompt path works.

**Simplifications**

- Milestone 1 = **one HTML file** (inline or adjacent CSS) as the UI skeleton—agreed.
- Fixed menu; overlays show/hide only—no dynamic addon loading.
- Piece format: directory containing `<title>/<title>.<version>.csd` (a new piece is `<title>.1.csd`), plus a `.mid` when MIDI is written. Opening a `.csd` writes that file into the root. Prompts live in `CsFileB` or `prompt.md` packed on export.
- Dependencies: the service worker caches the CDN scripts after the first load. CsoundAC is the copy in `deps/`. Ace is the copy in `deps/ace/`. Three.js and TrackballControls are the copies in `deps/three/`.
- Voice input: the prompt and the text editor each have a microphone button. Dictation uses the browser’s speech recognition and is written into that editor.

**Other suggestions**

- Keep **Cursor and the web UI** on the same directory of piece files.
- Use stylesheet tokens/classes close to cloud-5 so existing users recognize the chrome, but drop toolkit/addon APIs.
- Put **Play and MIDI** on the Render sub-menu early; that loop matters more than Score/Strudel/Shader for daily composing.
- Document one reference `.csd` that embeds a prompt + tiny sample via `CsFileB` and proves round-trip in `@csound/browser` before promising full embedding.

## Related

See also [SIMPLER.md](./SIMPLER.md) for the earlier feasibility notes (static hosting, API keys, Syncthing, `CsFileB`, no paid server).
