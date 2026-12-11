/* CLUTCH ADMIN — pont NUI (Phase 11).
   Le JS n'autorise rien : il masque les boutons hors de portée du grade (confort)
   et relaie chaque clic au Lua -> serveur, qui re-vérifie TOUT. */
(function () {
    'use strict';

    var RES = 'clutch_admin';
    var state = {
        weight: 0,       // poids du grade de l'admin
        perms: {},       // action -> poids requis
        grades: [],      // grades attribuables
        players: [],     // liste courante
        selected: null,  // id du joueur sélectionné
    };

    function $(id) { return document.getElementById(id); }

    function post(name, body) {
        return fetch('https://' + RES + '/' + name, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json; charset=UTF-8' },
            body: JSON.stringify(body || {}),
        }).catch(function () {});
    }

    function act(payload) { post('action', payload); }

    // Affiche/masque les contrôles selon le poids du grade.
    function applyPerms() {
        var els = document.querySelectorAll('[data-need]');
        for (var i = 0; i < els.length; i++) {
            var need = state.perms[els[i].getAttribute('data-need')] || 0;
            els[i].style.display = (state.weight >= need) ? '' : 'none';
        }
    }

    function esc(s) {
        return String(s == null ? '' : s)
            .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
    }

    function renderPlayers() {
        var q = ($('search').value || '').toLowerCase();
        var box = $('players');
        box.innerHTML = '';
        state.players.forEach(function (p) {
            if (q && p.name.toLowerCase().indexOf(q) === -1 && String(p.id).indexOf(q) === -1) return;
            var row = document.createElement('div');
            row.className = 'prow' + (state.selected === p.id ? ' active' : '');
            row.innerHTML =
                '<div><div class="pname">' + esc(p.name) + '</div>' +
                '<div class="pmeta">ELO ' + p.elo + ' · ' + esc(p.division) + ' · K/D ' + esc(p.kd) + '</div>' +
                '<span class="gtag">' + esc(p.gradeLbl) + '</span></div>' +
                '<div class="pid">#' + p.id + '<br>' + p.ping + 'ms</div>';
            row.onclick = function () { select(p.id); };
            box.appendChild(row);
        });
    }

    function selectedPlayer() {
        for (var i = 0; i < state.players.length; i++) {
            if (state.players[i].id === state.selected) return state.players[i];
        }
        return null;
    }

    function select(id) {
        state.selected = id;
        var p = selectedPlayer();
        $('selnone').classList.add('hidden');
        $('sel').classList.remove('hidden');
        $('infoBox').classList.add('hidden');
        if (p) {
            $('selName').textContent = p.name + '  (#' + p.id + ')';
            $('selMeta').textContent = p.gradeLbl + ' · ELO ' + p.elo + ' · ' + p.division +
                ' · ' + p.kills + 'K / ' + p.deaths + 'D (K/D ' + p.kd + ')';
        }
        renderPlayers();
    }

    function renderLogs(logs) {
        var box = $('logs');
        if (!box) return;
        box.innerHTML = '';
        (logs || []).forEach(function (l) {
            var row = document.createElement('div');
            row.className = 'lrow';
            row.innerHTML =
                '<span class="lact">' + esc(l.action) + '</span>' +
                '<span class="ladmin">' + esc(l.admin) + '</span>' +
                '<span>' + esc(l.target || '') + (l.detail ? ' — ' + esc(l.detail) : '') + '</span>';
            box.appendChild(row);
        });
    }

    function fillGrades() {
        var sel = $('gradeSel');
        sel.innerHTML = '';
        state.grades.forEach(function (g) {
            var o = document.createElement('option');
            o.value = g; o.textContent = g;
            sel.appendChild(o);
        });
    }

    // ---------- Messages Lua -> NUI ----------
    window.addEventListener('message', function (ev) {
        var m = ev.data || {};
        if (m.action === 'open') {
            var d = m.data || {};
            state.weight = d.weight || 0;
            state.perms = d.perms || {};
            state.grades = d.grades || [];
            state.players = d.players || [];
            state.selected = null;
            $('myGrade').textContent = d.grade || '—';
            fillGrades();
            applyPerms();
            renderPlayers();
            renderLogs(d.logs);
            $('sel').classList.add('hidden');
            $('selnone').classList.remove('hidden');
            $('overlay').classList.remove('hidden');
        } else if (m.action === 'data') {
            var dd = m.data || {};
            state.players = dd.players || state.players;
            renderPlayers();
            renderLogs(dd.logs);
        } else if (m.action === 'info') {
            var f = m.info || {};
            var box = $('infoBox');
            box.innerHTML =
                '<div><b>Identifiant</b></div><div>' + esc(f.identifier) + '</div>' +
                '<div><b>Grade</b></div><div>' + esc(f.grade) + '</div>' +
                '<div><b>ELO</b></div><div>' + f.elo + ' (' + esc(f.division) + ')</div>' +
                '<div><b>ELO saison</b></div><div>' + f.season_elo + '</div>' +
                '<div><b>Kills / Morts</b></div><div>' + f.kills + ' / ' + f.deaths + ' (K/D ' + esc(f.kd) + ')</div>' +
                '<div><b>V / D</b></div><div>' + f.wins + ' / ' + f.losses + '</div>' +
                '<div><b>Monnaie</b></div><div>' + f.currency + '</div>' +
                '<div><b>Abandons</b></div><div>' + f.ranked_abandons + '</div>' +
                '<div><b>Temps de jeu</b></div><div>' + Math.floor((f.playtime || 0) / 60) + ' min</div>';
            box.classList.remove('hidden');
        }
    });

    function closePanel() {
        $('overlay').classList.add('hidden');
        post('close', {});
    }

    // ---------- Interactions ----------
    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') closePanel();
    });

    window.addEventListener('load', function () {
        $('close').onclick = closePanel;
        $('search').oninput = renderPlayers;
        $('btnRefresh').onclick = function () { act({ type: 'refresh' }); };

        $('btnUnban').onclick = function () {
            var id = ($('unbanId').value || '').trim();
            if (id) act({ type: 'unban', identifier: id });
        };

        // Boutons d'action simples (data-act) : info / tp / bring / heal / reset / kick / bans.
        document.querySelectorAll('[data-act]').forEach(function (btn) {
            btn.addEventListener('click', function () {
                var type = btn.getAttribute('data-act');
                if (state.selected == null) return;
                if (type === 'info') { act({ type: 'info', id: state.selected }); return; }
                if (type === 'kick') {
                    var r = prompt('Raison du kick :', 'Comportement');
                    if (r === null) return;
                    act({ type: 'kick', id: state.selected, reason: r });
                    return;
                }
                if (type === 'banPerm') {
                    var rp = prompt('Raison du ban PERMANENT :', '');
                    if (rp === null) return;
                    act({ type: 'banPerm', id: state.selected, reason: rp });
                    return;
                }
                if (type === 'banTemp') {
                    var mn = prompt('Durée du ban (minutes) :', '60');
                    if (mn === null) return;
                    var rt = prompt('Raison :', '');
                    if (rt === null) return;
                    act({ type: 'banTemp', id: state.selected, minutes: parseInt(mn, 10) || 60, reason: rt });
                    return;
                }
                if (type === 'setGrade') {
                    act({ type: 'setGrade', id: state.selected, grade: $('gradeSel').value });
                    return;
                }
                if (type === 'setElo') {
                    act({ type: 'setElo', id: state.selected, value: parseInt($('eloVal').value, 10) });
                    return;
                }
                if (type === 'currency') {
                    act({ type: 'currency', id: state.selected, amount: parseInt($('curVal').value, 10) });
                    return;
                }
                // tp / bring / heal / resetStats : pas de paramètre.
                act({ type: type, id: state.selected });
            });
        });
    });
}());
