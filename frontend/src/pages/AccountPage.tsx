import { useEffect, useState, type FormEvent } from 'react';
import { Link, useNavigate, useSearchParams } from 'react-router-dom';
import { Seo } from '../components/Seo';
import { AddressForm } from '../components/AddressForm';
import { api, isAbortError, type ApiDatosCuenta, type ApiDireccion, type ApiFavorito } from '../services/api';
import { useAuth, useCart, useOrders, useProfile, type Pedido } from '../store/KlosetContext';
import { money, tallaRecomendada } from '../lib/fit';
import { cumplePoliticaContrasena, passwordRequirements } from '../lib/password';
import { nombreCortoDepartamento } from '../lib/locations';
import { CartPage } from './CartPage';

const tabs = [
  { id: 'resumen', texto: 'Resumen' }, { id: 'favoritos', texto: 'Favoritos' },
  { id: 'bolsa', texto: 'Bolsa' }, { id: 'pedidos', texto: 'Pedidos' },
  { id: 'datos', texto: 'Datos' },
] as const;
type Tab = (typeof tabs)[number]['id'];
const nombresEstado: Record<string, string> = { pagado: 'Pagado', en_preparacion: 'En preparación', enviado: 'Enviado', en_reparto: 'En reparto', entregado: 'Entregado', reembolsado: 'Reembolsado', cancelado: 'Cancelado' };
const etapasPedido = [
  { estado: 'pagado', etiqueta: 'Pagado' },
  { estado: 'en_preparacion', etiqueta: 'En preparación' },
  { estado: 'enviado', etiqueta: 'Enviado' },
  { estado: 'en_reparto', etiqueta: 'En reparto' },
  { estado: 'entregado', etiqueta: 'Entregado' },
];

function fechaEntrega(pedido: Pedido): string {
  if (!pedido.entregaEstimada) return 'fecha por confirmar';
  const estimada = new Date(`${pedido.entregaEstimada}T12:00:00`);
  return Number.isNaN(estimada.getTime())
    ? 'fecha por confirmar'
    : estimada.toLocaleDateString('es-PE', { weekday: 'long', day: 'numeric', month: 'long' });
}

export function AccountPage() {
  const navigate = useNavigate();
  const [params, setParams] = useSearchParams();
  const { usuario, cargandoSesion, sesionVersion, actualizarNombre, salir } = useAuth();
  const { bolsa } = useCart();
  const { pedidos } = useOrders();
  const { medidas, tienePerfil, corte, borrarPerfil } = useProfile();
  const active: Tab = tabs.find((t) => t.id === params.get('tab'))?.id ?? 'resumen';
  const [favoritos, setFavoritos] = useState<ApiFavorito[]>([]);
  const [direcciones, setDirecciones] = useState<ApiDireccion[]>([]);
  const [datos, setDatos] = useState<ApiDatosCuenta | null>(null);
  const [avisos, setAvisos] = useState<{ id_notificacion: number; id_pedido: number | null; mensaje_notificacion: string; fecha_creacion: string }[]>([]);
  const [nombre, setNombre] = useState('');
  const [telefono, setTelefono] = useState('');
  const [editandoTelefono, setEditandoTelefono] = useState(false);
  const [avisosPedidos, setAvisosPedidos] = useState(true);
  const [avisosNovedades, setAvisosNovedades] = useState(false);
  const [editorDireccion, setEditorDireccion] = useState<ApiDireccion | 'nuevo' | null>(null);
  const [claveAbierta, setClaveAbierta] = useState(false);
  const [claveActual, setClaveActual] = useState('');
  const [claveNueva, setClaveNueva] = useState('');
  const [error, setError] = useState('');
  const [mensaje, setMensaje] = useState('');
  const [ocupado, setOcupado] = useState(false);
  const [filtroPedidos, setFiltroPedidos] = useState<'todos' | 'curso' | 'entregados' | 'cancelados'>('todos');

  useEffect(() => { if (!cargandoSesion && !usuario) navigate('/entrar', { replace: true }); }, [cargandoSesion, usuario, navigate]);
  useEffect(() => {
    setFavoritos([]);
    setDirecciones([]);
    setDatos(null);
    setAvisos([]);
    setNombre(usuario?.nombre ?? '');
    setTelefono('');
    if (!usuario) return;

    const controller = new AbortController();
    const options = { signal: controller.signal };
    void api.favoritos.listar(options).then((r) => {
      if (!controller.signal.aborted && r.status === 'success') setFavoritos(r.productos);
    }).catch((requestError: unknown) => {
      if (!controller.signal.aborted && !isAbortError(requestError)) setError('No pudimos cargar tus favoritos.');
    });
    void api.direcciones.listar(options).then((r) => {
      if (!controller.signal.aborted && r.status === 'success') setDirecciones(r.direcciones);
    }).catch((requestError: unknown) => {
      if (!controller.signal.aborted && !isAbortError(requestError)) setError('No pudimos cargar tus direcciones.');
    });
    void api.cuenta.datos(options).then((r) => {
      if (controller.signal.aborted || r.status !== 'success' || !r.datos) return;
      setDatos(r.datos);
      setNombre(r.datos.nombre);
      setTelefono(r.datos.telefono ?? '');
      setAvisosPedidos(Boolean(r.datos.avisos_pedidos));
      setAvisosNovedades(Boolean(r.datos.avisos_novedades));
    }).catch((requestError: unknown) => {
      if (!controller.signal.aborted && !isAbortError(requestError)) setError('No pudimos cargar los datos de tu cuenta.');
    });
    void api.cuenta.avisos(options).then((r) => {
      if (!controller.signal.aborted && r.status === 'success') setAvisos(r.avisos);
    }).catch((requestError: unknown) => {
      if (!controller.signal.aborted && !isAbortError(requestError)) setError('No pudimos cargar tus avisos.');
    });

    return () => controller.abort();
  }, [usuario?.id, usuario?.rol, sesionVersion]);

  if (!usuario) return null;
  const tab = (value: Tab) => { setError(''); setMensaje(''); setParams(value === 'resumen' ? {} : { tab: value }); };
  const totalBolsa = bolsa.reduce((sum, item) => sum + item.price * item.cantidad, 0);
  const totalPrendas = bolsa.reduce((sum, item) => sum + item.cantidad, 0);
  const pedidosEnCurso = pedidos.filter((pedido) => ['pagado', 'en_preparacion', 'enviado', 'en_reparto'].includes(pedido.estado));
  const pedidosEntregados = pedidos.filter((pedido) => pedido.estado === 'entregado');
  const pedidosCancelados = pedidos.filter((pedido) => pedido.estado === 'cancelado');
  const pedidosVisibles = filtroPedidos === 'curso' ? pedidosEnCurso
    : filtroPedidos === 'entregados' ? pedidosEntregados
      : filtroPedidos === 'cancelados' ? pedidosCancelados : pedidos;
  const actual = pedidos.find((pedido) => ['pagado', 'en_preparacion', 'enviado', 'en_reparto'].includes(pedido.estado));
  const etapaPedido = actual ? nombresEstado[actual.estado] ?? actual.estado : 'Pagado';
  const indiceEtapaActual = actual ? etapasPedido.findIndex((etapa) => etapa.estado === actual.estado) : -1;
  const pedidoCancelado = actual?.estado === 'cancelado';

  const guardarDatos = async (event: FormEvent) => {
    event.preventDefault(); setError(''); setMensaje(''); setOcupado(true);
    try {
      const res = await api.cuenta.guardar({ nombre: nombre.trim(), telefono: telefono.trim(), avisos_pedidos: avisosPedidos, avisos_novedades: avisosNovedades });
      if (res.status !== 'success' || !res.datos) return setError(res.message || 'No se pudieron guardar los datos.');
      setDatos(res.datos); actualizarNombre(res.datos.nombre); setEditandoTelefono(false); setMensaje('Cambios guardados.');
    } catch { setError('No hay conexión con la API.'); } finally { setOcupado(false); }
  };
  const guardarClave = async (event: FormEvent) => {
    event.preventDefault(); setError(''); setMensaje('');
    if (!cumplePoliticaContrasena(claveNueva)) {
      return setError(`La contraseña debe tener ${passwordRequirements}`);
    }
    setOcupado(true);
    try {
      const res = await api.cuenta.clave(claveActual, claveNueva);
      if (res.status !== 'success') return setError(res.message || 'No se pudo actualizar la contraseña.');
      setClaveActual(''); setClaveNueva(''); setClaveAbierta(false); setMensaje('Contraseña actualizada.');
    } catch { setError('No hay conexión con la API.'); } finally { setOcupado(false); }
  };
  const quitarFavorito = async (id: number) => {
    setError('');
    try {
      const res = await api.favoritos.alternar(id);
      if (res.status !== 'success') return setError(res.message || 'No se pudo cambiar el favorito.');
      setFavoritos((lista) => lista.filter((p) => p.id_producto !== id));
    } catch { setError('No hay conexión con la API.'); }
  };
  const eliminarDireccion = async (id: number) => {
    if (!window.confirm('¿Quitar esta dirección de tu cuenta? Los pedidos anteriores conservarán su dirección de entrega.')) return;
    setError('');
    try {
      const res = await api.direcciones.eliminar(id);
      if (res.status !== 'success' || !res.direcciones) return setError(res.message || 'No se pudo quitar la dirección.');
      setDirecciones(res.direcciones);
    } catch { setError('No hay conexión con la API.'); }
  };
  const descargarMedidas = () => {
    const blob = new Blob([JSON.stringify({ estatura_cm: medidas.h, pecho_cm: medidas.chest, cintura_cm: medidas.waist, cadera_cm: medidas.hip, corte, talla_recomendada: tallaRecomendada(medidas, corte) }, null, 2)], { type: 'application/json' });
    const url = URL.createObjectURL(blob); const a = document.createElement('a'); a.href = url; a.download = 'kloset-mis-medidas.json'; a.click(); URL.revokeObjectURL(url);
  };
  const eliminarMedidas = async () => {
    if (!window.confirm('¿Borrar tus medidas guardadas? Se perderá tu recomendación de talla hasta que vuelvas a registrarlas.')) return;
    const fallo = await borrarPerfil();
    if (fallo) setError(fallo); else setMensaje('Tus medidas se borraron de la cuenta y de este navegador.');
  };

  return <div className="kl-rise mx-auto max-w-[1200px]">
    <Seo title="Mi cuenta" description="Gestiona tus favoritos, direcciones, bolsa, medidas y pedidos en Kloset." path="/cuenta" noindex />
    <div className="mb-6 flex flex-wrap items-center justify-between gap-4 border-b border-ink pb-6">
      <div className="flex items-center gap-4"><div className="flex h-16 w-16 items-center justify-center bg-ink font-display text-4xl text-paper">{usuario.nombre.charAt(0).toUpperCase()}</div><div><p className="mb-1 kl-type-label uppercase tracking-[0.1em] text-soft">Mi cuenta</p><h1 className="kl-type-page">{usuario.nombre}</h1><p className="mt-2 kl-type-secondary text-soft">{usuario.correo}</p></div></div>
      <Link to="/medidas" className="inline-flex min-h-12 items-center bg-ink px-5 font-narrow text-xs font-semibold uppercase tracking-[0.08em] text-paper">{tienePerfil ? 'Actualizar mis medidas' : 'Crear perfil de medidas'}</Link>
    </div>
    <nav aria-label="Secciones de mi cuenta" className="no-scrollbar mb-7 flex gap-6 overflow-x-auto border-b border-ink">
      {tabs.map((t) => <button key={t.id} type="button" onClick={() => tab(t.id)} className="min-h-12 shrink-0 cursor-pointer border-0 border-b-[3px] bg-transparent px-0 font-narrow text-xs font-semibold uppercase tracking-[0.08em]" style={{ borderColor: active === t.id ? 'var(--red)' : 'transparent', color: active === t.id ? 'var(--ink)' : 'var(--soft)' }}>{t.texto}{t.id === 'favoritos' ? ` ${favoritos.length}` : t.id === 'bolsa' ? ` ${totalPrendas}` : t.id === 'pedidos' ? ` ${pedidos.length}` : ''}</button>)}
    </nav>
    {error && <p role="alert" className="mb-5 border-l-[3px] border-red bg-surface px-4 py-3 text-sm text-red">{error}</p>}
    {mensaje && <p role="status" className="mb-5 border-l-[3px] border-red bg-surface px-4 py-3 text-sm text-body">{mensaje}</p>}

    {active === 'resumen' && <div className="space-y-7">
      <div className="grid gap-3 sm:grid-cols-3">
        {[
          { k: 'En la bolsa', v: totalPrendas, d: `${money(totalBolsa)} guardados`, icon: <><path d="M5 8h14l1 13H4L5 8Z" /><path d="M9 9V6a3 3 0 0 1 6 0v3" /></>, style: 'border-t-red bg-red/5', iconStyle: 'bg-red/10 text-red' },
          { k: 'Favoritos', v: favoritos.length, d: 'Prendas que te gustan', icon: <path d="M20.8 8.7c0 5.5-8.8 11-8.8 11s-8.8-5.5-8.8-11A4.7 4.7 0 0 1 12 6.5a4.7 4.7 0 0 1 8.8 2.2Z" />, style: 'border-t-ink bg-surface', iconStyle: 'bg-paper text-ink' },
          { k: 'Pedidos', v: pedidos.length, d: 'En tu historial', icon: <><path d="m12 3 9 5-9 5-9-5 9-5Z" /><path d="m3 8 9 5 9-5v10l-9 5-9-5V8Z" /><path d="M12 13v10" /></>, style: 'border-t-soft bg-surface-2', iconStyle: 'bg-paper text-soft' },
        ].map((s) => <article key={s.k} className={`min-h-[154px] border border-rule border-t-4 ${s.style} p-5`}>
          <div className="flex items-start justify-between gap-3">
            <div><div className="font-narrow text-xs font-semibold uppercase tracking-[0.1em] text-soft">{s.k}</div><div className="mt-2 font-display text-[38px] leading-none text-ink">{s.v}</div></div>
            <span className={`flex h-10 w-10 items-center justify-center ${s.iconStyle}`}><svg className="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">{s.icon}</svg></span>
          </div>
          <div className="mt-4 text-sm text-body">{s.d}</div>
        </article>)}
      </div>

      <div className="grid gap-8 lg:grid-cols-[1.35fr_0.95fr]">
        <section>
          <div className="border-b border-ink pb-3"><p className="kl-type-label font-semibold uppercase tracking-[0.14em] text-soft">Tu pedido en curso</p></div>

          {actual ? <div className="border-b border-rule pb-5">
            <div className="mt-4 flex items-center justify-between gap-3">
              <Link to={`/pedidos/${actual.id}`} className="kl-type-section text-ink">{actual.ref}</Link>
              <span className="kl-type-label font-semibold uppercase tracking-[0.12em] text-red">{etapaPedido}</span>
            </div>

            <div className="mt-6 grid grid-cols-5 gap-2 border-b border-rule pb-3">
              {etapasPedido.map((etapa, index) => {
                const esUltima = index === etapasPedido.length - 1;
                const etiqueta = pedidoCancelado && esUltima ? 'Cancelado' : etapa.etiqueta;
                const ok = !pedidoCancelado && index <= indiceEtapaActual;
                const isCurrent = pedidoCancelado ? esUltima : index === indiceEtapaActual;
                return <div key={etapa.estado} className="text-center">
                  <div className="mb-2 h-[2px] w-full bg-rule" style={{ background: ok ? 'var(--red)' : 'var(--rule)' }} />
                  <span className="block kl-type-label font-semibold uppercase tracking-[0.08em]" style={{ color: isCurrent ? 'var(--red)' : 'var(--soft)' }}>{etiqueta}</span>
                </div>;
              })}
            </div>

            <p className="mt-4 text-sm text-body">Entrega estimada el {fechaEntrega(actual)} entre las 9:00 y las 18:00.</p>

          </div> : <p className="py-6 text-sm text-soft">{pedidos.length ? <>No tienes pedidos en curso. <button type="button" onClick={() => tab('pedidos')} className="underline">Revisa tus pedidos</button>.</> : <>Aún no tienes pedidos. <Link to="/catalogo" className="underline">Explora el catálogo</Link>.</>}</p>}

          <div className="mt-6">
            <div className="border-b border-ink pb-3"><p className="kl-type-label font-semibold uppercase tracking-[0.14em] text-soft">Avisos</p></div>
            {avisos.length ? avisos.slice(0, 4).map((aviso) => <div key={aviso.id_notificacion} className="border-b border-rule py-3 text-sm text-body"><div className="flex items-start gap-3"><span className="mt-1 h-2 w-2 shrink-0 bg-red" />{aviso.id_pedido ? <Link to={`/pedidos/${aviso.id_pedido}`} className="underline">{aviso.mensaje_notificacion}</Link> : <span>{aviso.mensaje_notificacion}</span>}</div><small className="mt-2 ml-5 block text-soft">{aviso.fecha_creacion}</small></div>) : <p className="py-5 text-sm text-soft">Sin avisos por ahora.</p>}
          </div>
        </section>

        <aside className="border-t-[3px] border-red bg-surface p-5">
          <div className="border-b border-ink pb-3"><p className="kl-type-label font-semibold uppercase tracking-[0.14em] text-soft">Tu perfil de ajuste</p></div>

          {tienePerfil ? <>
            <div className="mt-5 space-y-3 text-sm text-body">
              {[['Estatura', medidas.h], ['Pecho', medidas.chest], ['Cintura', medidas.waist], ['Cadera', medidas.hip]].map(([label, value]) => (
                <div key={label as string} className="flex items-center justify-between gap-3 border-b border-rule pb-2 last:border-b-0 last:pb-0">
                  <span className="kl-type-label font-semibold uppercase tracking-[0.08em] text-soft">{label as string}</span>
                  <strong className="font-display text-[20px] leading-none">{value as number} cm</strong>
                </div>
              ))}
            </div>
            <div className="mt-5 flex items-start gap-3 border border-rule bg-paper px-3 py-3 text-[12px] text-soft">
              <span className="mt-0.5 flex h-5 w-5 items-center justify-center rounded-full border border-red text-[10px] font-bold text-red">i</span>
              <span>Las medidas se utilizan para recomendar la talla más adecuada en nuestros productos.</span>
            </div>
          </> : <p className="mt-4 text-sm text-soft">Todavía no tienes un perfil de medidas. <Link to="/medidas" className="underline">Crear perfil</Link>.</p>}
        </aside>
      </div>
    </div>}

    {active === 'favoritos' && <section><div className="mb-4 flex justify-between gap-3"><div><h2 className="kl-type-section">Mis favoritos</h2><p className="kl-type-secondary text-soft">Prendas que te encantan. Revisa la talla antes de añadirlas a la bolsa.</p></div><span className="kl-type-secondary text-soft">{favoritos.length} {favoritos.length === 1 ? 'prenda' : 'prendas'}</span></div>{favoritos.length ? favoritos.map((p) => <div key={p.id_producto} className="flex flex-wrap items-center gap-4 border-b border-rule py-4"><Link to={`/producto/${p.url_producto}`} className="flex h-24 w-24 shrink-0 items-center justify-center bg-surface">{p.url_imagen ? <img src={p.url_imagen} alt="" className="h-full w-full object-cover" /> : <span className="kl-type-label text-soft">Sin foto</span>}</Link><div className="min-w-0 flex-1"><Link to={`/producto/${p.url_producto}`} className="kl-type-product">{p.nombre_producto}</Link><p className="kl-type-secondary text-soft">{p.nombre_categoria}{Number(p.stock) <= 0 ? ' · Sin stock' : ''}</p></div><span className="kl-type-product">{money(Number(p.precio_producto))}</span><Link to={`/producto/${p.url_producto}`} className="inline-flex min-h-11 items-center bg-ink px-4 font-narrow text-xs font-semibold uppercase text-paper">Ver producto</Link><button type="button" onClick={() => void quitarFavorito(p.id_producto)} aria-label={`Quitar ${p.nombre_producto} de favoritos`} className="min-h-11 min-w-11 cursor-pointer border border-rule bg-transparent text-xl text-red">♥</button></div>) : <p className="border-t border-rule py-10 text-center kl-type-secondary text-soft">Aún no tienes favoritos. <Link to="/catalogo" className="underline">Explora el catálogo</Link>.</p>}</section>}

    {active === 'bolsa' && <CartPage compact />}

    {active === 'pedidos' && <section>
      <div className="mb-5 flex flex-wrap items-end justify-between gap-4">
        <div><p className="mb-1 kl-type-label font-semibold uppercase tracking-[0.14em] text-red">Tu cuenta</p><h2 className="kl-type-section">Mis pedidos</h2></div>
        <div className="flex max-w-full gap-2 overflow-x-auto pb-1" role="group" aria-label="Filtrar pedidos">
          {[
            { id: 'todos', label: 'Todos', count: pedidos.length },
            { id: 'curso', label: 'En curso', count: pedidosEnCurso.length },
            { id: 'entregados', label: 'Entregados', count: pedidosEntregados.length },
            { id: 'cancelados', label: 'Cancelados', count: pedidosCancelados.length },
          ].map((filtro) => <button key={filtro.id} type="button" aria-pressed={filtroPedidos === filtro.id} onClick={() => setFiltroPedidos(filtro.id as typeof filtroPedidos)} className={`min-h-10 shrink-0 rounded-full border px-3 font-narrow text-xs font-semibold uppercase tracking-[0.06em] transition-colors ${filtroPedidos === filtro.id ? 'border-ink bg-ink text-paper' : 'border-rule bg-transparent text-body hover:border-ink'}`}>{filtro.label} · {filtro.count}</button>)}
        </div>
      </div>

      {pedidos.length ? pedidosVisibles.length ? <div className="space-y-3">
        {pedidosVisibles.map((p) => {
          const totalUnidades = p.items.reduce((n, it) => n + it.cantidad, 0);
          const estadoLabel = p.estado === 'entregado' && p.reembolsoParcialConfirmado
            ? 'Entregado con reembolso parcial'
            : nombresEstado[p.estado] ?? p.estado;
          const estadoColor = p.estado === 'entregado' ? 'bg-green-50 text-green-800'
            : p.estado === 'reembolsado' ? 'bg-amber-50 text-amber-900'
            : p.estado === 'cancelado' ? 'bg-surface-2 text-soft' : 'bg-red/10 text-red';
          const estadoAction = ['pagado', 'enviado', 'en_reparto'].includes(p.estado) ? 'Seguir envío' : 'Ver detalle';
          const resumenPrendas = p.items.slice(0, 2).map((item) => `${item.name} · ${item.color} · Talla ${item.size} · ${item.cantidad} ud.`).join(' / ');
          const fechaCorta = p.fecha;
          return <article key={p.id} className="border border-rule bg-paper px-4 py-4 sm:px-5">
            <p className="mb-3 kl-type-meta font-narrow font-semibold uppercase tracking-[0.1em] text-soft">{p.ref} · {fechaCorta}</p>
            <div className="grid grid-cols-[auto_minmax(0,1fr)] items-center gap-x-4 gap-y-3 lg:grid-cols-[auto_minmax(0,1fr)_auto_auto_auto]">
              <div className="flex shrink-0 gap-2">
                {p.items.slice(0, 2).map((it, i) => <div key={`${p.id}-${i}`} className="flex h-[84px] w-[68px] items-center justify-center overflow-hidden border border-rule bg-surface">{it.imagen ? <img src={it.imagen} alt="" className="h-full w-full object-cover" /> : <span className="kl-type-label text-center text-soft">Sin foto</span>}</div>)}
                {p.items.length > 2 && <div className="flex h-[84px] w-[68px] items-center justify-center border border-rule bg-surface font-display text-lg text-ink">+{p.items.length - 2}</div>}
              </div>
              <div className="min-w-0">
                <p className="kl-type-product text-ink">{p.items[0]?.name ?? 'Pedido'}</p>
                <p className="mt-1 kl-type-meta text-soft">{resumenPrendas}{totalUnidades > 2 ? ` · ${totalUnidades} prendas en total` : ''}</p>
                <p className="mt-1 kl-type-meta text-soft">{p.estado === 'entregado' ? `Entregado el ${p.fecha}` : p.estado === 'cancelado' ? 'Pedido cancelado' : `Llega el ${fechaEntrega(p)}`}</p>
              </div>
              <div className="col-span-2 flex flex-wrap items-center justify-between gap-3 lg:col-span-3 lg:contents">
                <p className="kl-type-secondary font-narrow font-semibold text-ink">{money(p.total)}</p>
                <span className={`rounded-full px-3 py-1.5 text-center font-narrow text-xs font-semibold ${estadoColor}`}>{estadoLabel}</span>
                <Link to={`/pedidos/${p.id}`} className="inline-flex min-h-11 items-center justify-center border border-ink bg-transparent px-3 font-narrow text-xs font-semibold uppercase tracking-[0.06em] text-ink hover:bg-ink hover:text-paper">{estadoAction}</Link>
              </div>
            </div>
          </article>;
        })}
      </div> : <p className="border border-rule px-4 py-10 text-center text-sm text-soft">No hay pedidos en esta categoría.</p> : <p className="border border-rule px-4 py-10 text-center text-sm text-soft">Todavía no hay pedidos.</p>}
    </section>}



    {active === 'datos' && <section className="max-w-[850px]">
      <h2 className="mb-5 kl-type-section">Datos de la cuenta</h2>
      <form onSubmit={guardarDatos}>
        <div className="border-y border-ink">
          <label className="grid gap-2 border-b border-rule py-4 sm:grid-cols-[180px_1fr]">
            <span className="font-narrow text-xs uppercase text-soft">Nombre</span>
            <input value={nombre} onChange={(event) => setNombre(event.target.value)} maxLength={120} className="min-h-9 border-0 bg-transparent p-0 text-sm text-ink outline-none" />
          </label>
          <div className="grid gap-2 border-b border-rule py-4 sm:grid-cols-[180px_1fr]">
            <span className="font-narrow text-xs uppercase text-soft">Correo</span>
            <span className="text-sm">{datos?.correo ?? usuario.correo}</span>
          </div>
          <div className="grid gap-2 border-b border-rule py-4 sm:grid-cols-[180px_1fr_auto]">
            <span className="font-narrow text-xs uppercase text-soft">Teléfono</span>
            {editandoTelefono
              ? <input value={telefono} onChange={(event) => setTelefono(event.target.value)} maxLength={30} placeholder="Opcional" className="min-h-9 border-0 bg-transparent p-0 text-sm text-ink outline-none" />
              : <span className="text-sm">{telefono || 'No registrado'}</span>}
            <button type="button" onClick={() => setEditandoTelefono(!editandoTelefono)} className="min-h-9 cursor-pointer border-0 bg-transparent px-0 text-left font-narrow text-xs font-semibold uppercase underline sm:px-3">{editandoTelefono ? 'Listo' : 'Editar'}</button>
          </div>
        </div>

        <section className="mt-8" aria-labelledby="direcciones-title">
          <div className="mb-3 flex flex-wrap items-center justify-between gap-3 border-b border-ink pb-3">
            <h3 id="direcciones-title" className="font-narrow text-xs font-semibold uppercase tracking-[0.1em] text-soft">Direcciones de entrega</h3>
            <button type="button" onClick={() => setEditorDireccion('nuevo')} className="min-h-10 cursor-pointer border-none bg-ink px-4 font-narrow text-xs font-semibold uppercase text-paper">+ Añadir dirección</button>
          </div>
          {direcciones.length ? <div className="space-y-2">
            {direcciones.map((direccion) => <article key={direccion.id} className="flex flex-wrap items-center gap-4 border border-rule p-4">
              <span aria-hidden="true" className="text-xl">⌂</span>
              <div className="min-w-0 flex-1">
                <p className="text-sm font-semibold">{direccion.nombre} {Boolean(direccion.principal) && <span className="ml-2 bg-red/10 px-2 py-1 font-narrow text-xs font-normal uppercase text-red">Principal</span>}</p>
                <p className="mt-1 text-sm text-body">{direccion.direccion}</p>
                <p className="text-sm text-body">{direccion.ciudad}, {nombreCortoDepartamento(direccion.departamento)}, Perú</p>
                {direccion.referencia && <p className="text-xs text-soft">{direccion.referencia}</p>}
              </div>
              <div className="flex gap-2">
                <button type="button" onClick={() => setEditorDireccion(direccion)} className="min-h-10 cursor-pointer border border-ink bg-transparent px-3 font-narrow text-xs font-semibold uppercase">Editar</button>
                <button type="button" onClick={() => void eliminarDireccion(direccion.id)} className="min-h-10 cursor-pointer border border-red bg-transparent px-3 font-narrow text-xs font-semibold uppercase text-red">Eliminar</button>
              </div>
            </article>)}
          </div> : <p className="border border-rule px-4 py-5 text-sm text-soft">Todavía no tienes direcciones guardadas.</p>}
        </section>

        <div className="mt-8 border-b border-ink pb-3 font-narrow text-xs font-semibold uppercase tracking-[0.1em] text-soft">Preferencias</div>
        <label className="flex justify-between gap-4 border-b border-rule py-4 text-sm"><span>Avisos de pedido <small className="block text-soft">Se muestran en tu cuenta cuando cambia el estado.</small></span><input type="checkbox" checked={avisosPedidos} onChange={(event) => setAvisosPedidos(event.target.checked)} className="h-5 w-5 accent-red" /></label>
        <label className="flex justify-between gap-4 border-b border-rule py-4 text-sm"><span>Novedades y lanzamientos <small className="block text-soft">Preferencia guardada; el envío de campañas aún no está activo.</small></span><input type="checkbox" checked={avisosNovedades} onChange={(event) => setAvisosNovedades(event.target.checked)} className="h-5 w-5 accent-red" /></label>
        <div className="mt-6 flex flex-wrap gap-3">
          <button type="submit" disabled={ocupado} className="min-h-12 cursor-pointer border-none bg-ink px-5 font-narrow text-xs font-semibold uppercase text-paper disabled:opacity-50">Guardar cambios</button>
          <button type="button" onClick={() => { setClaveAbierta(!claveAbierta); setError(''); }} className="min-h-12 cursor-pointer border border-ink bg-transparent px-5 font-narrow text-xs font-semibold uppercase">Cambiar contraseña</button>
        </div>
      </form>
      {claveAbierta && <form onSubmit={guardarClave} className="mt-6 grid gap-4 border border-rule bg-surface p-5"><h3 className="font-display text-xl">Cambiar contraseña</h3><input type="password" value={claveActual} onChange={(event) => setClaveActual(event.target.value)} placeholder="Contraseña actual" className="min-h-11 border border-rule bg-paper px-3" /><input type="password" value={claveNueva} onChange={(event) => setClaveNueva(event.target.value)} placeholder="Nueva contraseña, mínimo 8 caracteres" className="min-h-11 border border-rule bg-paper px-3" /><button type="submit" disabled={ocupado} className="min-h-11 bg-ink font-narrow text-xs uppercase text-paper">Actualizar contraseña</button></form>}
      <div className="mt-8 border-t border-ink pt-5"><h3 className="font-display text-2xl">Tus datos corporales</h3><p className="mt-2 text-sm text-body">Puedes descargar o borrar tus medidas guardadas. Al borrarlas se pierde la recomendación personalizada hasta que vuelvas a registrarlas.</p><div className="mt-5 flex flex-wrap gap-3"><button type="button" onClick={descargarMedidas} disabled={!tienePerfil} className="min-h-11 cursor-pointer border border-ink bg-transparent px-4 font-narrow text-xs font-semibold uppercase disabled:opacity-50">Descargar mis medidas</button><button type="button" onClick={() => void eliminarMedidas()} disabled={!tienePerfil} className="min-h-11 cursor-pointer border border-red bg-transparent px-4 font-narrow text-xs font-semibold uppercase text-red disabled:opacity-50">Borrar mis medidas</button></div></div>
      <button type="button" onClick={() => { salir(); navigate('/'); }} className="mt-8 min-h-10 cursor-pointer border-none bg-transparent p-0 text-sm text-soft underline">Cerrar sesión</button>
    </section>}

    {editorDireccion && <AddressForm key={editorDireccion === 'nuevo' ? 'nueva' : editorDireccion.id} actual={editorDireccion === 'nuevo' ? null : editorDireccion} onClose={() => setEditorDireccion(null)} onSaved={(lista) => { setDirecciones(lista); setEditorDireccion(null); setMensaje('Dirección guardada.'); }} />}
  </div>;
}
