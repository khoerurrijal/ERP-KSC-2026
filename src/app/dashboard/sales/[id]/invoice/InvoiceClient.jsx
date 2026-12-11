'use client'

import { useRouter } from 'next/navigation'
import Image from 'next/image'
import { Printer, ArrowLeft, Download, Crown, MapPin, Phone, Mail } from 'lucide-react'
import { useState, useMemo } from 'react'
import { getInvoiceAdditionalCharges, getInvoiceBaseItems } from '@/utils/invoiceTotals'
import useSortableRows from '@/hooks/useSortableRows'
import SortableTableHeader from '@/components/SortableTableHeader'

export default function InvoiceClient({ order, storeConfig }) {
  const router = useRouter()
  const [isQrisOpen, setIsQrisOpen] = useState(false)
  const invoiceItems = getInvoiceBaseItems(order?.sales_items || [])
  const additionalCharges = getInvoiceAdditionalCharges(order?.sales_items || [])
  const invoiceTableRows = [
    ...invoiceItems.map((item, index) => ({
      rowType: 'item', key: item.id || `item-${index}`, item,
      product: item.products?.name || item.product_code,
      qty: Number(item.qty || 0), unit_multiplier: Number(item.unit_multiplier || 1),
      unit_price: Number(item.unit_price || 0), total_price: Number(item.total_price || 0)
    })),
    ...additionalCharges.map(charge => ({
      rowType: 'charge', key: charge.key, charge, product: charge.label,
      qty: 0, unit_multiplier: 0, unit_price: charge.amount, total_price: charge.amount
    }))
  ]
  const { sortedRows: sortedInvoiceItems, sortConfig, requestSort } = useSortableRows(invoiceTableRows)

  if (!order) {
    return (
      <div className="p-8 text-center text-foreground/60">
        Data Invoice tidak ditemukan.
      </div>
    )
  }

  const invoiceId = order.invoice_number
  const dateStr = new Date(order.date).toLocaleDateString('id-ID', { year: 'numeric', month: 'long', day: 'numeric' })
  const sisaBayar = Number(order.total_amount) - Number(order.dp_amount || 0)
  const canShowQris = Number(order.total_amount || 0) <= 500000
  const handlePrint = () => {
    window.print()
  }

  const store = storeConfig || {
    store_name: 'KING SABLON',
    slogan: 'Pusat Sablon Cup Plastik Terbaik',
    address: 'Jl. Industri Raya No. 45, Jakarta Pusat',
    phone: '0812-3456-7890',
    email: 'billing@kingsablon.com',
    logo_url: '/logo.png',
    wa_message_template: 'Halo berikut adalah invoice {invoice_number}',
    banks: [
      { bank_name: 'Bank BCA', account_number: '123-456-7890', account_name: 'PT KING SABLON NUSANTARA' },
      { bank_name: 'Bank Mandiri', account_number: '098-765-4321', account_name: 'PT KING SABLON NUSANTARA' }
    ]
  }

  const waTemplate = store.wa_message_template || 'Halo berikut adalah invoice {invoice_number}';
  const waText = waTemplate
    .replace(/{invoice_number}/g, invoiceId)
    .replace(/{customer_name}/g, order.customers?.name || 'Customer')
    .replace(/{total_amount}/g, Number(order.total_amount).toLocaleString('id-ID', { maximumFractionDigits: 0 }))
    .replace(/{sisa_bayar}/g, sisaBayar.toLocaleString('id-ID', { maximumFractionDigits: 0 }))
  const waUrl = `https://wa.me/?text=${encodeURIComponent(waText)}`

  return (
    <>
      {isQrisOpen && canShowQris && (
        <div className="fixed inset-0 z-[1200] bg-black/90 flex flex-col items-center justify-center p-4 backdrop-blur-sm animate-in fade-in" onClick={event => event.target === event.currentTarget && setIsQrisOpen(false)}>
          <Image src="/qris.png" alt="QRIS Full" width={900} height={900} className="max-w-full max-h-[60vh] object-contain rounded-xl bg-white p-2" />
          <div className="mt-8 flex flex-wrap justify-center gap-4">
            <a href="/qris.png" download="QRIS-KingSablon.png" className="bg-primary text-primary-foreground hover:bg-primary/90 px-6 py-3 rounded-full font-bold flex items-center gap-2 shadow-lg shadow-primary/20" onClick={e => e.stopPropagation()}>
              <Download className="w-5 h-5" /> Simpan QRIS
            </a>
            <button className="bg-white/10 text-white hover:bg-white/20 px-6 py-3 rounded-full font-bold" onClick={() => setIsQrisOpen(false)}>
              Tutup
            </button>
          </div>
        </div>
      )}

      <div className="max-w-4xl mx-auto space-y-6 animate-in fade-in zoom-in-95 duration-500 pb-20 print:pb-0 print:space-y-0 print:w-full print:max-w-none print:m-0">

      {/* Tombol Aksi - Disembunyikan saat di-print */}
      <style dangerouslySetInnerHTML={{
        __html: `
        .invoice-paper { border: 1px solid #e7e2d6 !important; border-radius: 18px !important; box-shadow: 0 24px 60px rgba(27, 25, 18, .12) !important; }
        .invoice-paper .invoice-logo { max-height: 56px; width: auto; filter: grayscale(.15) contrast(1.05); }
        .invoice-paper .invoice-header { position: relative; border-top: 1px solid #222 !important; border-bottom: 1px solid #ded9cb !important; padding-top: 16px !important; padding-bottom: 18px !important; gap: 16px !important; align-items: flex-start !important; }
        .invoice-paper .invoice-header::before { content: ''; position: absolute; top: -1px; left: 0; width: 56px; border-top: 3px solid #b39435; }
        .invoice-paper .invoice-header > div:last-child { width: auto !important; min-width: 180px; margin-top: 0 !important; border: 0 !important; padding: 0 !important; text-align: right; }
        .invoice-paper .invoice-title { display: inline-block; color: #111 !important; font-size: 2rem !important; line-height: 1.05; letter-spacing: .08em !important; padding-bottom: 5px; border-bottom: 2px solid #b39435; }
        .invoice-paper .invoice-customer { margin-top: 20px !important; margin-bottom: 20px !important; padding: 16px 0 18px !important; gap: 20px !important; border-bottom: 1px solid #ded9cb !important; }
        .invoice-paper .invoice-customer > div:last-child { min-width: 180px; border-left: 1px solid #b39435; padding-left: 20px; }
        .invoice-paper .invoice-customer .inline-block { border-color: #b39435 !important; border-radius: 5px !important; padding: 4px 10px !important; }
        .invoice-paper table { width: 100% !important; min-width: 0 !important; }
        .invoice-paper table thead tr { background-color: #f7f6f2 !important; border-top: 1px solid #b39435 !important; border-bottom: 2px solid #222 !important; }
        .invoice-paper table tbody tr { border-bottom: 1px solid #dedede !important; }
        .invoice-paper table th, .invoice-paper table td { padding-top: 12px !important; padding-bottom: 12px !important; }
        .invoice-paper .invoice-payment { margin-top: 22px !important; gap: 26px !important; align-items: flex-start !important; }
        .invoice-paper .invoice-payment-methods { width: 100% !important; padding: 0 0 0 14px !important; border: 0 !important; border-left: 2px solid #b39435 !important; border-radius: 0 !important; background: transparent !important; }
        .invoice-paper .invoice-payment-methods h4 { color: #80631b !important; font-size: .8rem !important; margin-bottom: 12px !important; letter-spacing: .06em !important; }
        .invoice-paper .invoice-payment-methods > div:last-child > div { padding: 0 0 10px !important; margin-top: 8px !important; border: 0 !important; border-bottom: 1px solid #ece7da !important; border-radius: 0 !important; background: transparent !important; box-shadow: none !important; }
        .invoice-paper .invoice-summary { width: 100% !important; margin-top: 0 !important; padding: 0 !important; border: 0 !important; }
        .invoice-paper .invoice-summary > div:first-child { border: 0 !important; padding: 0 0 12px !important; align-items: flex-end !important; }
        .invoice-paper .invoice-summary > div:first-child > span:first-child { color: #80631b !important; font-size: .8rem !important; text-transform: uppercase !important; letter-spacing: .06em !important; }
        .invoice-paper .invoice-summary > div:first-child > span:last-child { font-size: 1.7rem !important; line-height: 1.1 !important; }
        .invoice-paper .invoice-summary > div:last-child { margin-top: 0 !important; padding-top: 14px !important; border-top: 1px solid #b39435 !important; }
        .invoice-paper .invoice-summary > div:last-child > div:last-child { padding: 10px 0 0 !important; border: 0 !important; border-radius: 0 !important; border-top: 1px solid #dedede !important; background: transparent !important; }
        .invoice-paper .invoice-summary > div:last-child > div:last-child > span:first-child { color: #80631b !important; font-size: .8rem !important; text-transform: uppercase !important; letter-spacing: .05em !important; }
        .invoice-paper .invoice-summary > div:last-child > div:last-child > span:last-child { font-size: 1.2rem !important; }
        .invoice-paper .invoice-footer { margin-top: 22px !important; padding-top: 14px !important; border-top: 1px solid #d4d4d4 !important; }
        @media (min-width: 768px) {
          .invoice-paper .invoice-payment-methods { width: 58% !important; }
          .invoice-paper .invoice-summary { width: 36% !important; }
        }
        @media (max-width: 767px) {
          .invoice-paper .invoice-header > div:last-child { margin-top: 12px !important; text-align: left !important; }
          .invoice-paper .invoice-customer > div:last-child { min-width: 0; width: 100%; border-left: 0; border-top: 1px solid #b39435; padding: 12px 0 0; }
          .invoice-paper .invoice-title { font-size: 1.7rem !important; }
        }
        @media print {
          @page { size: A4 portrait; margin: 8mm; }
          .no-print, aside, nav, header { display: none !important; }
          main { margin: 0 !important; padding: 0 !important; max-width: none !important; width: 100% !important; flex: none !important; }
          body, html { background-color: white !important; margin: 0 !important; padding: 0 !important; width: 100% !important; }
          * { -webkit-print-color-adjust: economy !important; print-color-adjust: economy !important; }
          .invoice-paper { border: none !important; box-shadow: none !important; background: white !important; color: black !important; min-height: auto !important; overflow: visible !important; padding: 0 !important; border-radius: 0 !important; }
          .invoice-paper, .invoice-paper * { color: #111 !important; background-color: transparent !important; background-image: none !important; box-shadow: none !important; text-shadow: none !important; border-color: #d4d4d4 !important; }
          .invoice-paper .invoice-logo { max-height: 52px !important; width: auto !important; filter: grayscale(1) contrast(1.1) !important; }
          .invoice-paper .invoice-header { position: relative !important; border-top: 1px solid #222 !important; border-bottom: 1px solid #d4d4d4 !important; padding-top: 10px !important; padding-bottom: 10px !important; gap: 12px !important; align-items: flex-start !important; }
          .invoice-paper .invoice-header::before { content: ''; position: absolute; top: -1px; left: 0; width: 48px; border-top: 3px solid #b39435; }
          .invoice-paper .invoice-header > div:last-child { width: auto !important; min-width: 160px !important; margin-top: 0 !important; border: 0 !important; padding: 0 !important; text-align: right !important; }
          .invoice-paper .invoice-title { display: inline-block !important; color: #111 !important; font-size: 23pt !important; letter-spacing: .05em !important; padding-bottom: 3px !important; border-bottom: 2px solid #b39435 !important; }
          .invoice-paper .invoice-customer { margin-top: 14px !important; margin-bottom: 14px !important; padding: 10px 0 12px !important; gap: 12px !important; }
          .invoice-paper .invoice-customer > div:last-child { min-width: 175px !important; border-left: 1px solid #b39435 !important; padding-left: 20px !important; }
          .invoice-paper .invoice-customer .inline-block { border-color: #b39435 !important; border-radius: 3px !important; padding: 3px 9px !important; font-size: 8pt !important; }
          .invoice-paper .invoice-mobile-details { display: none !important; }
          .invoice-paper .invoice-desktop-table { display: block !important; }
          .invoice-paper table { width: 100% !important; min-width: 0 !important; }
          .invoice-paper table thead tr { background-color: #f7f6f2 !important; border-top: 1px solid #b39435 !important; border-bottom: 2px solid #222 !important; }
          .invoice-paper table tbody tr { border-bottom: 1px solid #dedede !important; }
          .invoice-paper table th, .invoice-paper table td { padding-top: 7px !important; padding-bottom: 7px !important; }
          .invoice-paper .invoice-payment { margin-top: 16px !important; gap: 24px !important; align-items: flex-start !important; }
          .invoice-paper .invoice-payment-methods { width: 58% !important; padding: 0 0 0 12px !important; border: 0 !important; border-left: 2px solid #b39435 !important; border-radius: 0 !important; background: transparent !important; }
          .invoice-paper .invoice-payment-methods h4 { color: #80631b !important; font-size: 8pt !important; margin-bottom: 10px !important; letter-spacing: .06em !important; }
          .invoice-paper .invoice-payment-methods > div:last-child > div { padding: 0 !important; margin-top: 5px !important; border: 0 !important; border-radius: 0 !important; background: transparent !important; box-shadow: none !important; }
          .invoice-paper .invoice-summary { width: 36% !important; margin-top: 0 !important; padding: 0 !important; border: 0 !important; }
          .invoice-paper .invoice-summary > div:first-child { border: 0 !important; padding: 0 0 10px !important; align-items: flex-end !important; }
          .invoice-paper .invoice-summary > div:first-child > span:first-child { color: #80631b !important; font-size: 8pt !important; text-transform: uppercase !important; letter-spacing: .06em !important; }
          .invoice-paper .invoice-summary > div:first-child > span:last-child { font-size: 19pt !important; line-height: 1.1 !important; }
          .invoice-paper .invoice-summary > div:last-child { margin-top: 0 !important; padding-top: 10px !important; border-top: 1px solid #b39435 !important; }
          .invoice-paper .invoice-summary > div:last-child > div:last-child { padding: 8px 0 0 !important; border: 0 !important; border-radius: 0 !important; border-top: 1px solid #dedede !important; background: transparent !important; }
          .invoice-paper .invoice-summary > div:last-child > div:last-child > span:first-child { color: #80631b !important; font-size: 8pt !important; text-transform: uppercase !important; letter-spacing: .05em !important; }
          .invoice-paper .invoice-summary > div:last-child > div:last-child > span:last-child { font-size: 13pt !important; }
          .invoice-paper .invoice-footer { margin-top: 18px !important; padding-top: 10px !important; border-top: 1px solid #d4d4d4 !important; }
        }
      `}} />

      <div className="flex flex-col sm:flex-row items-center justify-between mb-8 no-print gap-4 px-4 sm:px-0">
        <button onClick={() => router.back()} className="flex items-center gap-2 text-foreground/60 hover:text-primary transition-colors text-sm font-bold">
          <ArrowLeft className="w-4 h-4" /> Kembali
        </button>
        <div className="flex flex-wrap items-center gap-3">
          <a href={waUrl} target="_blank" rel="noopener noreferrer" className="bg-green-500/10 text-green-500 border border-green-500/20 hover:bg-green-500/20 h-10 px-4 rounded-xl text-sm font-bold flex items-center gap-2 transition-colors">
            <Phone className="w-4 h-4" /> Share WA
          </a>
          <button onClick={handlePrint} className="bg-primary text-primary-foreground hover:bg-primary/90 h-10 px-4 rounded-xl text-sm font-bold flex items-center gap-2 transition-colors shadow-lg shadow-primary/20">
            <Printer className="w-4 h-4" /> Cetak Invoice
          </button>
        </div>
      </div>

      {/* KERTAS INVOICE */}
      <div className="invoice-paper glass-card bg-white text-black p-5 sm:p-8 md:p-12 relative overflow-hidden print:overflow-visible print:m-0 print:border-none rounded-3xl shadow-2xl mx-4 sm:mx-0" style={{ background: '#ffffff', color: '#1a202c', minHeight: 'auto' }}>

        {/* Dekorasi Pojok */}
        <div className="absolute -top-24 -right-24 w-64 h-64 bg-primary/10 rounded-full blur-3xl no-print" />

        <div className="invoice-header flex flex-col md:flex-row justify-between items-start gap-6 md:gap-8 border-b border-gray-200 pb-6 md:pb-8 print:flex-row">
          <div>
            <div className="mb-2">
              <Image src={store.logo_url || '/logo.png'} alt="Logo" width={400} height={160} unoptimized className="invoice-logo h-12 sm:h-16 md:h-20 w-auto object-contain bg-transparent" />
            </div>
            <div className="mt-4 space-y-1 text-xs text-gray-600">
              <p className="flex items-center gap-2"><MapPin className="w-3 h-3 shrink-0" /> {store.address}</p>
              <p className="flex items-center gap-2"><Phone className="w-3 h-3 shrink-0" /> {store.phone}</p>
              <p className="flex items-center gap-2"><Mail className="w-3 h-3 shrink-0" /> {store.email}</p>
            </div>
          </div>

          <div className="text-left md:text-right w-full md:w-auto mt-4 md:mt-0">
            <h2 className="invoice-title page-display-title font-black text-gray-200 uppercase tracking-widest">INVOICE</h2>
            <div className="mt-2 md:mt-4 space-y-1 text-sm">
              <p className="text-gray-500">Nomor Faktur</p>
              <p className="font-bold text-gray-900">{invoiceId}</p>
            </div>
            <div className="mt-2 space-y-1 text-sm">
              <p className="text-gray-500">Tanggal</p>
              <p className="font-bold text-gray-900">{dateStr}</p>
            </div>
          </div>
        </div>

        <div className="invoice-customer mt-8 mb-8 flex flex-col md:flex-row justify-between items-start gap-8 print:flex-row">
          <div>
            <p className="text-xs text-gray-500 uppercase font-bold tracking-widest mb-2">Ditagihkan Kepada:</p>
            <h3 className="text-lg font-bold text-gray-900">{order.customers?.name || 'Customer'}</h3>
            <p className="text-sm text-gray-600 mt-1 max-w-xs leading-relaxed">
              {order.customers?.address || 'Alamat tidak tersedia'}, {order.customers?.city}
            </p>
            <p className="text-sm text-gray-600 mt-1">Telp: {order.customers?.phone || '-'}</p>
          </div>
          <div className="text-left md:text-right">
            <p className="text-xs text-gray-500 uppercase font-bold tracking-widest mb-2">Status Pembayaran:</p>
            <div className={`inline-block px-4 py-1.5 rounded-full font-bold text-sm border ${order.payment_status === 'LUNAS' ? 'bg-green-100 text-green-700 border-green-200' : 'bg-yellow-100 text-yellow-700 border-yellow-200'}`}>
              {order.payment_status === 'LUNAS' ? 'LUNAS' : 'BELUM LUNAS'}
            </div>
          </div>
        </div>

        <div className="mt-8">
          {/* Mobile View */}
          <div className="invoice-mobile-details md:hidden space-y-4">
            <h3 className="text-xs font-bold text-gray-500 uppercase tracking-widest border-b border-gray-900 pb-2 mb-4">Detail Pesanan</h3>
            {invoiceItems.map((item, idx) => (
              <div key={idx} className="flex justify-between items-start pb-4 border-b border-gray-100 last:border-0">
                <div className="pr-4">
                  <p className="font-bold text-gray-900 text-sm leading-tight">{item.products?.name || item.product_code}</p>
                  <p className="text-xs text-gray-500 mt-1">Order: {item.order_type}</p>
                  <p className="text-xs text-gray-400 mt-1">{Number(item.qty).toLocaleString('id-ID', { maximumFractionDigits: 0 })} Pcs x Rp {Number(item.unit_price).toLocaleString('id-ID', { maximumFractionDigits: 0 })}</p>
                </div>
                <div className="text-right shrink-0">
                  <p className="font-bold text-gray-900 text-sm">Rp {Number(item.total_price).toLocaleString('id-ID', { maximumFractionDigits: 0 })}</p>
                </div>
              </div>
            ))}
            {additionalCharges.map((charge) => (
              <div key={charge.key} className="flex justify-between items-start pb-4 border-b border-gray-100">
                <div>
                  <p className="font-bold text-gray-900 text-sm">{charge.label}</p>
                  <p className="text-xs text-gray-500 mt-1">Biaya tambahan pesanan</p>
                </div>
                <p className="font-bold text-gray-900 text-sm">Rp {charge.amount.toLocaleString('id-ID', { maximumFractionDigits: 0 })}</p>
              </div>
            ))}
          </div>

          {/* Desktop View */}
          <div className="invoice-desktop-table hidden md:block overflow-x-auto">
            <table className="w-full text-left border-collapse min-w-[500px]">
              <thead>
                <tr className="border-b-2 border-gray-900">
                  <SortableTableHeader sortKey="product" sortConfig={sortConfig} onSort={requestSort} className="py-3 font-bold text-gray-900 text-sm">Deskripsi Pesanan</SortableTableHeader>
                  <SortableTableHeader sortKey="qty" sortConfig={sortConfig} onSort={requestSort} className="py-3 font-bold text-gray-900 text-sm text-center" buttonClassName="w-full justify-center">Qty</SortableTableHeader>
                  <SortableTableHeader sortKey="unit_multiplier" sortConfig={sortConfig} onSort={requestSort} className="py-3 font-bold text-gray-900 text-sm text-center" buttonClassName="w-full justify-center">Satuan</SortableTableHeader>
                  <SortableTableHeader sortKey="unit_price" sortConfig={sortConfig} onSort={requestSort} className="py-3 font-bold text-gray-900 text-sm text-right" buttonClassName="w-full justify-end">Harga (Rp)</SortableTableHeader>
                  <SortableTableHeader sortKey="total_price" sortConfig={sortConfig} onSort={requestSort} className="py-3 font-bold text-gray-900 text-sm text-right" buttonClassName="w-full justify-end">Subtotal (Rp)</SortableTableHeader>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-100">
                {sortedInvoiceItems.map(row => row.rowType === 'charge' ? (
                  <tr key={row.key}>
                    <td colSpan={4} className="py-3 text-right font-bold text-gray-900">{row.charge.label}</td>
                    <td className="py-3 text-right font-bold text-gray-900">{row.charge.amount.toLocaleString('id-ID', { maximumFractionDigits: 0 })}</td>
                  </tr>
                ) : (
                  <tr key={row.key}>
                    <td className="py-4">
                      <p className="font-bold text-gray-900">{row.item.products?.name || row.item.product_code}</p>
                      <p className="text-xs text-gray-500 mt-1">Order: {row.item.order_type}</p>
                    </td>
                    <td className="py-4 text-center font-medium text-gray-900">{Number(row.item.qty).toLocaleString('id-ID', { maximumFractionDigits: 0 })}</td>
                    <td className="py-4 text-center text-gray-600">Pcs</td>
                    <td className="py-4 text-right text-gray-600">{Number(row.item.unit_price).toLocaleString('id-ID', { maximumFractionDigits: 0 })}</td>
                    <td className="py-4 text-right font-bold text-gray-900">{Number(row.item.total_price).toLocaleString('id-ID', { maximumFractionDigits: 0 })}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        <div className="invoice-payment mt-8 flex flex-col md:flex-row justify-between items-start gap-8 print:flex-row print:gap-4">
          <div className="invoice-payment-methods w-full md:w-1/2 p-5 bg-gray-50 rounded-xl border border-gray-200 print:w-1/2">
            <h4 className="font-bold text-gray-900 mb-4 text-sm uppercase tracking-wider">Metode Pembayaran</h4>
            
            {order.payment_status !== 'LUNAS' && canShowQris && (
              <div className="mb-6 pb-6 border-b border-gray-200 no-print space-y-4">
                <p className="text-xs text-gray-500 font-bold uppercase tracking-widest">Pembayaran Digital Instan (QRIS):</p>
                
                <div 
                  className="bg-white p-4 rounded-xl border border-gray-200 text-center shadow-sm cursor-pointer hover:border-primary/50 transition-all group"
                  onClick={() => setIsQrisOpen(true)}
                >
                  <p className="text-sm font-bold text-gray-900 mb-3 group-hover:text-primary transition-colors">Scan QRIS untuk Membayar</p>
                  
                  <div className="w-48 h-48 mx-auto relative overflow-hidden rounded-xl border border-gray-100 bg-gray-50 shadow-inner">
                    <Image src="/qris.png" alt="QRIS BCA" width={900} height={900} className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[140%] max-w-none mix-blend-multiply" />
                  </div>

                  <p className="text-xs text-gray-500 mt-3 font-semibold flex flex-col items-center gap-2">
                    <span>BCA Digital / Semua E-Wallet</span>
                    <span className="text-[10px] bg-primary/10 text-primary px-3 py-1 rounded-full">Klik untuk Perbesar & Unduh</span>
                  </p>
                </div>

              </div>
            )}

            <div className="space-y-4">
              <p className="text-xs text-gray-500 font-bold mb-1">Atau Transfer Manual Rekening:</p>
              {(store.banks || []).map((bank, idx) => (
                <div key={idx} className="flex items-center justify-between bg-white p-3 rounded-lg border border-gray-100 shadow-sm">
                  <div>
                    <p className="text-xs text-blue-600 font-bold">{bank.bank_name}</p>
                    <p className="font-bold text-gray-900 text-lg tracking-widest my-0.5">{bank.account_number}</p>
                    <p className="text-xs text-gray-500">A/N: {bank.account_name}</p>
                  </div>
                  <button 
                    onClick={() => {
                      navigator.clipboard.writeText(bank.account_number);
                      alert('Disalin: ' + bank.account_number);
                    }}
                    className="text-xs font-bold bg-gray-100 hover:bg-gray-200 text-gray-700 px-3 py-1.5 rounded-md transition-colors no-print"
                  >
                    Salin
                  </button>
                </div>
              ))}
            </div>
          </div>

          <div className="invoice-summary w-full md:w-1/3 space-y-3 print:w-1/2">
            <div className="flex justify-between items-center pt-2 border-b border-gray-200 pb-3">
              <span className="font-bold text-gray-900 text-lg">Total Tagihan</span>
              <span className="metric-value-compact font-black text-gray-900">Rp {Number(order.total_amount).toLocaleString('id-ID', { maximumFractionDigits: 0 })}</span>
            </div>

            <div className="mt-4 pt-4 border-t-2 border-dashed border-gray-300 space-y-2">
              <div className="flex justify-between items-center text-sm text-green-700 font-medium">
                <span>Telah Dibayar (DP)</span>
                <span>- Rp {Number(order.dp_amount || 0).toLocaleString('id-ID', { maximumFractionDigits: 0 })}</span>
              </div>
              {sisaBayar > 0 ? (
                <div className="flex justify-between items-center p-3 bg-red-50 rounded-lg text-red-700 font-bold">
                  <span>Sisa Pembayaran</span>
                  <span className="text-lg">Rp {sisaBayar.toLocaleString('id-ID', { maximumFractionDigits: 0 })}</span>
                </div>
              ) : (
                <div className="flex justify-between items-center p-3 bg-green-50 rounded-lg text-green-700 font-bold">
                  <span>Sisa Pembayaran</span>
                  <span className="text-lg">Rp 0 (LUNAS)</span>
                </div>
              )}
            </div>
          </div>
        </div>

        <div className="invoice-footer mt-8 md:mt-12 text-center border-t border-gray-200 pt-6 print:mt-8 print:pt-4">
          <p className="text-gray-500 text-sm">Terima kasih atas kepercayaan Anda kepada {store.store_name}.</p>
        </div>

      </div>
    </div>
    </>
  )
}
