extends RefCounted

# Brightness, contrast dan saturation dibuat lembut agar tetap cocok untuk anak.
const GRADING = [
	[1.02, 1.04, 1.12], # Lobby: cerah dan menyambut.
	[1.02, 1.04, 0.98], # Knowledge: sedikit lebih natural.
	[1.02, 1.03, 1.02], # Kindness: hangat mengikuti siklus desa.
	[1.02, 1.04, 1.09], # Money Town: warna kota lebih segar.
	[1.02, 1.03, 1.06], # Nature: hijau lebih hidup tanpa berlebihan.
]

static func terapkan(env: Environment, lokasi: int):
	if env == null: return
	var nilai: Array = GRADING[clampi(lokasi, 0, GRADING.size() - 1)]
	env.adjustment_enabled = true
	env.adjustment_brightness = nilai[0]
	env.adjustment_contrast = nilai[1]
	env.adjustment_saturation = nilai[2]
