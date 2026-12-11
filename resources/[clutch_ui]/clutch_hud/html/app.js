/* clutch_hud — NUI (Phase 5)
   Reçoit les messages Lua (SendNUIMessage) et met à jour le HUD, le killfeed
   et les notifications. Aucune donnée inventée : tout vient de clutch_ffa /
   clutch_killstreak / clutch_stats côté serveur. */
(function () {
    'use strict';

    const hud = document.getElementById('hud');
    const el = {
        mode: document.getElementById('hud-mode'),
        state: document.getElementById('hud-state'),
        timer: document.getElementById('hud-timer'),
        kills: document.getElementById('hud-kills'),
        deaths: document.getElementById('hud-deaths'),
        kd: document.getElementById('hud-kd'),
        streak: document.getElementById('hud-streak'),
        players: document.getElementById('hud-players'),
    };
    const killfeed = document.getElementById('killfeed');
    const duelbar = document.getElementById('duelbar');
    const endscreen = document.getElementById('endscreen');
    const dEl = {
        youName: document.getElementById('duel-you-name'),
        you: document.getElementById('duel-you'),
        opp: document.getElementById('duel-opp'),
        oppName: document.getElementById('duel-opp-name'),
        round: document.getElementById('duel-round'),
        endTitle: document.getElementById('end-title'),
        endScore: document.getElementById('end-score'),
        endSub: document.getElementById('end-sub'),
    };
    const notifs = document.getElementById('notifs');

    let timerSec = 0;
    let timerHandle = null;
    let hudEnabled = true;

    function fmtTime(s) {
        s = Math.max(0, Math.floor(s));
        const m = Math.floor(s / 60);
        return String(m).padStart(2, '0') + ':' + String(s % 60).padStart(2, '0');
    }

    function startTimer() {
        stopTimer();
        timerSec = 0;
        el.timer.textContent = '00:00';
        timerHandle = setInterval(() => {
            timerSec += 1;
            el.timer.textContent = fmtTime(timerSec);
        }, 1000);
    }
    function stopTimer() {
        if (timerHandle) { clearInterval(timerHandle); timerHandle = null; }
    }

    function setPosition(pos) {
        hud.className = 'hud ' + 'pos-' + (pos || 'top-right') +
            (hud.classList.contains('show') ? ' show' : ' hidden');
    }

    function bumpStreak(v) {
        el.streak.textContent = v;
        el.streak.classList.remove('pulse');
        void el.streak.offsetWidth; // reflow pour relancer l'animation
        el.streak.classList.add('pulse');
    }

    function applyHud(d) {
        if (d.mode !== undefined) el.mode.textContent = d.mode;
        if (d.state !== undefined) el.state.textContent = d.state;
        if (d.kills !== undefined) el.kills.textContent = d.kills;
        if (d.deaths !== undefined) el.deaths.textContent = d.deaths;
        if (d.kd !== undefined) el.kd.textContent = Number(d.kd).toFixed(2);
        if (d.players !== undefined) el.players.textContent = d.players;
        if (d.streak !== undefined) bumpStreak(d.streak);
    }

    function showHud(d) {
        if (!hudEnabled) return;
        if (d) applyHud(d);
        hud.classList.remove('hidden');
        requestAnimationFrame(() => hud.classList.add('show'));
        startTimer();
    }
    function hideHud() {
        hud.classList.remove('show');
        stopTimer();
        setTimeout(() => hud.classList.add('hidden'), 260);
    }

    function addKillfeed(d) {
        const item = document.createElement('div');
        item.className = 'kf-item';
        item.innerHTML =
            '<span class="killer"></span><span class="skull">☠</span><span class="victim"></span>';
        item.querySelector('.killer').textContent = d.killer || '???';
        item.querySelector('.victim').textContent = d.victim || '???';
        killfeed.appendChild(item);
        setTimeout(() => item.remove(), 5500);
        while (killfeed.children.length > 5) killfeed.removeChild(killfeed.firstChild);
    }

    function addNotif(d) {
        const n = document.createElement('div');
        n.className = 'notif ' + (d.ntype || 'info');
        n.textContent = d.text || '';
        notifs.appendChild(n);
        setTimeout(() => n.remove(), 4500);
        while (notifs.children.length > 4) notifs.removeChild(notifs.firstChild);
    }

    let endTimer = null;
    function duelScore(d) {
        dEl.youName.textContent = d.youName || 'Vous';
        dEl.oppName.textContent = d.oppName || 'Adversaire';
        dEl.you.textContent = d.you != null ? d.you : 0;
        dEl.opp.textContent = d.opp != null ? d.opp : 0;
        dEl.round.textContent = 'Manche ' + (d.round || 1);
        duelbar.classList.remove('hidden');
        requestAnimationFrame(() => duelbar.classList.add('show'));
    }
    function duelEnd(d) {
        duelbar.classList.remove('show');
        setTimeout(() => duelbar.classList.add('hidden'), 260);
        dEl.endTitle.textContent = d.win ? 'VICTOIRE' : 'DÉFAITE';
        dEl.endTitle.classList.toggle('lose', !d.win);
        dEl.endScore.textContent = (d.you != null ? d.you : 0) + ' — ' + (d.opp != null ? d.opp : 0);
        dEl.endSub.textContent = d.reason ? ('(' + d.reason + ')') : ('Adversaire : ' + (d.oppName || '???'));
        endscreen.classList.remove('hidden');
        requestAnimationFrame(() => endscreen.classList.add('show'));
        if (endTimer) clearTimeout(endTimer);
        endTimer = setTimeout(() => {
            endscreen.classList.remove('show');
            setTimeout(() => endscreen.classList.add('hidden'), 320);
        }, 5000);
    }

    window.addEventListener('message', (ev) => {
        const d = ev.data || {};
        switch (d.action) {
            case 'init':
                hudEnabled = d.enabled !== false;
                if (d.position) setPosition(d.position);
                if (!hudEnabled) hideHud();
                break;
            case 'hud:set':   applyHud(d); break;
            case 'hud:show':  showHud(d); break;
            case 'hud:hide':  hideHud(); break;
            case 'killfeed':  addKillfeed(d); break;
            case 'notify':    addNotif(d); break;
            case 'duel:score': duelScore(d); break;
            case 'duel:end':   duelEnd(d); break;
        }
    });
})();
