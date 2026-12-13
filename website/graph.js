/*
  Hintergrund der knowLinked-Seite: ein Wissensgraph im Zeitraffer.
  Punkte erscheinen, Kanten wachsen von Punkt zu Punkt, verbundene Punkte
  rücken zusammen. Danach kommt das Bild zur Ruhe und steht. Nur ab und zu
  leuchtet ein Knoten mit seinen Nachbarn kurz auf; dazwischen läuft keine
  Schleife, das schont den Akku.

  Bei "prefers-reduced-motion: reduce" entsteht ein stehendes Bild.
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

  const BILD_MS = 33;        // höchstens rund 30 Bilder pro Sekunde
  const AUFBAU_MS = 14000;   // so lange dauert der Zeitraffer ungefähr
  const FEDER = 70;          // Wunschlänge einer Kante in Pixeln
  const REICHWEITE = 210;    // weiter entfernte Punkte verbinden sich nicht

  let breite = 0;
  let hoehe = 0;
  let punkte = [];
  let kanten = [];
  let zielPunkte = 0;
  let zielKanten = 0;
  let waerme = 0;
  let schrittMs = 140;
  let naechsterSchritt = 0;
  let naechsterPuls = 0;
  let letztesBild = 0;
  let bildId = 0;
  let fertigSeit = 0;        // Zeitpunkt, zu dem der Aufbau abgeschlossen war
  let pulsUhr = 0;
  let farben = { punkt: '#999', kante: '#555', akzent: '#f0b860' };

  function farbenLesen() {
    const stil = getComputedStyle(document.documentElement);
    const lies = function (name, ersatz) {
      return stil.getPropertyValue(name).trim() || ersatz;
    };
    farben = {
      punkt: lies('--graph-punkt', farben.punkt),
      kante: lies('--graph-kante', farben.kante),
      akzent: lies('--graph-akzent', farben.akzent)
    };
  }

  function groesseSetzen() {
    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    breite = window.innerWidth;
    hoehe = window.innerHeight;
    canvas.width = Math.round(breite * dpr);
    canvas.height = Math.round(hoehe * dpr);
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  }

  function punktAnlegen(fertig) {
    const x = 20 + Math.random() * (breite - 40);
    const y = 20 + Math.random() * (hoehe - 40);
    punkte.push({
      x: x, y: y, hx: x, hy: y, vx: 0, vy: 0,
      grad: 0, radius: 2.2, alter: fertig ? 1 : 0, glut: 0,
      phase: Math.random() * Math.PI * 2,
      nachbarn: []
    });
  }

  // Eine neue Kante: von einem Punkt mit wenigen Kanten zum nächsten noch
  // nicht verbundenen in seiner Nähe. Gut vernetzte Punkte ziehen etwas
  // stärker an, so entstehen mehrere kleine Knotenpunkte statt eines großen.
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
      const wert = abstand / (1 + 0.22 * pb.grad);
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

  function altern(dt) {
    for (let i = 0; i < punkte.length; i++) {
      const p = punkte[i];
      if (p.alter < 1) { p.alter = Math.min(1, p.alter + dt / 600); }
      if (p.glut > 0) { p.glut = Math.max(0, p.glut - dt / 1800); }
      const zielRadius = Math.min(2.2 + 1.15 * Math.sqrt(p.grad), 8);
      p.radius += (zielRadius - p.radius) * 0.1;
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
      px[i] = p.x + Math.sin(zeit * 0.00042 + p.phase) * 3.5 * atmen;
      py[i] = p.y + Math.cos(zeit * 0.00035 + p.phase * 1.7) * 3.5 * atmen;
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
      if (!fertigSeit) { fertigSeit = zeit; }
      if (zeit >= naechsterPuls) {
        puls();
        naechsterPuls = zeit + 4500 + Math.random() * 3000;
      }
    }

    // Nach dem Aufbau wiegt sich das Bild noch acht Sekunden und kommt dann
    // über sechs Sekunden zum Stehen.
    const atmen = fertigSeit ? 1 - Math.min(1, Math.max(0, zeit - fertigSeit - 8000) / 6000) : 1;

    if (waerme > 0) { kraefte(); }
    altern(schrittweite);
    zeichnen(zeit, atmen);

    if (atmen === 0 && waerme === 0 && !glueht()) {
      // Ruhe: Schleife beenden, den nächsten Puls über eine Uhr anstoßen
      anhalten();
      naechsterPuls = Infinity;
      pulsUhr = setTimeout(function () {
        pulsUhr = 0;
        if (document.hidden || ruhig.matches) { return; }
        puls();
        letztesBild = 0;
        bildId = requestAnimationFrame(bild);
      }, 7000 + Math.random() * 5000);
    }
  }

  function glueht() {
    for (let i = 0; i < punkte.length; i++) {
      if (punkte[i].glut > 0 || punkte[i].alter < 1) { return true; }
    }
    for (let k = 0; k < kanten.length; k++) {
      if (kanten[k].glut > 0 || kanten[k].weg < 1) { return true; }
    }
    return false;
  }

  function anhalten() {
    if (bildId) { cancelAnimationFrame(bildId); bildId = 0; }
    if (pulsUhr) { clearTimeout(pulsUhr); pulsUhr = 0; }
  }

  function starten() {
    anhalten();
    farbenLesen();
    groesseSetzen();
    punkte = [];
    kanten = [];
    waerme = 0;
    fertigSeit = 0;
    zielPunkte = Math.max(28, Math.min(120, Math.round(breite * hoehe / 11500)));
    zielKanten = Math.round(zielPunkte * 1.25);

    if (ruhig.matches) {
      // stehendes Bild: alles sofort aufbauen, ausschwingen lassen, einmal zeichnen
      while (!aufbauFertig()) { schritt(true); }
      for (let i = 0; i < 320; i++) { waerme = Math.max(waerme, 0.3); kraefte(); }
      waerme = 0;
      altern(100000);
      for (let i = 0; i < 60; i++) { altern(16); }
      zeichnen(0, 0);
      return;
    }

    const start = Math.round(zielPunkte * 0.5);
    for (let i = 0; i < start; i++) { punktAnlegen(false); }
    const schritte = (zielPunkte - start) + zielKanten;
    schrittMs = Math.max(90, Math.min(260, AUFBAU_MS / schritte));
    letztesBild = 0;
    naechsterSchritt = 0;
    if (!document.hidden) { bildId = requestAnimationFrame(bild); }
  }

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
      for (let i = 0; i < punkte.length; i++) {
        const p = punkte[i];
        p.x *= fx; p.hx *= fx;
        p.y *= fy; p.hy *= fy;
      }
      if (!bildId) { zeichnen(0, 0); }
    }, 200);
  });

  document.addEventListener('visibilitychange', function () {
    if (document.hidden) {
      anhalten();
    } else if (!ruhig.matches && !bildId && !pulsUhr) {
      letztesBild = 0;
      bildId = requestAnimationFrame(bild);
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
