let trichordHost = null;
let canvas = null;

function csound_message_callback(text) {
  const host = trichordHost && trichordHost.cloud5_piece;
  if (host && host.log) host.log(String(text == null ? "" : text));
}

async function get_csound() {
  const host = trichordHost && trichordHost.cloud5_piece;
  const csound = globalThis.csound || (host ? host.csound : null);
  if (csound && typeof csound.ReadScore !== "function" && typeof csound.readScore === "function") {
    csound.ReadScore = function (text) { return csound.readScore(text); };
  }
  return csound;
}

async function sendScore(csound, event) {
  if (!csound || typeof csound.ReadScore !== "function") return;
  const sent = csound.ReadScore(event);
  if (sent && typeof sent.then === "function") await sent;
}

async function trichordScoreTime(csound) {
  const engine = csound || await get_csound();
  if (engine && engine.getScoreTime) {
    try {
      const now = Number(await engine.getScoreTime());
      if (Number.isFinite(now) && now >= 0) return now + 0.02;
    } catch (error) { /* The clock starts at zero. */ }
  }
  return 0.02;
}

function sprintf(format) {
  const args = Array.prototype.slice.call(arguments, 1);
  let index = 0;
  return String(format).replace(/%[-+0 #]*\d*(?:\.\d+)?[sdif]/g, function () {
    const value = args[index++];
    return value == null ? "" : String(value);
  });
}

function hsvToHex(h, s, v) {
  const sector = Math.floor(h * 6);
  const fraction = h * 6 - sector;
  const p = v * (1 - s);
  const q = v * (1 - fraction * s);
  const t = v * (1 - (1 - fraction) * s);
  const turn = sector % 6;
  const red = [v, q, p, p, t, v][turn];
  const green = [t, v, v, q, p, p][turn];
  const blue = [p, p, t, v, v, q][turn];
  const byte = function (channel) {
    return Math.round(Math.min(1, Math.max(0, channel)) * 255).toString(16).padStart(2, "0");
  };
  return "#" + byte(red) + byte(green) + byte(blue);
}

const tinycolor = {
  fromRatio(hsv) {
    const hex = hsvToHex(hsv.h || 0, hsv.s || 0, hsv.v || 0);
    return { toHexString() { return hex; } };
  }
};

function monospace_alert(message) {
  csound_message_callback(message);
}

        class ChordSpace {
            constructor(equivalence_class_, range_) {
                csound_message_callback("ChordSpace constructor: " + equivalence_class_ + ", " + range_ + "\n");
                this.equivalence_class = equivalence_class_;
                this.range = range_;
                this.chords = CsoundAC.allOfEquivalenceClass(3, this.equivalence_class, this.range, 1., 0., true);
            }
            contains(a) {
                let n = this.chords.size();
                for (let i = 0; i < n; i++) {
                    let b = this.chords.get(i);
                    if (a.equals(b)) {
                        return true;
                    }
                }
                return false;
            }
        };

        const pickPosition = { x: 0, y: 0 };

        function getCanvasRelativePosition(event) {
            const rect = canvas.getBoundingClientRect();
            return {
                x: (event.clientX - rect.left) * canvas.width / rect.width,
                y: (event.clientY - rect.top) * canvas.height / rect.height,
            };
        }

        function setPickPosition(event) {
            try {
                const pos = getCanvasRelativePosition(event);
                pickPosition.x = (pos.x / canvas.width) * 2 - 1;
                pickPosition.y = (pos.y / canvas.height) * -2 + 1;  // note we flip Y
            } catch (x) {
                csound_message_callback(x);
            }
        }

        function clearPickPosition() {
            // unlike the mouse which always has a position
            // if the user stops touching the screen we want
            // to stop picking. For now we just pick a value
            // unlikely to pick something
            pickPosition.x = -100000;
            pickPosition.y = -100000;
        }

        clearPickPosition();

        /**
         * Manages user interactions with the balls in the scene graph that represent 
         * chords. Chords are value types and balls are Three.js reference types.
         */
        class ChordSpaceController {
            constructor(view) {
                this.raycaster = new THREE.Raycaster();
                this.pickedObject = null;
                this.pickedObjectSavedColor = 0;
                this.view = view;
                /**
                 * Maps Three.js object ids to Chord instances.
                 */
                this.chords_for_balls = new Map();
                /**
                 * Maps Chord ids to Three.js object ids.
                 */
                this.balls_for_chords = new Map();
                /**
                 * OPT sector used for inversion.  Chords on shared sector facets
                 * belong to several sectors; reflection must use the same flat
                 * for both halves of an invert/invert pair.
                 */
                this.pickedSector = 0;
            }
            /**
             * Canonical OPT sector for a chord (lowest index among ties).
             */
            sector_for_chord(chord) {
                try {
                    const sectors = chord.opt_domain_sectors();
                    if (sectors != null) {
                        if (typeof sectors.size === 'function' && sectors.size() > 0) {
                            return sectors.get(0);
                        }
                        if (sectors.length > 0) {
                            return sectors[0];
                        }
                    }
                } catch (e) {
                    csound_message_callback("sector_for_chord: " + e.message + "\n");
                }
                for (let s = 0; s < chord.voices(); ++s) {
                    if (chord.is_in_rpt_sector_g(s, 12., 1.0) === true) {
                        return s;
                    }
                }
                return 0;
            }
            /**
             * Returns the chord associated with the object, or undefined if the chord 
             * does not exist.
             */
            chord_for_ball(object_) {
                if (object_ == null) {
                    return;
                }
                let id = object_.id;
                let chord = this.chords_for_balls.get(id);
                return chord;
            }
            /**
             * Returns the object associated with the chord, or undefined if the 
             * object does not exist.
             */
            ball_for_chord(chord) {
                if (chord == null) {
                    return;
                }
                // Use toString() (pitch-based) as the key, not name(), because
                // name() returns "" for any chord without a standard musical name,
                // causing all unnamed chords to alias the same map entry.
                let chord_id = chord.toString();
                let ball_id = this.balls_for_chords.get(chord_id);
                if (ball_id != null) {
                    return this.view.scene.getObjectById(ball_id);
                }
                // Exact string keys can miss after Rg; match by pitch equality.
                for (const [object_id, stored] of this.chords_for_balls.entries()) {
                    if (stored.equals(chord)) {
                        return this.view.scene.getObjectById(object_id);
                    }
                }
                return;
            }
            current_chord() {
                return this.chord_for_ball(this.pickedObject);
            }
            transpose(semitone) {
                let chord = this.current_chord();
                if (chord == null) {
                    return;
                }
                chord = chord.T(semitone).eOP();
                this.select_chord(chord);
            }
            invert() {
                let chord = this.current_chord();
                if (chord == null) {
                    return;
                }
                csound_message_callback(sprintf("invert: chord:      %s\n", chord.toString()));
                csound_message_callback(sprintf("invert: sector:     %d\n", this.pickedSector));
                // Rg maps to a cached RPg partner on the ET lattice (same as before).
                // Continuous R() can land off-lattice and miss every plotted ball.
                let reflection = chord.Rg(this.pickedSector, 1.0);
                reflection = reflection.eET(1.0);
                csound_message_callback(sprintf("invert: reflection: %s\n", reflection.toString()));
                // Keep pickedSector: facet chords may move to a different sector
                // after reflection, but involution requires the same flat.
                this.select_chord(reflection, false);
            } 
            nrr() {
                let chord = this.current_chord();
                if (chord == null) {
                    return;
                }
                chord = chord.nrR();
                this.select_chord(chord);
            }
            nrp() {
                let chord = this.current_chord();
                if (chord == null) {
                    return;
                }
                chord = chord.nrP();
                this.select_chord(chord);
            }
            nrl() {
                let chord = this.current_chord();
                if (chord == null) {
                    return;
                }
                chord = chord.nrL();
                this.select_chord(chord);
            }
            nrs() {
                let chord = this.current_chord();
                if (chord == null) {
                    return;
                }
                chord = chord.nrS();
                this.select_chord(chord);
            }
            nrn() {
                let chord = this.current_chord();
                if (chord == null) {
                    return;
                }
                chord = chord.nrN();
                this.select_chord(chord);
            }
            nrh() {
                let chord = this.current_chord();
                if (chord == null) {
                    return;
                }
                chord = chord.nrH();
                this.select_chord(chord);
            }
            nrd() {
                let chord = this.current_chord();
                if (chord == null) {
                    return;
                }
                chord = chord.nrD();
                this.select_chord(chord);
            }
            v1(semitone) {
                let chord = this.current_chord();
                if (chord == null) {
                    return;
                }
                chord = chord.move(0, semitone).eOP();
                this.select_chord(chord);
            }
            v2(semitone) {
                let chord = this.current_chord();
                if (chord == null) {
                    return;
                }
                chord = chord.move(1, semitone).eOP();
                this.select_chord(chord);
            }
            v3(semitone) {
                let chord = this.current_chord();
                if (chord == null) {
                    return;
                }
                chord = chord.move(2, semitone).eOP();
                this.select_chord(chord);
            }
            information() {
                let chord = this.current_chord();
                if (chord == null) {
                    return;
                }
                let text = chord.information();
                monospace_alert(text);
            }
            select_chord(chord, updateSector = true) {
                let ball = this.ball_for_chord(chord);
                // Note: "variable == null" is true if the variable is either undefined or null.
                if (ball == null) {
                    csound_message_callback(sprintf("select_chord: no ball for %s\n", chord.toString()));
                    return;
                }
                const mapped = this.chord_for_ball(ball);
                const selected = (mapped != null) ? mapped : chord;
                if (updateSector) {
                    this.pickedSector = this.sector_for_chord(selected);
                }
                this.select_ball(ball);
                this.view.on_picked_chord(selected);
            }
            select_ball(ball) {
                // Restore the state of a previoiusly picked chord.
                if (this.pickedObject !== null) {
                    this.pickedObject.material.emissive.setHex(this.pickedObjectSavedColor);
                    this.pickedObject.scale.set(1, 1, 1);
                    this.pickedObject.material.emissive.multiplyScalar(.5);
                }
                this.pickedObject = ball;
                // Save the state of the picked chord.
                this.pickedObjectSavedColor = this.pickedObject.material.emissive.getHex();
                this.pickedObject.scale.set(1.5, 1.5, 1.5);
                this.pickedObject.material.emissive.multiplyScalar(2.);
                this.view.render();
            }
            pick(normalizedPosition, scene, camera, time) {
                try {
                    // Cast a ray through the view frustum.
                    this.raycaster.setFromCamera(normalizedPosition, camera);
                    // Returns the list of the objects that the ray intersects.
                    const intersectedObjects = this.raycaster.intersectObjects(scene.children);
                    for (let i = 0; i < intersectedObjects.length; ++i) {
                        let picked_ = intersectedObjects[i].object;
                        // We are only interested in objects that have associated chords.
                        let chord = this.chord_for_ball(picked_);
                        if (chord == null) {
                            continue;
                        } else {
                            this.pickedSector = this.sector_for_chord(chord);
                            this.select_ball(picked_);
                            break;
                        }
                    }
                    return this.pickedObject;
                } catch (x) {
                    csound_message_callback("Exception in ChordSpaceController.pick:\n", x.message);
                    return null;
                }
            }
        }

        class ChordSpaceView {
            constructor(chord_space_) {
                this.chord_space = chord_space_
                this.score = null;
                this.canvas = null;
                this.context = null;
                this.scene = null;
                this.camera = null;
                this.renderer = null;
                this.controls = null;
                this.major = CsoundAC.chordForName("CM").normal_form();
                this.minor = CsoundAC.chordForName("Cm").normal_form();
                this.augmented = CsoundAC.chordForName("C+").normal_form();
                this.controller = new ChordSpaceController(this);
                this.current_chord = null;
                this.prior_chord = null;
            }
            async play_chord() {
                const host = trichordHost && trichordHost.cloud5_piece;
                let csound_ = host && typeof host.ensure_playing === "function" ? await host.ensure_playing() : await get_csound();
                if (csound_ && typeof csound_.ReadScore !== "function" && typeof csound_.readScore === "function") {
                    csound_.ReadScore = function (text) { return csound_.readScore(text); };
                }
                if (csound_ == null) {
                    return;
                }
                if (this.prior_chord !== null && this.current_chord && this.current_chord.equals(this.prior_chord)) {
                    return;
                }
                const time = await trichordScoreTime(csound_);
                const lines = [];
                if (this.prior_chord !== null) {
                    for (let voice = 0; voice < this.prior_chord.voices(); ++voice) {
                        const instrument = 1 + voice;
                        const key = 60 + this.prior_chord.getPitch(voice);
                        lines.push(sprintf("i %9.4f %9.4f %9.4f %9.4f %9.4f %9.4f %9.4f %9.4f \n", -instrument, time, 0, key, 60, 0, voice / 4, 0));
                    }
                }
                if (this.current_chord != null) {
                    for (let voice = 0; voice < this.current_chord.voices(); ++voice) {
                        const instrument = 1 + voice;
                        const key = 60 + this.current_chord.getPitch(voice);
                        lines.push(sprintf("i %9.4f %9.4f %9.4f %9.4f %9.4f %9.4f %9.4f %9.4f \n", instrument, time, -100, key, 60, 0, voice / 4, 0));
                    }
                }
                if (lines.length) await sendScore(csound_, lines.join(""));
            }
            render() {
                this.renderer.render(this.scene, this.camera);
            }
            on_picked_chord(new_chord) {
                this.render();
                this.prior_chord = this.current_chord;
                this.current_chord = new_chord;
                csound_message_callback("Prior chord:\n" + (this.prior_chord ? this.prior_chord.toString() : "None") + "\n");
                csound_message_callback("Picked chord:\n" + (this.current_chord ? this.current_chord.toString() : "None") + "\n");
                this.play_chord().catch((error) => {
                    csound_message_callback(error && error.message ? error.message : "The chord could not be played");
                });
            }
            prepareScene3D() {
                let canvas = this.canvas;
                canvas.width = canvas.clientWidth;
                canvas.height = canvas.clientHeight;
                this.scene = new THREE.Scene();
                let scene = this.scene;
                this.renderer = new THREE.WebGLRenderer({
                    canvas: this.canvas,
                    antialias: true
                });
                let renderer = this.renderer;
                renderer.setClearColor(0);
                renderer.sortObjects = false;
                renderer.setViewport(0, 0, canvas.clientWidth, canvas.clientHeight);
                renderer.setPixelRatio(canvas.devicePixelRatio);
                // Wire up the view controls to the camera.
                this.camera = new THREE.PerspectiveCamera(45, canvas.clientWidth / canvas.clientHeight, 1, 100000);
                let camera = this.camera;
                this.controls = new THREE.TrackballControls(camera, renderer.domElement);
                let controls = this.controls;
                controls.rotateSpeed = 1.0;
                controls.zoomSpeed = 1;
                controls.panSpeed = 1;
                controls.noZoom = false;
                controls.noPan = false;
                controls.staticMoving = true;
                controls.dynamicDampingFactor = 0.3;
                //controls.keys = [ 65, 83, 68 ];
                var chord_space_view = this;
                this.canvas.addEventListener("mousemove", function (e) {
                    chord_space_view.render3D();
                });
                this.canvas.addEventListener("mousedown", function (e) {
                    ///csound_message_callback(e.toString() + "\n");
                    clearPickPosition();
                    setPickPosition(e);
                    const picked = chord_space_view.controller.pick(pickPosition, chord_space_view.scene, chord_space_view.camera, 0);
                    let chord = chord_space_view.controller.chord_for_ball(picked);
                    if (chord == null) {
                        return;
                    } else {
                        chord_space_view.on_picked_chord(chord);
                    }
                });
                // Ensure that all sides are lighted.
                let light = new THREE.DirectionalLight(0xffffff, 3);
                light.position.set(-1, -2, 11).normalize();
                this.scene.add(light);
                let light2 = new THREE.DirectionalLight(0xffffff, 2);
                light2.position.set(2, 1, -22).normalize();
                this.scene.add(light2);
                var onResize = function () {
                    canvas.width = canvas.clientWidth;
                    canvas.height = canvas.clientHeight;
                    this.renderer.setViewport(0, 0, canvas.clientWidth, canvas.clientHeight);
                    this.camera.aspect = canvas.clientWidth / canvas.clientHeight;
                    this.controls.handleResize();
                    this.camera.updateProjectionMatrix();
                    this.renderer.render(this.scene, this.camera);
                };
                window.addEventListener('resize', onResize, false);
            }
            render3D() {
                this.controls.update();
                this.camera.updateProjectionMatrix();
                this.renderer.render(this.scene, this.camera);
            }
            plotChord3D(chord) {
                let hue;
                let saturation;
                let value;
                let normal_form = chord.normal_form();
                if (normal_form.equals(this.augmented)) {
                    hue = 0.;
                    saturation = 0.;
                    value = .75;
                } else if (normal_form.equals(this.major)) {
                    hue = 0.;
                    saturation = 1.;
                    value = 1.;
                } else if (normal_form.equals(this.minor)) {
                    hue = 240. / 360.;
                    saturation = 1.;
                    value = 1.;
                } else {
                    hue = (chord.getPitch(0) + chord.getPitch(1) * 2.0 + chord.getPitch(2)) / 44.0;
                    saturation = 1.0;
                    value = .2;
                }
                let color_ = tinycolor.fromRatio({ h: hue, s: saturation, v: value }).toHexString();
                let emissive_ = tinycolor.fromRatio({ h: hue, s: saturation, v: value / 3. }).toHexString();
                let specular_ = tinycolor.fromRatio({ h: hue, s: saturation / 2, v: value / 3. }).toHexString();
                let geometry = new THREE.SphereGeometry(0.125, 12, 12);
                let material = new THREE.MeshPhongMaterial({
                    specular: specular_,
                    color: color_, emissive: emissive_, side: THREE.DoubleSide
                });
                let ball = new THREE.Mesh(geometry, material);
                ball.position.x = chord.getPitch(0);
                ball.position.y = chord.getPitch(1);
                ball.position.z = chord.getPitch(2);
                this.scene.add(ball);
                // Use toString() (pitch-based) as the key so that every chord
                // gets its own unique entry regardless of whether it has a name.
                this.controller.balls_for_chords.set(chord.toString(), ball.id);
                this.controller.chords_for_balls.set(ball.id, chord);
                ///csound_message_callback("plotChord3D: normal_form: " + chord.normal_form().toString() + " chord: " + chord.name() + "\n");
            }
            lookAtFullScene3D() {
                let bounding_box = new THREE.Box3().setFromObject(this.scene);
                this.camera.lookAt(bounding_box.getCenter());
                this.camera.fov = 2.5 * Math.atan((bounding_box.getSize().x / (this.canvas.width / this.canvas.height)) / (2 * bounding_box.getSize().y)) * (180 / Math.PI);
                this.camera.position.copy(bounding_box.getCenter());
                this.camera.position.z = 1.125 * Math.min(bounding_box.getSize().x, bounding_box.getSize().y);
                this.camera.position.y = this.camera.position.x * 5;
                this.camera.position.x = this.camera.position.x * 4;
                this.controls.target.copy(bounding_box.getCenter());
                this.controls.update();
                this.camera.updateProjectionMatrix();
                this.renderer.render(this.scene, this.camera);
            }
            drawAxes() {
                let range = this.chord_space.range * 1.125;
                const material = new THREE.LineBasicMaterial({ color: "yellow", linewidth: 5 });
                const geometry = new THREE.Geometry();
                geometry.vertices.push(new THREE.Vector3(0, 0, 0), new THREE.Vector3(range, 0, 0), new THREE.Vector3(0, 0, 0), new THREE.Vector3(0, range, 0), new THREE.Vector3(0, 0, 0), new THREE.Vector3(0, 0, range));
                const line = new THREE.Line(geometry, material);
                this.scene.add(line);
                const center_material = new THREE.LineBasicMaterial({ color: "white", linewidth: 5 });
                const center_geometry = new THREE.Geometry();
                range = range * .4;
                center_geometry.vertices.push(new THREE.Vector3(0, 0, 0), new THREE.Vector3(range, range, range));
                const center_line = new THREE.Line(center_geometry, center_material);
                this.scene.add(center_line);
            }
            connect(origin, neighbor) {
                if (this.chord_space.contains(neighbor) === false) {
                    return;
                } else {
                    const material = new THREE.LineBasicMaterial({ color: "green", linewidth: 3, opacity: .25 });
                    const geometry = new THREE.Geometry();
                    geometry.vertices.push(new THREE.Vector3(origin.getPitch(0), origin.getPitch(1), origin.getPitch(2)), new THREE.Vector3(neighbor.getPitch(0), neighbor.getPitch(1), neighbor.getPitch(2)));
                    const line = new THREE.Line(geometry, material);
                    this.scene.add(line);
                }
            }
            drawConnections() {
                let n = this.chord_space.chords.size();
                for (let i = 0; i < n; i++) {
                    let chord = this.chord_space.chords.get(i);
                    this.connect(chord, chord.move(0, 1.).eP());
                    this.connect(chord, chord.move(1, 1.).eP());
                    this.connect(chord, chord.move(2, 1.).eP());
                    this.connect(chord, chord.move(0, -1.).eP());
                    this.connect(chord, chord.move(1, -1.).eP());
                    this.connect(chord, chord.move(2, -1.).eP());
                }
            }
            draw3D(canvas_) {
                this.canvas = canvas_;
                this.prepareScene3D(canvas_, this.chord_space);
                // Plot the chords.
                let n = this.chord_space.chords.size();
                for (var i = 0; i < n; i++) {
                    let chord = this.chord_space.chords.get(i);
                    this.plotChord3D(chord);
                }
                this.drawAxes();
                this.drawConnections();
                this.lookAtFullScene3D();
                return canvas;
            }
        };



class TrichordSpace extends Cloud5Element {
  connectedCallback() {
    trichordHost = this;
    this.usesShaderCanvas = true;
    this.style.pointerEvents = "none";
    this.style.background = "transparent";
    this._semitone = 1;
    this._equivalence = "OP";
    this._equivalenceButtons = {};
    this._onKey = (event) => {
      this._semitone = event.shiftKey ? -1 : 1;
    };
    window.addEventListener("keydown", this._onKey);
    window.addEventListener("keyup", this._onKey);
    const bar = document.createElement("div");
    bar.style.cssText = "display:flex;flex-wrap:wrap;align-items:center;pointer-events:auto;padding:2px 6px;";
    const commands = [
      ["OP", "Octave and permutational equivalence", () => this.draw("OP")],
      ["OPTg", "Octave, permutational, and transpositional equivalence", () => this.draw("OPTg")],
      ["OPTIg", "Octave, permutational, transpositional, and inversional equivalence", () => this.draw("OPTIg")],
      ["T", "Transpose the selected chord by one semitone. Shift reverses the direction.", () => this.command("transpose")],
      ["I", "Invert the selected chord", () => this.command("invert")],
      ["R", "Relative transformation", () => this.command("nrr")],
      ["P", "Parallel transformation", () => this.command("nrp")],
      ["L", "Leading-tone exchange", () => this.command("nrl")],
      ["S", "Slide transformation", () => this.command("nrs")],
      ["N", "Nebenverwandt transformation", () => this.command("nrn")],
      ["X", "Hexpole transformation", () => this.command("nrh")],
      ["D", "Transpose the selected chord down a perfect fifth", () => this.command("nrd")],
      ["1", "Move voice 1 by one semitone. Shift reverses the direction.", () => this.command("v1")],
      ["2", "Move voice 2 by one semitone. Shift reverses the direction.", () => this.command("v2")],
      ["3", "Move voice 3 by one semitone. Shift reverses the direction.", () => this.command("v3")],
      ["?", "Chord information", () => this.command("information")]
    ];
    for (const [label, tip, run] of commands) {
      const button = document.createElement("button");
      button.type = "button";
      button.className = "w3-btn w3-hover-text-light-green";
      button.textContent = label;
      button.title = tip;
      button.setAttribute("aria-label", tip);
      button.addEventListener("click", (event) => {
        event.preventDefault();
        event.stopPropagation();
        run();
      });
      bar.appendChild(button);
      if (label === "OP" || label === "OPTg" || label === "OPTIg") this._equivalenceButtons[label] = button;
    }
    this.appendChild(bar);
    this.markEquivalence();
    const start = async () => {
      if (!globalThis.CsoundAC && typeof createCsoundAC === "function") {
        globalThis.CsoundAC = await createCsoundAC();
      }
      if (!globalThis.CsoundAC || !globalThis.THREE) {
        csound_message_callback("Trichord space could not be drawn");
        return;
      }
      try {
        this.draw("OP");
      } catch (error) {
        try {
          this.draw("OP");
        } catch (again) {
          csound_message_callback(again && again.stack ? again.stack : "Trichord space could not be drawn");
        }
      }
    };
    start();
  }

  disconnectedCallback() {
    window.removeEventListener("keydown", this._onKey);
    window.removeEventListener("keyup", this._onKey);
  }

  markEquivalence() {
    for (const name of Object.keys(this._equivalenceButtons || {})) {
      this._equivalenceButtons[name].classList.toggle("is-on", name === this._equivalence);
    }
  }

  command(name) {
    const controller = this.view && this.view.controller;
    if (!controller || typeof controller[name] !== "function") return;
    if (name === "transpose" || name === "v1" || name === "v2" || name === "v3") controller[name](this._semitone);
    else controller[name]();
  }

  draw(value) {
    const host = this.cloud5_piece;
    if (!host || typeof host.replace_shader_canvas !== "function") return;
    this._equivalence = value || "OP";
    this.markEquivalence();
    let equivalence = "RP";
    if (value === "OPTg") equivalence = "RPTg";
    else if (value === "OPTIg") equivalence = "RPTIg";
    canvas = host.replace_shader_canvas();
    canvas.classList.add("is-open", "is-interactive");
    canvas.removeAttribute("inert");
    canvas.setAttribute("aria-hidden", "false");
    const space = new ChordSpace(equivalence, 12);
    this.view = new ChordSpaceView(space);
    canvas.width = Math.max(1, canvas.clientWidth);
    canvas.height = Math.max(1, canvas.clientHeight);
    this.view.draw3D(canvas);
    this.view.lookAtFullScene3D();
  }
}

customElements.define("trichord-space", TrichordSpace);
