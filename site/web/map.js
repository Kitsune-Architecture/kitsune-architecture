// Kitsune Architecture · the maps with a camera: the round trip of the
// welcome page and the data flow of chapter 5. A map is a `figure.w-flow-fig`
// that `welcome.dart` or `flowmap.dart` writes, and it already reads well
// without this script: the whole map and its steps as a list.
//
// Each step says which part of the map the camera looks at (on a wide screen
// and on a phone), which boxes light up and where the dot goes. With
// `data-autoplay="off"` a map waits for the reader to press play; otherwise
// it plays by itself while it is on screen, stops as soon as the reader takes
// over, and starts again when the reader has left it alone for a while. With
// "reduce motion" nothing moves by itself.
(() => {
  const still = matchMedia('(prefers-reduced-motion: reduce)').matches;

  // How long the reader has to leave an animation alone before it plays again.
  const IDLE = 8000;

  // Plays [beat] over and over while [el] is on screen and the tab is in
  // front: [beat] does one step and returns how long to wait for the next.
  // A press or a key inside [el] pauses it; IDLE later it goes on, unless
  // [held]: then it only plays after resume(), and a press stops it.
  const autoplay = (el, beat, first, held = false) => {
    let timer = null;
    let idle = null;
    let seen = false;
    let paused = still || held;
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
      if (held) return;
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

  const map = (fig) => {
    fig.classList.add('js');
    const svg = fig.querySelector('.w-map');
    const dot = svg.querySelector('.w-dot');
    const steps = [...fig.querySelectorAll('.w-steps li')];
    const lit = [...svg.querySelectorAll('[data-node], .w-zone')];
    const zones = [...svg.querySelectorAll('.w-zone')];
    const details = [...svg.querySelectorAll('.w-detail')];
    const scenes = [...fig.querySelectorAll('.w-scenes button')];
    const phone = matchMedia('(max-width: 46rem)');
    const held = fig.dataset.autoplay === 'off';
    fig.querySelector('.w-steps').setAttribute('aria-live', 'polite');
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
      // The parts whose inside is shown: the step's own, or its scene's.
      const near = (li.dataset.zone ?? scene).split(' ');
      const on = li.dataset.on.split(' ');
      fig.dataset.scene = scene;
      steps.forEach((s, j) => s.classList.toggle('on', j === i));
      lit.forEach((n) => n.classList.toggle('on', on.includes(n.dataset.node || n.dataset.zone)));
      details.forEach((d) => d.classList.toggle('shown', near.includes(d.dataset.zone)));
      zones.forEach((z) => z.classList.toggle('near', near.includes(z.dataset.zone)));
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
    }, 4500, held);

    scenes.forEach((b) => b.addEventListener('click', () => show(Number(b.dataset.step), true)));
    // From afar, a part of the drawing takes you to it.
    zones.forEach((zone) => zone.addEventListener('click', () => {
      const b = scenes.find((s) => s.dataset.scene === zone.dataset.zone);
      if (b && fig.dataset.scene !== zone.dataset.zone) show(Number(b.dataset.step), true);
    }));
    fig.querySelector('[data-flow="play"]').addEventListener('click', () => {
      show(0, false);
      trip.resume(1200);
    });
    fig.querySelector('[data-flow="prev"]').addEventListener('click', () => {
      if (index > 0) show(index - 1, true);
    });
    fig.querySelector('[data-flow="next"]').addEventListener('click', () => {
      if (index < steps.length - 1) show(index + 1, true);
    });
    // A new size of window: the same view, with the new shape.
    addEventListener('resize', () => aim(steps[index], false));

    show(0, false);
  };

  window.Kitsune = { autoplay };
  document.querySelectorAll('.w-flow-fig').forEach(map);
})();
