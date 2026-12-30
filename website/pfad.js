/*
  Der Pfad auf der knowLinked-Seite: zeigt, an welcher Station man ist, und
  bringt einen mit einem Klick zur nächsten. Mit dem Finger rastet der Browser
  selbst ein (scroll-snap in stil.css). Mit Maus, Touchpad und Tastatur scrollt
  man frei; wer zwischen zwei Stationen stehen bleibt, wird in seine Richtung
  weitergebracht. Ohne JavaScript sind
  „Weiter“ und die Punkte gewöhnliche Links.
  Keine Cookies, kein Speicher im Browser, keine Netzwerkzugriffe.
*/
(function () {
  'use strict';

  const pfad = document.getElementById('pfad');
  if (!pfad) { return; }

  const wurzel = document.documentElement;
  const links = Array.prototype.slice.call(pfad.querySelectorAll('a'));
  const stationen = links.map(function (a) { return document.querySelector(a.getAttribute('href')); });
  const nachlesen = document.getElementById('nachlesen');
  const halte = nachlesen ? stationen.concat(nachlesen) : stationen;
  const ruhig = window.matchMedia('(prefers-reduced-motion: reduce)');

  // Eingerastet wird nur, wenn jede Station ganz ins Fenster passt. Bei
  // großer Schrift oder im niedrigen Fenster bliebe sonst etwas verborgen.
  function rasten() {
    const passt = stationen.every(function (s) { return s.offsetHeight <= window.innerHeight + 1; });
    wurzel.classList.toggle('rastet', passt && !ruhig.matches);
  }

  // Solange die Seite zu einer Station fährt, ist das Einrasten des Browsers
  // aus (.faehrt in stil.css). Safari auf dem iPhone merkt sich sonst die
  // Station, auf der zuletzt ein Finger eingerastet ist, und springt nach
  // jedem „Weiter“ dorthin zurück. Das Ende der Fahrt erkennt eine kurze
  // Ruhe beim Scrollen, denn „scrollend“ kennt nicht jeder Browser.
  let fahrt = 0;          // Uhr bis zum Ende der Fahrt, 0 = keine Fahrt
  let wohin = null;       // das Ziel der Fahrt
  let beruehrt = false;   // ein Finger hat die Fahrt angehalten
  let gewischt = false;   // und dabei gewischt, nicht nur getippt
  let fingerY = 0;
  function fahren(frist) {
    window.clearTimeout(fahrt);
    fahrt = window.setTimeout(ankommen, frist);
    wurzel.classList.add('faehrt');
  }
  function abstand(s) { return Math.abs(s.getBoundingClientRect().top); }
  // Nach einem Tippen geht es weiter zum Ziel, nach einem Wischen zur nächsten
  // Station. In „Zum Nachlesen“ bleibt man, wo man hingewischt hat.
  function ankommen() {
    if (beruehrt && wurzel.classList.contains('rastet')) {
      const frei = gewischt && nachlesen && nachlesen.getBoundingClientRect().top <= 0;
      const ziel = gewischt ? halte.reduce(function (a, b) { return abstand(b) < abstand(a) ? b : a; }) : wohin;
      if (!frei && abstand(ziel) > 2) { hin(ziel); return; }
    }
    fahrt = 0;
    wurzel.classList.remove('faehrt');
  }
  window.addEventListener('scroll', function () { if (fahrt) { fahren(200); } }, { passive: true });
  window.addEventListener('touchstart', function (ereignis) {
    if (!fahrt) { return; }
    beruehrt = true;
    fingerY = ereignis.changedTouches[0].clientY;
    fahren(10000);
  }, { passive: true });
  // „touchcancel“ heißt: Der Browser scrollt jetzt selbst mit dem Finger
  ['touchend', 'touchcancel'].forEach(function (art) {
    window.addEventListener(art, function (ereignis) {
      if (!fahrt) { return; }
      if (art === 'touchcancel' || Math.abs(ereignis.changedTouches[0].clientY - fingerY) > 10) { gewischt = true; }
      fahren(200);
    }, { passive: true });
  });

  function hin(ziel, sofort) {
    wohin = ziel;
    beruehrt = false;
    gewischt = false;
    fahren(400);
    ziel.scrollIntoView({ behavior: sofort || ruhig.matches ? 'instant' : 'smooth', block: 'start' });
  }

  // Mit der Maus: Das Scrollen ist zu Ende, aber zwischen zwei Stationen. Dann
  // geht es in dieselbe Richtung bis zur nächsten. Das gilt nur, wenn jemand
  // selbst gescrollt hat, nicht nach einem Sprung der Suche im Browser oder der
  // Tabulatortaste. Ab „Zum Nachlesen“ bleibt alles, wie es ist.
  const finger = window.matchMedia('(pointer: coarse)');
  let ruhe = 0;          // hier stand die Seite zuletzt still
  let selbst = false;    // Rad, Finger oder Taste seit dem letzten Stillstand
  const TASTEN = ['ArrowDown', 'ArrowUp', 'PageDown', 'PageUp', ' '];
  function merken(ereignis) {
    selbst = ereignis.type !== 'keydown' || TASTEN.indexOf(ereignis.key) >= 0;
  }
  ['wheel', 'touchstart', 'keydown'].forEach(function (art) {
    window.addEventListener(art, merken, { passive: true });
  });
  function ausrichten() {
    const vorher = ruhe;
    const war = selbst;
    ruhe = window.scrollY;
    selbst = false;
    if (!war || finger.matches || !wurzel.classList.contains('rastet')) { return; }
    const oben = halte.map(function (s) { return s.getBoundingClientRect().top; });
    if (oben[oben.length - 1] <= 1 || oben.some(function (y) { return Math.abs(y) <= 2; })) { return; }
    let n = 0;
    oben.forEach(function (y, k) { if (y < 0) { n = k; } });
    // Eine Station mit aufgeklappter Hilfe ist höher als das Fenster: darin
    // scrollt man frei
    if (halte[n].getBoundingClientRect().bottom >= window.innerHeight - 2) { return; }
    hin(halte[ruhe > vorher ? n + 1 : n]);
  }
  if ('onscrollend' in window) {
    window.addEventListener('scrollend', ausrichten);
  } else {
    let uhr = 0;
    window.addEventListener('scroll', function () {
      window.clearTimeout(uhr);
      uhr = window.setTimeout(ausrichten, 180);
    }, { passive: true });
  }

  // Die Station, die gerade die Mitte des Fensters füllt
  let jetzt = -1;
  function markieren() {
    const mitte = window.innerHeight / 2;
    let n = 0;
    stationen.forEach(function (s, k) { if (s.getBoundingClientRect().top <= mitte) { n = k; } });
    if (n === jetzt) { return; }
    jetzt = n;
    links.forEach(function (a, k) {
      a.classList.toggle('gegangen', k < n);
      if (k === n) { a.setAttribute('aria-current', 'step'); } else { a.removeAttribute('aria-current'); }
    });
    pfad.style.setProperty('--pfad-fort', (n / (links.length - 1)).toFixed(3));
  }

  let bild = 0;
  window.addEventListener('scroll', function () {
    if (bild) { return; }
    bild = window.requestAnimationFrame(function () { bild = 0; markieren(); });
  }, { passive: true });

  // Ein Klick auf „Weiter“ oder einen Punkt geht zur Station, ohne einen
  // Eintrag im Verlauf: „Zurück“ verlässt die Seite wie gewohnt.
  document.addEventListener('click', function (ereignis) {
    if (ereignis.defaultPrevented || ereignis.button !== 0 || ereignis.metaKey || ereignis.ctrlKey || ereignis.shiftKey) { return; }
    const a = ereignis.target.closest('.pfad a, .weiter a, .direkt, .marke');
    if (!a) { return; }
    const ziel = document.querySelector(a.getAttribute('href'));
    if (!ziel) { return; }
    ereignis.preventDefault();
    hin(ziel);
    // Tastatur und Screenreader gehen mit zur Überschrift
    // („Einrichten“ hat zwei, je nach Gerät ist eine zu sehen)
    const titel = Array.prototype.find.call(ziel.querySelectorAll('h1, h2'), function (h) {
      return h.offsetParent !== null;
    });
    if (titel) {
      titel.tabIndex = -1;
      titel.focus({ preventScroll: true });
    }
  });

  let warten = 0;
  window.addEventListener('resize', function () {
    window.clearTimeout(warten);
    warten = window.setTimeout(function () { rasten(); markieren(); }, 150);
  });
  ruhig.addEventListener('change', rasten);

  // Erst messen, wenn die anderen Skripte ihre Teile gezeigt haben
  window.addEventListener('load', function () {
    rasten();
    // Der Link vom Handy (#einrichten): Die Seite ist seit dem Sprung des
    // Browsers anders hoch geworden
    const ziel = window.location.hash.length > 1 && document.getElementById(window.location.hash.slice(1));
    if (ziel && ziel.closest('main')) { hin(ziel, true); }
    ruhe = window.scrollY;
    markieren();
  });
  markieren();
}());
