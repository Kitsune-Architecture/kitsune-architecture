// Kitsune Architecture · the little the site does in the browser: the
// search box, the menu on narrow screens, the copy buttons of the code and
// the current section in the table of contents. The pages work without it.
(function () {
  'use strict';

  var meta = function (name) {
    var m = document.querySelector('meta[name="' + name + '"]');
    return m ? m.getAttribute('content') : null;
  };
  var base = meta('kitsune-base') || '/';
  var lang = meta('kitsune-lang') || document.documentElement.lang || 'es';
  var spec = meta('kitsune-spec');
  var words = {
    es: { copy: 'Copiar', copied: 'Copiado' },
    en: { copy: 'Copy', copied: 'Copied' },
  }[lang] || { copy: 'Copy', copied: 'Copied' };

  // ------------------------------------------------------------- the menu

  var toggle = document.querySelector('.menu-toggle');
  var sidebar = document.getElementById('sidebar');
  if (toggle && sidebar) {
    toggle.addEventListener('click', function () {
      var open = sidebar.classList.toggle('open');
      toggle.setAttribute('aria-expanded', open ? 'true' : 'false');
    });
    document.addEventListener('click', function (e) {
      if (!sidebar.classList.contains('open')) return;
      if (sidebar.contains(e.target) || toggle.contains(e.target)) return;
      sidebar.classList.remove('open');
      toggle.setAttribute('aria-expanded', 'false');
    });
  }

  // Closes the version menu when clicking elsewhere.
  document.addEventListener('click', function (e) {
    document.querySelectorAll('details.version-menu[open]').forEach(function (d) {
      if (!d.contains(e.target)) d.removeAttribute('open');
    });
  });

  // ------------------------------------------------------- copy the code

  if (navigator.clipboard) {
    document.querySelectorAll('.doc pre').forEach(function (pre) {
      var button = document.createElement('button');
      button.type = 'button';
      button.className = 'copy';
      button.textContent = words.copy;
      button.addEventListener('click', function () {
        var code = pre.querySelector('code');
        navigator.clipboard.writeText((code || pre).innerText).then(function () {
          button.textContent = words.copied;
          setTimeout(function () { button.textContent = words.copy; }, 1500);
        });
      });
      pre.appendChild(button);
    });
  }

  // ------------------------------------- the section you are reading, in the TOC

  var tocLinks = Array.prototype.slice.call(document.querySelectorAll('.toc a[href^="#"]'));
  if (tocLinks.length && 'IntersectionObserver' in window) {
    var byId = {};
    tocLinks.forEach(function (a) {
      byId[decodeURIComponent(a.getAttribute('href').slice(1))] = a;
    });
    var visible = {};
    var observer = new IntersectionObserver(function (entries) {
      entries.forEach(function (e) { visible[e.target.id] = e.isIntersecting; });
      var headings = document.querySelectorAll('.doc h2[id], .doc h3[id]');
      var current = null;
      for (var i = 0; i < headings.length; i++) {
        if (visible[headings[i].id]) { current = headings[i].id; break; }
      }
      if (!current) return;
      tocLinks.forEach(function (a) { a.classList.remove('active'); });
      var link = byId[current];
      if (!link) return;
      link.classList.add('active');
      // Keeps the link in sight in a long table (the rules have 49).
      var toc = link.closest('.toc');
      if (toc && (link.offsetTop < toc.scrollTop ||
          link.offsetTop > toc.scrollTop + toc.clientHeight - 40)) {
        toc.scrollTop = link.offsetTop - toc.clientHeight / 3;
      }
    }, { rootMargin: '-60px 0px -60% 0px' });
    document.querySelectorAll('.doc h2[id], .doc h3[id]').forEach(function (h) {
      observer.observe(h);
    });
  }

  // ------------------------------------------------------------ the search

  var input = document.getElementById('search');
  var results = document.getElementById('search-results');
  if (!input || !results) return;

  var index = null;
  var loading = null;
  var selected = -1;

  var fold = function (s) {
    return (s || '').toLowerCase().normalize('NFD').replace(/[̀-ͯ]/g, '');
  };

  var load = function () {
    if (loading) return loading;
    loading = fetch(base + lang + '/search.json')
      .then(function (r) { return r.json(); })
      .then(function (entries) {
        index = entries
          // The spec of the version being read, and the pages that are not versioned.
          .filter(function (e) { return !e.v || !spec || e.v === spec; })
          .map(function (e) {
            e.fp = fold(e.p);
            e.fs = fold(e.s);
            e.ft = fold(e.t);
            return e;
          });
        return index;
      });
    return loading;
  };

  var escape = function (s) {
    return s.replace(/[&<>"]/g, function (c) {
      return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c];
    });
  };

  // Marks the terms in `text`, comparing without accents or case.
  var mark = function (text, terms) {
    var folded = fold(text);
    var ranges = [];
    terms.forEach(function (t) {
      var from = 0;
      var i;
      while (t && (i = folded.indexOf(t, from)) >= 0) {
        ranges.push([i, i + t.length]);
        from = i + t.length;
      }
    });
    ranges.sort(function (a, b) { return a[0] - b[0]; });
    var out = '';
    var at = 0;
    ranges.forEach(function (r) {
      if (r[0] < at) return;
      out += escape(text.slice(at, r[0])) + '<mark>' + escape(text.slice(r[0], r[1])) + '</mark>';
      at = r[1];
    });
    return out + escape(text.slice(at));
  };

  var snippet = function (text, terms) {
    var folded = fold(text);
    var first = -1;
    terms.forEach(function (t) {
      var i = folded.indexOf(t);
      if (i >= 0 && (first < 0 || i < first)) first = i;
    });
    if (first < 0) return text.slice(0, 140);
    var start = Math.max(0, first - 50);
    return (start > 0 ? '…' : '') + text.slice(start, start + 160) + '…';
  };

  // Words of one or two letters ("de", "la") match everywhere: they only
  // count when there is nothing else to look for.
  var termsOf = function (query) {
    var all = fold(query).split(/\s+/).filter(Boolean);
    var long = all.filter(function (t) { return t.length > 2 || /^r\d/.test(t); });
    return long.length ? long : all;
  };

  var search = function (query) {
    var terms = termsOf(query);
    if (!terms.length) return [];
    var found = [];
    index.forEach(function (e) {
      var score = 0;
      for (var i = 0; i < terms.length; i++) {
        var t = terms[i];
        var s = 0;
        if (e.fs.indexOf(t) >= 0) s += 6;
        if (e.fp.indexOf(t) >= 0) s += 3;
        if (e.ft.indexOf(t) >= 0) s += 1;
        if (!s) return;
        score += s;
      }
      // An id such as R41 goes straight to the rule.
      if (/^r\d+$/.test(terms[0]) && e.fs.indexOf(terms[0] + ' ') === 0) score += 50;
      found.push({ e: e, score: score });
    });
    found.sort(function (a, b) { return b.score - a.score; });
    return found.slice(0, 12).map(function (f) { return f.e; });
  };

  var render = function () {
    var query = input.value.trim();
    selected = -1;
    if (!query) {
      results.classList.remove('open');
      results.innerHTML = '';
      return;
    }
    var terms = termsOf(query);
    var hits = search(query);
    if (!hits.length) {
      results.innerHTML = '<div class="empty">' + escape(input.getAttribute('data-no-results') || '') + '</div>';
    } else {
      results.innerHTML = hits.map(function (e) {
        var where = e.p + (e.v ? ' · ' + e.v : '');
        return '<a role="option" href="' + escape(e.u) + '">' +
          '<span class="where">' + escape(where) + '</span>' +
          '<span class="what">' + mark(e.s || e.p, terms) + '</span>' +
          (e.t ? '<span class="text">' + mark(snippet(e.t, terms), terms) + '</span>' : '') +
          '</a>';
      }).join('');
    }
    results.classList.add('open');
  };

  var select = function (i) {
    var links = results.querySelectorAll('a');
    if (!links.length) return;
    selected = (i + links.length) % links.length;
    links.forEach(function (a, j) { a.classList.toggle('selected', j === selected); });
    links[selected].scrollIntoView({ block: 'nearest' });
  };

  input.addEventListener('focus', load);
  input.addEventListener('input', function () {
    load().then(render);
  });
  input.addEventListener('keydown', function (e) {
    if (e.key === 'ArrowDown') { e.preventDefault(); select(selected + 1); }
    else if (e.key === 'ArrowUp') { e.preventDefault(); select(selected - 1); }
    else if (e.key === 'Enter') {
      var links = results.querySelectorAll('a');
      var a = links[selected < 0 ? 0 : selected];
      if (a) { e.preventDefault(); window.location.href = a.href; }
    } else if (e.key === 'Escape') {
      input.value = '';
      render();
      input.blur();
    }
  });
  document.addEventListener('keydown', function (e) {
    if (e.key === '/' && document.activeElement !== input &&
        !/^(INPUT|TEXTAREA|SELECT)$/.test(document.activeElement.tagName)) {
      e.preventDefault();
      input.focus();
    }
  });
  document.addEventListener('click', function (e) {
    if (!results.contains(e.target) && e.target !== input) results.classList.remove('open');
  });
})();
