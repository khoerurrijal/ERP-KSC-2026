import Image from 'next/image'
import PromoSelector from './PromoSelector'

export const metadata = {
  title: 'PROMO KING SABLON CUP | King Sablon Cup',
  description: 'Pilih varian dan jumlah cup untuk memesan promo King Sablon Cup melalui WhatsApp.',
}

export default function PromoKingPage() {
  return (
    <main style={{ colorScheme: 'light' }} className="min-h-screen bg-[#f7f4ed] text-stone-900">
      <header className="border-b border-stone-200 bg-white">
        <div className="mx-auto flex max-w-3xl items-center justify-center px-5 py-4">
          <Image src="/logo.png" alt="King Sablon Cup" width={180} height={88} priority className="h-16 w-auto object-contain" />
        </div>
      </header>

      <div className="mx-auto max-w-3xl px-4 pb-12 pt-7 sm:px-6 sm:pt-10">
        <section className="overflow-hidden rounded-3xl border border-[#d8c18a] bg-white shadow-sm">
          <div className="bg-gradient-to-br from-[#181818] to-[#34302a] px-6 py-8 text-center text-white sm:px-10 sm:py-10">
            <h1 className="text-3xl font-black tracking-tight sm:text-4xl">PROMO KING SABLON CUP</h1>
            <address className="mt-3 text-sm not-italic text-stone-200 sm:text-base">Jl. Ir. H. Juanda No. 71 - Weru, Kab. Cirebon</address>
          </div>

          <div className="px-5 py-6 sm:px-8 sm:py-8">
            <PromoSelector />
            <section className="mt-7 rounded-2xl border border-stone-200 bg-stone-50 p-4 sm:p-5" aria-labelledby="production-time-heading">
              <h2 id="production-time-heading" className="text-sm font-bold text-stone-900">Estimasi pengerjaan</h2>
              <div className="mt-3 grid grid-cols-2 gap-3 text-sm">
                <div className="rounded-xl bg-white px-3 py-3 ring-1 ring-stone-200">
                  <span className="block text-stone-500">Normal</span>
                  <strong className="mt-1 block text-stone-900">3–5 hari kerja</strong>
                </div>
                <div className="rounded-xl bg-white px-3 py-3 ring-1 ring-stone-200">
                  <span className="block text-stone-500">Fast Track</span>
                  <strong className="mt-1 block text-stone-900">1–3 hari kerja</strong>
                </div>
              </div>
            </section>
            <p className="mt-5 text-center text-xs text-stone-500">Harga sudah termasuk sablon 1 warna dan tutup.</p>
          </div>
        </section>
      </div>
    </main>
  )
}
