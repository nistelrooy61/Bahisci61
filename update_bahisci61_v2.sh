#!/data/data/com.termux/files/usr/bin/bash
set -e

python3 - << 'PYEOF'
from pathlib import Path

# 1. web/index.html guncelleme (5 sekmeli alt menu ve sag alt kupon menusu stilleri)
index_html = """<!doctype html>
<html lang="tr">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
<meta name="theme-color" content="#0a0a0b">
<title>Bahisçi61</title>
<link rel="stylesheet" href="app.css">
<style>
.chip-pill{background:#16a34a;color:#fff;font-weight:700;font-size:.82rem;padding:6px 11px;border-radius:999px;border:none;cursor:pointer;white-space:nowrap}
.chip-pill:active{opacity:.85}
.k-card{position:relative;background:var(--card,#141923);border:1px solid rgba(255,255,255,.08);border-radius:12px;padding:12px;margin-bottom:10px}
.k-card.won{border-color:#22c55e;background:rgba(34,197,94,.08)}
.k-card.lost{border-color:#ef4444;background:rgba(239,68,68,.08)}
.k-head{display:flex;justify-content:space-between;align-items:center;font-size:.82rem;margin-bottom:6px;font-weight:700}
.k-line{font-size:.82rem;padding:4px 0;border-top:1px solid rgba(255,255,255,.06);display:flex;justify-content:space-between;gap:8px}
.st-won{color:#4ade80}.st-lost{color:#f87171}.st-pend{color:#facc15}
.k-foot{display:flex;justify-content:space-between;align-items:center;margin-top:8px;padding-top:6px;border-top:1px dashed rgba(255,255,255,.08)}
.k-more-btn{background:rgba(255,255,255,.08);color:#e5e7eb;border:1px solid rgba(255,255,255,.14);border-radius:8px;padding:4px 10px;font-size:.95rem;font-weight:700;cursor:pointer;line-height:1.2}
.k-more-btn:active{background:rgba(255,255,255,.18)}
.k-actions{display:flex;gap:8px;justify-content:flex-end;margin-top:8px}
.k-act-btn{border:none;border-radius:8px;padding:6px 11px;font-size:.78rem;font-weight:700;cursor:pointer}
.k-act-arc{background:#2563eb;color:#fff}
.k-act-del{background:#dc2626;color:#fff}
.set-box{background:var(--card,#141923);border:1px solid rgba(255,255,255,.08);border-radius:12px;padding:14px;margin-bottom:12px}
.set-box h3{margin:0 0 6px 0;font-size:.95rem;color:#fff}
.set-box p{margin:0 0 12px 0;font-size:.8rem;color:var(--muted,#9ca3af)}
.set-btn{width:100%;padding:11px;border:none;border-radius:10px;font-weight:700;font-size:.86rem;cursor:pointer;margin-bottom:8px;color:#fff}
.tabs button span{font-size:.68rem}
</style>
</head>
<body>
<header class="top">
  <div class="brand">
    <svg viewBox="0 0 32 32" class="logo" aria-hidden="true">
      <rect width="32" height="32" rx="9" fill="#22c55e"/>
      <text x="16" y="22" text-anchor="middle" font-size="17" font-weight="800" fill="#0d1220">B</text>
    </svg>
    <div>
      <div class="title">Bahisçi61</div>
      <div class="sub"><span id="sub">bülten yükleniyor…</span> <span id="livecount" class="livecount hidden"></span></div>
    </div>
  </div>
  <div style="display:flex;align-items:center;gap:8px">
    <button class="chip-pill" id="chipBtn" title="Sanal Çip Kasası">10000.00 Çip</button>
    <button class="icon-btn" id="refresh" aria-label="Yenile">
      <svg viewBox="0 0 24 24"><path d="M20 12a8 8 0 1 1-2.34-5.66M20 4v5h-5" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/></svg>
    </button>
  </div>
</header>

<div id="banner" class="banner hidden"></div>
<main id="view"></main>

<nav class="tabs" id="tabs">
  <button data-tab="bulten" class="on"><svg viewBox="0 0 24 24"><path d="M5 6h14M5 12h14M5 18h14" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"/></svg><span>Bülten</span></button>
  <button data-tab="kupon"><svg viewBox="0 0 24 24"><path d="M5 4h14v5a3 3 0 0 0 0 6v5H5v-5a3 3 0 0 0 0-6z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg><span>Kupon</span><b id="kcount" class="badge hidden">0</b></button>
  <button data-tab="gecmis"><svg viewBox="0 0 24 24"><path d="M9 5H7a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2h-2M9 5a2 2 0 0 0 2 2h2a2 2 0 0 0 2-2M9 5a2 2 0 0 1 2-2h2a2 2 0 0 1 2 2m-6 9l2 2 4-4" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg><span>Kuponlarım</span><b id="hcount" class="badge hidden">0</b></button>
  <button data-tab="arsiv"><svg viewBox="0 0 24 24"><path d="M21 8v13H3V8M1 3h22v5H1zM10 12h4" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg><span>Arşiv</span><b id="acount" class="badge hidden">0</b></button>
  <button data-tab="ayarlar"><svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="3" fill="none" stroke="currentColor" stroke-width="2"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 1 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 1 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 1 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 1 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg><span>Ayarlar</span></button>
</nav>

<div id="sheet" class="sheet hidden" role="dialog" aria-modal="true">
  <div class="sheet-body" id="sheetBody"></div>
</div>
<div id="toast" class="toast hidden"></div>

<script src="app.js"></script>
</body>
</html>
"""
Path("web/index.html").write_text(index_html, encoding="utf-8")

# 2. web/app.js icindeki render yonlendirmesini ve Bahisci61 v2 bloklarini guncelle
js = Path("web/app.js").read_text(encoding="utf-8")

# render() icinde arsiv ve ayarlar sekmelerini destekle
old_render_line = 'if (tab === "gecmis") { vGecmis(); return; }'
new_render_line = 'if (tab === "gecmis") { vGecmis(); return; }\n    if (tab === "arsiv") { vArsiv(); return; }\n    if (tab === "ayarlar") { vAyarlar(); return; }'
if old_render_line in js:
    js = js.replace(old_render_line, new_render_line)

# Onceki addon blogunu temizleyip v2 ile degistir
marker = "// ---------- Bahisci61 Sanal Cip ve Kupon Motoru ----------"
if marker in js:
    js = js[:js.index(marker)]

addon_v2 = """// ---------- Bahisci61 Sanal Cip ve Kupon Motoru ----------
  let openMenuCouponId = null;

  function getChips() {
    let v = LS.get("b61_chips", null);
    if (v === null || isNaN(Number(v))) { v = 10000; LS.set("b61_chips", v); }
    return Number(v);
  }
  function setChips(v) {
    const val = Math.max(0, Math.round(Number(v) * 100) / 100);
    LS.set("b61_chips", val);
    const btn = $("#chipBtn");
    if (btn) btn.textContent = val.toFixed(2) + " Çip";
  }
  function getPlayedCoupons() {
    return LS.get("b61_coupons", []);
  }
  function savePlayedCoupons(list) {
    LS.set("b61_coupons", list);
    const hb = $("#hcount");
    const pend = list.filter(x => x.status === "PENDING").length;
    if (hb) { hb.textContent = pend; hb.classList.toggle("hidden", !pend); }
  }
  function getArchivedCoupons() {
    return LS.get("b61_archive", []);
  }
  function saveArchivedCoupons(list) {
    LS.set("b61_archive", list);
    const ab = $("#acount");
    if (ab) { ab.textContent = list.length; ab.classList.toggle("hidden", !list.length); }
  }

  // Kupondaki ilk macin baslayip baslamadigini kontrol eder
  function hasFirstMatchStarted(coupon) {
    const now = Date.now();
    let earliestMs = Infinity;

    for (const s of (coupon.selections || [])) {
      // Canli skor servisinde mac basladiysa (phase >= 1)
      const lv = LIVE[s.kod];
      if (lv && Number(lv.phase) >= 1) return true;

      let iso = s.baslama || "";
      if (!iso) {
        const mObj = typeof byKod === "function" ? byKod(s.kod) : null;
        if (mObj && mObj.baslama) iso = mObj.baslama;
      }
      if (iso) {
        const ms = Date.parse(iso);
        if (!isNaN(ms) && ms < earliestMs) {
          earliestMs = ms;
        }
      }
    }
    if (earliestMs === Infinity) return false;
    return now >= earliestMs;
  }

  vKupon = function() {
    const ks = Object.entries(kupon);
    if (!ks.length) return `<div class="empty"><svg viewBox="0 0 24 24"><path d="M5 4h14v5a3 3 0 0 0 0 6v5H5v-5a3 3 0 0 0 0-6z" fill="none" stroke="currentColor" stroke-width="1.6"/></svg>
      <p>Kuponun boş.<br>Bülten veya maç detayında bir orana dokun.</p></div>`;
    let h = `<div class="h"><h2>Kuponum</h2><span>${ks.length} maç</span></div>`;
    for (const [k, s] of ks) {
      h += `<div class="card kitem"><button class="x" data-del="${esc(k)}" aria-label="Sil">✕</button>
        <div class="info"><div class="t">${esc(s.saat || "")} · ${esc(s.mac)}</div><div class="s">${esc(s.pa)}: ${esc(s.mk ? niceOut(s.s) : nice(s.s))}</div>
        <div class="kchk" data-kchk="${esc(k)}">${kuponCheck(k)}</div></div><div class="o">${odd(s.o)}</div></div>`;
    }
    const to = ks.reduce((a, [, s]) => a * s.o, 1);
    const stake = Number(LS.get("stake", 100)) || 100;
    h += `<div class="sum">
      <div class="row"><span>Toplam Oran</span><b>${odd(to)}</b></div>
      <div class="stake"><span>Misli (Çip)</span><input id="stake" type="number" min="1" inputmode="decimal" value="${esc(stake)}"><span>Çip</span></div>
      <div class="row"><span>Olası Kazanç</span><b style="color:#4ade80">${(stake * to).toFixed(2)} Çip</b></div>
    </div>
    <div class="warn" id="kwarn"></div>
    <div class="kbtns">
      <button class="btn pri" id="playCouponBtn" style="background:#16a34a;color:#fff;font-weight:700">✓ Kuponu Oyna (${stake} Çip)</button>
      <button class="btn" id="clear">Temizle</button>
    </div>`;
    return h;
  };

  function evaluatePickFromScore(sel, ht, at) {
    const t = sel.mk ? Number(sel.mk.t) : 0;
    const st = sel.mk ? Number(sel.mk.st) : 0;
    const sov = sel.mk && sel.mk.sov != null ? parseFloat(sel.mk.sov) : NaN;
    const lbl = String(sel.s || "").trim();
    const pa = String(sel.pa || "").toLowerCase();
    const tot = ht + at;

    if (pa === "maç sonucu" || (t === 1 && st === 1)) {
      if (lbl === "1") return ht > at;
      if (lbl === "0" || lbl === "X") return ht === at;
      if (lbl === "2") return at > ht;
    }
    if (pa.includes("çifte şans") && !pa.includes("yarı")) {
      if (lbl.includes("1") && lbl.includes("0")) return ht >= at;
      if (lbl.includes("1") && lbl.includes("2")) return ht !== at;
      if (lbl.includes("0") && lbl.includes("2")) return at >= ht;
    }
    if ((pa.startsWith("alt/üst") || pa.includes("toplam gol alt/üst")) && !pa.includes("yarı") && !pa.includes("ev") && !pa.includes("dep") && !pa.includes("korner") && !pa.includes("kart") && !isNaN(sov)) {
      if (lbl.toLowerCase().includes("alt")) return tot < sov;
      if (lbl.toLowerCase().includes("üst") || lbl.toLowerCase().includes("ust")) return tot > sov;
    }
    if (pa === "karşılıklı gol" || pa === "kg var/yok") {
      if (lbl.toLowerCase() === "var") return ht > 0 && at > 0;
      if (lbl.toLowerCase() === "yok") return ht === 0 || at === 0;
    }
    if (pa.includes("tek / çift") && !pa.includes("yarı")) {
      if (lbl.toLowerCase() === "tek") return tot % 2 === 1;
      if (lbl.toLowerCase() === "çift") return tot % 2 === 0;
    }
    return null;
  }

  async function checkPlayedCouponsResults(manual) {
    const list = getPlayedCoupons();
    if (!list.some(c => c.status === "PENDING")) {
      if (manual) toast("Bekleyen kupon bulunmuyor");
      return;
    }
    try { await fetchLive(); } catch (e) {}

    let wonChips = 0;
    let updatedCount = 0;
    for (const c of list) {
      if (c.status !== "PENDING") continue;
      for (const s of c.selections) {
        if (s.outcome !== "PENDING") continue;
        const lv = LIVE[s.kod];
        if (lv && (lv.phase === 4 || lv.status === "MS" || lv.finished) && lv.ht != null && lv.at != null) {
          const res = evaluatePickFromScore(s, Number(lv.ht), Number(lv.at));
          if (res !== null) {
            s.outcome = res ? "WON" : "LOST";
            s.score = `${lv.ht}-${lv.at}`;
          }
        }
      }
      if (c.selections.some(x => x.outcome === "LOST")) {
        c.status = "LOST";
        updatedCount++;
      } else if (c.selections.every(x => x.outcome === "WON")) {
        c.status = "WON";
        wonChips += Number(c.potentialWin) || 0;
        updatedCount++;
      }
    }
    if (wonChips > 0) setChips(getChips() + wonChips);
    savePlayedCoupons(list);
    if (tab === "gecmis") render(true);
    if (manual) {
      toast(updatedCount > 0 ? `${updatedCount} kupon sonuçlandı (+${wonChips.toFixed(2)} Çip)` : "Henüz tamamlanan maç skoru düşmedi");
    }
  }

  function renderCouponCards(list, isArchive) {
    let h = "";
    for (const c of list) {
      const cls = c.status === "WON" ? "won" : c.status === "LOST" ? "lost" : "";
      const stText = c.status === "WON" ? `KAZANDI (+${Number(c.potentialWin).toFixed(2)} Çip)` : c.status === "LOST" ? "KAYBETTİ" : "BEKLİYOR";
      const stCls = c.status === "WON" ? "st-won" : c.status === "LOST" ? "st-lost" : "st-pend";
      const started = hasFirstMatchStarted(c);
      const refundNote = (!isArchive && c.status === "PENDING" && !started)
        ? `<span style="font-size:.72rem;color:#4ade80">İlk maç başlamadı (İadeli silinebilir)</span>`
        : `<span style="font-size:.72rem;color:var(--muted)">${isArchive ? "Arşivlenmiş kupon" : ""}</span>`;
      const isMenuOpen = openMenuCouponId === c.id;

      h += `<div class="k-card ${cls}">
        <div class="k-head"><span>${esc(c.id)} · ${esc(c.createdAt)}</span><span class="${stCls}">${stText}</span></div>
        <div style="font-size:.78rem;color:var(--muted);margin-bottom:6px">Misli: <b>${c.stake} Çip</b> · Toplam Oran: <b>${Number(c.totalOdds).toFixed(2)}</b> · Olası: <b>${Number(c.potentialWin).toFixed(2)} Çip</b></div>`;
      for (const s of c.selections) {
        const icon = s.outcome === "WON" ? "✓" : s.outcome === "LOST" ? "✕" : "•";
        const icls = s.outcome === "WON" ? "st-won" : s.outcome === "LOST" ? "st-lost" : "st-pend";
        const scTxt = s.score ? ` (${s.score})` : "";
        h += `<div class="k-line"><span><b class="${icls}">${icon}</b> ${esc(s.mac)}${esc(scTxt)} — <i>${esc(s.pa)}: ${esc(s.label)}</i></span><b>${Number(s.o).toFixed(2)}</b></div>`;
      }
      h += `<div class="k-foot">
        <div>${refundNote}</div>
        <button class="k-more-btn" data-kmenu="${esc(c.id)}" aria-label="Kupon Seçenekleri">⋮</button>
      </div>`;
      if (isMenuOpen) {
        h += `<div class="k-actions">
          ${!isArchive ? `<button class="k-act-btn k-act-arc" data-karc="${esc(c.id)}">Arşive Ekle</button>` : ""}
          <button class="k-act-btn k-act-del" data-kdel="${esc(c.id)}" data-fromarc="${isArchive ? "1" : "0"}">Kuponu Sil</button>
        </div>`;
      }
      h += `</div>`;
    }
    return h;
  }

  vGecmis = function() {
    const list = getPlayedCoupons();
    let h = `<div class="h" style="display:flex;justify-content:space-between;align-items:center;gap:8px">
      <h2 style="margin:0">Kuponlarım</h2>
      <button class="btn pri" id="checkResBtn" style="width:auto;padding:7px 12px;font-size:.78rem;margin:0">Sonuçları Kontrol Et</button>
    </div>`;
    if (!list.length) {
      view.innerHTML = h + `<div class="empty"><p>Henüz oynanmış kuponun yok.<br>Bültenden maç seçip Kupon sekmesinden oynayabilirsin.</p></div>`;
      return;
    }
    view.innerHTML = h + renderCouponCards(list, false);
  };

  function vArsiv() {
    const list = getArchivedCoupons();
    let h = `<div class="h"><h2>Arşiv</h2><span>${list.length} kupon</span></div>`;
    if (!list.length) {
      view.innerHTML = h + `<div class="empty"><p>Arşivde kayıtlı kupon bulunmuyor.<br>Kuponlarım sekmesindeki sağ alt (⋮) menüsünden kuponlarını arşive alabilirsin.</p></div>`;
      return;
    }
    view.innerHTML = h + renderCouponCards(list, true);
  }

  function vAyarlar() {
    const bal = getChips();
    const playedCnt = getPlayedCoupons().length;
    const arcCnt = getArchivedCoupons().length;
    view.innerHTML = `
      <div class="h"><h2>Ayarlar</h2><span>Bahisçi61</span></div>
      <div class="set-box">
        <h3>Sanal Çip Kasası</h3>
        <p>Mevcut Bakiyeniz: <b style="color:#4ade80;font-size:.95rem">${bal.toFixed(2)} Çip</b></p>
        <button class="set-btn" id="setAddChips" style="background:#16a34a">+5.000 Sanal Çip Ekle</button>
        <button class="set-btn" id="setResetChips" style="background:#2563eb">Bakiyeyi 10.000 Çipe Sıfırla</button>
      </div>
      <div class="set-box">
        <h3>Kupon ve Arşiv Yönetimi</h3>
        <p>Aktif Kuponlarım: <b>${playedCnt}</b> · Arşivlenen Kuponlar: <b>${arcCnt}</b></p>
        <button class="set-btn" id="setClearHistory" style="background:#dc2626">Tüm Kupon ve Arşiv Kayıtlarını Sil</button>
      </div>
    `;
  }

  document.addEventListener("click", (ev) => {
    const btn = ev.target.closest("button");
    if (!btn) return;
    const d = btn.dataset;

    // Kupon sag alt menu ac/kapa
    if (d.kmenu) {
      ev.stopPropagation();
      openMenuCouponId = (openMenuCouponId === d.kmenu) ? null : d.kmenu;
      render(true);
      return;
    }

    // Kuponu Arsive Ekleme (Onayli)
    if (d.karc) {
      ev.stopPropagation();
      const list = getPlayedCoupons();
      const idx = list.findIndex(x => x.id === d.karc);
      if (idx === -1) return;
      if (!confirm(`${list[idx].id} numaralı kuponu arşive taşımak istediğinize emin misiniz?`)) return;
      const [item] = list.splice(idx, 1);
      savePlayedCoupons(list);
      const arc = getArchivedCoupons();
      arc.unshift(item);
      saveArchivedCoupons(arc);
      openMenuCouponId = null;
      render(true);
      toast("Kupon arşive taşındı");
      return;
    }

    // Kuponu Silme (Onayli + Ilk mac baslamadiysa cip iadesi)
    if (d.kdel) {
      ev.stopPropagation();
      const fromArc = d.fromarc === "1";
      const list = fromArc ? getArchivedCoupons() : getPlayedCoupons();
      const idx = list.findIndex(x => x.id === d.kdel);
      if (idx === -1) return;
      const coupon = list[idx];
      const eligibleRefund = !fromArc && coupon.status === "PENDING" && !hasFirstMatchStarted(coupon);

      const msg = eligibleRefund
        ? `${coupon.id} kuponunun ilk maçı henüz başlamadı.\n\nSilerseniz yatırdığınız ${coupon.stake} Çip bakiyenize geri iade edilecek. Onaylıyor musunuz?`
        : `${coupon.id} kuponunu kalıcı olarak silmek istediğinize emin misiniz?\n(Maç başladığı veya sonuçlandığı için çip iadesi yapılmaz)`;

      if (!confirm(msg)) return;

      list.splice(idx, 1);
      if (fromArc) saveArchivedCoupons(list);
      else savePlayedCoupons(list);

      if (eligibleRefund) {
        setChips(getChips() + Number(coupon.stake));
        toast(`Kupon silindi, ${coupon.stake} Çip iade edildi`);
      } else {
        toast("Kupon silindi");
      }
      openMenuCouponId = null;
      render(true);
      return;
    }

    if (btn.id === "playCouponBtn") {
      const ks = Object.entries(kupon);
      if (!ks.length) return;
      const stake = Number(LS.get("stake", 100)) || 100;
      const bal = getChips();
      if (stake <= 0) { toast("Geçerli bir misli gir"); return; }
      if (stake > bal) { toast("Yetersiz sanal çip bakiyesi!"); return; }
      const to = ks.reduce((a, [, s]) => a * s.o, 1);
      const nowStr = new Date().toLocaleString("tr-TR", { day: "2-digit", month: "2-digit", hour: "2-digit", minute: "2-digit" });
      const newCoupon = {
        id: "KPN-" + String(Date.now()).slice(-5),
        createdAt: nowStr,
        stake,
        totalOdds: to,
        potentialWin: stake * to,
        status: "PENDING",
        selections: ks.map(([kod, s]) => {
          const mObj = typeof byKod === "function" ? byKod(kod) : null;
          return {
            kod,
            mac: s.mac,
            pa: s.pa,
            s: s.s,
            label: s.mk ? niceOut(s.s) : nice(s.s),
            o: s.o,
            baslama: s.baslama || (mObj ? mObj.baslama : ""),
            mk: s.mk || null,
            outcome: "PENDING",
            score: ""
          };
        })
      };
      const all = getPlayedCoupons();
      all.unshift(newCoupon);
      savePlayedCoupons(all);
      setChips(bal - stake);
      kupon = {};
      saveKupon();
      tab = "gecmis";
      render();
      toast("Kupon oynandı!");
    } else if (btn.id === "checkResBtn") {
      checkPlayedCouponsResults(true);
    } else if (btn.id === "chipBtn") {
      tab = "ayarlar";
      render();
    } else if (btn.id === "setAddChips") {
      setChips(getChips() + 5000);
      render(true);
      toast("+5.000 Sanal Çip eklendi");
    } else if (btn.id === "setResetChips") {
      if (confirm("Sanal bakiyeniz 10.000 Çip olarak sıfırlansın mı?")) {
        setChips(10000);
        render(true);
        toast("Bakiye 10.000 Çip yapıldı");
      }
    } else if (btn.id === "setClearHistory") {
      if (confirm("Tüm oynanmış ve arşivlenmiş kupon kayıtları silinecek. Onaylıyor musunuz?")) {
        savePlayedCoupons([]);
        saveArchivedCoupons([]);
        render(true);
        toast("Tüm kayıtlar temizlendi");
      }
    }
  });

  async function startStandalone() {
    setChips(getChips());
    savePlayedCoupons(getPlayedCoupons());
    saveArchivedCoupons(getArchivedCoupons());
    if (!DATA) {
      DATA = {
        tarih: todayTR(),
        oran_zamani: new Date().toISOString(),
        rapor_zamani: new Date().toISOString(),
        uyari: "",
        maclar: [],
        ozet: [],
        kuponlar: [],
        pazarlar: []
      };
    }
    tab = "bulten";
    render();
    await loadBulletin();
    if (BUL && BUL.size > 0) {
      DATA.maclar = [...BUL.values()].map(extMatch);
      $("#sub").textContent = `${DATA.tarih} · ${DATA.maclar.length} maç`;
      render();
    }
    checkPlayedCouponsResults(false);
  }

  $("#refresh")?.addEventListener("click", async (e) => {
    e.stopImmediatePropagation();
    toast("Bülten güncelleniyor…");
    bulVer = 0;
    await loadBulletin();
    if (BUL && BUL.size > 0) {
      DATA.maclar = [...BUL.values()].map(extMatch);
      $("#sub").textContent = `${DATA.tarih} · ${DATA.maclar.length} maç`;
      render(true);
      toast(`Güncellendi (${DATA.maclar.length} maç)`);
    }
  }, true);

  setTimeout(startStandalone, 50);
})();
"""

js = js + addon_v2
Path("web/app.js").write_text(js, encoding="utf-8")
print("Bahisci61 v2 guncellemesi basariyla yazildi!")
PYEOF
