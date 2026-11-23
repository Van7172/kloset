import { Seo } from '../components/Seo';
import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAuth, useCart, useCartActions } from '../store/KlosetContext';
import { money } from '../lib/fit';
import { Marco } from '../components/Marco';
import { useToast } from '../components/ToastNotifications';

export function CartPage({ compact = false }: { compact?: boolean }) {
  const navigate = useNavigate();
  const { usuario, setIntencion } = useAuth();
  const { bolsa } = useCart();
  const { quitarDeBolsa, cambiarCantidad } = useCartActions();
  const { notify } = useToast();
  const [error, setError] = useState('');
  const totalPrendas = bolsa.reduce((a, b) => a + b.cantidad, 0);
  const subtotal = bolsa.reduce((a, b) => a + b.price * b.cantidad, 0);

  const pagar = () => {
    if (!usuario) {
      setIntencion({ then: 'checkout' });
      navigate('/entrar');
      return;
    }
    navigate('/pago');
  };

  return (
    <div className={compact ? 'kl-rise' : 'kl-rise mx-auto max-w-[900px]'}>
      {!compact && <Seo title="Tu bolsa" description="Revisa las prendas, tallas y cortes de tu bolsa antes de pasar por caja." path="/bolsa" noindex />}
      <h2 className="mb-[6px] mt-[6px] kl-type-page">Tu bolsa</h2>
      <p className="mb-[22px] kl-type-body text-soft">
        {totalPrendas} {totalPrendas === 1 ? 'prenda' : 'prendas'} con talla y corte elegidos.
      </p>

      {bolsa.length === 0 ? (
        <div className="border-b border-t-2 border-ink px-5 py-11 text-center">
          <div className="mb-[10px] kl-type-section">Todavía no hay nada aquí</div>
          <p className="mb-5 kl-type-secondary text-soft">Elige una prenda y revisa su talla antes de decidir.</p>
          <button
            type="button"
            onClick={() => navigate('/catalogo')}
            className="min-h-[50px] cursor-pointer border-none bg-ink px-6 font-narrow text-sm font-semibold uppercase tracking-[0.08em] text-paper hover:bg-red hover:text-[#F2F2F0]"
          >
            Ir al catálogo
          </button>
        </div>
      ) : (
        <>
          <div className="border-t border-ink">
            {bolsa.map((it) => (
              <div key={it.id_carrito_item ?? `${it.id_producto}-${it.size}-${it.fit}`} className="flex gap-4 border-b border-rule py-4">
                <Marco
                  src={it.imagen}
                  alt={it.name}
                  ratio="78/96"
                  className="h-24 w-[78px] shrink-0"
                />
                <div className="min-w-0 flex-1">
                  <div className="kl-type-product">{it.name}</div>
                  <div className="mt-1 kl-type-meta text-soft">
                    {it.color} · talla {it.size} · corte {it.fit} · SKU {it.sku}
                    {it.cantidad > 1 && ` · ×${it.cantidad}`}
                  </div>
                  {it.id_carrito_item && <div className="mt-3 flex items-center gap-3" aria-label={`Cantidad de ${it.name}`}><button type="button" disabled={it.cantidad <= 1} onClick={async () => { const fallo = await cambiarCantidad(it.id_carrito_item!, it.cantidad - 1); setError(fallo ?? ''); }} className="h-9 w-9 cursor-pointer border border-rule bg-transparent disabled:opacity-40" aria-label="Reducir cantidad">−</button><span className="min-w-4 text-center text-sm">{it.cantidad}</span><button type="button" onClick={async () => { const fallo = await cambiarCantidad(it.id_carrito_item!, it.cantidad + 1); setError(fallo ?? ''); }} className="h-9 w-9 cursor-pointer border border-rule bg-transparent" aria-label="Aumentar cantidad">+</button></div>}
                </div>
                <div className="flex flex-col items-end justify-between">
                  <span className="kl-type-product">{money(it.price * it.cantidad)}</span>
                  <button
                    type="button"
                    onClick={async () => {
                      if (!it.id_carrito_item) return;
                      const fallo = await quitarDeBolsa(it.id_carrito_item);
                      if (fallo) notify(fallo, 'error');
                    }}
                    className="min-h-[44px] cursor-pointer border-none bg-transparent kl-type-meta text-soft underline"
                  >
                    Quitar
                  </button>
                </div>
              </div>
            ))}
          </div>

          <div className="mt-6 border-t-2 border-ink pt-[6px]">
            <div className="flex justify-between border-b border-rule py-[11px] kl-type-secondary text-body">
              <span>Subtotal</span>
              <span className="text-ink">{money(subtotal)}</span>
            </div>
            <div className="flex justify-between border-b border-rule py-[11px] kl-type-secondary text-body">
              <span>Envío</span>
              <span className="text-ink">Gratis</span>
            </div>
            <div className="flex items-baseline justify-between pb-5 pt-4">
              <span className="kl-type-label uppercase tracking-[0.12em]">Total</span>
              <span className="font-display text-[30px] tracking-[-0.02em]">{money(subtotal)}</span>
            </div>
            <button
              type="button"
              onClick={pagar}
              className="min-h-[58px] w-full cursor-pointer border-none bg-ink font-narrow text-base font-semibold uppercase tracking-[0.08em] text-paper hover:bg-red hover:text-[#F2F2F0]"
            >
              Ir al pago de prueba · {money(subtotal)}
            </button>
          </div>
        </>
      )}
      {error && <p role="alert" className="mt-4 border-l-[3px] border-red pl-3 kl-type-secondary text-red">{error}</p>}
    </div>
  );
}
