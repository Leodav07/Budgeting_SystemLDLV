// toISOString() devuelve la hora en UTC: en UTC-6 (Honduras), después de las 6 pm
// daría la fecha de mañana. Estas funciones usan la hora local del navegador.
const dos = (n) => String(n).padStart(2, '0')

export function hoyLocal() {
  const d = new Date()
  return `${d.getFullYear()}-${dos(d.getMonth() + 1)}-${dos(d.getDate())}`
}

export function ahoraLocalInput() {
  const d = new Date()
  return `${hoyLocal()}T${dos(d.getHours())}:${dos(d.getMinutes())}`
}
