// Kitsune Architecture · the welcome page (`/es/`, `/en/`). Small
// animations over HTML that already reads well without them: the board that
// goes from mess to order and the six levels. The map of the round trip is
// web/map.js's, like every map. Each one plays by itself, over and over,
// while it is on screen; it stops as soon as the reader takes over, and
// starts again when the reader has left it alone for a while. With "reduce
// motion" nothing moves by itself.
(() => {
  const root = document.querySelector('.welcome');
  if (!root) return;
  root.classList.add('js');

  // Plays an animation over and over while it is on screen (web/map.js).
  const { autoplay } = window.Kitsune;

  // ------------------------------------------------------------ the board
  const board = root.querySelector('[data-board]');
  if (board) {
    const stage = board.closest('.w-stage');
    const chips = [...board.querySelectorAll('.w-chip')];
    const tangle = board.querySelector('.w-tangle');
    const caption = stage.querySelector('.w-caption');
    const buttons = [...stage.querySelectorAll('[data-mode]')];
    let mode = 'tidy';
    const scatter = () => {
      const box = board.getBoundingClientRect();
      const centres = chips.map((chip) => {
        chip.style.transform = '';
        const r = chip.getBoundingClientRect();
        const x = Math.random() * Math.max(0, box.width - r.width);
        const y = Math.random() * Math.max(0, box.height - r.height);
        const dx = x - (r.left - box.left);
        const dy = y - (r.top - box.top);
        const turn = (Math.random() - 0.5) * 24;
        chip.style.transform = `translate(${dx}px, ${dy}px) rotate(${turn}deg)`;
        return [x + r.width / 2, y + r.height / 2];
      });
      // Threads between pieces that should not know each other.
      tangle.setAttribute('viewBox', `0 0 ${box.width} ${box.height}`);
      let d = '';
      for (let i = 0; i < chips.length; i++) {
        const j = (i * 7 + 3) % chips.length;
        if (i === j) continue;
        const [x1, y1] = centres[i];
        const [x2, y2] = centres[j];
        d += `M${x1.toFixed(0)} ${y1.toFixed(0)} L${x2.toFixed(0)} ${y2.toFixed(0)} `;
      }
      tangle.innerHTML = `<path d="${d}"/>`;
    };

    const set = (next) => {
      mode = next;
      board.classList.toggle('messy', mode === 'messy');
      if (mode === 'messy') {
        scatter();
      } else {
        chips.forEach((chip) => (chip.style.transform = ''));
      }
      buttons.forEach((b) =>
        b.setAttribute('aria-pressed', String(b.dataset.mode === mode)));
      caption.textContent = caption.dataset[mode === 'messy' ? 'captionMessy' : 'captionTidy'];
    };

    buttons.forEach((b) => b.addEventListener('click', () => {
      set(b.dataset.mode);
    }));
    addEventListener('resize', () => { if (mode === 'messy') scatter(); });

    // It starts in a mess and, once seen, puts itself in order; then it
    // falls apart again, and so on.
    set('messy');
    autoplay(stage, () => {
      set(mode === 'messy' ? 'tidy' : 'messy');
      return mode === 'tidy' ? 5200 : 2600;
    }, 1600);
  }

  // ----------------------------------------------------------- the levels
  const levels = root.querySelector('.w-levels');
  if (levels) {
    const tabs = [...levels.querySelectorAll('[role="tab"]')];
    const panels = [...levels.querySelectorAll('[role="tabpanel"]')];
    const boxes = [...levels.querySelectorAll('.w-levels-art .w-box')];
    let current = 1;
    const show = (n, focus) => {
      current = n;
      tabs.forEach((t) => {
        const on = Number(t.dataset.level) === n;
        t.setAttribute('aria-selected', String(on));
        t.tabIndex = on ? 0 : -1;
        if (on && focus) t.focus();
      });
      panels.forEach((p) => (p.hidden = Number(p.dataset.level) !== n));
      boxes.forEach((b) => {
        const level = Number(b.dataset.level);
        b.classList.toggle('on', level === n);
        b.classList.toggle('past', level < n);
      });
    };
    tabs.forEach((t) => t.addEventListener('click', () => {
      show(Number(t.dataset.level), false);
    }));
    levels.querySelector('[role="tablist"]').addEventListener('keydown', (e) => {
      const step = { ArrowRight: 1, ArrowDown: 1, ArrowLeft: -1, ArrowUp: -1 }[e.key];
      if (!step) return;
      e.preventDefault();
      show(((current - 1 + step + tabs.length) % tabs.length) + 1, true);
    });

    show(1, false);
    // One level after another; the last one stays a little longer.
    autoplay(levels.querySelector('.w-levels-ui'), () => {
      show((current % tabs.length) + 1, false);
      return current === tabs.length ? 5000 : 3200;
    }, 1800);
  }
})();
