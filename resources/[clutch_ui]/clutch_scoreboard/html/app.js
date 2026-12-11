/* clutch_scoreboard — NUI (Phase 5). Affiche les lignes reçues de clutch_ffa. */
(function () {
    'use strict';
    const board = document.getElementById('board');
    const rowsEl = document.getElementById('board-rows');
    const countEl = document.getElementById('board-count');

    function kd(k, d) { return (d <= 0 ? k : k / d).toFixed(2); }

    function render(rows) {
        rows = rows || [];
        countEl.textContent = rows.length + (rows.length > 1 ? ' joueurs' : ' joueur');
        rowsEl.innerHTML = '';
        rows.forEach((r, i) => {
            const div = document.createElement('div');
            div.className = 'row';
            const cells = [
                ['rank', i + 1],
                ['name', r.name || '???'],
                ['kills', r.kills || 0],
                ['deaths', r.deaths || 0],
                ['kd', kd(r.kills || 0, r.deaths || 0)],
            ];
            cells.forEach(([cls, val]) => {
                const s = document.createElement('span');
                s.className = cls;
                s.textContent = val;
                div.appendChild(s);
            });
            rowsEl.appendChild(div);
        });
    }

    function show(rows) {
        render(rows);
        board.classList.remove('hidden');
        requestAnimationFrame(() => board.classList.add('show'));
    }
    function hide() {
        board.classList.remove('show');
        setTimeout(() => board.classList.add('hidden'), 180);
    }

    window.addEventListener('message', (ev) => {
        const d = ev.data || {};
        if (d.action === 'scoreboard:show') show(d.rows);
        else if (d.action === 'scoreboard:hide') hide();
    });
})();
