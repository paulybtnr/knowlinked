/*
  Bedienung der knowLinked-Seite: Wahl zwischen Windows und Mac, der Hinweis
  nach dem Klick auf den Knopf für Windows, die Bildfolge darunter und der
  Kopier-Knopf. Ohne JavaScript stehen beide Wege untereinander, Windows zuerst.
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

  // Die Bildfolge nach dem Laden: Jedes Bild läuft einmal, wenn es ins Fenster
  // kommt. Nach dem Klick auf den Knopf läuft das erste noch einmal: Es zeigt
  // den Weg vom Knopf zur eben geladenen Datei. Auf kleinen Bildschirmen liegt
  // es dann noch unter dem Rand, deshalb wartet es, bis es zu sehen ist.
  // Bei „Bewegung reduzieren“ und ohne IntersectionObserver stehen alle Bilder
  // fertig da.
  const bilder = Array.prototype.slice.call(document.querySelectorAll('#bildfolge > li'));
  const ruhig = window.matchMedia('(prefers-reduced-motion: reduce)');
  if (bilder.length && !ruhig.matches && 'IntersectionObserver' in window) {
    const waechter = new IntersectionObserver(function (eintraege) {
      eintraege.forEach(function (eintrag) {
        if (!eintrag.isIntersecting) { return; }
        waechter.unobserve(eintrag.target);
        eintrag.target.parentNode.classList.replace('wartet', 'laeuft');
      });
    }, { threshold: 0.6 });
    // Beobachtet wird die Zeichnung selbst, die Klassen trägt ihr Listenpunkt
    const bereitstellen = function (punkt) {
      const bild = punkt.querySelector('.bild');
      punkt.classList.remove('laeuft');
      punkt.classList.add('wartet');
      waechter.unobserve(bild);
      waechter.observe(bild);
    };
    bilder.forEach(bereitstellen);
    if (laden) {
      laden.addEventListener('click', function () { bereitstellen(bilder[0]); });
    }
  }

  const reiter = Array.prototype.slice.call(wahl.querySelectorAll('[role="tab"]'));
  const meldung = document.getElementById('meldung');

  function zeigen(aktiv, fokus) {
    reiter.forEach(function (knopf) {
      const an = knopf === aktiv;
      knopf.setAttribute('aria-selected', an ? 'true' : 'false');
      knopf.tabIndex = an ? 0 : -1;
      // Ein Reiter steuert sein Feld.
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

  // Vorauswahl nach dem Gerät: Ein Mac bekommt den Mac, alles andere (auch
  // ein Handy) den ersten Reiter, Windows.
  const geraet = (navigator.userAgentData && navigator.userAgentData.platform) ||
    navigator.platform || navigator.userAgent || '';
  const mac = /mac/i.test(geraet);
  zeigen(document.getElementById(mac ? 'reiter-mac' : 'reiter-windows'), false);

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
