/*
  Vorführung „So sieht es aus“ auf der knowLinked-Seite: eine Bühne mit drei
  Schritten. Je Schritt tippt sich ein Befehl in ein Eingabefeld, wie man es
  aus KI-Chats kennt, darunter erscheint sein Ergebnis. Ab 44 rem laufen die Schritte einmal von selbst durch, mit einem
  Knopf zum Anhalten; darunter wählt man sie über die Reiter.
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

    dauer:    so lange steht ein Schritt im Selbstlauf, in Millisekunden.
    vorlauf:  so lange steht das Eingabefeld leer, mit blinkender
              Schreibmarke, bevor das Tippen beginnt.
    tippen:   Zeit je Zeichen des Befehls, im Mittel.
    nachlauf: Pause nach dem letzten Zeichen, dann ist der Befehl
              „abgeschickt“ und das Ergebnis erscheint.
              Alle drei in Millisekunden. Die Prüfung rechnet nach, dass der
              längste Befehl in der ersten Hälfte des Schritts fertig ist.
    schritte: ein Eintrag je Reiter, in der Reihenfolge der Reiter und der
              Sätze in index.html. "art" ist der Name des Befehls.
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
    "dauer": 6200,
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

  const feld = document.getElementById('vf-feld');
  const bildfeld = document.getElementById('vf-bild');
  const netzBild = document.getElementById('vf-netz');
  const leiste = document.getElementById('vf-reiter');
  const halt = document.getElementById('vf-halt');
  if (!feld || !bildfeld || !netzBild || !leiste || !halt) { return; }

  const schritte = DATEN.schritte;
  const saetze = Array.prototype.slice.call(feld.querySelectorAll('.vf-satz'));
  const reiter = Array.prototype.slice.call(leiste.querySelectorAll('[role="tab"]'));
  if (saetze.length !== schritte.length || reiter.length !== schritte.length) { return; }

  // Von selbst läuft die Vorführung erst ab dieser Breite. Die Grenze ist
  // dieselbe wie in stil.css.
  const breit = window.matchMedia('(min-width: 44rem)');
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

  // Das Bild eines Schritts: oben das Eingabefeld mit dem Befehl, darunter
  // das Ergebnis. Das Feld sieht aus wie die Eingabe eines KI-Chats, ist aber
  // keine: Plus und Pfeil sind nur gezeichnet, keine Knöpfe, und für
  // Screenreader nicht da. Vorgelesen wird der Befehl aus dem Platzhalter.
  function szeneBauen(s) {
    const root = el('div', 'vf-szene');
    const eingabe = el('div', 'vf-eingabe');
    const zeile = el('p', 'vf-befehl');
    const tipp = el('span', 'vf-tipp');
    tipp.setAttribute('aria-hidden', 'true');
    zeile.appendChild(el('code', 'vf-platz', s.befehl));
    zeile.appendChild(tipp);
    const zier = el('div', 'vf-zier');
    zier.setAttribute('aria-hidden', 'true');
    zier.appendChild(zeichen('vf-plus', 'M8 3v10M3 8h10'));
    zier.appendChild(zeichen('vf-senden', 'M8 13V3.5M3.5 8 8 3.5 12.5 8'));
    eingabe.appendChild(zeile);
    eingabe.appendChild(zier);
    root.appendChild(eingabe);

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
    bildfeld.appendChild(root);

    let lauf = 0;
    let uhr = 0;
    let gespielt = false;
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
      gespielt = true;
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
    fertig();
    return {
      root: root,
      spielen: spielen,
      fertig: fertig,
      gespielt: function () { return gespielt; }
    };
  }

  document.documentElement.classList.add('mit-vf');
  const szenen = schritte.map(szeneBauen);

  let schritt = 0;       // der gezeigte Schritt
  let laeuft = false;    // der Selbstlauf
  let zuEnde = false;    // er ist einmal durchgelaufen
  let sichtbar = false;  // das Feld ist zur Hälfte im Fenster
  let maus = false;      // die Maus liegt über dem Feld
  let warDa = false;
  let vergangen = 0;     // so lange steht der Schritt schon, in Millisekunden
  let zuletzt = 0;
  let bild = 0;

  function selbstlauf() { return breit.matches && !ruhig.matches; }

  // Der Strich unter dem gewählten Reiter: voll, oder so weit wie die Zeit
  function strich() {
    reiter.forEach(function (r, k) {
      const anteil = k !== schritt ? 0 : (laeuft ? Math.min(1, vergangen / DATEN.dauer) : 1);
      r.style.setProperty('--vf-fort', anteil.toFixed(3));
    });
  }

  function knopf() {
    const zeigt = laeuft ? 'pause' : (zuEnde ? 'neu' : 'start');
    halt.hidden = !selbstlauf();
    halt.setAttribute('data-zeigt', zeigt);
    halt.setAttribute('aria-label', zeigt === 'pause' ? 'Anhalten' : (zeigt === 'neu' ? 'Nochmal abspielen' : 'Abspielen'));
    // Solange es von selbst läuft, liest ein Screenreader die Wechsel nicht vor
    feld.setAttribute('aria-live', laeuft ? 'off' : 'polite');
  }

  // Einen Schritt zeigen. wie: 'neu' spielt ihn ab, 'einmal' nur, wenn er
  // noch nie getippt wurde (sonst steht er fertig da), false zeigt den
  // fertigen Stand.
  function zeigen(n, wie) {
    schritt = n;
    vergangen = 0;
    reiter.forEach(function (r, k) {
      r.setAttribute('aria-selected', k === n ? 'true' : 'false');
      r.tabIndex = k === n ? 0 : -1;
    });
    szenen.forEach(function (s, k) { s.root.classList.toggle('aktiv', k === n); });
    saetze.forEach(function (s, k) { s.classList.toggle('aktiv', k === n); });
    feld.setAttribute('aria-labelledby', reiter[n].id);
    if (wie === 'neu' || (wie === 'einmal' && !szenen[n].gespielt())) {
      szenen[n].spielen();
    } else {
      szenen[n].fertig();
    }
    strich();
  }

  // Die Zeit läuft nur, solange das Feld zu sehen ist und die Maus nicht
  // darüber liegt. Nach dem letzten Schritt ist Schluss, ohne Schleife.
  function takt(jetzt) {
    bild = 0;
    if (!laeuft) { return; }
    if (sichtbar && !maus) { vergangen += Math.min(100, jetzt - zuletzt); }
    zuletzt = jetzt;
    if (vergangen >= DATEN.dauer) {
      if (schritt < schritte.length - 1) {
        zeigen(schritt + 1, 'neu');
      } else {
        laeuft = false;
        zuEnde = true;
        strich();
        knopf();
        return;
      }
    }
    strich();
    bild = window.requestAnimationFrame(takt);
  }

  function starten() {
    if (!selbstlauf()) { return; }
    laeuft = true;
    zuEnde = false;
    zuletzt = window.performance.now();
    if (!bild) { bild = window.requestAnimationFrame(takt); }
    strich();
    knopf();
  }

  function anhalten() {
    laeuft = false;
    strich();
    knopf();
  }

  // Wer einen Schritt wählt, sieht ihn beim ersten Mal getippt. Wer zu einem
  // Schritt zurückkommt, findet ihn fertig vor. Wer den gewählten Reiter noch
  // einmal drückt, spielt den Schritt neu ab.
  function waehlen(n) {
    const nochmal = n === schritt && warDa;
    warDa = true;        // wer selbst wählt, wird nicht mehr auf den Anfang gesetzt
    zuEnde = false;
    anhalten();
    zeigen(n, nochmal ? 'neu' : 'einmal');
  }

  halt.addEventListener('click', function () {
    if (laeuft) { anhalten(); return; }
    if (zuEnde) { zeigen(0, 'neu'); }
    starten();
  });

  reiter.forEach(function (r, k) {
    r.addEventListener('click', function () { waehlen(k); });
    r.addEventListener('keydown', function (ereignis) {
      let ziel = -1;
      if (ereignis.key === 'ArrowRight') { ziel = (k + 1) % reiter.length; }
      if (ereignis.key === 'ArrowLeft') { ziel = (k - 1 + reiter.length) % reiter.length; }
      if (ereignis.key === 'Home') { ziel = 0; }
      if (ereignis.key === 'End') { ziel = reiter.length - 1; }
      if (ziel === -1) { return; }
      ereignis.preventDefault();
      waehlen(ziel);
      reiter[ziel].focus();
    });
  });

  // Wer mit der Tastatur ins Feld oder auf die Reiter kommt, liest oder
  // wählt: Der Selbstlauf hält an und läuft erst auf den runden Knopf weiter.
  // Ein Mausklick setzt den Fokus auch, zählt hier aber nicht.
  function mitTastatur(element) {
    try { return element.matches(':focus-visible'); } catch (fehler) { return true; }
  }
  function tastaturFokus(ereignis) {
    if (laeuft && mitTastatur(ereignis.target)) { anhalten(); }
  }
  // Steht der Fokus der Tastatur schon im Feld oder auf den Reitern? Wer mit
  // der Tabulatortaste ankommt, ist oft dort, bevor das Feld als sichtbar gilt.
  function tastaturDrin() {
    const wo = document.activeElement;
    return Boolean(wo) && (feld.contains(wo) || leiste.contains(wo)) && mitTastatur(wo);
  }
  feld.addEventListener('focusin', tastaturFokus);
  leiste.addEventListener('focusin', tastaturFokus);

  // Nur eine echte Maus hält die Zeit an, und erst, wenn sie sich über dem
  // Feld bewegt. Ein Finger auf einem Tablet käme nie wieder „herunter“,
  // dort gibt es den runden Knopf. Und wer scrollt, hat den Zeiger oft schon
  // dort liegen, wo das Feld dann ankommt: Der Browser meldet das wie eine
  // Bewegung, der Ort des Zeigers auf dem Bildschirm bleibt aber gleich.
  let zeiger = null;
  feld.addEventListener('pointermove', function (ereignis) {
    if (ereignis.pointerType !== 'mouse') { return; }
    if (zeiger && (zeiger[0] !== ereignis.screenX || zeiger[1] !== ereignis.screenY)) { maus = true; }
    zeiger = [ereignis.screenX, ereignis.screenY];
  });
  feld.addEventListener('pointerleave', function () { maus = false; zeiger = null; });

  function imFenster(da) {
    sichtbar = da;
    if (da && !warDa) {
      warDa = true;
      zeigen(0, 'neu');
      if (!tastaturDrin()) { starten(); }
    }
  }
  if ('IntersectionObserver' in window) {
    // Zur Hälfte im Fenster, oder das Feld füllt das halbe Fenster (sehr
    // schmale Fenster oder große Schrift: das Feld ist dann höher als das Fenster)
    new window.IntersectionObserver(function (eintraege) {
      const e = eintraege[eintraege.length - 1];
      const fenster = e.rootBounds ? e.rootBounds.height : window.innerHeight;
      imFenster(e.intersectionRatio >= 0.5 || e.intersectionRect.height >= fenster * 0.5);
    }, { threshold: [0, 0.125, 0.25, 0.375, 0.5, 0.75, 1] }).observe(feld);
  } else {
    imFenster(true);
  }

  function umstellen() {
    if (!selbstlauf() && laeuft) { anhalten(); }
    knopf();
  }
  breit.addEventListener('change', umstellen);
  ruhig.addEventListener('change', umstellen);

  zeigen(0, false);
  knopf();
}());
