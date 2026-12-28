/*
  Die Übung auf der knowLinked-Seite: Man klickt die vier Schritte der
  Einrichtung einmal durch, bevor man sie wirklich macht. Alle Stände stehen
  in index.html (#ueb-feld), hier wird nur umgeschaltet. Die Knöpfe laden
  nichts und schicken nichts ab.
  Keine Cookies, kein Speicher im Browser, keine Netzwerkzugriffe.
*/
(function () {
  'use strict';

  const feld = document.getElementById('ueb-feld');
  const satz = document.getElementById('ueb-satz');
  const nochmal = document.getElementById('ueb-nochmal');
  if (!feld || !satz || !nochmal) { return; }

  const FALSCH = 'Dann passiert nichts. „Ausführen“ ist richtig.';
  const alle = Array.prototype.slice.call(feld.querySelectorAll('.ueb-stand'));
  let staende = [];
  let stelle = 0;

  function zeigen(n, fokus) {
    stelle = n;
    alle.forEach(function (stand) { stand.hidden = stand !== staende[n]; });
    satz.textContent = staende[n].getAttribute('data-satz');
    nochmal.hidden = n !== staende.length - 1;
    // Der gedrückte Knopf ist weg: Der Fokus geht mit in den neuen Stand
    if (fokus) { staende[n].focus({ preventScroll: true }); }
  }

  feld.addEventListener('click', function (ereignis) {
    const knopf = ereignis.target.closest('button');
    if (!knopf) { return; }
    if (knopf.hasAttribute('data-falsch')) { satz.textContent = FALSCH; return; }
    if (stelle < staende.length - 1) { zeigen(stelle + 1, true); }
  });
  nochmal.addEventListener('click', function () { zeigen(0, true); });

  // seite.js sagt, welches Gerät gewählt ist. Mit dem Gerät beginnt die Übung neu.
  document.addEventListener('geraet', function (ereignis) {
    staende = alle.filter(function (stand) { return stand.getAttribute('data-uebung') === ereignis.detail; });
    feld.setAttribute('aria-labelledby', 'ueb-' + ereignis.detail);
    zeigen(0, false);
  });
}());
