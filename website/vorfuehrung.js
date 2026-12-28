/*
  Die Szenen der Stationen „Einlesen“, „Fragen“ und „Lernen“ auf der
  knowLinked-Seite. Je Station ein Eingabefeld, wie man es aus KI-Chats
  kennt, darunter das Ergebnis. „Einlesen“ und „Lernen“ spielen einmal ab,
  sobald sie zu sehen sind; bei „Fragen“ stellst du die Frage mit einem
  Druck selbst.
  Hier läuft keine KI, der Inhalt ist ausgedacht und steht unten in DATEN.
  Keine Cookies, kein Speicher im Browser, keine Netzwerkzugriffe.
*/
(function () {
  'use strict';

  /*
    Die Prüfung im Repo (.github/scripts/website-pruefen.py) liest den Block
    zwischen den beiden Marken als JSON. Sie gleicht Befehle und Namen von
    Seiten mit vault-vorlage/ ab und rechnet das Netz nach. Deshalb steht
    hier reines JSON: doppelte Anführungszeichen, kein Komma am Ende, keine
    Kommentare.

    vorlauf:  so lange steht das Eingabefeld leer, mit blinkender
              Schreibmarke, bevor das Tippen beginnt.
    tippen:   Zeit je Zeichen des Befehls, im Mittel.
    nachlauf: Pause nach dem letzten Zeichen, dann ist der Befehl
              „abgeschickt“ und das Ergebnis erscheint.
              Alle drei in Millisekunden. Die Prüfung rechnet nach, dass das
              Ergebnis nach höchstens drei Sekunden kommt.
    schritte: ein Eintrag je Station, in der Reihenfolge des Pfads. "art" ist
              der Name des Befehls, die Szene steht in #vf-einlesen,
              #vf-frage und #vf-lernen.
              frage:  "aussage" und ihr "beleg" in der Form, die der Befehl
                      vorschreibt (Seite; Quelle: Datei, Stelle).
              lernen: die erste "frage" der Runde und die "seite", aus der
                      sie kommt; dann das Ergebnis nach der Runde: "fragen",
                      davon "richtig", und die schwachen Themen mit Quote.
    netz:     das Bild zu /einlesen. "knoten": "name" steht im Bild, "datei"
              ist der ganze Name im Studien-Ordner, "art" ist quelle,
              zusammenfassung, thema oder begriff. x, y und r sind Lage und
              Radius des Punkts, "schild" ist die Grundlinie des Namens:
              x, y und die Ausrichtung (start, middle, end).
              "kanten": von, nach. Eine Linie wächst von „von“ aus.
  */
  /* DATEN-ANFANG */
  const DATEN = {
    "vorlauf": 500,
    "tippen": 36,
    "nachlauf": 350,
    "schritte": [
      {
        "art": "einlesen",
        "befehl": "/einlesen Skript Entwicklungspsychologie.pdf"
      },
      {
        "art": "frage",
        "befehl": "/frage Was steht bei mir zur Bindungstheorie?",
        "aussage": "Bowlby beschreibt Bindung als angeborenes Bedürfnis nach Nähe zu einer Bezugsperson.",
        "beleg": "Bindungstheorie; Quelle: Skript Entwicklungspsychologie.pdf, S. 14"
      },
      {
        "art": "lernen",
        "befehl": "/lernen Entwicklungspsychologie",
        "frage": "Welche vier Bindungstypen unterscheidet dein Skript?",
        "seite": "Bindungstypen",
        "fragen": 5,
        "richtig": 4,
        "schwach": [
          {"seite": "Fremde-Situations-Test", "gefragt": 1, "richtig": 0}
        ]
      }
    ],
    "netz": {
      "breite": 320,
      "hoehe": 250,
      "schrift": 12.5,
      "knoten": {
        "q": {"name": "Skript", "datei": "Skript Entwicklungspsychologie.pdf", "art": "quelle", "x": 24, "y": 128, "r": 6, "schild": [24, 113, "middle"]},
        "z": {"name": "Zusammenfassung", "datei": "Zusammenfassung Skript Entwicklungspsychologie", "art": "zusammenfassung", "x": 150, "y": 128, "r": 6, "schild": [158, 151, "end"]},
        "t1": {"name": "Bindungstheorie", "datei": "Bindungstheorie", "art": "thema", "x": 208, "y": 80, "r": 8, "schild": [218, 62, "end"]},
        "t2": {"name": "Bindungstypen", "datei": "Bindungstypen", "art": "thema", "x": 216, "y": 178, "r": 8, "schild": [224, 202, "end"]},
        "b1": {"name": "Bezugsperson", "datei": "Bezugsperson", "art": "begriff", "x": 284, "y": 48, "r": 5.5, "schild": [274, 33, "middle"]},
        "b2": {"name": "Sichere Basis", "datei": "Sichere Basis", "art": "begriff", "x": 292, "y": 116, "r": 5.5, "schild": [318, 137, "end"]},
        "b3": {"name": "Fremde-Situations-Test", "datei": "Fremde-Situations-Test", "art": "begriff", "x": 286, "y": 224, "r": 5.5, "schild": [318, 245, "end"]}
      },
      "kanten": [
        ["q", "z"], ["z", "t1"], ["z", "t2"], ["t1", "t2"], ["t1", "b1"], ["t1", "b2"], ["t2", "b3"]
      ]
    }
  };
  /* DATEN-ENDE */

  const orte = {
    einlesen: document.getElementById('vf-einlesen'),
    frage: document.getElementById('vf-frage'),
    lernen: document.getElementById('vf-lernen')
  };
  const netzBild = document.getElementById('vf-netz');
  if (!orte.einlesen || !orte.frage || !orte.lernen || !netzBild) { return; }

  const ruhig = window.matchMedia('(prefers-reduced-motion: reduce)');

  function el(name, klasse, text) {
    const knoten = document.createElement(name);
    if (klasse) { knoten.className = klasse; }
    if (text != null) { knoten.textContent = text; }
    return knoten;
  }

  function svg(name, werte) {
    const knoten = document.createElementNS(netzBild.namespaceURI, name);
    Object.keys(werte).forEach(function (k) { knoten.setAttribute(k, werte[k]); });
    return knoten;
  }

  // Einen Stand ohne Übergang setzen
  function sofort(knoten, tun) {
    knoten.classList.add('vf-sofort');
    tun();
    void knoten.offsetWidth;
    knoten.classList.remove('vf-sofort');
  }

  // Das Netz zu /einlesen zeichnen. Gibt eine Funktion zurück: Stand 0 zeigt
  // nur die Quelle, Stand 1 alles. Die Wartezeiten stehen als Variable am
  // Element, stil.css liest sie.
  function netzBauen() {
    const netz = DATEN.netz;
    const teile = [];
    const seiten = [];
    let quelle = '';
    netz.kanten.forEach(function (k, i) {
      const a = netz.knoten[k[0]];
      const b = netz.knoten[k[1]];
      const linie = svg('path', { 'class': 'kante', d: 'M' + a.x + ' ' + a.y + 'L' + b.x + ' ' + b.y });
      linie.style.setProperty('--vf-laenge', Math.hypot(b.x - a.x, b.y - a.y).toFixed(1));
      linie.style.setProperty('--vf-warten', (i * 0.09).toFixed(2) + 's');
      netzBild.appendChild(linie);
      teile.push({ el: linie, ab: 1 });
    });
    Object.keys(netz.knoten).forEach(function (id) {
      const k = netz.knoten[id];
      const istQuelle = k.art === 'quelle';
      // „ist-quelle“ und nicht „quelle“: so heißt in stil.css schon die Zeile
      // mit dem Beleg.
      const g = svg('g', { 'class': 'knoten' + (istQuelle ? ' ist-quelle' : '') });
      g.appendChild(svg('circle', { cx: k.x, cy: k.y, r: k.r }));
      const name = svg('text', { x: k.schild[0], y: k.schild[1], 'text-anchor': k.schild[2], 'font-size': netz.schrift });
      name.textContent = k.name;
      g.appendChild(name);
      if (istQuelle) {
        quelle = k.datei;
      } else {
        g.style.setProperty('--vf-warten', (0.15 + seiten.length * 0.09).toFixed(2) + 's');
        seiten.push(k.datei);
      }
      netzBild.appendChild(g);
      teile.push({ el: g, ab: istQuelle ? 0 : 1 });
    });
    netzBild.setAttribute('aria-label', 'Aus ' + quelle + ' sind ' + seiten.length +
      ' verknüpfte Seiten entstanden: ' + seiten.join(', ') + '.');
    return function (stand) {
      teile.forEach(function (t) { t.el.classList.toggle('da', t.ab <= stand); });
    };
  }

  // Ein gezeichnetes Zeichen für das Eingabefeld
  function zeichen(klasse, pfad) {
    const huelle = el('span', klasse);
    const bild = svg('svg', { viewBox: '0 0 16 16' });
    bild.appendChild(svg('path', { d: pfad }));
    huelle.appendChild(bild);
    return huelle;
  }

  // Niemand tippt gleichmäßig: Die Zeit je Zeichen schwankt um ihr Mittel.
  const TAKT = [1, 0.8, 1.25, 0.9, 1.05];

  // Eine Szene füllen: oben das Eingabefeld mit dem Befehl, darunter das
  // Ergebnis. Das Feld sieht aus wie die Eingabe eines KI-Chats, tippen kann
  // man darin nicht: Der Pfeil ist nur gezeichnet und für Screenreader nicht
  // da. Vorgelesen wird der Befehl aus dem Platzhalter. Bei „Fragen“ ist das
  // ganze Feld ein Knopf, er stellt die Frage.
  function szeneBauen(s) {
    const root = orte[s.art];
    const selbst = s.art === 'frage';
    const eingabe = el(selbst ? 'button' : 'div', 'vf-eingabe');
    if (selbst) { eingabe.type = 'button'; }
    const zeile = el(selbst ? 'span' : 'p', 'vf-befehl');
    const tipp = el('span', 'vf-tipp');
    tipp.setAttribute('aria-hidden', 'true');
    zeile.appendChild(el('code', 'vf-platz', s.befehl));
    zeile.appendChild(tipp);
    const zier = el('span', 'vf-zier');
    zier.setAttribute('aria-hidden', 'true');
    zier.appendChild(zeichen('vf-senden', 'M8 13V3.5M3.5 8 8 3.5 12.5 8'));
    eingabe.appendChild(zeile);
    eingabe.appendChild(zier);
    root.appendChild(eingabe);

    const hinweis = el('p', 'vf-klein', 'Drück auf die Frage.');
    if (selbst) { root.appendChild(hinweis); }

    const rest = el('div', 'vf-rest');
    let netzStand = null;
    const teil = function (knoten, warten) {
      knoten.classList.add('vf-teil');
      knoten.style.setProperty('--vf-warten', warten.toFixed(2) + 's');
      rest.appendChild(knoten);
    };
    if (s.art === 'einlesen') {
      netzStand = netzBauen();
      rest.appendChild(netzBild);
    } else if (s.art === 'frage') {
      teil(el('p', 'vf-aussage', s.aussage), 0);
      teil(el('p', 'quelle', s.beleg), 0.3);
    } else {
      teil(el('p', 'vf-klein', 'Frage 1 von ' + s.fragen), 0);
      teil(el('p', 'vf-aussage', s.frage), 0.15);
      // Der echte Befehl meldet das Ergebnis erst nach der Runde: wie viele
      // richtig waren, welche Themen schwach sind (mit Quote) und dass der
      // Lernstand geschrieben ist.
      const runde = el('div', 'vf-runde');
      runde.appendChild(el('p', 'vf-klein', 'Nach der Runde'));
      const punkte = el('div', 'vf-punkte');
      punkte.setAttribute('aria-hidden', 'true');
      for (let i = 0; i < s.fragen; i += 1) {
        const punkt = el('span', 'vf-punkt' + (i < s.richtig ? ' voll' : ''));
        punkt.style.setProperty('--vf-warten', '0.8s');
        punkt.style.setProperty('--vf-punkt', (0.5 + i * 0.14).toFixed(2) + 's');
        punkte.appendChild(punkt);
      }
      runde.appendChild(punkte);
      runde.appendChild(el('p', null, s.richtig + ' von ' + s.fragen + ' richtig'));
      const schwach = s.schwach.map(function (t) {
        return t.seite + ' (' + t.richtig + ' von ' + t.gefragt + ')';
      }).join(', ');
      runde.appendChild(el('p', 'vf-klein', 'Noch schwach: ' + schwach + '. Dein Lernstand ist geschrieben.'));
      teil(runde, 0.8);
    }
    root.appendChild(rest);

    let lauf = 0;
    let uhr = 0;
    function zeig() {
      root.classList.add('an');
      if (netzStand) { netzStand(1); }
    }
    // Was gerade läuft, abbrechen. Die Klassen am Bild: „tippt“ zeigt die
    // Schreibmarke, „wartet“ lässt sie blinken, „leer“ macht den Pfeil blass,
    // „gesendet“ drückt ihn einmal.
    function stopp() {
      lauf += 1;
      window.clearTimeout(uhr);
      root.classList.remove('tippt', 'wartet', 'leer', 'gesendet');
    }
    // Den fertigen Stand zeigen, ohne Bewegung
    function fertig() {
      stopp();
      tipp.textContent = s.befehl;
      sofort(root, zeig);
    }
    // Den Schritt abspielen: Das Feld steht kurz leer, die Schreibmarke
    // blinkt. Dann tippt sich der Befehl, er wird „abgeschickt“, und das
    // Ergebnis kommt.
    function spielen() {
      if (ruhig.matches) { fertig(); return; }
      stopp();
      const meins = lauf;
      let i = 0;
      // Das leere Feld steht sofort da, ohne Übergang vom Stand davor
      sofort(root, function () {
        root.classList.remove('an');
        if (netzStand) { netzStand(0); }
        tipp.textContent = '';
        root.classList.add('tippt', 'wartet', 'leer');
      });
      function senden() {
        if (meins !== lauf) { return; }
        root.classList.remove('tippt', 'wartet');
        root.classList.add('gesendet');
        zeig();
      }
      function tippen() {
        if (meins !== lauf) { return; }
        i += 1;
        tipp.textContent = s.befehl.slice(0, i);
        root.classList.remove('wartet', 'leer');
        if (i < s.befehl.length) {
          uhr = window.setTimeout(tippen, DATEN.tippen * TAKT[i % TAKT.length]);
        } else {
          root.classList.add('wartet');
          uhr = window.setTimeout(senden, DATEN.nachlauf);
        }
      }
      uhr = window.setTimeout(tippen, DATEN.vorlauf);
    }
    // Die Frage steht da, die Antwort kommt erst auf den Druck
    function warten() {
      stopp();
      tipp.textContent = s.befehl;
      sofort(root, function () { root.classList.remove('an'); });
      rest.hidden = true;
    }
    function stellen() {
      stopp();
      hinweis.hidden = true;
      rest.hidden = false;
      if (ruhig.matches) { fertig(); return; }
      sofort(root, function () { root.classList.remove('an'); });
      root.classList.add('gesendet');
      zeig();
    }
    if (selbst) {
      // vorgelesen wird die Antwort, sobald sie kommt
      rest.setAttribute('aria-live', 'polite');
      eingabe.addEventListener('click', stellen);
      warten();
      return;
    }
    fertig();
    if (!('IntersectionObserver' in window)) { return; }
    // Einmal abspielen, wenn die Szene zur Hälfte im Fenster ist. Wer
    // zurückkommt, findet sie fertig vor.
    const waechter = new window.IntersectionObserver(function (eintraege) {
      if (!eintraege[eintraege.length - 1].isIntersecting) { return; }
      waechter.disconnect();
      spielen();
    }, { threshold: 0.5 });
    waechter.observe(root);
  }

  document.documentElement.classList.add('mit-vf');
  DATEN.schritte.forEach(szeneBauen);
}());
