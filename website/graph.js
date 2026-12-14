/*
  Hintergrund der knowLinked-Seite: ein Wissensgraph im Zeitraffer, wie das
  Wiki einer Studentin der Sozialen Arbeit. Jeder Punkt ist ein Begriff, die
  Begriffe gehören zu Gruppen (Theorien, Methoden, Recht ...), und Punkte
  derselben Gruppe verbinden sich bevorzugt.

  Das erste Bild ist schon halb verbunden, der Rest wächst in rund neun
  Sekunden dazu. Danach kommt das Bild zur Ruhe und steht. Nur ab und zu
  leuchtet ein Knoten mit seinen Nachbarn kurz auf; dazwischen läuft keine
  Schleife, das schont den Akku.

  Mit Maus: Das Canvas nimmt keine Ereignisse an (pointer-events: none), die
  Position kommt deshalb vom Fenster. Nach dem Aufbau schiebt die Maus Punkte
  in ihrer Nähe ein Stück mit, die Kanten folgen. Die nächsten Punkte am
  Zeiger zeigen ihren Begriff, als Wort oder als [[Link]].
  Ohne Maus: Ein paar Begriffe stehen von selbst, fest, dort, wo der Schleier
  den Graphen frei lässt (--graph-frei und --graph-versatz in stil.css, auf
  schmalen Bildschirmen das Band --graph-band-oben bis --graph-band-unten).
  Wo am Seitenanfang ein Element mit data-graph-deckt über dem Graphen liegt
  (die Beispiel-Antwort), steht kein fester Begriff.

  Bei "prefers-reduced-motion: reduce" entsteht ein stehendes Bild mit diesen
  festen Begriffen, ohne Mausreaktion.
  Keine Abhängigkeiten, keine Netzwerkzugriffe.
*/
(function () {
  'use strict';

  const canvas = document.getElementById('graph');
  if (!canvas || !canvas.getContext) { return; }
  const ctx = canvas.getContext('2d');
  if (!ctx) { return; }

  const ruhig = window.matchMedia('(prefers-reduced-motion: reduce)');
  const hell = window.matchMedia('(prefers-color-scheme: light)');

  // Begriffe aus dem Studium der Sozialen Arbeit, freigegeben in CHG-003.
  // Nur Fachwörter, keine Personennamen, nichts, das nach einem echten Fall klingt.
  const GRUPPEN = [
    ['Lebensweltorientierung', 'Systemtheorie', 'Empowerment', 'Lebensbewältigung',
      'Capability Approach', 'Tripelmandat'],
    ['Einzelfallhilfe', 'Gruppenarbeit', 'Gruppendynamik', 'Gemeinwesenarbeit',
      'Case Management', 'Sozialraumorientierung', 'Beratung'],
    ['SGB I', 'SGB II', 'SGB III', 'SGB V', 'SGB VIII', 'SGB IX', 'SGB XI', 'SGB XII',
      'BGB', 'Grundgesetz', 'Familienrecht', 'Jugendstrafrecht', 'Kindeswohl',
      'Hilfeplan', 'Hilfen zur Erziehung', 'Inobhutnahme', 'Sozialdatenschutz',
      'Schweigepflicht', 'UN-Kinderrechtskonvention'],
    ['Leistungsträger', 'Kostenträger', 'Soziale Sicherung', 'Solidaritätsprinzip',
      'Subsidiaritätsprinzip', 'Freie Träger', 'Dritter Sektor', 'Jugendamt',
      'Sozialamt', 'Neues Steuerungsmodell'],
    ['Bindungstheorie', 'Resilienz', 'Sozialisation', 'Entwicklungsaufgaben',
      'Salutogenese', 'Lebenslanges Lernen'],
    ['Erstgespräch', 'Aktives Zuhören', 'Motivierende Gesprächsführung',
      'Nähe und Distanz'],
    ['Soziale Ungleichheit', 'Armut', 'Sozialstaat', 'Milieu', 'Inklusion',
      'Partizipation', 'Diversität'],
    ['Hilfen zur Erziehung', 'Behinderung und psychische Erkrankungen',
      'Erwachsenenbildung', 'Resozialisierung', 'Suchtkrankenhilfe',
      'Interkulturelle Soziale Arbeit', 'Jugendsozialarbeit',
      'Soziale Arbeit mit Familien', 'Schulsozialarbeit',
      'Integrierte Stadtentwicklung', 'Sozialberatung', 'Altern'],
    ['Propädeutik', 'Praxissemester', 'Hausarbeit', 'Klausur', 'Forschungsmethoden',
      'Berufsethik', 'Bachelorarbeit']
  ];
  // Ein Begriff, der in zwei Gruppen steht, ist ein einziger Punkt mit zwei Gruppen.
  const BEGRIFFE = (function () {
    const nachWort = {};
    const liste = [];
    GRUPPEN.forEach(function (woerter, g) {
      woerter.forEach(function (wort) {
        if (!nachWort[wort]) {
          nachWort[wort] = { wort: wort, gruppen: [] };
          liste.push(nachWort[wort]);
        }
        nachWort[wort].gruppen.push(g);
      });
    });
    return liste;
  })();

  const BILD_MS = 33;        // höchstens rund 30 Bilder pro Sekunde
  const AUFBAU_MS = 9000;    // so lange wächst der Rest nach dem ersten Bild
  const FEDER = 70;          // Wunschlänge einer Kante in Pixeln
  const REICHWEITE = 210;    // weiter entfernte Punkte verbinden sich nicht
  const FREMD = 3;           // so viel "weiter" wirkt ein Punkt einer anderen Gruppe
  const MAUS_RADIUS = 150;   // so weit reicht der Schub der Maus
  const MAUS_SCHUB = 0.16;
  const VERSATZ_MAX = 34;    // so weit lässt sich ein Punkt höchstens schieben
  const SCHILD_RADIUS = 130; // Punkte in diesem Umkreis zeigen ihren Begriff
  const SCHILD_MAX = 5;      // ... aber höchstens so viele
  const FEST_MAX = 5;        // feste Begriffe ohne Maus

  let breite = 0;
  let hoehe = 0;
  let punkte = [];
  let kanten = [];
  let zielPunkte = 0;
  let zielKanten = 0;
  let vorrat = [];           // Begriffe für die noch kommenden Punkte
  let orte = [];             // Mittelpunkt und Streuung je Gruppe
  let waerme = 0;
  let schrittMs = 140;
  let naechsterSchritt = 0;
  let naechsterPuls = 0;
  let letztesBild = 0;
  let bildId = 0;
  let fertigSeit = 0;        // Zeitpunkt, zu dem der Aufbau abgeschlossen war
  let pulsUhr = 0;
  let frei = Infinity;       // halbe Breite des verschleierten Bands, Infinity: keine freie Zone
  let versatz = 0;           // so weit liegt die Mitte des Bands rechts (+) oder links (-) der Fenstermitte
  let band = null;           // schmal: { y0, y1 }, der Streifen oben ohne Schleier, sonst null
  let decken = [];           // Flächen mit data-graph-deckt am Seitenanfang, { x0, x1, y0, y1 }
  let fest = [];             // Punkte mit festem Begriff
  let festGeprueft = false;  // nach dem Ausschwingen noch einmal geprüft?
  let maus = null;           // { x, y } am Fenster, null ohne Maus
  let mausDx = 0;
  let mausDy = 0;
  let farben = {
    punkt: '#999', kante: '#555', akzent: '#f0b860', schrift: '#ccc', link: '#f0b860',
    grund: '#15161c'
  };
  let schriftart = '500 12.5px sans-serif';

  function farbenLesen() {
    const stil = getComputedStyle(document.documentElement);
    const lies = function (name, ersatz) {
      return stil.getPropertyValue(name).trim() || ersatz;
    };
    farben = {
      punkt: lies('--graph-punkt', farben.punkt),
      kante: lies('--graph-kante', farben.kante),
      akzent: lies('--graph-akzent', farben.akzent),
      schrift: lies('--graph-schrift', farben.schrift),
      // Links in der Akzentfarbe für Text, sie ist auf Lesbarkeit geprüft
      link: lies('--akzent', farben.link),
      grund: lies('--grund', farben.grund)
    };
    schriftart = '500 12.5px ' + lies('--schrift', 'sans-serif');
    ctx.font = schriftart;
    for (let i = 0; i < punkte.length; i++) { textMessen(punkte[i]); }
  }

  // Die Zone ohne Schleier: links und rechts der Textspalte. stil.css nennt
  // die halbe Breite des verschleierten Bands in --graph-frei und in
  // --graph-versatz, wie weit seine Mitte neben der Fenstermitte liegt.
  // Auf schmalen Bildschirmen gibt es statt der Seiten ein Band oben auf der
  // Seite (--graph-band-oben, --graph-band-unten), in dem der Graph frei steht.
  function zoneLesen() {
    const stil = getComputedStyle(document.documentElement);
    const rem = parseFloat(stil.fontSize) || 16;
    const laenge = function (name) {
      const wert = stil.getPropertyValue(name).trim();
      const zahl = parseFloat(wert);
      if (isNaN(zahl)) { return NaN; }
      return /rem$/.test(wert) ? zahl * rem : zahl;
    };
    const halb = laenge('--graph-frei');
    frei = halb > 0 ? halb : Infinity;
    versatz = laenge('--graph-versatz') || 0;
    const oben = laenge('--graph-band-oben');
    const unten = laenge('--graph-band-unten');
    band = frei === Infinity && oben >= 0 && unten > oben ? { y0: oben, y1: unten } : null;
    // gemessen ab dem Seitenanfang, wie die Seite ohne Scrollen dasteht
    const sx = window.scrollX || 0;
    const sy = window.scrollY || 0;
    decken = [];
    Array.prototype.forEach.call(document.querySelectorAll('[data-graph-deckt]'), function (el) {
      const r = el.getBoundingClientRect();
      if (r.width > 0 && r.height > 0) {
        decken.push({ x0: r.left + sx, x1: r.right + sx, y0: r.top + sy, y1: r.bottom + sy });
      }
    });
  }

  function mitte() {
    return breite / 2 + versatz;
  }

  function groesseSetzen() {
    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    breite = window.innerWidth;
    hoehe = window.innerHeight;
    canvas.width = Math.round(breite * dpr);
    canvas.height = Math.round(hoehe * dpr);
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx.font = schriftart;
  }

  function mischen(liste) {
    for (let i = liste.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      const t = liste[i]; liste[i] = liste[j]; liste[j] = t;
    }
    return liste;
  }

  function gauss() {
    const u = 1 - Math.random();
    const v = Math.random();
    return Math.sqrt(-2 * Math.log(u)) * Math.cos(2 * Math.PI * v);
  }

  // Reihum je Gruppe einen Begriff, bis genug da sind: so kommen alle Gruppen
  // gleich oft vor, soweit sie Begriffe haben.
  function begriffeWaehlen(anzahl) {
    const toepfe = GRUPPEN.map(function (woerter) { return mischen(woerter.slice()); });
    const genommen = {};
    const wahl = [];
    let weiter = true;
    while (wahl.length < anzahl && weiter) {
      weiter = false;
      for (let g = 0; g < toepfe.length && wahl.length < anzahl; g++) {
        while (toepfe[g].length) {
          const wort = toepfe[g].pop();
          if (genommen[wort]) { continue; }
          genommen[wort] = true;
          wahl.push(BEGRIFFE.find(function (b) { return b.wort === wort; }));
          weiter = true;
          break;
        }
      }
    }
    return mischen(wahl);
  }

  // Jede Gruppe bekommt eine Zelle in einem Raster über den Bildschirm.
  // Zellen in der freien Zone kommen zuerst dran, damit dort Begriffe stehen.
  function orteSetzen() {
    const n = GRUPPEN.length;
    const spalten = Math.max(1, Math.round(Math.sqrt(n * breite / hoehe)));
    const zeilen = Math.ceil(n / spalten);
    const zb = breite / spalten;
    const zh = hoehe / zeilen;
    const zellen = [];
    for (let z = 0; z < zeilen; z++) {
      for (let s = 0; s < spalten; s++) {
        const x = (s + 0.5) * zb;
        const y = (z + 0.5) * zh;
        const liegtImBand = band !== null && y - zh / 2 < band.y1 && y + zh / 2 > band.y0;
        zellen.push({ x: x, y: y, frei: imFreien(x, x) || liegtImBand, los: Math.random() });
      }
    }
    zellen.sort(function (a, b) {
      return (b.frei - a.frei) || (a.los - b.los);
    });
    const streuung = 0.3 * Math.min(zb, zh);
    orte = [];
    for (let g = 0; g < n; g++) {
      const zelle = zellen[g];
      orte.push({
        x: zelle.x + (Math.random() - 0.5) * 0.3 * zb,
        y: zelle.y + (Math.random() - 0.5) * 0.3 * zh,
        streuung: streuung
      });
    }
  }

  function textMessen(p) {
    p.text = p.link ? '[[' + p.wort + ']]' : p.wort;
    p.textBreite = ctx.measureText(p.text).width;
  }

  function punktAnlegen(fertig) {
    const begriff = vorrat.pop();
    if (!begriff) { zielPunkte = punkte.length; return; }
    let ox = 0;
    let oy = 0;
    begriff.gruppen.forEach(function (g) { ox += orte[g].x; oy += orte[g].y; });
    ox /= begriff.gruppen.length;
    oy /= begriff.gruppen.length;
    const s = orte[begriff.gruppen[0]].streuung;
    const x = Math.min(Math.max(ox + gauss() * s, 20), breite - 20);
    const y = Math.min(Math.max(oy + gauss() * s, 20), hoehe - 20);
    const p = {
      x: x, y: y, hx: x, hy: y, vx: 0, vy: 0,
      ox: 0, oy: 0, ovx: 0, ovy: 0,
      grad: 0, radius: 2.2, alter: fertig ? 1 : 0, glut: 0,
      phase: Math.random() * Math.PI * 2,
      nachbarn: [],
      wort: begriff.wort, gruppen: begriff.gruppen,
      link: Math.random() < 0.45, schild: 0, schildZiel: 0
    };
    textMessen(p);
    punkte.push(p);
  }

  function gemeinsam(a, b) {
    for (let i = 0; i < a.gruppen.length; i++) {
      if (b.gruppen.indexOf(a.gruppen[i]) !== -1) { return true; }
    }
    return false;
  }

  // Eine neue Kante: von einem Punkt mit wenigen Kanten zum nächsten noch
  // nicht verbundenen in seiner Nähe, bevorzugt aus derselben Gruppe. Gut
  // vernetzte Punkte ziehen etwas stärker an, so entstehen mehrere kleine
  // Knotenpunkte statt eines großen.
  function kanteAnlegen(fertig) {
    if (punkte.length < 2) { return; }
    let a = Math.floor(Math.random() * punkte.length);
    for (let versuch = 0; versuch < 2; versuch++) {
      const anderer = Math.floor(Math.random() * punkte.length);
      if (punkte[anderer].grad < punkte[a].grad) { a = anderer; }
    }
    const pa = punkte[a];
    let bester = -1;
    let besterWert = Infinity;
    for (let i = 0; i < punkte.length; i++) {
      const pb = punkte[i];
      if (i === a || pb.grad >= 7 || pa.nachbarn.indexOf(i) !== -1) { continue; }
      const dx = pb.x - pa.x;
      const dy = pb.y - pa.y;
      const abstand = Math.sqrt(dx * dx + dy * dy);
      if (abstand > REICHWEITE) { continue; }
      const wert = abstand / (1 + 0.22 * pb.grad) * (gemeinsam(pa, pb) ? 1 : FREMD);
      if (wert < besterWert) { besterWert = wert; bester = i; }
    }
    if (bester === -1) {
      // niemand in Reichweite: diese Kante entfällt
      zielKanten--;
      return;
    }
    const pb = punkte[bester];
    pa.nachbarn.push(bester);
    pb.nachbarn.push(a);
    pa.grad++;
    pb.grad++;
    kanten.push({ a: a, b: bester, weg: fertig ? 1 : 0, glut: fertig ? 0 : 1 });
    if (!fertig) { pa.glut = 1; }
    waerme = Math.max(waerme, 0.7);
  }

  function aufbauFertig() {
    return punkte.length >= zielPunkte && kanten.length >= zielKanten;
  }

  function schritt(fertig) {
    const fehltPunkt = punkte.length < zielPunkte;
    const fehltKante = kanten.length < zielKanten;
    if (fehltPunkt && (fertig || !fehltKante || Math.random() < 0.55)) {
      punktAnlegen(fertig);
    } else if (fehltKante) {
      kanteAnlegen(fertig);
    }
  }

  function kraefte() {
    const n = punkte.length;
    for (let i = 0; i < n; i++) {
      const p = punkte[i];
      // sanft zurück zum Ausgangsort, damit der Graph den Bildschirm füllt
      p.vx += (p.hx - p.x) * 0.006 * waerme;
      p.vy += (p.hy - p.y) * 0.006 * waerme;
      for (let j = i + 1; j < n; j++) {
        const q = punkte[j];
        const dx = q.x - p.x;
        const dy = q.y - p.y;
        const d2 = dx * dx + dy * dy + 0.01;
        if (d2 > 26000) { continue; }
        const f = Math.min(260 / d2, 0.9) * waerme;
        const d = Math.sqrt(d2);
        const fx = dx / d * f;
        const fy = dy / d * f;
        p.vx -= fx; p.vy -= fy;
        q.vx += fx; q.vy += fy;
      }
    }
    for (let k = 0; k < kanten.length; k++) {
      const kante = kanten[k];
      const p = punkte[kante.a];
      const q = punkte[kante.b];
      const dx = q.x - p.x;
      const dy = q.y - p.y;
      const d = Math.sqrt(dx * dx + dy * dy) + 0.01;
      const f = (d - FEDER) * 0.008 * waerme * kante.weg;
      const fx = dx / d * f;
      const fy = dy / d * f;
      p.vx += fx; p.vy += fy;
      q.vx -= fx; q.vy -= fy;
    }
    for (let i = 0; i < n; i++) {
      const p = punkte[i];
      p.vx *= 0.84;
      p.vy *= 0.84;
      p.x = Math.min(Math.max(p.x + p.vx, 8), breite - 8);
      p.y = Math.min(Math.max(p.y + p.vy, 8), hoehe - 8);
    }
    waerme *= 0.988;
    if (waerme < 0.02) { waerme = 0; }
  }

  // Die Maus schiebt Punkte in ihrer Nähe in ihre Richtung mit, Nachbarn
  // schwächer. Das ist ein Versatz zur Ruhelage, eine Feder holt ihn zurück.
  function mausKraefte() {
    const n = punkte.length;
    if (maus && (mausDx || mausDy)) {
      const schub = new Array(n).fill(0);
      for (let i = 0; i < n; i++) {
        const p = punkte[i];
        const dx = p.x + p.ox - maus.x;
        const dy = p.y + p.oy - maus.y;
        const d = Math.sqrt(dx * dx + dy * dy);
        if (d < MAUS_RADIUS) {
          const anteil = 1 - d / MAUS_RADIUS;
          schub[i] = Math.max(schub[i], anteil * anteil);
          for (let k = 0; k < p.nachbarn.length; k++) {
            const j = p.nachbarn[k];
            schub[j] = Math.max(schub[j], anteil * anteil * 0.4);
          }
        }
      }
      for (let i = 0; i < n; i++) {
        if (!schub[i]) { continue; }
        punkte[i].ovx += mausDx * MAUS_SCHUB * schub[i];
        punkte[i].ovy += mausDy * MAUS_SCHUB * schub[i];
      }
    }
    mausDx = 0;
    mausDy = 0;
    for (let i = 0; i < n; i++) {
      const p = punkte[i];
      p.ovx = (p.ovx - p.ox * 0.06) * 0.82;
      p.ovy = (p.ovy - p.oy * 0.06) * 0.82;
      p.ox += p.ovx;
      p.oy += p.ovy;
      const weit = Math.sqrt(p.ox * p.ox + p.oy * p.oy);
      if (weit > VERSATZ_MAX) {
        p.ox *= VERSATZ_MAX / weit;
        p.oy *= VERSATZ_MAX / weit;
      }
      if (Math.abs(p.ox) + Math.abs(p.oy) + Math.abs(p.ovx) + Math.abs(p.ovy) < 0.05) {
        p.ox = 0; p.oy = 0; p.ovx = 0; p.ovy = 0;
      }
    }
  }

  function puls() {
    // einen gut vernetzten Knoten samt Nachbarn kurz aufleuchten lassen
    let wahl = -1;
    for (let versuch = 0; versuch < 6; versuch++) {
      const i = Math.floor(Math.random() * punkte.length);
      if (wahl === -1 || punkte[i].grad > punkte[wahl].grad) { wahl = i; }
    }
    if (wahl === -1) { return; }
    punkte[wahl].glut = 1;
    for (let k = 0; k < kanten.length; k++) {
      const kante = kanten[k];
      if (kante.a === wahl || kante.b === wahl) {
        kante.glut = 1;
        punkte[kante.a === wahl ? kante.b : kante.a].glut = 0.8;
      }
    }
  }

  // Wo steht die Beschriftung eines Punkts? Links der Mitte links vom Punkt,
  // rechts der Mitte rechts davon, damit sie vom Text weg zeigt; passt sie
  // dort nicht auf den Bildschirm, auf der anderen Seite.
  function schildOrt(p, x, y) {
    const abstand = p.radius + 6;
    const links = x < mitte()
      ? x - abstand - p.textBreite >= 6
      : x + abstand + p.textBreite > breite - 6;
    const x0 = links ? x - abstand - p.textBreite : x + abstand;
    return { x0: x0, x1: x0 + p.textBreite, y0: y - 9, y1: y + 9, links: links };
  }

  function ueberlappt(b, boxen, luftX, luftY) {
    return boxen.some(function (o) {
      return b.x0 < o.x1 + luftX && b.x1 > o.x0 - luftX && b.y0 < o.y1 + luftY && b.y1 > o.y0 - luftY;
    });
  }

  function imFreien(x0, x1) {
    return x1 < mitte() - frei || x0 > mitte() + frei;
  }

  function imBand(y0, y1) {
    return band !== null && y0 >= band.y0 && y1 <= band.y1;
  }

  // Feste Begriffe ohne Maus: gut vernetzte Punkte in der freien Zone,
  // möglichst aus verschiedenen Gruppen, ohne Überlappung.
  // behalten: die bisherigen festen Begriffe bleiben, solange sie noch
  // passen (nach dem Ausschwingen kann einer aus der Zone gerutscht sein)
  function festeWaehlen(behalten) {
    const vorher = behalten ? fest : [];
    fest = [];
    if (frei === Infinity && band === null) { return; }
    const kandidaten = [];
    for (let i = 0; i < punkte.length; i++) {
      const p = punkte[i];
      const ort = schildOrt(p, p.x, p.y);
      if (ort.y0 < 6 || ort.y1 > hoehe - 6) { continue; }
      if (band !== null) {
        if (!imBand(ort.y0 - 4, ort.y1 + 4)) { continue; }
      } else if (!imFreien(Math.min(ort.x0, p.x - p.radius), Math.max(ort.x1, p.x + p.radius))) { continue; }
      const flaeche = { x0: Math.min(ort.x0, p.x - p.radius), x1: Math.max(ort.x1, p.x + p.radius), y0: ort.y0, y1: ort.y1 };
      if (ueberlappt(flaeche, decken, 10, 8)) { continue; }
      const bonus = vorher.indexOf(i) !== -1 ? 1000 : 0;
      kandidaten.push({ i: i, ort: ort, wert: p.grad + Math.random() + bonus });
    }
    kandidaten.sort(function (a, b) { return b.wert - a.wert; });
    const gruppen = {};
    const boxen = [];
    for (let runde = 0; runde < 2 && fest.length < FEST_MAX; runde++) {
      for (let k = 0; k < kandidaten.length && fest.length < FEST_MAX; k++) {
        const c = kandidaten[k];
        const p = punkte[c.i];
        if (fest.indexOf(c.i) !== -1) { continue; }
        if (runde === 0 && gruppen[p.gruppen[0]]) { continue; }
        const b = c.ort;
        if (ueberlappt(b, boxen, 14, 22)) { continue; }
        fest.push(c.i);
        boxen.push(b);
        gruppen[p.gruppen[0]] = true;
      }
    }
  }

  // Welche Punkte sollen gerade ihren Begriff zeigen?
  function schilderZielen() {
    for (let i = 0; i < punkte.length; i++) { punkte[i].schildZiel = 0; }
    if (maus && !ruhig.matches) {
      const nah = [];
      for (let i = 0; i < punkte.length; i++) {
        const p = punkte[i];
        const dx = p.x + p.ox - maus.x;
        const dy = p.y + p.oy - maus.y;
        const d = Math.sqrt(dx * dx + dy * dy);
        if (d < SCHILD_RADIUS) { nah.push({ i: i, d: d }); }
      }
      nah.sort(function (a, b) { return a.d - b.d; });
      // der nächste Punkt zuerst; wessen Beschriftung eine schon gezeigte
      // überdecken würde, bleibt unbeschriftet
      const boxen = [];
      for (let k = 0; k < nah.length && boxen.length < SCHILD_MAX; k++) {
        const p = punkte[nah[k].i];
        const b = schildOrt(p, p.x + p.ox, p.y + p.oy);
        if (ueberlappt(b, boxen, 6, 4)) { continue; }
        boxen.push(b);
        p.schildZiel = 1;
      }
    } else if (ruhig.matches || fertigSeit) {
      for (let k = 0; k < fest.length; k++) {
        if (punkte[fest[k]]) { punkte[fest[k]].schildZiel = 1; }
      }
    }
  }

  function altern(dt) {
    for (let i = 0; i < punkte.length; i++) {
      const p = punkte[i];
      if (p.alter < 1) { p.alter = Math.min(1, p.alter + dt / 600); }
      if (p.glut > 0) { p.glut = Math.max(0, p.glut - dt / 1800); }
      const zielRadius = Math.min(2.2 + 1.15 * Math.sqrt(p.grad), 8);
      p.radius += (zielRadius - p.radius) * 0.1;
      if (p.schild < p.schildZiel) {
        p.schild = Math.min(p.schildZiel, p.schild + dt / 260);
      } else if (p.schild > p.schildZiel) {
        p.schild = Math.max(p.schildZiel, p.schild - dt / 420);
      }
    }
    for (let k = 0; k < kanten.length; k++) {
      const kante = kanten[k];
      if (kante.weg < 1) { kante.weg = Math.min(1, kante.weg + dt / 700); }
      if (kante.glut > 0) { kante.glut = Math.max(0, kante.glut - dt / 1800); }
    }
  }

  function zeichnen(zeit, atmen) {
    ctx.clearRect(0, 0, breite, hoehe);
    const n = punkte.length;
    const px = new Array(n);
    const py = new Array(n);
    for (let i = 0; i < n; i++) {
      const p = punkte[i];
      px[i] = p.x + p.ox + Math.sin(zeit * 0.00042 + p.phase) * 3.5 * atmen;
      py[i] = p.y + p.oy + Math.cos(zeit * 0.00035 + p.phase * 1.7) * 3.5 * atmen;
    }

    ctx.lineWidth = 1;
    ctx.lineCap = 'round';
    for (let k = 0; k < kanten.length; k++) {
      const kante = kanten[k];
      const ax = px[kante.a];
      const ay = py[kante.a];
      const bx = ax + (px[kante.b] - ax) * kante.weg;
      const by = ay + (py[kante.b] - ay) * kante.weg;
      ctx.globalAlpha = 1;
      ctx.strokeStyle = farben.kante;
      ctx.beginPath();
      ctx.moveTo(ax, ay);
      ctx.lineTo(bx, by);
      ctx.stroke();
      if (kante.glut > 0) {
        ctx.globalAlpha = kante.glut * 0.6;
        ctx.strokeStyle = farben.akzent;
        ctx.beginPath();
        ctx.moveTo(ax, ay);
        ctx.lineTo(bx, by);
        ctx.stroke();
      }
    }

    for (let i = 0; i < n; i++) {
      const p = punkte[i];
      ctx.globalAlpha = p.alter;
      ctx.fillStyle = farben.punkt;
      ctx.beginPath();
      ctx.arc(px[i], py[i], p.radius, 0, Math.PI * 2);
      ctx.fill();
      if (p.glut > 0) {
        ctx.globalAlpha = p.glut * 0.85 * p.alter;
        ctx.fillStyle = farben.akzent;
        ctx.beginPath();
        ctx.arc(px[i], py[i], p.radius + 0.6, 0, Math.PI * 2);
        ctx.fill();
      }
    }

    // Beschriftungen obenauf, mit einem Rand in der Grundfarbe, damit sie
    // über Kanten lesbar bleiben
    ctx.textBaseline = 'middle';
    ctx.lineJoin = 'round';
    ctx.lineWidth = 4;
    for (let i = 0; i < n; i++) {
      const p = punkte[i];
      if (p.schild <= 0) { continue; }
      const ort = schildOrt(p, px[i], py[i]);
      ctx.globalAlpha = p.schild * p.alter;
      ctx.strokeStyle = farben.grund;
      ctx.strokeText(p.text, ort.x0, py[i]);
      ctx.fillStyle = p.link ? farben.link : farben.schrift;
      ctx.fillText(p.text, ort.x0, py[i]);
    }
    ctx.globalAlpha = 1;
  }

  function bild(zeit) {
    bildId = requestAnimationFrame(bild);
    // nach einer Pause zählt das erste Bild als ein gewöhnliches
    const dt = letztesBild ? zeit - letztesBild : BILD_MS;
    if (dt < BILD_MS) { return; }
    letztesBild = zeit;
    const schrittweite = Math.min(dt, 1000);

    if (!aufbauFertig()) {
      // Der Aufbau richtet sich nach der Uhr, nicht nach der Bildrate:
      // bremst der Browser die Bilder, holt die Schleife bis zu acht
      // Schritte pro Bild nach.
      if (!naechsterSchritt) { naechsterSchritt = zeit; }
      for (let i = 0; i < 8 && zeit >= naechsterSchritt && !aufbauFertig(); i++) {
        schritt(false);
        naechsterSchritt += schrittMs;
      }
      if (zeit >= naechsterSchritt) { naechsterSchritt = zeit + schrittMs; }
      naechsterPuls = zeit + 5000;
    } else {
      if (!fertigSeit) {
        fertigSeit = zeit;
        festeWaehlen(false);
      }
      if (zeit >= naechsterPuls) {
        puls();
        naechsterPuls = zeit + 4500 + Math.random() * 3000;
      }
    }

    // Nach dem Aufbau wiegt sich das Bild noch acht Sekunden und kommt dann
    // über sechs Sekunden zum Stehen.
    const atmen = fertigSeit ? 1 - Math.min(1, Math.max(0, zeit - fertigSeit - 8000) / 6000) : 1;

    if (waerme > 0) { kraefte(); }
    if (fertigSeit) { mausKraefte(); } else { mausDx = 0; mausDy = 0; }
    schilderZielen();
    altern(schrittweite);
    zeichnen(zeit, atmen);

    if (atmen === 0 && waerme === 0 && !festGeprueft) {
      festGeprueft = true;
      festeWaehlen(true);
      schilderZielen();
    }

    if (atmen === 0 && waerme === 0 && !inBewegung()) {
      // Ruhe: Schleife beenden, den nächsten Puls über eine Uhr anstoßen;
      // eine schon gestellte Uhr bleibt stehen
      if (bildId) { cancelAnimationFrame(bildId); bildId = 0; }
      naechsterPuls = Infinity;
      if (pulsUhr) { return; }
      pulsUhr = setTimeout(function () {
        pulsUhr = 0;
        if (document.hidden || ruhig.matches) { return; }
        puls();
        weiter();
      }, 7000 + Math.random() * 5000);
    }
  }

  function inBewegung() {
    for (let i = 0; i < punkte.length; i++) {
      const p = punkte[i];
      if (p.glut > 0 || p.alter < 1 || p.schild !== p.schildZiel || p.ox || p.oy) { return true; }
    }
    for (let k = 0; k < kanten.length; k++) {
      if (kanten[k].glut > 0 || kanten[k].weg < 1) { return true; }
    }
    return false;
  }

  function weiter() {
    if (bildId || document.hidden || ruhig.matches) { return; }
    letztesBild = 0;
    bildId = requestAnimationFrame(bild);
  }

  function anhalten() {
    if (bildId) { cancelAnimationFrame(bildId); bildId = 0; }
    if (pulsUhr) { clearTimeout(pulsUhr); pulsUhr = 0; }
  }

  function starten() {
    anhalten();
    farbenLesen();
    zoneLesen();
    groesseSetzen();
    punkte = [];
    kanten = [];
    fest = [];
    festGeprueft = false;
    waerme = 0;
    fertigSeit = 0;
    mausDx = 0;
    mausDy = 0;
    zielPunkte = Math.max(28, Math.min(120, Math.round(breite * hoehe / 11500)));
    zielPunkte = Math.min(zielPunkte, BEGRIFFE.length);
    zielKanten = Math.round(zielPunkte * 1.25);
    vorrat = begriffeWaehlen(zielPunkte);
    orteSetzen();

    if (ruhig.matches) {
      // stehendes Bild: alles sofort aufbauen, ausschwingen lassen, einmal zeichnen
      while (!aufbauFertig()) { schritt(true); }
      for (let i = 0; i < 320; i++) { waerme = Math.max(waerme, 0.3); kraefte(); }
      waerme = 0;
      altern(100000);
      for (let i = 0; i < 60; i++) { altern(16); }
      festeWaehlen(false);
      schilderZielen();
      for (let i = 0; i < punkte.length; i++) { punkte[i].schild = punkte[i].schildZiel; }
      zeichnen(0, 0);
      return;
    }

    // Das erste Bild ist schon halb verbunden und ausgeschwungen, der Rest
    // wächst danach dazu.
    const startPunkte = Math.round(zielPunkte * 0.55);
    const startKanten = Math.round(zielKanten * 0.45);
    for (let i = 0; i < startPunkte; i++) { punktAnlegen(true); }
    // kanteAnlegen streicht eine Kante, die keinen Partner findet; beim
    // Vorbau zählt das nicht, die Kante kann später noch entstehen
    const merkKanten = zielKanten;
    for (let i = 0; i < startKanten * 3 && kanten.length < startKanten; i++) { kanteAnlegen(true); }
    zielKanten = merkKanten;
    for (let i = 0; i < 120; i++) { waerme = Math.max(waerme, 0.35); kraefte(); }
    waerme = 0.5;
    const schritte = Math.max(1, (zielPunkte - punkte.length) + (zielKanten - kanten.length));
    schrittMs = Math.max(70, Math.min(260, AUFBAU_MS / schritte));
    letztesBild = 0;
    naechsterSchritt = 0;
    zeichnen(0, 1);
    weiter();
  }

  // Die Maus: am Fenster gelesen, weil das Canvas keine Ereignisse annimmt.
  // Finger und Stift zählen nicht, dort bleiben die festen Begriffe.
  // Steht das Bild, läuft die Schleife nur an, wenn die Maus Punkten nahe
  // kommt oder gerade Begriffe zu sehen sind.
  function nahe(x, y) {
    const r = Math.max(MAUS_RADIUS, SCHILD_RADIUS) + VERSATZ_MAX;
    for (let i = 0; i < punkte.length; i++) {
      const p = punkte[i];
      const dx = p.x + p.ox - x;
      const dy = p.y + p.oy - y;
      if (dx * dx + dy * dy < r * r) { return true; }
    }
    return false;
  }

  function beschriftet() {
    for (let i = 0; i < punkte.length; i++) {
      if (punkte[i].schild > 0) { return true; }
    }
    return false;
  }

  window.addEventListener('pointermove', function (e) {
    if (e.pointerType !== 'mouse' || ruhig.matches) { return; }
    const alt = maus;
    if (alt) {
      mausDx += e.clientX - alt.x;
      mausDy += e.clientY - alt.y;
    }
    maus = { x: e.clientX, y: e.clientY };
    if (bildId) { return; }
    if (nahe(maus.x, maus.y) || (alt && nahe(alt.x, alt.y)) || beschriftet()) {
      weiter();
    } else {
      mausDx = 0;
      mausDy = 0;
    }
  }, { passive: true });

  // Maus verlässt das Fenster: relatedTarget ist dann leer
  document.addEventListener('mouseout', function (e) {
    if (e.relatedTarget || !maus) { return; }
    maus = null;
    mausDx = 0;
    mausDy = 0;
    weiter();
  });

  let merkBreite = window.innerWidth;
  let warten = 0;
  window.addEventListener('resize', function () {
    clearTimeout(warten);
    warten = setTimeout(function () {
      const neu = window.innerWidth;
      const stark = Math.abs(neu - merkBreite) / merkBreite > 0.2;
      if (!breite || !hoehe || !merkBreite || stark) {
        merkBreite = neu;
        starten();
        return;
      }
      // kleine Änderung (etwa die Adressleiste am Handy): das Bild bleibt,
      // es wird nur an die neue Größe angepasst
      const fx = neu / breite;
      const fy = window.innerHeight / hoehe;
      groesseSetzen();
      zoneLesen();
      for (let i = 0; i < punkte.length; i++) {
        const p = punkte[i];
        p.x *= fx; p.hx *= fx;
        p.y *= fy; p.hy *= fy;
      }
      if (fertigSeit || ruhig.matches) {
        festeWaehlen(false);
        schilderZielen();
        if (ruhig.matches) {
          for (let i = 0; i < punkte.length; i++) { punkte[i].schild = punkte[i].schildZiel; }
        }
      }
      if (!bildId) { zeichnen(0, 0); }
      weiter();
    }, 200);
  });

  document.addEventListener('visibilitychange', function () {
    if (document.hidden) {
      anhalten();
    } else if (!pulsUhr) {
      weiter();
    }
  });

  function beiWechsel(abfrage, tun) {
    if (abfrage.addEventListener) {
      abfrage.addEventListener('change', tun);
    } else if (abfrage.addListener) {
      abfrage.addListener(tun);
    }
  }
  beiWechsel(ruhig, starten);
  beiWechsel(hell, function () {
    farbenLesen();
    if (!bildId) { zeichnen(0, 0); }
  });

  starten();
})();
