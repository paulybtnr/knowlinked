/*
  Vorführung auf der knowLinked-Seite: ein fester Ablauf aus vier Befehlen.
  Chat, Ordner und Netz zeigen denselben Stand; ein Zähler treibt alle drei.
  Hier läuft keine KI, der Inhalt ist ausgedacht und steht unten in DATEN.
  Keine Cookies, kein Speicher im Browser, keine Netzwerkzugriffe.
*/
(function () {
  'use strict';

  /*
    Die Prüfung im Repo (.github/scripts/website-pruefen.py) liest den Block
    zwischen den beiden Marken als JSON. Sie gleicht Befehle, Ordner, Dateien
    und Seiten mit vault-vorlage/ ab und rechnet nach, dass im Netz keine
    Linie den Namen eines Knotens kreuzt. Deshalb steht hier reines JSON:
    doppelte Anführungszeichen, kein Komma am Ende, keine Kommentare.

    schritte: ein Eintrag je Befehl. "antwort" sind Absätze; "beleg" steht in
              der Farbe der Quelle darunter, "sprung" ist eine leise Zeile
              für Zeit, die in der Vorführung übersprungen wird.
    knoten:   "name" in Zeilen fürs Netz, "datei" wie im Ordner, "ab" der
              Schritt, mit dem der Knoten erscheint (eine Quelle liegt von
              Anfang an im Ordner und steht im Netz, sobald die erste Seite
              auf sie verweist), "nutzt" der Schritt, in dem er leuchtet.
              "hoch" (breite Bildschirme) und "quer" (schmale) sind Lage
              x, y und die Seite des Namens: o oben, u unten, l links,
              r rechts.
    kanten:   von, nach, ab welchem Schritt.
  */
  /* DATEN-ANFANG */
  const DATEN = {
    "befehle": 8,
    "schritte": [
      {
        "befehl": "/einlesen Skript Entwicklungspsychologie.pdf",
        "wartet": "Ich lese das Skript, 38 Seiten …",
        "antwort": [
          {"text": "Fertig. Neu in deinem Wiki: 1 Zusammenfassung, 2 Themen und 3 Begriffe."},
          {"text": "An jeder Aussage steht die Stelle im Skript. Die Datei selbst habe ich nicht verändert."}
        ],
        "seiten": 6,
        "vorteil": "Du tippst nichts ab. Aus einer Datei werden verlinkte Seiten, und das Original bleibt, wie es ist."
      },
      {
        "befehl": "/einlesen Folien Woche 3.pdf",
        "wartet": "Ich lese die Folien, 24 Folien …",
        "antwort": [
          {"text": "Fertig. 3 neue Seiten. „Bindungstheorie“ und „Bindungstypen“ gab es schon. Ich habe sie ergänzt und mit den neuen Seiten verknüpft."}
        ],
        "seiten": 9,
        "vorteil": "Neues hängt sich an das, was schon da ist. So wächst dein Wiki von Woche zu Woche."
      },
      {
        "befehl": "/frage Was steht bei mir zur Bindungstheorie?",
        "wartet": "Ich schaue in deinem Wiki nach …",
        "antwort": [
          {"text": "Bowlby beschreibt Bindung als angeborenes Bedürfnis nach Nähe zu einer Bezugsperson.", "beleg": "Bindungstheorie; Quelle: Skript Entwicklungspsychologie.pdf, S. 14"},
          {"text": "Die Vorlesung unterscheidet vier Bindungstypen.", "beleg": "Bindungstypen; Quelle: Folien Woche 3.pdf, Folie 7"}
        ],
        "seiten": 9,
        "vorteil": "Die Antwort kommt aus deinem Stoff. Du siehst, auf welchen Seiten sie steht, und kannst nachschlagen."
      },
      {
        "befehl": "/lernen Entwicklungspsychologie",
        "wartet": "Ich stelle fünf Fragen aus deinem Wiki zusammen …",
        "antwort": [
          {"text": "Frage 1 von 5: Welche vier Bindungstypen unterscheidet deine Vorlesung?"},
          {"sprung": "Du antwortest, vier Fragen später:"},
          {"text": "3 von 5 richtig. Noch schwach: Inneres Arbeitsmodell (0 von 1). Deinen Lernstand habe ich geschrieben."}
        ],
        "seiten": 10,
        "vorteil": "Abgefragt wird, was in deinen Unterlagen steht. Was noch nicht sitzt, kommt öfter dran."
      }
    ],
    "netz": {
      "hoch": {"breite": 320, "hoehe": 456},
      "quer": {"breite": 300, "hoehe": 270},
      "schrift": 12.5,
      "zeile": 15
    },
    "knoten": {
      "q1": {"name": ["Skript"], "datei": "Skript Entwicklungspsychologie.pdf", "art": "quelle", "ab": 1, "nutzt": 3, "hoch": [50, 50, "o"], "quer": [61, 12, "l"]},
      "z1": {"name": ["Zusammenfassung", "Skript"], "datei": "Zusammenfassung Skript Entwicklungspsychologie", "ab": 1, "hoch": [169, 50, "o"], "quer": [151, 19, "r"]},
      "t1": {"name": ["Bindungstheorie"], "datei": "Bindungstheorie", "ab": 1, "nutzt": 3, "r": 9, "hoch": [132, 178, "l"], "quer": [131, 88, "l"]},
      "t2": {"name": ["Bindungstypen"], "datei": "Bindungstypen", "ab": 1, "nutzt": 3, "r": 8, "hoch": [205, 178, "r"], "quer": [185, 123, "r"]},
      "b1": {"name": ["Bezugsperson"], "datei": "Bezugsperson", "ab": 1, "hoch": [60, 250, "u"], "quer": [87, 131, "u"]},
      "b2": {"name": ["Fremde-", "Situations-Test"], "datei": "Fremde-Situations-Test", "ab": 1, "hoch": [258, 106, "o"], "quer": [227, 77, "o"]},
      "b3": {"name": ["Sichere Basis"], "datei": "Sichere Basis", "ab": 1, "hoch": [60, 108, "o"], "quer": [90, 48, "o"]},
      "q2": {"name": ["Folien"], "datei": "Folien Woche 3.pdf", "art": "quelle", "ab": 2, "nutzt": 3, "hoch": [50, 408, "o"], "quer": [50, 234, "o"]},
      "z2": {"name": ["Zusammenfassung", "Folien"], "datei": "Zusammenfassung Folien Woche 3", "ab": 2, "hoch": [140, 408, "u"], "quer": [122, 226, "u"]},
      "t3": {"name": ["Bindung im", "Erwachsenenalter"], "datei": "Bindung im Erwachsenenalter", "ab": 2, "r": 8, "hoch": [168, 300, "l"], "quer": [150, 174, "l"]},
      "b4": {"name": ["Inneres", "Arbeitsmodell"], "datei": "Inneres Arbeitsmodell", "ab": 2, "hoch": [207, 395, "r"], "quer": [187, 231, "r"]},
      "l1": {"name": ["Lernstand"], "datei": "Lernstand Entwicklungspsychologie", "ab": 4, "hoch": [266, 262, "l"], "quer": [214, 170, "r"]}
    },
    "kanten": [
      ["q1", "z1", 1], ["z1", "t1", 1], ["z1", "t2", 1], ["t1", "t2", 1], ["t1", "b1", 1], ["t1", "b3", 1], ["t2", "b2", 1],
      ["q2", "z2", 2], ["z2", "t3", 2], ["z2", "b4", 2], ["t3", "t1", 2], ["t3", "t2", 2], ["t3", "b4", 2],
      ["l1", "t2", 4], ["l1", "b4", 4]
    ]
  };
  /* DATEN-ENDE */

  const feld = document.getElementById('vf');
  const verlauf = document.getElementById('vf-verlauf');
  const befehl = document.getElementById('vf-befehl');
  const los = document.getElementById('vf-los');
  const ordner = document.getElementById('vf-ordner');
  const baum = document.getElementById('vf-baum');
  const graph = document.getElementById('vf-graph');
  const graphStand = document.getElementById('vf-graph-stand');
  const leer = document.getElementById('vf-leer');
  const stand = document.getElementById('vf-stand');
  const vorteil = document.getElementById('vf-vorteil');
  if (!feld || !verlauf || !befehl || !los || !ordner || !baum || !graph || !graphStand || !leer || !stand || !vorteil) { return; }

  const schritte = DATEN.schritte;
  const zahlen = Array.prototype.slice.call(feld.querySelectorAll('.vf-zahl'));
  const wahl = Array.prototype.slice.call(feld.querySelectorAll('.vf-wahl button'));
  const zeilen = Array.prototype.slice.call(baum.querySelectorAll('li'));
  // Breit stehen alle drei Felder nebeneinander, das Netz ist dann hoch.
  // Die Grenze ist dieselbe wie in stil.css.
  const breit = window.matchMedia('(min-width: 68.75rem)');
  const ruhig = window.matchMedia('(prefers-reduced-motion: reduce)');

  let schritt = 0;      // so viele Befehle sind gelaufen
  let laeuft = false;
  let punkte = [];
  let linien = [];

  function svg(name, werte) {
    const el = document.createElementNS(graph.namespaceURI, name);
    Object.keys(werte).forEach(function (k) { el.setAttribute(k, werte[k]); });
    return el;
  }

  // Das Netz in der Lage für breite oder schmale Bildschirme zeichnen
  function netzBauen() {
    const lage = breit.matches ? 'hoch' : 'quer';
    const mass = DATEN.netz[lage];
    const schrift = DATEN.netz.schrift;
    const zeile = DATEN.netz.zeile;
    Array.prototype.slice.call(graph.querySelectorAll('line, g')).forEach(function (el) { el.remove(); });
    graph.setAttribute('viewBox', '0 0 ' + mass.breite + ' ' + mass.hoehe);

    linien = DATEN.kanten.map(function (k) {
      const a = DATEN.knoten[k[0]];
      const b = DATEN.knoten[k[1]];
      const el = svg('line', { x1: a[lage][0], y1: a[lage][1], x2: b[lage][0], y2: b[lage][1], pathLength: 1, 'class': 'kante' });
      graph.appendChild(el);
      // Eine Kante leuchtet, wenn beide Seiten an ihren Enden genutzt werden.
      return { el: el, ab: k[2], nutzt: a.nutzt && a.nutzt === b.nutzt && !a.art && !b.art ? a.nutzt : 0 };
    });

    punkte = Object.keys(DATEN.knoten).map(function (id) {
      const k = DATEN.knoten[id];
      const x = k[lage][0];
      const y = k[lage][1];
      const seite = k[lage][2];
      const r = k.r || 6;
      const hoehe = zeile * k.name.length;
      // „ist-quelle“ und nicht „quelle“: so heißt in stil.css schon die Zeile
      // mit dem Beleg, und deren fette Schrift soll das Netz nicht erben.
      const g = svg('g', { 'class': 'knoten' + (k.art ? ' ist-' + k.art : '') });
      g.appendChild(svg('circle', { cx: x, cy: y, r: r }));
      k.name.forEach(function (text, i) {
        // Grundlinie der Zeile: 11.5 unter ihrer Oberkante
        let tx = x;
        let ty = y - hoehe / 2;
        let anker = 'middle';
        if (seite === 'u') { ty = y + r + 4; }
        if (seite === 'o') { ty = y - r - 4 - hoehe; }
        if (seite === 'r') { tx = x + r + 5; anker = 'start'; }
        if (seite === 'l') { tx = x - r - 5; anker = 'end'; }
        const t = svg('text', { x: tx, y: ty + 11.5 + zeile * i, 'text-anchor': anker, 'font-size': schrift });
        t.textContent = text;
        g.appendChild(t);
      });
      graph.appendChild(g);
      return { el: g, ab: k.ab, nutzt: k.nutzt || 0, datei: k.datei, quelle: !!k.art };
    });
  }

  // Ordner und Netz auf den Stand nach n Befehlen bringen
  function zeigen(n) {
    zeilen.forEach(function (li) {
      const ab = +li.getAttribute('data-ab') || 0;
      if (ab) { li.classList.toggle('da', ab <= n); }
      li.classList.toggle('genutzt', n > 0 && +li.getAttribute('data-nutzt') === n);
    });
    // Was neu dazukommt, erscheint nacheinander: erst die Knoten, dann die
    // Kanten. Die Wartezeit steht als Variable am Element, stil.css liest sie.
    let warten = 0;
    const einblenden = function (teil) {
      const da = teil.ab <= n;
      if (da && !teil.el.classList.contains('da')) {
        teil.el.style.setProperty('--warten', (warten * 60) + 'ms');
        warten += 1;
      }
      if (!da) { teil.el.style.removeProperty('--warten'); }
      teil.el.classList.toggle('da', da);
      teil.el.classList.toggle('genutzt', n > 0 && teil.nutzt === n);
    };
    punkte.forEach(einblenden);
    linien.forEach(einblenden);
    const seiten = n ? schritte[n - 1].seiten : 0;
    const text = seiten + ' Seiten';
    zahlen.forEach(function (el) { el.textContent = text; });
    leer.hidden = n > 0;
    const namen = punkte.filter(function (p) { return !p.quelle && p.ab <= n; }).map(function (p) { return p.datei; });
    graphStand.textContent = namen.length ? 'Jetzt ' + namen.length + ' Seiten: ' + namen.join(', ') + '.' : 'Noch leer.';
  }

  // Schmal ist der Ordner höher als sein Feld: zur ersten Zeile schieben, die
  // neu ist oder gerade genutzt wird. Geschoben wird nur im Feld, nie die Seite.
  function ordnerSchieben(n) {
    if (ordner.scrollHeight <= ordner.clientHeight + 1) { return; }
    let ziel = 0;
    if (n > 0) {
      const erste = zeilen.filter(function (li) {
        return +li.getAttribute('data-ab') === n || li.classList.contains('genutzt');
      })[0];
      if (erste) {
        // den Ordner darüber mitzeigen
        let oben = erste;
        while (oben.previousElementSibling && !oben.classList.contains('t0')) { oben = oben.previousElementSibling; }
        const platz = ordner.clientHeight - (erste.offsetTop + erste.offsetHeight - oben.offsetTop);
        ziel = platz >= 0 ? oben.offsetTop - baum.offsetTop : erste.offsetTop - baum.offsetTop - erste.offsetHeight;
      }
    }
    ordner.scrollTo({ top: Math.max(0, ziel), behavior: ruhig.matches ? 'auto' : 'smooth' });
  }

  function absatz(klasse, text) {
    const p = document.createElement('p');
    p.className = klasse;
    p.textContent = text;
    verlauf.appendChild(p);
    return p;
  }

  // Den Verlauf so schieben, dass der letzte Befehl oben steht. Ist die
  // Antwort dafür zu lang, steht ihr Anfang oben.
  function verlaufSchieben(blase, antwort) {
    const oben = function (el) { return el.getBoundingClientRect().top - verlauf.getBoundingClientRect().top + verlauf.scrollTop; };
    let ziel = oben(blase);
    if (antwort && verlauf.scrollHeight - ziel > verlauf.clientHeight) { ziel = oben(antwort); }
    verlauf.scrollTo({ top: ziel, behavior: ruhig.matches ? 'auto' : 'smooth' });
  }

  function bereit() {
    laeuft = false;
    los.removeAttribute('aria-disabled');
    if (schritt < schritte.length) {
      // Der Befehl steht als Code da, der Satz am Ende als gewöhnlicher Text
      const code = document.createElement('code');
      code.textContent = schritte[schritt].befehl;
      befehl.textContent = '';
      befehl.appendChild(code);
      los.textContent = 'Ausführen';
    } else {
      befehl.textContent = 'Das waren ' + schritte.length + ' von ' + DATEN.befehle + ' Befehlen.';
      los.textContent = 'Noch einmal';
    }
  }

  function ausfuehren() {
    if (laeuft) { return; }
    if (schritt >= schritte.length) {
      schritt = 0;
      verlauf.textContent = '';
      vorteil.textContent = '';
      stand.textContent = '';
      zeigen(0);
      ordnerSchieben(0);
      bereit();
      return;
    }
    laeuft = true;
    // Kein disabled: ein gesperrter Knopf verliert den Fokus, und wer mit der
    // Tastatur bedient, käme nicht weiter. Der Klick wird oben abgefangen.
    los.setAttribute('aria-disabled', 'true');
    const takt = ruhig.matches ? 0 : 750;
    const s = schritte[schritt];
    befehl.textContent = '';
    const blase = absatz('du', s.befehl);
    const wartet = absatz('wartet', s.wartet);
    verlaufSchieben(blase, null);
    window.setTimeout(function () {
      schritt += 1;
      zeigen(schritt);
      ordnerSchieben(schritt);
      wartet.remove();
      let erster = null;
      s.antwort.forEach(function (teil) {
        const p = teil.sprung ? absatz('pause', teil.sprung) : absatz('antwort', teil.text);
        if (!erster) { erster = p; }
        if (teil.beleg) { absatz('quelle', teil.beleg); }
      });
      verlaufSchieben(blase, erster);
      stand.textContent = 'Befehl ' + schritt + ' von ' + schritte.length;
      vorteil.textContent = s.vorteil;
      window.setTimeout(bereit, takt);
    }, takt * 1.6);
  }

  // Schmal zeigt das obere Feld Netz oder Ordner
  function sicht(name) {
    feld.setAttribute('data-sicht', name);
    wahl.forEach(function (knopf) {
      knopf.setAttribute('aria-pressed', knopf.getAttribute('data-sicht') === name ? 'true' : 'false');
    });
    if (name === 'ordner') { ordnerSchieben(schritt); }
  }

  function lage() {
    netzBauen();
    zeigen(schritt);
    // Nur wo der Ordner in seinem Feld rollt, braucht er den Fokus der Tastatur.
    if (breit.matches) { ordner.removeAttribute('tabindex'); } else { ordner.tabIndex = 0; }
  }

  document.documentElement.classList.add('mit-vf');
  lage();
  bereit();
  los.addEventListener('click', ausfuehren);
  wahl.forEach(function (knopf) {
    knopf.addEventListener('click', function () { sicht(knopf.getAttribute('data-sicht')); });
  });
  breit.addEventListener('change', lage);
}());
