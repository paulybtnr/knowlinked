/*
  Bedienung der knowLinked-Seite: Wahl zwischen Mac und Windows und der
  Kopier-Knopf. Ohne JavaScript stehen beide Zeilen und beide Ausschnitte
  aus dem Terminal untereinander.
  Keine Cookies, kein Speicher im Browser, keine Netzwerkzugriffe.
*/
(function () {
  'use strict';

  const wahl = document.getElementById('wahl');
  if (!wahl) { return; }

  document.documentElement.classList.add('mit-js');

  const reiter = Array.prototype.slice.call(wahl.querySelectorAll('[role="tab"]'));
  const meldung = document.getElementById('meldung');

  function zeigen(aktiv, fokus) {
    reiter.forEach(function (knopf) {
      const an = knopf === aktiv;
      knopf.setAttribute('aria-selected', an ? 'true' : 'false');
      knopf.tabIndex = an ? 0 : -1;
      // Ein Reiter steuert sein Feld und seinen Ausschnitt aus dem Terminal.
      knopf.getAttribute('aria-controls').split(/\s+/).forEach(function (id) {
        const teil = document.getElementById(id);
        if (teil) { teil.hidden = !an; }
      });
    });
    if (meldung) { meldung.textContent = ''; }
    if (fokus) { aktiv.focus(); }
  }

  reiter.forEach(function (knopf, stelle) {
    knopf.addEventListener('click', function () { zeigen(knopf, false); });
    knopf.addEventListener('keydown', function (ereignis) {
      let ziel = -1;
      if (ereignis.key === 'ArrowRight') { ziel = (stelle + 1) % reiter.length; }
      if (ereignis.key === 'ArrowLeft') { ziel = (stelle - 1 + reiter.length) % reiter.length; }
      if (ereignis.key === 'Home') { ziel = 0; }
      if (ereignis.key === 'End') { ziel = reiter.length - 1; }
      if (ziel !== -1) {
        ereignis.preventDefault();
        zeigen(reiter[ziel], true);
      }
    });
  });

  // Vorauswahl nach dem Gerät; alles, was nicht Windows ist, bekommt den Mac.
  const geraet = (navigator.userAgentData && navigator.userAgentData.platform) ||
    navigator.platform || navigator.userAgent || '';
  const windows = /win/i.test(geraet);
  zeigen(document.getElementById(windows ? 'reiter-windows' : 'reiter-mac'), false);

  function melden(text) {
    if (!meldung) { return; }
    // erst leeren, damit auch derselbe Text ein zweites Mal angesagt wird
    meldung.textContent = '';
    setTimeout(function () { meldung.textContent = text; }, 60);
  }

  function markieren(element) {
    const bereich = document.createRange();
    bereich.selectNodeContents(element);
    const auswahl = window.getSelection();
    auswahl.removeAllRanges();
    auswahl.addRange(bereich);
  }

  Array.prototype.forEach.call(wahl.querySelectorAll('.kopieren'), function (knopf) {
    const quelle = document.getElementById(knopf.getAttribute('data-kopiert'));
    if (!quelle) { return; }
    knopf.hidden = false;
    knopf.addEventListener('click', function () {
      const text = quelle.textContent.trim();
      const ohneZwischenablage = function () {
        markieren(quelle);
        melden('Die Zeile ist markiert. Kopiere sie mit Strg+C oder Cmd+C.');
      };
      if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(text).then(function () {
          melden('Kopiert. Jetzt ins Terminal einfügen und Enter drücken.');
        }, ohneZwischenablage);
      } else {
        ohneZwischenablage();
      }
    });
  });
})();
