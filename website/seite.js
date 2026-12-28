/*
  Bedienung der knowLinked-Seite: Wahl zwischen Windows und Mac, der Hinweis
  nach dem Klick auf den Knopf für Windows, der Kopier-Knopf und am Handy der
  Link zum Laptop. Den Pfad führt pfad.js, die Übung ueben.js, den Film neben
  dem Knopf ablauf.js. Ohne JavaScript stehen beide Wege untereinander,
  Windows zuerst.
  Keine Cookies, kein Speicher im Browser, keine Netzwerkzugriffe.
*/
(function () {
  'use strict';

  const wahl = document.getElementById('wahl');
  if (!wahl) { return; }

  document.documentElement.classList.add('mit-js');

  // Nach dem Klick auf den Knopf für Windows steht da, was als Nächstes kommt.
  const laden = document.querySelector('#laden-windows .knopf');
  const geladen = document.getElementById('geladen');
  if (laden && geladen) {
    laden.addEventListener('click', function () { geladen.hidden = false; });
  }

  const meldung = document.getElementById('meldung');

  // Die Wahl steht an zwei Stationen, „Üben“ und „Einrichten“, und gilt für
  // die ganze Seite: Teile mit data-nur gehören zu einem der beiden Geräte.
  // ueben.js hört auf das Ereignis „geraet“.
  function zeigen(system) {
    Array.prototype.forEach.call(document.querySelectorAll('[role="tab"][data-system]'), function (knopf) {
      const an = knopf.getAttribute('data-system') === system;
      knopf.setAttribute('aria-selected', an ? 'true' : 'false');
      knopf.tabIndex = an ? 0 : -1;
    });
    Array.prototype.forEach.call(document.querySelectorAll('[data-nur]'), function (teil) {
      teil.hidden = teil.getAttribute('data-nur') !== system;
    });
    if (meldung) { meldung.textContent = ''; }
    document.dispatchEvent(new CustomEvent('geraet', { detail: system }));
  }

  Array.prototype.forEach.call(document.querySelectorAll('.reiter'), function (leiste) {
    const reiter = Array.prototype.slice.call(leiste.querySelectorAll('[role="tab"]'));
    reiter.forEach(function (knopf, stelle) {
      knopf.addEventListener('click', function () { zeigen(knopf.getAttribute('data-system')); });
      knopf.addEventListener('keydown', function (ereignis) {
        let ziel = -1;
        if (ereignis.key === 'ArrowRight') { ziel = (stelle + 1) % reiter.length; }
        if (ereignis.key === 'ArrowLeft') { ziel = (stelle - 1 + reiter.length) % reiter.length; }
        if (ereignis.key === 'Home') { ziel = 0; }
        if (ereignis.key === 'End') { ziel = reiter.length - 1; }
        if (ziel !== -1) {
          ereignis.preventDefault();
          zeigen(reiter[ziel].getAttribute('data-system'));
          reiter[ziel].focus();
        }
      });
    });
  });

  // Vorauswahl nach dem Gerät: Ein Mac bekommt den Mac, alles andere (auch
  // ein Handy) den ersten Reiter, Windows.
  const geraet = (navigator.userAgentData && navigator.userAgentData.platform) ||
    navigator.platform || navigator.userAgent || '';
  // ueben.js lädt später und muss die Wahl schon mitbekommen
  document.addEventListener('DOMContentLoaded', function () {
    zeigen(/mac/i.test(geraet) ? 'mac' : 'windows');
  });

  function melden(text, wo) {
    const zeile = wo || meldung;
    if (!zeile) { return; }
    // erst leeren, damit auch derselbe Text ein zweites Mal angesagt wird
    zeile.textContent = '';
    setTimeout(function () { zeile.textContent = text; }, 60);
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

  // Am Handy: der Link zum Laptop. Zuerst das Teilen-Menü des Geräts, sonst
  // die Zwischenablage. Die Seite schickt selbst nichts ab.
  const schicken = document.getElementById('link-schicken');
  const linkMeldung = document.getElementById('link-meldung');
  const adresse = document.querySelector('link[rel="canonical"]');
  if (schicken && adresse) {
    const link = adresse.href + '#einrichten';
    const kopieren = function () {
      const vonHand = function () {
        melden('Das ging nicht. Öffne am Laptop ' + new URL(adresse.href).hostname + '.', linkMeldung);
      };
      if (!navigator.clipboard || !navigator.clipboard.writeText) { vonHand(); return; }
      navigator.clipboard.writeText(link).then(function () {
        melden('Der Link ist kopiert. Schick ihn dir, zum Beispiel per Mail.', linkMeldung);
      }, vonHand);
    };
    schicken.addEventListener('click', function () {
      if (!navigator.share) { kopieren(); return; }
      navigator.share({ title: 'knowLinked einrichten', url: link }).catch(function (fehler) {
        // Wer das Menü schließt, will gerade nicht teilen
        if (fehler.name !== 'AbortError') { kopieren(); }
      });
    });
  }

  // Ein Laptop mit Touchscreen meldet sich manchmal wie ein Handy
  const doch = document.getElementById('doch-laptop');
  if (doch) {
    doch.addEventListener('click', function () {
      document.documentElement.classList.add('doch-laptop');
      const knopf = document.querySelector('#einrichten .reiter [aria-selected="true"]');
      if (knopf) { knopf.focus({ preventScroll: true }); }
    });
  }
})();
