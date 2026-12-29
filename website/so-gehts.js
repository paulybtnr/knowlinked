/*
  Die Seite „So geht’s mit Claude“ (so-gehts.html): die Knöpfe zum Kopieren
  und die drei Beispiel-Chats zum Durchklicken.
  Die Chats stehen fertig in so-gehts.html. Hier läuft keine KI: Ein Druck auf
  den nächsten Satz zeigt nur, was schon da ist. Ohne JavaScript stehen alle
  Chats ganz da, und die Knöpfe fehlen.
  Keine Cookies, kein Speicher im Browser, keine Netzwerkzugriffe.
*/
(function () {
  'use strict';

  function alle(auswahl, wo) {
    return Array.prototype.slice.call((wo || document).querySelectorAll(auswahl));
  }

  function el(name, klasse, text) {
    const knoten = document.createElement(name);
    if (klasse) { knoten.className = klasse; }
    if (text) { knoten.textContent = text; }
    return knoten;
  }

  // Safari überspringt mit Tab Knöpfe ohne ausdrückliches tabindex
  function knopf(klasse, text) {
    const k = el('button', klasse, text);
    k.type = 'button';
    k.tabIndex = 0;
    return k;
  }

  function markieren(element) {
    const bereich = document.createRange();
    bereich.selectNodeContents(element);
    const auswahl = window.getSelection();
    auswahl.removeAllRanges();
    auswahl.addRange(bereich);
  }

  // Kopieren: Die Meldung steht unter dem Satz, auch für Screenreader
  alle('[data-kopiert]').forEach(function (k) {
    const satz = document.getElementById(k.getAttribute('data-kopiert'));
    const meldung = k.parentNode.nextElementSibling;
    let uhr = 0;
    function melden(text) {
      // erst leeren, damit derselbe Text auch ein zweites Mal angesagt wird
      window.clearTimeout(uhr);
      meldung.textContent = '';
      uhr = window.setTimeout(function () { meldung.textContent = text; }, 60);
    }
    function vonHand() {
      markieren(satz);
      melden('Der Satz ist markiert. Kopier ihn mit Strg+C oder Cmd+C, am Handy über das Menü.');
    }
    k.hidden = false;
    k.tabIndex = 0;
    k.addEventListener('click', function () {
      if (!navigator.clipboard || !navigator.clipboard.writeText) { vonHand(); return; }
      navigator.clipboard.writeText(satz.textContent.trim()).then(function () {
        melden('Kopiert. Füg ihn jetzt in Claude ein.');
      }, vonHand);
    });
  });

  // Der gezeichnete Pfeil im Eingabefeld, wie bei den Szenen der Startseite
  function pfeil() {
    const zier = el('span', 'vf-zier');
    zier.setAttribute('aria-hidden', 'true');
    zier.innerHTML = '<span class="vf-senden"><svg viewBox="0 0 16 16"><path d="M8 13V3.5M3.5 8 8 3.5 12.5 8"/></svg></span>';
    return zier;
  }

  // Ein Chat: Der nächste Satz steht im Eingabefeld, das ganze Feld ist ein
  // Knopf. Ein Druck schickt ihn „ab“, darüber erscheint die Antwort.
  alle('.bsp').forEach(function (chat) {
    const schritte = alle(':scope > li', chat);
    const saetze = schritte.map(function (s) { return s.querySelector('.bsp-satz').textContent; });
    let stand = 0;

    const feld = knopf('vf-eingabe');
    const satz = el('span', 'vf-befehl');
    feld.appendChild(satz);
    feld.appendChild(pfeil());
    const nochmal = knopf('knopf leer', 'Nochmal');
    const lage = el('p', 'fussnote bsp-lage');
    lage.id = chat.id + '-lage';
    feld.setAttribute('aria-describedby', lage.id);

    function zeigen() {
      const fertig = stand === schritte.length;
      schritte.forEach(function (s, i) { s.hidden = i >= stand; });
      chat.hidden = stand === 0;
      feld.hidden = fertig;
      nochmal.hidden = !fertig;
      if (!fertig) { satz.textContent = saetze[stand]; }
      lage.textContent = fertig ? 'Das war’s. Jetzt du, mit deinem eigenen Stoff.' :
        'Schritt ' + (stand + 1) + ' von ' + schritte.length + ': Drück auf den Satz.';
    }

    feld.addEventListener('click', function () {
      const neu = schritte[stand];
      stand += 1;
      // Von unten einblenden; bei „Bewegung reduzieren“ steht es sofort da
      neu.classList.add('kommt');
      zeigen();
      void neu.offsetWidth;
      neu.classList.remove('kommt');
      if (stand === schritte.length) { nochmal.focus({ preventScroll: true }); }
    });
    nochmal.addEventListener('click', function () {
      stand = 0;
      zeigen();
      feld.focus();
    });

    // Vorgelesen wird jede Antwort, sobald sie kommt
    const huelle = el('div', 'bsp-huelle');
    huelle.setAttribute('aria-live', 'polite');
    chat.parentNode.insertBefore(huelle, chat);
    huelle.appendChild(chat);
    huelle.after(feld, nochmal, lage);
    zeigen();
  });

  document.documentElement.classList.add('mit-js');
}());
