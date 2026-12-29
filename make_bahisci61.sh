#!/data/data/com.termux/files/usr/bin/bash
set -e

python3 - << 'PYEOF'
from pathlib import Path

# 1. web/index.html guncelleme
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
.k-card{background:var(--card,#141923);border:1px solid rgba(255,255,255,.08);border-radius:12px;padding:12px;margin-bottom:10px}
.k-card.won{border-color:#22c55e;background:rgba(34,197,94,.08)}
.k-card.lost{border-color:#ef4444;background:rgba(239,68,68,.08)}
.k-head{display:flex;justify-content:space-between;align-items:center;font-size:.82rem;margin-bottom:6px;font-weight:700}
.k-line{font-size:.82rem;padding:4px 0;border-top:1px solid rgba(255,255,255,.06);display:flex;justify-content:space-between;gap:8px}
.st-won{color:#4ade80}.st-lost{color:#f87171}.st-pend{color:#facc15}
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
    <button class="chip-pill" id="chipBtn" title="Sanal Çip Kasası">10.000 Çip</button>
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

# 2. web/app.js uzerine Bahisci61 yamasi
js = Path("web/app.js").read_text(encoding="utf-8")

# Varsayilan sekmeyi bulten yap
js = js.replace('tab = "secim"', 'tab = "bulten"')

# bday varsayilanini analiz yerine bugun yap (varsa)
js = js.replace('bday = "analiz"', 'bday = "bugun"')

# drawDetail icinde sadece Oranlar kalsin, Bilgiler/Istatistik/Analiz gizlensin
old_tabs = 'const tabs = [["oran", "Oranlar"], ["bilgi", "Bilgiler"], ["ist", "İstatistik"], ["analiz", "Analiz"]];'
new_tabs = 'const tabs = [["oran", "Tüm Bahisler"]];'
js = js.replace(old_tabs, new_tabs)

# Sanal cip ve oynanan kupon motoru + bagimsiz baslatma kodu
addon_js = """
  // ---------- Bahisci61 Sanal Cip ve Kupon Motoru ----------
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

  // vKupon fonksiyonunu sanal ciple oynanabilir hale getir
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

  // Oynanan kuponlar ve canli skorlardan otomatik sonuclandirma
  function evaluatePickFromScore(sel, ht, at) {
    const t = sel.mk ? Number(sel.mk.t) : 0;
    const st = sel.mk ? Number(sel.mk.st) : 0;
    const sov = sel.mk && sel.mk.sov != null ? parseFloat(sel.mk.sov) : NaN;
    const lbl = String(sel.s || "").trim();
    const pa = String(sel.pa || "").toLowerCase();
    const tot = ht + at;

    // Mac Sonucu
    if (pa === "maç sonucu" || (t === 1 && st === 1)) {
      if (lbl === "1") return ht > at;
      if (lbl === "0" || lbl === "X") return ht === at;
      if (lbl === "2") return at > ht;
    }
    // Cifte Sans
    if (pa.includes("çifte şans") && !pa.includes("yarı")) {
      if (lbl.includes("1") && lbl.includes("0")) return ht >= at;
      if (lbl.includes("1") && lbl.includes("2")) return ht !== at;
      if (lbl.includes("0") && lbl.includes("2")) return at >= ht;
    }
    // Alt / Ust (Mac geneli)
    if ((pa.startsWith("alt/üst") || pa.includes("toplam gol alt/üst")) && !pa.includes("yarı") && !pa.includes("ev") && !pa.includes("dep") && !pa.includes("korner") && !pa.includes("kart") && !isNaN(sov)) {
      if (lbl.toLowerCase().includes("alt")) return tot < sov;
      if (lbl.toLowerCase().includes("üst") || lbl.toLowerCase().includes("ust")) return tot > sov;
    }
    // Karsilikli Gol
    if (pa === "karşılıklı gol" || pa === "kg var/yok") {
      if (lbl.toLowerCase() === "var") return ht > 0 && at > 0;
      if (lbl.toLowerCase() === "yok") return ht === 0 || at === 0;
    }
    // Tek / Cift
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
    try {
      await fetchLive();
    } catch (e) {}

    let wonChips = 0;
    let updatedCount = 0;
    for (const c of list) {
      if (c.status !== "PENDING") continue;
      for (const s of c.selections) {
        if (s.outcome !== "PENDING") continue;
        const lv = LIVE[s.kod];
        // phase === 4 veya bitmis mac skoru kontrolu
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
    if (wonChips > 0) {
      setChips(getChips() + wonChips);
    }
    savePlayedCoupons(list);
    if (tab === "gecmis") render(true);
    if (manual) {
      toast(updatedCount > 0 ? `${updatedCount} kupon sonuçlandı (+${wonChips.toFixed(2)} Çip)` : "Henüz tamamlanan maç skoru düşmedi");
    }
  }

  vGecmis = function() {
    const list = getPlayedCoupons();
    let h = `<div class="h"><h2>Kuponlarım</h2><button class="btn pri" id="checkResBtn" style="padding:6px 10px;font-size:.78rem">Sonuçları Kontrol Et</button></div>`;
    if (!list.length) {
      view.innerHTML = h + `<div class="empty"><p>Henüz oynanmış kuponun yok.<br>Bültenden maç seçip Kupon sekmesinden oynayabilirsin.</p></div>`;
      return;
    }
    for (const c of list) {
      const cls = c.status === "WON" ? "won" : c.status === "LOST" ? "lost" : "";
      const stText = c.status === "WON" ? `KAZANDI (+${Number(c.potentialWin).toFixed(2)} Çip)` : c.status === "LOST" ? "KAYBETTİ" : "BEKLİYOR";
      const stCls = c.status === "WON" ? "st-won" : c.status === "LOST" ? "st-lost" : "st-pend";
      h += `<div class="k-card ${cls}">
        <div class="k-head"><span>${esc(c.id)} · ${esc(c.createdAt)}</span><span class="${stCls}">${stText}</span></div>
        <div style="font-size:.78rem;color:var(--muted);margin-bottom:6px">Misli: <b>${c.stake} Çip</b> · Toplam Oran: <b>${Number(c.totalOdds).toFixed(2)}</b> · Olası: <b>${Number(c.potentialWin).toFixed(2)} Çip</b></div>`;
      for (const s of c.selections) {
        const icon = s.outcome === "WON" ? "✓" : s.outcome === "LOST" ? "✕" : "•";
        const icls = s.outcome === "WON" ? "st-won" : s.outcome === "LOST" ? "st-lost" : "st-pend";
        const scTxt = s.score ? ` (${s.score})` : "";
        h += `<div class="k-line"><span><b class="${icls}">${icon}</b> ${esc(s.mac)}${esc(scTxt)} — <i>${esc(s.pa)}: ${esc(s.label)}</i></span><b>${Number(s.o).toFixed(2)}</b></div>`;
      }
      h += `</div>`;
    }
    view.innerHTML = h;
  };

  document.addEventListener("click", (ev) => {
    const btn = ev.target.closest("button");
    if (!btn) return;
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
        selections: ks.map(([kod, s]) => ({
          kod,
          mac: s.mac,
          pa: s.pa,
          s: s.s,
          label: s.mk ? niceOut(s.s) : nice(s.s),
          o: s.o,
          mk: s.mk || null,
          outcome: "PENDING",
          score: ""
        }))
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
      const cur = getChips();
      if (confirm(`Mevcut Bakiye: ${cur.toFixed(2)} Çip\n\nBakiyeye +5.000 Sanal Çip eklensin mi?`)) {
        setChips(cur + 5000);
        toast("+5.000 Sanal Çip eklendi");
      }
    }
  });

  // Bagimsiz yerel baslangic (../data.json olmadan dogrudan canli iddaa.com bulteniyle acilir)
  async function startStandalone() {
    setChips(getChips());
    savePlayedCoupons(getPlayedCoupons());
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

  // Refresh butonunu da canli bulten yenilemeye bagla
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
"""

# IIFE kapanisindan hemen once addon_js ekle
idx = js.rfind("})();")
if idx != -1:
    js = js[:idx] + addon_js + "\n})();\n"
Path("web/app.js").write_text(js, encoding="utf-8")

# 3. MainActivity.java icinde yerel asset yuklemesi ve dis API isteklerine izin
main_java = """package com.krallkan.iddaaanaliz;

import android.app.Activity;
import android.os.Bundle;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.FrameLayout;

public class MainActivity extends Activity {
    private WebView web;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        getWindow().setStatusBarColor(0xFF0A0A0B);
        getWindow().setNavigationBarColor(0xFF0A0A0B);
        web = new WebView(this);
        web.setBackgroundColor(0xFF0A0A0B);
        FrameLayout root = new FrameLayout(this);
        root.addView(web);
        setContentView(root);

        WebSettings s = web.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setAllowFileAccess(true);
        s.setAllowContentAccess(true);
        s.setAllowUniversalAccessFromFileURLs(true);
        s.setAllowFileAccessFromFileURLs(true);
        s.setMixedContentMode(WebSettings.MIXED_CONTENT_ALWAYS_ALLOW);
        s.setCacheMode(WebSettings.LOAD_DEFAULT);

        web.setWebViewClient(new WebViewClient());
        if (savedInstanceState != null) {
            web.restoreState(savedInstanceState);
        } else {
            web.loadUrl("file:///android_asset/index.html");
        }
    }

    @Override
    protected void onSaveInstanceState(Bundle out) {
        super.onSaveInstanceState(out);
        web.saveState(out);
    }

    @Override
    public void onBackPressed() {
        if (web.canGoBack()) web.goBack();
        else super.onBackPressed();
    }
}
"""
Path("android/app/src/main/java/com/krallkan/iddaaanaliz/MainActivity.java").write_text(main_java, encoding="utf-8")

# 4. Uygulama adini strings.xml icinde Bahisci61 yap
strings_path = Path("android/app/src/main/res/values/strings.xml")
if strings_path.exists():
    st = strings_path.read_text(encoding="utf-8")
    st = st.replace("Skor Radar", "Bahisçi61")
    strings_path.write_text(st, encoding="utf-8")

# 5. apk.yml workflow dosyasini web/ klasorunu android assets icine kopyalayip Bahisci61.apk uretecek sekilde guncelle
apk_yml = """name: Build Bahisci61 APK

on:
  push:
    branches: [ main, master ]
  workflow_dispatch:

permissions:
  contents: write

jobs:
  apk:
    runs-on: ubuntu-latest
    timeout-minutes: 30
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: "17"

      - uses: gradle/actions/setup-gradle@v4
        with:
          gradle-version: "8.9"

      - name: Web arayuzunu Android assets icine kopyala
        run: |
          mkdir -p android/app/src/main/assets
          cp -r web/* android/app/src/main/assets/

      - name: APK derle
        working-directory: android
        env:
          VERSION_CODE: ${{ github.run_number }}
          REPORT_URL: https://localhost/
        run: gradle --no-daemon assembleDebug

      - name: Dosya adi
        run: cp android/app/build/outputs/apk/debug/app-debug.apk Bahisci61-latest.apk

      - name: Release olarak yayinla
        uses: softprops/action-gh-release@v2
        with:
          tag_name: latest-build
          name: Bahisçi61 Son Derleme (APK)
          make_latest: "true"
          files: Bahisci61-latest.apk
          body: "Bahisçi61 güncel Android APK dosyası."
"""
Path(".github/workflows/apk.yml").write_text(apk_yml, encoding="utf-8")
print("Bahisci61 donusumu tamamlandi!")
PYEOF

rm -f .github/workflows/analiz.yml
