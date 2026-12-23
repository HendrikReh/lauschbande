const tv = document.getElementById('tv');
const video = tv.querySelector('video');
const toggle = document.getElementById('toggle');
const mood = document.getElementById('mood');

// Pause legt die Bande schlafen, genau wie in der App.
function show(awake, text) {
  tv.classList.toggle('sleeping', !awake);
  toggle.textContent = awake ? 'Pause' : 'Anhören';
  if (text) mood.textContent = text;
  if (awake) video.play().catch(() => {});
  else video.pause();
}

toggle.hidden = false;
toggle.addEventListener('click', () => {
  const awake = tv.classList.contains('sleeping');
  show(awake, awake ? 'Alle tanzen wieder. Im Browser bleibt es stumm.' : 'Pssst, alle schlafen.');
});
if (matchMedia('(prefers-reduced-motion: reduce)').matches) show(false, 'Pssst, alle schlafen.');
else show(true);

// Die Tanzszene läuft nur, solange sie zu sehen ist.
const dance = document.getElementById('dance');
const danceToggle = document.getElementById('dance-toggle');
let wantsDance = !matchMedia('(prefers-reduced-motion: reduce)').matches;
let danceVisible = false;
function updateDance() {
  danceToggle.textContent = wantsDance ? 'Animation anhalten' : 'Animation abspielen';
  if (wantsDance && danceVisible) dance.play().catch(() => {});
  else dance.pause();
}
danceToggle.hidden = false;
danceToggle.addEventListener('click', () => { wantsDance = !wantsDance; updateDance(); });
new IntersectionObserver(([entry]) => { danceVisible = entry.isIntersecting; updateDance(); }, { threshold: 0.25 }).observe(dance);
updateDance();

for (const block of document.querySelectorAll('.code')) {
  const button = document.createElement('button');
  button.type = 'button';
  button.className = 'copy';
  button.textContent = 'Kopieren';
  button.addEventListener('click', async () => {
    try {
      await navigator.clipboard.writeText(block.querySelector('code').textContent);
      button.textContent = 'Kopiert';
    } catch {
      button.textContent = 'Bitte markieren';
    }
    setTimeout(() => { button.textContent = 'Kopieren'; }, 1800);
  });
  block.append(button);
}
