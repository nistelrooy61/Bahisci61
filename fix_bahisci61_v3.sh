#!/data/data/com.termux/files/usr/bin/bash
set -e

python3 - << 'PYEOF'
from pathlib import Path

# 1. web/index.html icine ozel onay modali stilleri ve HTML'i ekle
html = Path("web/index.html").read_text(encoding="utf-8")

modal_css = """
.b61-modal{position:fixed;inset:0;background:rgba(0,0,0,.72);display:flex;align-items:center;justify-content:center;padding:20px;z-index:9999}
.b61-modal.hidden{display:none}
.b61-box{background:#141923;border:1px solid rgba(255,255,255,.14);border-radius:14px;padding:18px;max-width:340px;width:100%;color:#f3f4f6;box-shadow:0 12px 32px rgba(0,0,0,.5)}
.b61-box h4{margin:0 0 8px 0;font-size:1rem;color:#fff}
.b61-box p{margin:0 0 16px 0;font-size:.85rem;line-height:1.45;color:#d1d5db;white-space:pre-line}
.b61-btns{display:flex;gap:10px;justify-content:flex-end}
.b61-btn{border:none;border-radius:9px;padding:9px 14px;font-size:.84rem;font-weight:700;cursor:pointer}
.b61-cancel{background:rgba(255,255,255,.1);color:#e5e7eb}
.b61-ok{background:#16a34a;color:#fff}
.b61-ok.danger{background:#dc2626}
</style>"""

if ".b61-modal" not in html:
    html = html.replace("</style>", modal_css)

modal_html = """<div id="b61Modal" class="b61-modal hidden" role="dialog" aria-modal="true">
  <div class="b61-box">
    <h4 id="b61ModalTitle">Onay</h4>
    <p id="b61ModalMsg"></p>
    <div class="b61-btns">
      <button type="button" class="b61-btn b61-cancel" id="b61ModalCancel">Vazgeç</button>
      <button type="button" class="b61-btn b61-ok" id="b61ModalOk">Onayla</button>
    </div>
  </div>
</div>
<div id="toast" class="toast hidden"></div>"""

if 'id="b61Modal"' not in html:
    html = html.replace('<div id="toast" class="toast hidden"></div>', modal_html)

Path("web/index.html").write_text(html, encoding="utf-8")

# 2. web/app.js guncelleme
js = Path("web/app.js").read_text(encoding="utf-8")

# Ozel onay penceresi yardimci fonksiyonu
confirm_helper = """  let b61ConfirmCb = null;
  function showB61Confirm(title, msg, okText, isDanger, onConfirm) {
    const m = $("#b61Modal");
    if (!m) { onConfirm(); return; }
    $("#b61ModalTitle").textContent = title;
    $("#b61ModalMsg").textContent = msg;
    const okBtn = $("#b61ModalOk");
    okBtn.textContent = okText || "Onayla";
    okBtn.classList.toggle("danger", !!isDanger);
    b61ConfirmCb = onConfirm;
    m.classList.remove("hidden");
  }
  function closeB61Confirm() {
    const m = $("#b61Modal");
    if (m) m.classList.add("hidden");
    b61ConfirmCb = null;
  }
"""

if "showB61Confirm" not in js:
    js = js.replace("let openMenuCouponId = null;", "let openMenuCouponId = null;\n" + confirm_helper)

# Ayarlar ekranini sadeleştir (sadece +5.000 Cip Ekle kalsin)
old_ayarlar = """  function vAyarlar() {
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
  }"""

new_ayarlar = """  function vAyarlar() {
    const bal = getChips();
    view.innerHTML = `
      <div class="h"><h2>Ayarlar</h2><span>Bahisçi61</span></div>
      <div class="set-box">
        <h3>Sanal Çip Kasası</h3>
        <p>Mevcut Bakiyeniz: <b style="color:#4ade80;font-size:.95rem">${bal.toFixed(2)} Çip</b></p>
        <button class="set-btn" id="setAddChips" style="background:#16a34a;margin-bottom:0">+5.000 Sanal Çip Ekle</button>
      </div>
    `;
  }"""

js = js.replace(old_ayarlar, new_ayarlar)

# Arsive Ekle ve Kuponu Sil butonlarini ozel onay modalina bagla
old_arc_block = """    // Kuponu Arsive Ekleme (Onayli)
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
        ? `${coupon.id} kuponunun ilk maçı henüz başlamadı.\\n\\nSilerseniz yatırdığınız ${coupon.stake} Çip bakiyenize geri iade edilecek. Onaylıyor musunuz?`
        : `${coupon.id} kuponunu kalıcı olarak silmek istediğinize emin misiniz?\\n(Maç başladığı veya sonuçlandığı için çip iadesi yapılmaz)`;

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
    }"""

new_arc_block = """    if (btn.id === "b61ModalCancel") {
      ev.stopPropagation();
      closeB61Confirm();
      return;
    }
    if (btn.id === "b61ModalOk") {
      ev.stopPropagation();
      const cb = b61ConfirmCb;
      closeB61Confirm();
      if (cb) cb();
      return;
    }

    // Kuponu Arsive Ekleme (Uygulama ici onayli)
    if (d.karc) {
      ev.stopPropagation();
      const targetId = d.karc;
      const list = getPlayedCoupons();
      const item = list.find(x => x.id === targetId);
      if (!item) return;
      showB61Confirm(
        "Arşive Ekle",
        `${item.id} numaralı kuponu arşive taşımak istiyor musunuz?`,
        "Arşive Ekle",
        false,
        () => {
          const curList = getPlayedCoupons();
          const idx = curList.findIndex(x => x.id === targetId);
          if (idx === -1) return;
          const [moved] = curList.splice(idx, 1);
          savePlayedCoupons(curList);
          const arc = getArchivedCoupons();
          arc.unshift(moved);
          saveArchivedCoupons(arc);
          openMenuCouponId = null;
          render(true);
          toast("Kupon arşive taşındı");
        }
      );
      return;
    }

    // Kuponu Silme (Uygulama ici onayli + Ilk mac baslamadiysa cip iadesi)
    if (d.kdel) {
      ev.stopPropagation();
      const targetId = d.kdel;
      const fromArc = d.fromarc === "1";
      const list = fromArc ? getArchivedCoupons() : getPlayedCoupons();
      const coupon = list.find(x => x.id === targetId);
      if (!coupon) return;
      const eligibleRefund = !fromArc && coupon.status === "PENDING" && !hasFirstMatchStarted(coupon);

      const msg = eligibleRefund
        ? `${coupon.id} kuponunun ilk maçı henüz başlamadı.\n\nSilerseniz yatırdığınız ${coupon.stake} Çip bakiyenize iade edilecek. Onaylıyor musunuz?`
        : `${coupon.id} kuponunu kalıcı olarak silmek istiyor musunuz?\n(Maç başladığı veya sonuçlandığı için çip iadesi yapılmaz)`;

      showB61Confirm(
        "Kuponu Sil",
        msg,
        "Evet, Sil",
        true,
        () => {
          const curList = fromArc ? getArchivedCoupons() : getPlayedCoupons();
          const idx = curList.findIndex(x => x.id === targetId);
          if (idx === -1) return;
          const [removed] = curList.splice(idx, 1);
          if (fromArc) saveArchivedCoupons(curList);
          else savePlayedCoupons(curList);

          if (!fromArc && removed.status === "PENDING" && !hasFirstMatchStarted(removed)) {
            setChips(getChips() + Number(removed.stake));
            toast(`Kupon silindi, ${removed.stake} Çip iade edildi`);
          } else {
            toast("Kupon silindi");
          }
          openMenuCouponId = null;
          render(true);
        }
      );
      return;
    }"""

assert old_arc_block in js, "Eski blok bulunamadi"
js = js.replace(old_arc_block, new_arc_block)

# Kullanilmayan reset/clear buton dinleyicilerini temizle
js = js.replace("""    } else if (btn.id === "setResetChips") {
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
      }""", "")

Path("web/app.js").write_text(js, encoding="utf-8")
print("Guncelleme tamamlandi!")
PYEOF
