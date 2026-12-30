// A model of the Dock: the same rules as DockClickResolver, plus what macOS does itself.
const desk = document.querySelector('.desk');
const said = document.querySelector('.said');
const apps = {};
for (const el of desk.querySelectorAll('.window')) (apps[el.dataset.app] ??= []).push(el);

let active = 'editor';
let top = 10;

const minimized = w => w.classList.contains('minimized');
const front = app => apps[app].filter(w => !minimized(w)).sort((a, b) => b.style.zIndex - a.style.zIndex)[0];
const raise = w => { w.classList.remove('minimized'); w.style.zIndex = ++top; };
const name = w => w.querySelector('b').textContent;

function click(app) {
  const windows = apps[app];
  let window, what;
  if (app !== active) {
    active = app;
    const open = windows.filter(w => !minimized(w)).sort((a, b) => a.style.zIndex - b.style.zIndex);
    (open.length ? open : windows.slice(0, 1)).forEach(raise);
    window = front(app);
    what = 'activated';
  } else if (windows.length === 1) {
    window = windows[0];
    what = minimized(window) ? 'restored' : 'minimized';
    if (what === 'restored') raise(window); else window.classList.add('minimized');
  } else {
    window = windows[(windows.indexOf(front(app)) + 1) % windows.length];
    what = minimized(window) ? 'restored' : 'focused';
    raise(window);
  }
  said.textContent = said.dataset[what].replace('{}', name(window));
  markFront();
}

function markFront() {
  const current = front(active);
  desk.querySelectorAll('.window').forEach(w => w.classList.toggle('front', w === current));
}

desk.querySelectorAll('.dock button').forEach(b => b.addEventListener('click', () => click(b.dataset.app)));
markFront();
