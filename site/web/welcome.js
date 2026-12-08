// Kitsune Architecture · the welcome page (`/es/`, `/en/`). Three small
// animations over HTML that already reads well without them: the board that
// goes from mess to order, the six levels and the round trip. Each one
// starts on its own when it comes into view, once, and stops as soon as the
// reader takes over. With "reduce motion" nothing moves by itself.
(() => {
  const root = document.querySelector('.welcome');
  if (!root) return;
  root.classList.add('js');
  const still = matchMedia('(prefers-reduced-motion: reduce)').matches;

  // Runs [fn] the first time [el] is mostly on screen.
  const onceVisible = (el, fn) => {
    if (!('IntersectionObserver' in window)) return fn();
    const io = new IntersectionObserver((entries) => {
      if (entries.some((e) => e.isIntersecting)) {
        io.disconnect();
        fn();
      }
    }, { threshold: 0.25 });
    io.observe(el);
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
    let touched = false;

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
      touched = true;
      set(b.dataset.mode);
    }));
    addEventListener('resize', () => { if (mode === 'messy') scatter(); });

    // It starts in a mess and, once seen, puts itself in order.
    set('messy');
    if (!still) {
      onceVisible(board, () => setTimeout(() => { if (!touched) set('tidy'); }, 1600));
    }
  }

  // ----------------------------------------------------------- the levels
  const levels = root.querySelector('.w-levels');
  if (levels) {
    const tabs = [...levels.querySelectorAll('[role="tab"]')];
    const panels = [...levels.querySelectorAll('[role="tabpanel"]')];
    const boxes = [...levels.querySelectorAll('.w-levels-art .w-box')];
    let current = 1;
    let timer = null;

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
    const stop = () => { clearInterval(timer); timer = null; };

    tabs.forEach((t) => t.addEventListener('click', () => {
      stop();
      show(Number(t.dataset.level), false);
    }));
    levels.querySelector('[role="tablist"]').addEventListener('keydown', (e) => {
      const step = { ArrowRight: 1, ArrowDown: 1, ArrowLeft: -1, ArrowUp: -1 }[e.key];
      if (!step) return;
      e.preventDefault();
      stop();
      show(((current - 1 + step + tabs.length) % tabs.length) + 1, true);
    });

    show(1, false);
    if (!still) {
      onceVisible(levels, () => {
        timer = setInterval(() => {
          if (current === tabs.length) return stop();
          show(current + 1, false);
        }, 3200);
      });
    }
  }

  // ---------------------------------------------------------- the journey
  const flow = root.querySelector('.w-flow');
  if (flow) {
    const steps = [...flow.querySelectorAll('.w-steps li')];
    const nodes = [...flow.querySelectorAll('.w-node')];
    // The wide drawing and the tall one: CSS shows one, both move.
    const drawings = [...flow.querySelectorAll('.w-flow-svg')].map((svg) => ({
      dot: svg.querySelector('.w-dot'),
      key: svg.classList.contains('w-flow-tall') ? 'pathTall' : 'pathWide',
      frame: null,
    }));
    const list = flow.querySelector('.w-steps');
    list.setAttribute('aria-live', 'polite');
    let index = 0;
    let playing = null;

    const points = (li, key) => li.dataset[key].split(' ').map((p) => p.split(',').map(Number));
    const place = (dot, [x, y]) => { dot.setAttribute('cx', x); dot.setAttribute('cy', y); };

    // Moves the dot of one drawing along the wires of a step.
    const travel = (d, path) => {
      cancelAnimationFrame(d.frame);
      if (still || path.length < 2) return place(d.dot, path[path.length - 1]);
      const legs = [];
      let total = 0;
      for (let i = 1; i < path.length; i++) {
        const length = Math.hypot(path[i][0] - path[i - 1][0], path[i][1] - path[i - 1][1]);
        legs.push([path[i - 1], path[i], length]);
        total += length;
      }
      const duration = Math.max(500, total * 2.2);
      const start = performance.now();
      const tick = (now) => {
        let left = Math.min(1, (now - start) / duration) * total;
        for (const [a, b, length] of legs) {
          if (left <= length) {
            const k = length === 0 ? 1 : left / length;
            place(d.dot, [a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k]);
            break;
          }
          left -= length;
        }
        if (now - start < duration) d.frame = requestAnimationFrame(tick);
        else place(d.dot, path[path.length - 1]);
      };
      d.frame = requestAnimationFrame(tick);
    };

    const show = (i, move) => {
      index = i;
      const li = steps[i];
      steps.forEach((s, j) => s.classList.toggle('on', j === i));
      nodes.forEach((n) => n.classList.toggle('on', n.dataset.node === li.dataset.node));
      for (const d of drawings) {
        d.dot.classList.toggle('answer', li.hasAttribute('data-answer'));
        const path = points(li, d.key);
        if (move) travel(d, path);
        else place(d.dot, path[path.length - 1]);
      }
    };
    const stop = () => { clearTimeout(playing); playing = null; };
    const play = (from) => {
      stop();
      const run = (i) => {
        show(i, true);
        if (i < steps.length - 1) playing = setTimeout(() => run(i + 1), 2800);
        else playing = null;
      };
      run(from);
    };

    flow.querySelector('[data-flow="play"]').addEventListener('click', () => play(0));
    flow.querySelector('[data-flow="prev"]').addEventListener('click', () => {
      stop();
      if (index > 0) show(index - 1, false);
    });
    flow.querySelector('[data-flow="next"]').addEventListener('click', () => {
      stop();
      if (index < steps.length - 1) show(index + 1, true);
    });

    show(0, false);
    if (!still) onceVisible(flow, () => play(0));
  }
})();
