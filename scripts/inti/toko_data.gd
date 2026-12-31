extends RefCounted
const BARANG = {
	"cepat":{"nama":"Langkah Kilat","harga":30,"durasi":180.0,"info":"Gerak 25% lebih cepat selama 3 menit."},
	"stamina":{"nama":"Sprint Ceria","harga":50,"durasi":180.0,"info":"Stamina sprint tidak berkurang selama 3 menit."},
	"sepeda":{"nama":"Sepeda Petualang","harga":150,"durasi":0.0,"info":"Milik permanen. Pakai atau turunkan dengan R."}}
static var tas := {"cepat":0,"stamina":0,"sepeda":false}
static var aktif := {"cepat":0.0,"stamina":0.0}
static func muat(cfg: ConfigFile):
	tas = {"cepat":0,"stamina":0,"sepeda":false}
	aktif = {"cepat":0.0,"stamina":0.0}
	for id in ["cepat","stamina"]:
		tas[id] = clampi(int(cfg.get_value("toko",id,0)),0,99)
		aktif[id] = clampf(float(cfg.get_value("toko","aktif_"+id,0.0)),0,180)
	tas.sepeda = bool(cfg.get_value("toko","sepeda",false))
	var hadiah = cfg.get_value("celengan","punya",{})
	if hadiah is Dictionary and hadiah.has(2): tas.sepeda = true
static func tulis(cfg: ConfigFile):
	for id in tas: cfg.set_value("toko",id,tas[id])
	for id in aktif: cfg.set_value("toko","aktif_"+id,aktif[id])
static func beli(w, id: String) -> String:
	if not BARANG.has(id): return "Barang tidak tersedia."
	if id == "sepeda" and tas.sepeda: return "Sepeda sudah kamu miliki."
	if id != "sepeda" and tas[id] >= 99: return "Tas booster penuh."
	var harga: int = BARANG[id].harga
	if w.koin < harga: return "Koin belum cukup. Kumpulkan koin dari petualanganmu."
	var sebelum: Dictionary = tas.duplicate()
	var uang: int = w.koin
	w.koin -= harga
	tas[id] = true if id == "sepeda" else int(tas[id])+1
	if not w.simpan_transaksi_toko():
		tas = sebelum
		w.koin = uang
		return "Pembelian belum tersimpan. Koin dikembalikan."
	return BARANG[id].nama+" masuk ke tasmu!"
static func pakai(w, id: String) -> String:
	if not aktif.has(id) or int(tas.get(id,0)) <= 0: return "Belum ada booster ini di tas."
	if aktif[id] > 0: return "Booster ini masih aktif."
	tas[id] -= 1
	aktif[id] = BARANG[id].durasi
	if not w.simpan_transaksi_toko():
		tas[id] += 1
		aktif[id] = 0.0
		return "Booster belum tersimpan. Barang dikembalikan ke tas."
	if id == "stamina":
		w.stamina = 100.0
		w.stamina_habis = false
	return BARANG[id].nama+" aktif selama 3 menit!"
static func detik(delta: float) -> bool:
	var habis := false
	for id in aktif:
		var lama: float = aktif[id]
		aktif[id] = maxf(0,lama-delta)
		habis = habis or (lama>0 and aktif[id]<=0)
	return habis
static func waktu(id: String) -> String:
	var n := ceili(float(aktif[id]))
	return "%02d:%02d" % [n/60,n%60]
