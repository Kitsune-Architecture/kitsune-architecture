// Kitsune Architecture · the welcome page (`/es/`, `/en/`). Small
// animations over HTML that already reads well without them: the board that
// goes from mess to order, the six levels and the map of the round trip. Each one plays
// by itself, over and over, while it is on screen; it stops as soon as the
// reader takes over, and starts again when the reader has left it alone for
// a while. With "reduce motion" nothing moves by itself.
(() => {
  const root = document.querySelector('.welcome');
  if (!root) return;
  root.classList.add('js');
  const still = matchMedia('(prefers-reduced-motion: reduce)').matches;

  // How long the reader has to leave an animation alone before it plays again.
  const IDLE = 8000;

  // Plays [beat] over and over while [el] is on screen and the tab is in
  // front: [beat] does one step and returns how long to wait for the next.
  // A press or a key inside [el] pauses it; IDLE later, it goes on.
  const autoplay = (el, beat, first) => {
    let timer = null;
    let idle = null;
    let seen = false;
    let paused = still;
    const go = () => !paused && seen && !document.hidden;
    const run = () => {
      timer = null;
      if (go()) timer = setTimeout(run, beat());
    };
    const start = (wait) => {
      if (timer === null && go()) timer = setTimeout(run, wait);
    };
    const halt = () => {
      clearTimeout(timer);
      timer = null;
    };
    const pause = () => {
      if (still) return;
      paused = true;
      halt();
      clearTimeout(idle);
      idle = setTimeout(() => {
        paused = false;
        start(0);
      }, IDLE);
    };
    el.addEventListener('pointerdown', pause);
    el.addEventListener('keydown', pause);
    document.addEventListener('visibilitychange', () => (go() ? start(first) : halt()));
    if ('IntersectionObserver' in window) {
      new IntersectionObserver((entries) => {
        seen = entries[entries.length - 1].isIntersecting;
        if (go()) start(first);
        else halt();
      }, { threshold: 0.25 }).observe(el);
    } else {
      seen = true;
      start(first);
    }
    // Plays again after [wait], from wherever [beat] is, and forgets the pause.
    const resume = (wait = 0) => {
      if (still) return;
      clearTimeout(idle);
      paused = false;
      halt();
      start(wait);
    };
    return { pause, resume };
  };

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

  // ---------------------------------------------------------- the journey
  // One map and a camera: from afar the three parts, closer what is inside
  // the one in front. Each step says where the camera looks (on a wide
  // screen and on a phone), which boxes light up and where the dot goes.
  const flow = root.querySelector('.w-flow');
  if (flow) {
    const fig = flow.querySelector('.w-flow-fig');
    const svg = flow.querySelector('.w-map');
    const dot = svg.querySelector('.w-dot');
    const steps = [...flow.querySelectorAll('.w-steps li')];
    const lit = [...svg.querySelectorAll('[data-node], .w-zone')];
    const scenes = [...flow.querySelectorAll('.w-scenes button')];
    const phone = matchMedia('(max-width: 46rem)');
    const list = flow.querySelector('.w-steps');
    list.setAttribute('aria-live', 'polite');
    let index = 0;
    let view = svg.getAttribute('viewBox').split(' ').map(Number);
    let camera = null;
    let travel = null;

    const numbers = (s) => s.split(' ').map(Number);
    const points = (li) => li.dataset.path.split(' ').map((p) => p.split(',').map(Number));
    const place = ([x, y]) => { dot.setAttribute('cx', x); dot.setAttribute('cy', y); };

    // Widens what the camera has to frame until it has the shape of the
    // drawing, so nothing is cut and the middle stays in the middle.
    const fit = ([x, y, w, h]) => {
      const box = svg.getBoundingClientRect();
      const shape = box.width && box.height ? box.width / box.height : w / h;
      if (w / h < shape) {
        const wider = h * shape;
        return [x - (wider - w) / 2, y, wider, h];
      }
      const taller = w / shape;
      return [x, y - (taller - h) / 2, w, taller];
    };
    // Lines and the dot keep their size on screen, however near the camera.
    const look = (v) => {
      view = v;
      svg.setAttribute('viewBox', v.map((n) => n.toFixed(1)).join(' '));
      const k = v[2] / (svg.getBoundingClientRect().width || v[2]);
      svg.style.setProperty('--k', k.toFixed(3));
      dot.setAttribute('r', (7 * k).toFixed(1));
    };
    const ease = (t) => (t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2);
    const aim = (li, move) => {
      cancelAnimationFrame(camera);
      const to = fit(numbers(phone.matches ? li.dataset.close : li.dataset.wide));
      if (still || !move) return look(to);
      const from = view;
      const start = performance.now();
      const tick = (now) => {
        const t = Math.min(1, (now - start) / 1100);
        look(from.map((n, i) => n + (to[i] - n) * ease(t)));
        if (t < 1) camera = requestAnimationFrame(tick);
      };
      camera = requestAnimationFrame(tick);
    };

    // Moves the dot along the wires of a step.
    const run = (path, move) => {
      cancelAnimationFrame(travel);
      if (still || !move || path.length < 2) return place(path[path.length - 1]);
      const legs = [];
      let total = 0;
      for (let i = 1; i < path.length; i++) {
        const length = Math.hypot(path[i][0] - path[i - 1][0], path[i][1] - path[i - 1][1]);
        legs.push([path[i - 1], path[i], length]);
        total += length;
      }
      const duration = Math.min(2600, Math.max(600, total * 2));
      const start = performance.now();
      const tick = (now) => {
        let left = Math.min(1, (now - start) / duration) * total;
        for (const [a, b, length] of legs) {
          if (left <= length) {
            const k = length === 0 ? 1 : left / length;
            place([a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k]);
            break;
          }
          left -= length;
        }
        if (now - start < duration) travel = requestAnimationFrame(tick);
        else place(path[path.length - 1]);
      };
      travel = requestAnimationFrame(tick);
    };

    const show = (i, move) => {
      index = i;
      const li = steps[i];
      const scene = li.dataset.scene;
      const on = li.dataset.on.split(' ');
      fig.dataset.scene = scene;
      steps.forEach((s, j) => s.classList.toggle('on', j === i));
      lit.forEach((n) => n.classList.toggle('on', on.includes(n.dataset.node || n.dataset.zone)));
      // The button of the part in front; the overview's while between parts.
      scenes.forEach((b) => b.setAttribute('aria-pressed', String(b.dataset.scene === scene)));
      dot.setAttribute('class', `w-dot ${li.dataset.dot}`);
      aim(li, move);
      run(points(li), move);
    };

    // Step after step; at the end the camera goes back to the overview. The
    // overview stays a while first, to be read.
    const trip = autoplay(fig, () => {
      show((index + 1) % steps.length, true);
      return index === 0 || index === steps.length - 1 ? 5200 : 3800;
    }, 4500);

    scenes.forEach((b) => b.addEventListener('click', () => show(Number(b.dataset.step), true)));
    // From afar, a part of the drawing takes you to it.
    svg.querySelectorAll('.w-zone').forEach((zone) => zone.addEventListener('click', () => {
      const b = scenes.find((s) => s.dataset.scene === zone.dataset.zone);
      if (b && fig.dataset.scene !== zone.dataset.zone) show(Number(b.dataset.step), true);
    }));
    flow.querySelector('[data-flow="play"]').addEventListener('click', () => {
      show(0, false);
      trip.resume(1200);
    });
    flow.querySelector('[data-flow="prev"]').addEventListener('click', () => {
      if (index > 0) show(index - 1, true);
    });
    flow.querySelector('[data-flow="next"]').addEventListener('click', () => {
      if (index < steps.length - 1) show(index + 1, true);
    });
    // A new size of window: the same view, with the new shape.
    addEventListener('resize', () => aim(steps[index], false));

    show(0, false);
  }
})();
