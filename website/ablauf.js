/*
  Vorführung „So geht es nach dem Klick“ im Reiter Windows: eine Bühne, die
  wie ein kurzes Video abläuft. Ein gezeichneter Mauszeiger klickt, danach
  sieht man, was passiert. Aufbau und Muster wie vorfuehrung.js, nur hängt
  hier jedes Bild allein von der Stelle in der Zeit ab: Anhalten hält es
  wirklich an, und mit Ton gibt die Aufnahme die Zeit vor.
  Die Zeichnungen und Untertitel stehen in index.html, ohne JavaScript stehen
  sie als Liste da. Keine Cookies, kein Speicher im Browser, keine
  Netzwerkzugriffe.
*/
(function () {
  'use strict';

  /*
    Die Prüfung im Repo (.github/scripts/website-pruefen.py) liest den Block
    zwischen den beiden Marken als JSON: doppelte Anführungszeichen, kein
    Komma am Ende, keine Kommentare. Alle Zeiten in Millisekunden ab Beginn
    des Schritts, alle Orte in Einheiten des Bilds (320 mal 200).

    schritte:  ein Eintrag je Listenpunkt in #ablauf, gleiche Reihenfolge.
      text:    Untertitel, wörtlich wie in index.html.
      sprechtext: was jemand dazu vorliest, etwas länger als der Untertitel.
      sprechzeit: so lang darf die Aufnahme höchstens sein.
      ton:     die Tondatei des Schritts, "ton/ablauf-1.mp3" und so weiter.
               Noch keine: null. Erst wenn alle Schritte eine haben,
               erscheint der Knopf „Mit Ton“.
      dauer:   so lange läuft der Schritt. Mit Ton wartet er zusätzlich, bis
               die Aufnahme zu Ende ist.
      stand:   diese Stelle zeigt das stehende Bild (Blättern in der Pause,
               „Bewegung reduzieren“). Das Bild in index.html zeigt dieselbe.
      maus:    Weg des Zeigers: Zeit, x, y. Dazwischen bewegt er sich weich.
      klicks:  zu diesen Zeiten klickt er.
      teile:   was erst kommt oder wieder geht: von, bis (null: bleibt).
               Der Name steht als data-teil an der Zeichnung.
      fuellt:  Balken, die sich füllen: von, bis.
  */
  /* DATEN-ANFANG */
  const DATEN = {
    "schritte": [
      {
        "text": "Klicke auf „Für Windows laden“.",
        "sprechtext": "Klicke auf „Für Windows laden“. Dein Browser zeigt dir danach die geladene Datei.",
        "sprechzeit": 6500,
        "ton": null,
        "dauer": 4600,
        "stand": 4600,
        "maus": [[0, 262, 172], [500, 262, 172], [1500, 176, 152]],
        "klicks": [1700],
        "teile": {"datei": [2100, null]},
        "fuellt": {}
      },
      {
        "text": "Klicke die Datei in deinen Downloads doppelt an.",
        "sprechtext": "Öffne deinen Ordner Downloads. Dort klickst du die Datei doppelt an.",
        "sprechzeit": 6000,
        "ton": null,
        "dauer": 4200,
        "stand": 2470,
        "maus": [[0, 268, 170], [700, 268, 170], [1700, 166, 96]],
        "klicks": [2000, 2300],
        "teile": {"gewaehlt": [2000, null]},
        "fuellt": {}
      },
      {
        "text": "Windows fragt nach. Klicke auf „Ausführen“.",
        "sprechtext": "Windows fragt jetzt nach, das ist normal. Klicke auf „Ausführen“.",
        "sprechzeit": 5500,
        "ton": null,
        "dauer": 4800,
        "stand": 2870,
        "maus": [[0, 166, 96], [1300, 166, 96], [2300, 138, 150]],
        "klicks": [2700],
        "teile": {"frage": [300, 3500]},
        "fuellt": {}
      },
      {
        "text": "Klicke auf „Jetzt einrichten“ und warte kurz.",
        "sprechtext": "Das Fenster von knowLinked geht auf. Klicke auf „Jetzt einrichten“. Es legt deinen Studien-Ordner an und installiert, was noch fehlt. Das dauert ein paar Minuten.",
        "sprechzeit": 10000,
        "ton": null,
        "dauer": 7600,
        "stand": 2470,
        "maus": [[0, 138, 150], [1000, 138, 150], [2000, 230, 140], [3000, 230, 140], [3800, 268, 176]],
        "klicks": [2300],
        "teile": {
          "knopf": [0, 2700],
          "laeuft": [2900, null],
          "haken1": [3700, null],
          "haken2": [4700, null],
          "haken3": [5700, null],
          "haken4": [6500, null]
        },
        "fuellt": {"balken": [3100, 6500]}
      }
    ]
  };
  /* DATEN-ENDE */

  const film = document.getElementById('ablauf');
  const steuer = document.getElementById('ablauf-steuer');
  const halt = document.getElementById('ablauf-halt');
  const zurueck = document.getElementById('ablauf-zurueck');
  const vor = document.getElementById('ablauf-vor');
  const leiste = document.getElementById('ablauf-leiste');
  const tonKnopf = document.getElementById('ablauf-ton');
  if (!film || !steuer || !halt || !zurueck || !vor || !leiste || !tonKnopf) { return; }

  const schritte = DATEN.schritte;
  const punkte = Array.prototype.slice.call(film.children);
  const striche = Array.prototype.slice.call(leiste.children);
  if (punkte.length !== schritte.length || striche.length !== schritte.length) { return; }

  const ruhig = window.matchMedia('(prefers-reduced-motion: reduce)');
  const BLENDE = 250;   // so lange kommt oder geht ein Teil
  const KLICK = 400;    // so lange steht der Ring eines Klicks

  function anteil(t, von, bis) { return Math.max(0, Math.min(1, (t - von) / (bis - von))); }
  function weich(a) { return a * a * (3 - 2 * a); }

  // Wo der Zeiger zur Zeit t steht
  function ort(weg, t) {
    let i = 0;
    while (i < weg.length - 1 && t >= weg[i + 1][0]) { i += 1; }
    const a = weg[i];
    const b = weg[Math.min(i + 1, weg.length - 1)];
    const w = a === b ? 0 : weich(anteil(t, a[0], b[0]));
    return [a[1] + (b[1] - a[1]) * w, a[2] + (b[2] - a[2]) * w];
  }

  // Ein Bild so zeichnen, wie es an der Stelle t aussieht. Es hängt von
  // nichts anderem ab, deshalb kann man überall anhalten und hinspringen.
  function malen(n, t) {
    const s = schritte[n];
    const bild = punkte[n];
    const teil = function (name) { return bild.querySelector('[data-teil="' + name + '"]'); };
    Object.keys(s.teile).forEach(function (name) {
      const von = s.teile[name][0];
      const bis = s.teile[name][1];
      const da = von === 0 ? 1 : anteil(t, von, von + BLENDE);
      const weg = bis === null ? 0 : anteil(t, bis, bis + BLENDE);
      teil(name).setAttribute('opacity', (da * (1 - weg)).toFixed(3));
    });
    Object.keys(s.fuellt).forEach(function (name) {
      teil(name).setAttribute('stroke-dashoffset', (1 - anteil(t, s.fuellt[name][0], s.fuellt[name][1])).toFixed(3));
    });
    const hier = ort(s.maus, t);
    const stelle = 'translate(' + hier[0].toFixed(1) + ' ' + hier[1].toFixed(1) + ')';
    let ring = -1;
    s.klicks.forEach(function (k) { if (t >= k && t < k + KLICK) { ring = (t - k) / KLICK; } });
    const klick = bild.querySelector('.klick');
    klick.setAttribute('transform', stelle);
    klick.setAttribute('r', (7 + 9 * Math.max(0, ring)).toFixed(1));
    klick.setAttribute('opacity', ring < 0 ? '0' : (1 - ring).toFixed(3));
    // Der Knopf unter dem Zeiger gibt beim Klick kurz nach
    const ziel = bild.querySelector('[data-ziel]');
    if (ziel) { ziel.classList.toggle('gedrueckt', ring >= 0 && ring < 0.4); }
    bild.querySelector('.zeiger').setAttribute('transform', stelle + (ring >= 0 && ring < 0.4 ? ' scale(0.88)' : ''));
  }

  let schritt = 0;       // der gezeigte Schritt
  let stelle = 0;        // die Stelle darin, in Millisekunden
  let laeuft = false;
  let steht = false;     // gezeigt wird das stehende Bild, nicht eine Stelle im Lauf
  let zuEnde = false;
  let zuSehen = false;   // ein Stück der Bühne ist im Fenster
  let halb = false;      // sie ist zur Hälfte im Fenster
  let vonHand = false;   // jemand hat selbst auf Abspielen oder „Mit Ton“ gedrückt
  let warDa = false;
  let zuletzt = 0;
  let bild = 0;

  // Der Ton: eine Aufnahme je Schritt, abgespielt von einem einzigen Element.
  // Es entsteht erst beim Druck auf „Mit Ton“, vorher wird nichts geladen.
  const hatTon = schritte.every(function (s) { return s.ton; });
  let mitTon = false;
  let ton = null;
  let tonSchritt = -1;   // zu diesem Schritt gehört, was im Element steckt

  // Den Ton dem Bild nachführen: Er läuft nur, wenn auch das Bild läuft
  function tonFolgen() {
    if (!ton) { return; }
    if (!mitTon || !laeuft || !sichtbar()) { ton.pause(); return; }
    if (tonSchritt !== schritt) {
      tonSchritt = schritt;
      ton.src = schritte[schritt].ton;
    }
    if (ton.paused && !ton.ended) {
      // Abgebrochen wird auch beim Blättern, das ist kein Fehler
      ton.play().catch(function (fehler) { if (fehler.name !== 'AbortError') { ohneTon(); } });
    }
  }

  // Lässt sich eine Aufnahme nicht abspielen, geht es ohne Ton weiter
  function ohneTon() {
    mitTon = false;
    if (ton) { ton.pause(); }
    knoepfe();
  }

  // Die Zeit läuft, wenn die Bühne zur Hälfte zu sehen ist. Wer selbst auf
  // Abspielen drückt, sieht ihr zu, dann reicht ein Stück.
  function sichtbar() { return !document.hidden && (halb || (vonHand && zuSehen)); }

  function strich() {
    striche.forEach(function (s, k) {
      const voll = k < schritt || (k === schritt && steht) ? 1 : (k > schritt ? 0 : anteil(stelle, 0, schritte[k].dauer));
      s.style.setProperty('--ab-fort', voll.toFixed(3));
    });
  }

  function knoepfe() {
    const zeigt = laeuft ? 'pause' : (zuEnde ? 'neu' : 'start');
    halt.hidden = ruhig.matches;
    tonKnopf.hidden = ruhig.matches || !hatTon;
    tonKnopf.setAttribute('aria-pressed', mitTon ? 'true' : 'false');
    halt.setAttribute('data-zeigt', zeigt);
    halt.setAttribute('aria-label', zeigt === 'pause' ? 'Anhalten' : (zeigt === 'neu' ? 'Nochmal abspielen' : 'Abspielen'));
    // aria-disabled statt disabled: der Fokus der Tastatur bleibt am Knopf
    zurueck.setAttribute('aria-disabled', schritt === 0 ? 'true' : 'false');
    vor.setAttribute('aria-disabled', schritt === schritte.length - 1 ? 'true' : 'false');
    steuer.setAttribute('aria-label', 'Vorführung steuern, Schritt ' + (schritt + 1) + ' von ' + schritte.length);
    // Solange es von selbst läuft, liest ein Screenreader die Wechsel nicht vor
    film.setAttribute('aria-live', laeuft ? 'off' : 'polite');
  }

  // Einen Schritt zeigen: abspielbereit von vorn, oder als stehendes Bild
  function zeigen(n, stehend) {
    schritt = n;
    tonSchritt = -1;     // die Aufnahme beginnt von vorn
    steht = stehend;
    zuEnde = false;
    stelle = stehend ? schritte[n].stand : 0;
    malen(n, stelle);
    punkte.forEach(function (p, k) { p.classList.toggle('aktiv', k === n); });
    strich();
    knoepfe();
  }

  // Wie weit der Schritt ist. Solange eine Aufnahme spricht, gibt sie die
  // Stelle vor, sonst zählt die Uhr.
  function weiter(jetzt) {
    if (mitTon && sichtbar() && tonSchritt === schritt && !ton.ended) {
      zuletzt = jetzt;
      return Math.max(stelle, ton.currentTime * 1000);
    }
    const dazu = sichtbar() ? Math.min(100, Math.max(0, jetzt - zuletzt)) : 0;
    zuletzt = jetzt;
    return stelle + dazu;
  }

  // Nach dem letzten Schritt ist Schluss, ohne Schleife
  function takt(jetzt) {
    bild = 0;
    if (!laeuft) { return; }
    tonFolgen();
    stelle = Math.min(weiter(jetzt), schritte[schritt].dauer);
    if (stelle >= schritte[schritt].dauer && (!mitTon || ton.ended)) {
      if (schritt < schritte.length - 1) {
        zeigen(schritt + 1, false);
      } else {
        laeuft = false;
        zuEnde = true;
        knoepfe();
      }
    }
    malen(schritt, stelle);
    strich();
    if (laeuft) { bild = window.requestAnimationFrame(takt); }
  }

  function starten() {
    if (ruhig.matches) { return; }
    if (zuEnde) { zeigen(0, false); } else if (steht) { zeigen(schritt, false); }
    laeuft = true;
    zuletzt = window.performance.now();
    if (!bild) { bild = window.requestAnimationFrame(takt); }
    knoepfe();
  }

  function anhalten() {
    laeuft = false;
    tonFolgen();
    knoepfe();
  }

  // Läuft es, geht es im neuen Schritt weiter. Steht es, kommt das stehende Bild.
  function blaettern(richtung) {
    const ziel = schritt + richtung;
    if (ziel < 0 || ziel >= schritte.length) { return; }
    warDa = true;
    zeigen(ziel, !laeuft);
    // Wer selbst blättert, bekommt den Satz auch im Lauf vorgelesen
    film.setAttribute('aria-live', 'polite');
  }

  halt.addEventListener('click', function () {
    warDa = true;
    vonHand = true;
    if (laeuft) { anhalten(); } else { starten(); }
  });
  // „Mit Ton“ spricht den Schritt von vorn. Der erste Druck spielt sofort,
  // sonst erlauben manche Browser den Ton nicht.
  tonKnopf.addEventListener('click', function () {
    warDa = true;
    if (mitTon) { ohneTon(); return; }
    mitTon = true;
    vonHand = true;
    if (!ton) {
      ton = new window.Audio();
      ton.addEventListener('error', ohneTon);
      // Hält die Medientaste oder das System den Ton an, hält alles an
      ton.addEventListener('pause', function () {
        if (mitTon && laeuft && sichtbar() && ton.paused && !ton.ended && tonSchritt === schritt) { anhalten(); }
      });
    }
    if (!zuEnde) { zeigen(schritt, false); }
    starten();
    tonFolgen();
  });
  zurueck.addEventListener('click', function () { blaettern(-1); });
  vor.addEventListener('click', function () { blaettern(1); });

  // Wer die Datei wirklich lädt, hat den ersten Schritt hinter sich: Es geht
  // beim zweiten weiter. Die Zeit zählt erst, wenn die Bühne zu sehen ist.
  const laden = document.querySelector('#laden-windows .knopf');
  if (laden) {
    laden.addEventListener('click', function () {
      warDa = true;
      vonHand = false;
      zeigen(1, ruhig.matches);
      starten();
    });
  }

  document.addEventListener('visibilitychange', tonFolgen);

  function imFenster(einStueck, zurHaelfte) {
    zuSehen = einStueck;
    halb = zurHaelfte;
    tonFolgen();
    if (halb && !warDa) {
      warDa = true;
      starten();
    }
  }

  ruhig.addEventListener('change', function () {
    if (ruhig.matches) { ohneTon(); laeuft = false; zeigen(schritt, true); }
    knoepfe();
  });

  document.documentElement.classList.add('mit-ablauf');
  steuer.hidden = false;
  zeigen(0, ruhig.matches);

  if ('IntersectionObserver' in window) {
    // Zur Hälfte im Fenster, oder die Bühne füllt das halbe Fenster
    new window.IntersectionObserver(function (eintraege) {
      const e = eintraege[eintraege.length - 1];
      const fenster = e.rootBounds ? e.rootBounds.height : window.innerHeight;
      imFenster(e.isIntersecting, e.isIntersecting && (e.intersectionRatio >= 0.5 || e.intersectionRect.height >= fenster * 0.5));
    }, { threshold: [0, 0.125, 0.25, 0.375, 0.5, 0.75, 1] }).observe(film);
  } else {
    zuSehen = true;    // ohne Beobachter startet nichts von selbst, nur der Knopf
  }
}());
