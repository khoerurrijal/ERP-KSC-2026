'use client'

import { useState } from 'react'

const KING_WHATSAPP_NUMBER = '6282121316926'
const QUANTITIES = [1000, 5000]
const PRODUCTS = [
  { id: 'pp-7gr', name: '12oz 7gr + strawless', prices: { 1000: 762, 5000: 742 } },
  { id: 'pet', name: '12oz PET + strawless', prices: { 1000: 910, 5000: 890 } },
  { id: 'inject-oval', name: '12oz Inject Oval (Bening Glossy)', prices: { 1000: 1080, 5000: 1050 } },
]

const rupiah = value => `Rp${new Intl.NumberFormat('id-ID').format(value)}`
const quantityLabel = value => `${new Intl.NumberFormat('id-ID').format(value)} pcs`

export default function PromoSelector() {
  const [quantity, setQuantity] = useState(1000)
  const [productId, setProductId] = useState('')
  const product = PRODUCTS.find(item => item.id === productId)
  const unitPrice = product?.prices[quantity]
  const total = unitPrice ? unitPrice * quantity : 0
  const message = product
    ? `Hai Kak, saya scan dari brosur PROMO KING SABLON CUP dan mau pesan ${quantityLabel(quantity)} ${product.name} dengan harga ${rupiah(unitPrice)}/pcs (total ${rupiah(total)}).`
    : ''
  const whatsappUrl = product
    ? `https://wa.me/${KING_WHATSAPP_NUMBER}?text=${encodeURIComponent(message)}`
    : undefined

  return (
    <div>
      <fieldset>
        <legend className="text-sm font-bold text-stone-900">1. Pilih jumlah</legend>
        <div className="mt-3 grid grid-cols-2 gap-3">
          {QUANTITIES.map(value => (
            <button
              key={value}
              type="button"
              aria-pressed={quantity === value}
              onClick={() => setQuantity(value)}
              className={`rounded-xl border px-4 py-3 text-sm font-bold transition ${quantity === value ? 'border-[#a88329] bg-[#fbf4df] text-stone-950 ring-2 ring-[#d8c18a]' : 'border-stone-200 bg-white text-stone-700 hover:border-stone-400'}`}
            >
              {quantityLabel(value)}
            </button>
          ))}
        </div>
      </fieldset>

      <fieldset className="mt-7">
        <legend className="text-sm font-bold text-stone-900">2. Pilih produk</legend>
        <div className="mt-3 space-y-3">
          {PRODUCTS.map(item => {
            const selected = productId === item.id
            return (
              <button
                key={item.id}
                type="button"
                aria-pressed={selected}
                onClick={() => setProductId(item.id)}
                className={`flex w-full items-center justify-between gap-4 rounded-xl border px-4 py-4 text-left transition ${selected ? 'border-[#a88329] bg-[#fbf4df] ring-2 ring-[#d8c18a]' : 'border-stone-200 bg-white hover:border-stone-400'}`}
              >
                <span className="font-semibold text-stone-900">{item.name}</span>
                <span className="shrink-0 text-right">
                  <span className="block font-black text-stone-950">{rupiah(item.prices[quantity])}</span>
                  <span className="text-xs text-stone-500">/pcs</span>
                </span>
              </button>
            )
          })}
        </div>
      </fieldset>

      {product && (
        <div className="mt-5 flex items-center justify-between rounded-xl bg-stone-100 px-4 py-3 text-sm">
          <span className="text-stone-600">Total {quantityLabel(quantity)}</span>
          <strong className="text-base text-stone-950">{rupiah(total)}</strong>
        </div>
      )}

      <a
        href={whatsappUrl}
        target="_blank"
        rel="noopener noreferrer"
        aria-disabled={!product}
        onClick={event => { if (!product) event.preventDefault() }}
        className={`mt-5 flex w-full items-center justify-center rounded-xl px-5 py-4 text-center text-sm font-extrabold transition ${product ? 'bg-[#1f7a4c] text-white hover:bg-[#17623c]' : 'cursor-not-allowed bg-stone-200 text-stone-500'}`}
      >
        {product ? 'Lanjut pesan via WhatsApp' : 'Pilih produk untuk lanjut ke WhatsApp'}
      </a>
    </div>
  )
}
