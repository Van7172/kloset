import { useEffect, useState, type FormEvent } from 'react';
import { Link, useNavigate, useParams, useSearchParams } from 'react-router-dom';
import { Seo } from '../components/Seo';
import { ShipmentInfo } from '../components/ShipmentInfo';
import { useToast } from '../components/ToastNotifications';
import { api, getToken, isAbortError, type ApiPedido, type ApiSolicitudPostventa } from '../services/api';
import { useAuth, useOrders } from '../store/KlosetContext';
import { money } from '../lib/fit';

type IconoEtapa = 'check' | 'camion' | 'paquete' | 'cancelado';
type EtapaPedido = { estado: string; label: string; icono: IconoEtapa };

const etapas: EtapaPedido[] = [
  { estado: 'pagado', label: 'Pagado', icono: 'check' },
  { estado: 'en_preparacion', label: 'En preparación', icono: 'paquete' },
  { estado: 'enviado', label: 'Enviado', icono: 'camion' },
  { estado: 'en_reparto', label: 'En reparto', icono: 'camion' },
  { estado: 'entregado', label: 'Entregado', icono: 'paquete' },
];

function IconoEstado({ nombre }: { nombre: IconoEtapa }) {
  if (nombre === 'check') return <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" aria-hidden="true"><path d="m5 12 4 4L19 6" /></svg>;
  if (nombre === 'paquete') return <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.6" aria-hidden="true"><path d="m12 3 8 4.5v9L12 21l-8-4.5v-9L12 3Z" /><path d="m4.5 7.8 7.5 4.4 7.5-4.4M12 12.2V21M8 5.2l8 4.6" /></svg>;
  if (nombre === 'cancelado') return <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" aria-hidden="true"><circle cx="12" cy="12" r="9" /><path d="m9 9 6 6m0-6-6 6" /></svg>;
  return <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.6" aria-hidden="true"><path d="M3 6h11v11H3zM14 10h4l3 3v4h-7z" /><circle cx="7.5" cy="18" r="1.8" /><circle cx="17.5" cy="18" r="1.8" /></svg>;
}

function fecha(valor?: string) {
  if (!valor) return '';
  const date = new Date(valor.replace(' ', 'T'));
  return Number.isNaN(date.getTime()) ? valor : date.toLocaleString('es-PE', { day: 'numeric', month: 'long', year: 'numeric', hour: '2-digit', minute: '2-digit' });
}

function fechaEntrega(valor?: string | null) {
  if (!valor) return 'Por confirmar';
  const date = new Date(`${valor}T12:00:00`);
  return Number.isNaN(date.getTime()) ? 'Por confirmar' : date.toLocaleDateString('es-PE', { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' });
}

const etapasPostventa = {
  cambio: [
    ['pendiente_revision', 'Incidencia registrada'],
    ['en_revision', 'En revisión'],
    ['aprobada', 'Cambio aprobado'],
    ['cambio_en_preparacion', 'Cambio en preparación'],
    ['cambio_enviado', 'Reemplazo enviado'],
    ['cambio_en_reparto', 'Reemplazo en reparto'],
    ['entregado', 'Entregado'],
    ['completada', 'Completada'],
  ],
  reembolso: [
    ['pendiente_revision', 'Incidencia registrada'],
    ['en_revision', 'En revisión'],
    ['aprobada', 'Reembolso aprobado'],
    ['reembolso_en_proceso', 'Reembolso en proceso'],
    ['reembolso_realizado', 'Reembolso realizado'],
    ['completada', 'Completada'],
  ],
} as const;

function indiceEtapaPostventa(tipo: 'cambio' | 'reembolso', estado: string) {
  const estados = tipo === 'cambio'
    ? ['pendiente_revision', 'en_revision', 'aprobada', 'cambio_en_preparacion', 'cambio_enviado', 'cambio_en_reparto', 'entregado', 'completada']
    : ['pendiente_revision', 'en_revision', 'aprobada', 'reembolso_en_proceso', 'reembolso_realizado', 'completada'];
  return estados.indexOf(estado);
}

export function OrdersPage() {
  const navigate = useNavigate();
  const { id } = useParams();
  const [params] = useSearchParams();
  const { usuario, cargandoSesion, sesionVersion } = useAuth();
  const { pedidos, recargarPedidos } = useOrders();
  const { notify } = useToast();
  const nuevo = params.get('nuevo') === '1';
  const correoFallo = nuevo && params.get('correo') === 'fallo';
  const seguimientoId = Number(params.get('incidencia') || 0);
  const pedidoId = Number(id || (nuevo ? pedidos[0]?.id : 0));
  const [pedido, setPedido] = useState<ApiPedido | null>(null);
  const [error, setError] = useState('');
  const [cancelando, setCancelando] = useState(false);
  const [copiado, setCopiado] = useState('');
  const [errorCopia, setErrorCopia] = useState(false);
  const [solicitudesPostventa, setSolicitudesPostventa] = useState<ApiSolicitudPostventa[]>([]);
  const [cargandoPostventa, setCargandoPostventa] = useState(Boolean(seguimientoId));
  const [errorPostventa, setErrorPostventa] = useState('');
  const [mostrarFormularioIncidencia, setMostrarFormularioIncidencia] = useState(false);
  const [enviandoIncidencia, setEnviandoIncidencia] = useState(false);
  const [errorEnvioIncidencia, setErrorEnvioIncidencia] = useState('');
  const [mensajeEnvioIncidencia, setMensajeEnvioIncidencia] = useState('');
  const [tipoIncidencia, setTipoIncidencia] = useState<'cambio' | 'reembolso'>('reembolso');
  const [itemsIncidencia, setItemsIncidencia] = useState<Record<number, number>>({});
  const [recargaPostventa, setRecargaPostventa] = useState(0);

  useEffect(() => { if (!cargandoSesion && !usuario) navigate('/entrar', { replace: true }); }, [cargandoSesion, usuario, navigate]);
  useEffect(() => { if (!id && !nuevo && !cargandoSesion) navigate('/cuenta?tab=pedidos', { replace: true }); }, [id, nuevo, cargandoSesion, navigate]);
  useEffect(() => {
    if (!usuario || !pedidoId) return;
    const controller = new AbortController();
    const options = { signal: controller.signal };
    setPedido(null);
    setError('');
    setSolicitudesPostventa([]);
    setErrorPostventa('');
    setCargandoPostventa(true);

    void api.pedidos.detalle(pedidoId, options).then((res) => {
      if (controller.signal.aborted) return;
      if (res.status === 'success' && res.pedido) setPedido(res.pedido);
      else setError(res.message || 'Pedido no encontrado');
    }).catch((error: unknown) => {
      if (!controller.signal.aborted && !isAbortError(error)) setError('No pudimos cargar el pedido.');
    });
    void api.postventa.listar(options).then(async (res) => {
      if (controller.signal.aborted) return;
      if (res.status === 'success') {
        const solicitudes = (res.solicitudes ?? []).filter((solicitud) => Number(solicitud.id_pedido) === pedidoId);
        const detalles = await Promise.all(solicitudes.map(async (solicitud) => {
          const detalle = await api.postventa.detalle(solicitud.id_solicitud_postventa, options);
          return detalle.status === 'success' ? { ...solicitud, ...detalle.solicitud, reembolso: detalle.reembolso, items: detalle.items, cambios: detalle.cambios, historial: detalle.historial, evidencias: detalle.evidencias } : solicitud;
        }));
        if (!controller.signal.aborted) setSolicitudesPostventa(detalles);
      } else {
        setErrorPostventa(res.message || 'No pudimos consultar tus incidencias.');
      }
    }).catch((error: unknown) => {
      if (!controller.signal.aborted && !isAbortError(error)) setErrorPostventa('No pudimos consultar tus incidencias.');
    }).finally(() => {
      if (!controller.signal.aborted) setCargandoPostventa(false);
    });
    return () => controller.abort();
  }, [usuario?.id, usuario?.rol, sesionVersion, pedidoId, recargarPedidos, recargaPostventa]);

  if (!usuario) return null;
  if (error) return <div className="mx-auto max-w-[800px] py-10 text-center"><p role="alert" className="mb-5 text-red">{error}</p><Link to="/cuenta?tab=pedidos" className="underline">Volver a mis pedidos</Link></div>;
  if (!pedido) return <p className="py-12 text-center text-soft">Cargando pedido…</p>;
  const etapaActual = ({ pagado: 0, en_preparacion: 1, enviado: 2, en_reparto: 3, entregado: 4, reembolsado: 4 } as Record<string, number>)[pedido.estado_pedido ?? ''] ?? -1;
  const items = pedido.items ?? [];
  const historial = pedido.historial ?? [];
  const codigos = [
    { titulo: 'Código de entrega', valor: pedido.codigo_entrega, tipo: 'entrega', textoVacio: 'No disponible' },
    { titulo: 'Código de cancelación', valor: pedido.codigo_anulacion, tipo: 'anulacion', textoVacio: 'No disponible' },
  ];
  const tarjetasCodigos = codigos.map((codigo) => <div key={codigo.tipo} className="flex min-w-0 items-center gap-3 border border-rule p-3">
    <span className="h-6 w-6 shrink-0 text-ink"><IconoEstado nombre="check" /></span>
    <span className="min-w-0 flex-1"><span className="block text-xs text-soft">{codigo.titulo}</span><strong className="block break-all text-sm">{codigo.valor || codigo.textoVacio}</strong></span>
    {codigo.valor && <button type="button" aria-label={`Copiar ${codigo.titulo.toLowerCase()}`} onClick={() => void copiarCodigo(codigo.tipo, codigo.valor!)} className="shrink-0 cursor-pointer text-soft hover:text-ink"><svg className="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.6" aria-hidden="true"><rect x="8" y="8" width="12" height="12" rx="1" /><path d="M16 8V4H4v12h4" /></svg></button>}
    {copiado === codigo.tipo && <span className="text-xs text-soft">Copiado</span>}
  </div>);
  const cancelar = async () => {
    if (!window.confirm('¿Cancelar este pedido? Las unidades volverán al inventario.')) return;
    setCancelando(true);
    const res = await api.pedidos.cancelar(pedido.id_pedido).catch(() => ({ status: 'error', message: 'No se pudo conectar' }));
    setCancelando(false);
    if (res.status !== 'success') return setError(res.message || 'No se pudo cancelar');
    setPedido({ ...pedido, estado_pedido: 'cancelado', codigo_anulacion: 'codigo_anulacion' in res ? res.codigo_anulacion ?? null : null }); void recargarPedidos();
    notify(res.message || 'Pedido cancelado correctamente.', 'success');
  };
  const enviarIncidencia = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    setErrorEnvioIncidencia('');
    const seleccionados = Object.entries(itemsIncidencia).map(([id, cantidad]) => ({
      id_pedido_item: Number(id),
      cantidad,
    }));
    if (pedido.estado_pedido !== 'en_reparto') {
      setErrorEnvioIncidencia('Solo puedes registrar una incidencia cuando el pedido está en reparto.');
      return;
    }
    if (!seleccionados.length || seleccionados.some(({ id_pedido_item, cantidad }) => {
      const item = items.find((linea) => Number(linea.id_pedido_item) === id_pedido_item);
      return !item || !Number.isInteger(cantidad) || cantidad < 1 || cantidad > Number(item.cantidad_pedido_item ?? 0);
    })) {
      setErrorEnvioIncidencia('Selecciona al menos un producto e indica una cantidad válida.');
      return;
    }
    const formulario = event.currentTarget;
    const datos = new FormData(formulario);
    datos.set('id_pedido', String(pedido.id_pedido));
    datos.set('items', JSON.stringify(seleccionados));
    setEnviandoIncidencia(true);
    try {
      const res = await api.postventa.crear(datos);
      if (res.status !== 'success') {
        setErrorEnvioIncidencia(res.message || 'No se pudo registrar la incidencia.');
        return;
      }
      formulario.reset();
      setItemsIncidencia({});
      setMostrarFormularioIncidencia(false);
      setMensajeEnvioIncidencia(res.message || 'Tu incidencia quedó pendiente de revisión.');
      setRecargaPostventa((actual) => actual + 1);
    } catch (error: unknown) {
      if (!isAbortError(error)) setErrorEnvioIncidencia('No se pudo conectar para registrar la incidencia. Inténtalo nuevamente.');
    } finally {
      setEnviandoIncidencia(false);
    }
  };
  const verEvidencia = async (id: number) => {
    const token = getToken();
    if (!token) return;
    const root = (window as Window & { __KLOSET_ROOT__?: string }).__KLOSET_ROOT__ ?? '';
    const res = await fetch(`${root}/api/v1/postventa/evidencia?id=${id}`, {
      headers: { Authorization: `Bearer ${token}` },
    }).catch(() => null);
    if (!res?.ok) return setErrorCopia(true);
    const blob = await res.blob();
    const url = URL.createObjectURL(blob);
    if (res.headers.get('Content-Type')?.startsWith('application/pdf')) {
      const link = document.createElement('a');
      link.href = url;
      link.download = `evidencia-${id}.pdf`;
      link.click();
    } else {
      window.open(url, '_blank', 'noopener,noreferrer');
    }
    window.setTimeout(() => URL.revokeObjectURL(url), 60_000);
  };
  const copiarCodigo = async (tipo: string, valor: string) => {
    try {
      await navigator.clipboard.writeText(valor);
      setCopiado(tipo);
      setErrorCopia(false);
    } catch {
      setCopiado('');
      setErrorCopia(true);
    }
  };
  const reembolsoParcialConfirmado = Number(pedido.reembolso_parcial_confirmado) === 1;
  const nombreEstado = pedido.estado_pedido === 'entregado' && reembolsoParcialConfirmado
    ? 'Entregado con reembolso parcial'
    : pedido.estado_pedido === 'en_preparacion' ? 'Tu pedido está en preparación'
    : pedido.estado_pedido === 'enviado' ? 'Tu pedido está en camino'
      : pedido.estado_pedido === 'en_reparto' ? 'Tu pedido está en reparto'
        : pedido.estado_pedido === 'entregado' ? 'Tu pedido fue entregado'
          : pedido.estado_pedido === 'reembolsado' ? 'REEMBOLSO PROCESADO'
          : pedido.estado_pedido === 'cancelado' ? 'Este pedido fue cancelado'
            : 'Tu pedido está confirmado';
  const solicitudSeleccionada = solicitudesPostventa.find((solicitud) => Number(solicitud.id_solicitud_postventa) === seguimientoId);
  const nombreResultado = (solicitud: ApiSolicitudPostventa) => solicitud.estado_descriptivo
    || ({
      pendiente_revision: 'Incidencia registrada', en_revision: 'En revisión', aprobada: solicitud.tipo_solicitud === 'cambio' ? 'Cambio aprobado' : 'Reembolso aprobado',
      rechazada: 'Incidencia rechazada', cambio_en_preparacion: 'Cambio en preparación', cambio_enviado: 'Reemplazo enviado', cambio_en_reparto: 'Reemplazo en reparto',
      reembolso_en_proceso: 'Reembolso en proceso', reembolso_realizado: 'Reembolso realizado'
    } as Record<string, string>)[solicitud.estado_solicitud]
    || solicitud.estado_solicitud.replace(/_/g, ' ');
  const colorResultado = (solicitud: ApiSolicitudPostventa) => solicitud.estado_solicitud === 'rechazada'
    ? 'bg-red/10 text-red'
    : solicitud.estado_solicitud === 'completada' || solicitud.estado_solicitud === 'reembolso_realizado'
      ? 'bg-green-50 text-green-800'
      : 'bg-surface-2 text-soft';

  return <div className="kl-rise mx-auto max-w-[1120px]">
    <Seo title={`${nuevo ? 'Pedido registrado' : 'Detalle del pedido'} ${pedido.ref}`} description="Consulta el detalle y el progreso de tu pedido Kloset." path={id ? `/pedidos/${id}` : '/pedidos'} noindex />
    {!nuevo && !seguimientoId && <><div className="mb-5 flex flex-wrap items-center justify-between gap-3"><Link to="/cuenta?tab=pedidos" className="font-narrow text-xs font-semibold uppercase tracking-[0.08em] text-soft">← Mis pedidos</Link><span className="kl-type-label font-semibold uppercase tracking-[0.12em] text-red">Mi cuenta</span></div>
    </>}
    {nuevo && <div className="mb-7 text-center"><span className="mx-auto mb-4 flex h-16 w-16 items-center justify-center rounded-full bg-green-100 text-3xl text-green-700">✓</span><h1 className="kl-type-page">¡Pago confirmado!</h1><p className="mx-auto mt-2 max-w-[54ch] kl-type-body text-body">Tu pedido ha sido procesado correctamente.<br />El detalle de tu compra quedó registrado en tu cuenta.</p><div className={`mx-auto mt-4 flex max-w-[620px] items-center gap-3 border px-5 py-3 text-left kl-type-secondary ${correoFallo ? 'border-amber-200 bg-amber-50 text-amber-950' : 'border-green-200 bg-green-50 text-green-950'}`}><span className="text-2xl" aria-hidden="true">{correoFallo ? '!' : '✉'}</span><span><strong className="block">{correoFallo ? 'Pedido confirmado, correo pendiente' : `Detalle de compra enviado a ${usuario.correo}`}</strong><span>{correoFallo ? 'Puedes consultar el detalle desde la sección Mis pedidos. El pedido no se duplicó.' : 'También puedes consultar la confirmación desde la sección Mis pedidos.'}</span></span></div></div>}
    {nuevo && <><p className="mb-5 border border-rule p-4 text-sm">Código del pedido: <strong>{pedido.ref}</strong>. Guarda estos códigos para consultar y confirmar tu pedido.</p><div className="mb-5 grid gap-2 sm:grid-cols-2">{tarjetasCodigos}</div></>}
    {!nuevo && !seguimientoId && <><header className="mb-5 flex flex-wrap items-end justify-between gap-3 border-b border-rule pb-4">
      <div><p className="mb-1 kl-type-label font-semibold uppercase tracking-[0.14em] text-red">Detalle del pedido</p><h1 className="kl-type-page">{pedido.ref}</h1><p className="mt-2 kl-type-meta text-soft">Realizado el {fecha(pedido.fecha_creacion)}</p></div><span className="rounded-full bg-red/10 px-3 py-1.5 font-narrow text-xs font-semibold text-red">{nombreEstado.replace('Tu pedido está ', '').replace('Tu pedido fue ', '')}</span>
    </header>
    <div className="grid items-start gap-3 md:grid-cols-[minmax(0,1.35fr)_minmax(240px,.75fr)]"><div className="space-y-3">
    <div className="mb-6 grid border-y border-rule sm:grid-cols-2 sm:divide-x sm:divide-rule">
      {tarjetasCodigos}
    </div>
    <section aria-label="Progreso del pedido" className="mb-5 border-b border-rule pb-5">
      <div className="mb-4 flex flex-wrap items-center justify-between gap-2">
        <h2 className="kl-type-label font-semibold uppercase tracking-[0.1em]">Seguimiento del pedido</h2>
        <span className="border-l-2 border-red pl-2 kl-type-label font-semibold uppercase tracking-[0.06em] text-red">{nombreEstado}</span>
      </div>
      <div className="overflow-x-auto pb-2">
        <div className="relative grid min-w-[500px] grid-cols-5 gap-1 pb-4 pt-1 sm:min-w-0">
          <div className="absolute left-[10%] right-[10%] top-[18px] h-px bg-rule" />
          {pedido.estado_pedido !== 'cancelado' && <div className="absolute left-[10%] top-[18px] h-px bg-red transition-all" style={{ width: `${Math.max(0, etapaActual) * 20}%` }} />}
          {etapas.map((etapa, i) => {
            const cancelado = pedido.estado_pedido === 'cancelado';
            const ultimaEtapa = i === etapas.length - 1;
            const estadoVisual = cancelado && ultimaEtapa ? 'cancelado' : etapa.estado;
            const evento = historial.filter((h) => h.estado === estadoVisual).at(-1);
            const actual = estadoVisual === pedido.estado_pedido;
            const completo = !cancelado && i <= etapaActual || Boolean(evento);
            return <div key={etapa.estado} className="relative flex min-w-0 flex-col items-center text-center">
              <span className="flex h-9 w-9 items-center justify-center rounded-full border" style={{ borderColor: actual || completo ? 'var(--red)' : 'var(--rule)', background: actual ? 'var(--red)' : completo ? 'var(--ink)' : 'var(--paper)', color: actual || completo ? 'var(--paper)' : 'var(--soft)' }}>
                <span className="h-5 w-5"><IconoEstado nombre={cancelado && ultimaEtapa ? 'cancelado' : etapa.icono} /></span>
              </span>
              <span className="mt-2 font-narrow text-xs font-semibold">{cancelado && ultimaEtapa ? 'Cancelado' : etapa.label}</span>
              <span className="mt-1 whitespace-pre-line text-center text-xs leading-[1.35] text-soft">{evento ? fecha(evento.fecha).replace(', ', '\n') : actual ? 'Estado actual' : 'Pendiente'}</span>
            </div>;
          })}
        </div>
      </div>
      {pedido.estado_pedido === 'cancelado' && <p className="mt-2 border-l-[3px] border-red bg-surface p-4 text-sm text-body">Este pedido fue cancelado. El pago simulado permanece registrado como aprobado; no se ha registrado un reembolso.</p>}
    </section>
    {pedido.estado_pedido !== 'cancelado' && <div className="mb-5 flex items-center gap-3 bg-red/5 px-4 py-3">
      <span className="flex h-10 w-10 shrink-0 items-center justify-center bg-red/10 text-red"><span className="h-6 w-6"><IconoEstado nombre={etapas[Math.max(0, etapaActual)]?.icono ?? 'check'} /></span></span>
      <span><strong className="block kl-type-product">{nombreEstado}</strong><span className="kl-type-meta text-soft">{pedido.estado_pedido === 'entregado' ? 'Gracias por elegir Kloset.' : `Entrega estimada: ${fechaEntrega(pedido.entrega_estimada_pedido)}.`}</span></span>
    </div>}
    {cargandoPostventa && <p className="mb-4 kl-type-secondary text-soft">Consultando tus incidencias…</p>}
    {errorPostventa && <p role="alert" className="mb-4 border-l-2 border-red bg-red/5 px-3 py-2 kl-type-secondary text-body">{errorPostventa}</p>}
    {mensajeEnvioIncidencia && <p role="status" className="mb-4 border-l-2 border-ink bg-surface px-3 py-2 kl-type-secondary text-body">{mensajeEnvioIncidencia}</p>}
    {pedido.estado_pedido === 'en_reparto' && !cargandoPostventa && !errorPostventa && solicitudesPostventa.length === 0 && <section className="border border-rule bg-paper p-4 sm:p-5">
      {!mostrarFormularioIncidencia
        ? <button type="button" onClick={() => { setErrorEnvioIncidencia(''); setMensajeEnvioIncidencia(''); setMostrarFormularioIncidencia(true); }} className="min-h-11 border border-ink px-4 font-narrow text-xs font-semibold uppercase tracking-[0.08em] text-ink">Generar incidencia</button>
        : <form onSubmit={(event) => void enviarIncidencia(event)} className="space-y-4">
          <div><p className="kl-type-label font-semibold uppercase tracking-[0.12em] text-red">Postventa</p><h2 className="mt-1 kl-type-section">Generar incidencia</h2><p className="mt-1 kl-type-secondary text-soft">Selecciona los productos afectados y describe lo ocurrido. La solicitud quedará pendiente de revisión.</p></div>
          <label className="block"><span className="mb-1 block kl-type-label font-semibold uppercase tracking-[0.08em]">Tipo de solicitud</span><select name="tipo" value={tipoIncidencia} onChange={(event) => setTipoIncidencia(event.target.value as 'cambio' | 'reembolso')} className="min-h-10 w-full border border-rule bg-paper px-3 text-sm text-ink"><option value="reembolso">Reembolso</option><option value="cambio">Cambio de producto</option></select></label>
          <fieldset><legend className="mb-2 kl-type-label font-semibold uppercase tracking-[0.08em]">Productos y cantidades afectados *</legend><div className="space-y-2">{items.map((item, index) => {
            const itemId = Number(item.id_pedido_item);
            const seleccionado = itemsIncidencia[itemId] !== undefined;
            const cantidadMaxima = Number(item.cantidad_pedido_item ?? 1);
            return <div key={item.id_pedido_item ?? index} className="flex flex-wrap items-center gap-3 border border-rule p-3">
              <label className="flex min-w-0 flex-1 items-start gap-2 kl-type-secondary"><input type="checkbox" checked={seleccionado} onChange={(event) => setItemsIncidencia((actual) => {
                const siguiente = { ...actual };
                if (event.target.checked) siguiente[itemId] = 1;
                else delete siguiente[itemId];
                return siguiente;
              })} className="mt-0.5 accent-red" /><span><strong className="block text-ink">{item.nombre_producto}</strong><span className="text-soft">{item.nombre_color} · talla {item.talla_variante} · {item.sku_variante} · comprado: {cantidadMaxima}</span></span></label>
              {seleccionado && <label className="flex items-center gap-2 kl-type-label uppercase text-soft">Cantidad<input type="number" min={1} max={cantidadMaxima} step={1} value={itemsIncidencia[itemId]} onChange={(event) => setItemsIncidencia((actual) => ({ ...actual, [itemId]: Number(event.target.value) }))} className="h-9 w-20 border border-rule bg-paper px-2 text-sm text-ink" /></label>}
            </div>;
          })}</div></fieldset>
          <label className="block"><span className="mb-1 block kl-type-label font-semibold uppercase tracking-[0.08em]">Motivo *</span><input name="motivo" required maxLength={120} className="min-h-10 w-full border border-rule bg-paper px-3 text-sm text-ink" placeholder="Producto equivocado, defectuoso o diferente" /></label>
          <label className="block"><span className="mb-1 block kl-type-label font-semibold uppercase tracking-[0.08em]">Descripción de lo sucedido *</span><textarea name="descripcion" required minLength={10} maxLength={5000} rows={4} className="w-full border border-rule bg-paper px-3 py-2 text-sm text-ink" placeholder="Describe lo ocurrido" /></label>
          <label className="block"><span className="mb-1 block kl-type-label font-semibold uppercase tracking-[0.08em]">Fotografías u otras pruebas *</span><input name="evidencias[]" type="file" accept="image/jpeg,image/png,image/webp,application/pdf" multiple required className="block w-full kl-type-secondary text-soft file:mr-3 file:min-h-10 file:cursor-pointer file:border file:border-ink file:bg-ink file:px-3 file:py-2 file:font-narrow file:text-xs file:font-semibold file:uppercase file:text-paper hover:file:border-red hover:file:bg-red focus-visible:outline focus-visible:outline-2 focus-visible:outline-red" /><span className="mt-1 block kl-type-meta text-soft">Obligatorio: adjunta al menos una foto o documento PDF. Puedes seleccionar hasta 5 archivos de máximo 5 MB cada uno.</span></label>
          {errorEnvioIncidencia && <p role="alert" className="border-l-2 border-red bg-red/5 px-3 py-2 kl-type-secondary text-body">{errorEnvioIncidencia}</p>}
          <div className="flex flex-wrap gap-2"><button type="submit" disabled={enviandoIncidencia} className="min-h-11 bg-ink px-4 font-narrow text-xs font-semibold uppercase text-paper disabled:opacity-50">{enviandoIncidencia ? 'Enviando…' : 'Enviar solicitud'}</button><button type="button" disabled={enviandoIncidencia} onClick={() => { setMostrarFormularioIncidencia(false); setItemsIncidencia({}); setErrorEnvioIncidencia(''); }} className="min-h-11 border border-rule px-4 font-narrow text-xs font-semibold uppercase text-soft">Cancelar</button></div>
        </form>}
    </section>}
    {solicitudesPostventa.map((solicitud) => <article key={solicitud.id_solicitud_postventa} className="border border-rule bg-paper px-4 py-4 sm:px-5">
      <div className="flex flex-wrap items-start justify-between gap-3"><div><p className="kl-type-label font-semibold uppercase tracking-[0.08em] text-red">Postventa · incidencia #{solicitud.id_solicitud_postventa} · {solicitud.tipo_solicitud === 'cambio' ? 'Cambio de prenda' : 'Reembolso'}</p><h2 className="mt-1 kl-type-section">{solicitud.motivo_solicitud}</h2></div><span className={`rounded-full px-3 py-1 font-narrow text-xs font-semibold ${colorResultado(solicitud)}`}>{nombreResultado(solicitud)}</span></div>
      <p className="mt-2 line-clamp-2 kl-type-secondary text-soft">{solicitud.historial?.at(-1)?.comentario || solicitud.descripcion_solicitud}</p>
      <Link to={`/pedidos/${pedido.id_pedido}?incidencia=${solicitud.id_solicitud_postventa}`} className="mt-3 inline-flex min-h-11 items-center border-b border-ink font-narrow text-xs font-semibold uppercase tracking-[0.08em] text-ink">Ver seguimiento →</Link>
    </article>)}
    {solicitudesPostventa.length > 0 && <section className="hidden">
      <div className="mb-4 flex flex-wrap items-end justify-between gap-2 border-b border-rule pb-3">
        <div><p className="mb-1 font-narrow text-[10px] font-semibold uppercase tracking-[0.14em] text-red">Postventa</p><h2 className="font-display text-[24px] leading-tight">Seguimiento de la incidencia</h2></div>
        <span className="kl-type-label font-semibold uppercase tracking-[0.1em] text-soft">{solicitudesPostventa.length} {solicitudesPostventa.length === 1 ? 'incidencia' : 'incidencias'}</span>
      </div>
      {solicitudesPostventa.map((solicitud) => {
        const estado = solicitud.estado_solicitud.replace(/_/g, ' ');
        const actualizaciones = new Map((solicitud.historial ?? []).map((avance) => [avance.estado_nuevo, avance]));
        const indice = solicitud.estado_solicitud === 'rechazada'
          ? 2
          : indiceEtapaPostventa(solicitud.tipo_solicitud, solicitud.estado_solicitud);
        return <article key={solicitud.id_solicitud_postventa} className="py-2 text-sm">
          <div className="flex flex-wrap items-start justify-between gap-3">
            <div><p className="font-narrow text-[10px] font-semibold uppercase tracking-[0.12em] text-soft">Incidencia #{solicitud.id_solicitud_postventa} · {solicitud.tipo_solicitud === 'cambio' ? 'Cambio de prenda' : 'Reembolso'}</p><p className="mt-1 font-display text-lg">{solicitud.motivo_solicitud}</p></div>
            <span className="border border-red/30 px-2.5 py-1 font-narrow text-[10px] font-semibold uppercase tracking-[0.08em] text-red">{estado.replace(/ /g, ' ')}</span>
          </div>
          <div className="mt-4 grid grid-cols-2 gap-3 md:grid-cols-4 xl:grid-cols-8">
            {etapasPostventa[solicitud.tipo_solicitud].map(([codigo, etapa], i) => {
              const avance = actualizaciones.get(codigo) ?? (codigo === 'aprobada' && solicitud.estado_solicitud === 'rechazada' ? actualizaciones.get('rechazada') : undefined);
              const completa = i < indice || (i === indice && solicitud.estado_solicitud === 'completada');
              const actual = i === indice && solicitud.estado_solicitud !== 'completada';
              return <div key={codigo} className={`min-h-[82px] border-t-2 pt-2.5 ${i <= indice ? 'border-red' : 'border-rule'}`}>
                <div className="flex items-start gap-2">
                  <span className={`flex h-5 w-5 shrink-0 items-center justify-center font-narrow text-[10px] font-semibold ${completa ? 'bg-ink text-paper' : actual ? 'bg-red text-white' : 'border border-rule text-soft'}`}>{completa ? '✓' : i + 1}</span>
                  <div className="min-w-0"><span className={`block text-[11px] font-semibold leading-tight ${i <= indice ? 'text-ink' : 'text-soft'}`}>{codigo === 'aprobada' && solicitud.estado_solicitud === 'rechazada' ? 'Rechazada' : etapa}</span><span className="mt-1 block text-[10px] leading-tight text-soft">{completa ? 'Completada' : actual ? 'Estado actual' : 'Pendiente'}</span></div>
                </div>
                {avance && <time className="mt-2 block pl-7 text-[10px] leading-tight text-soft">{fecha(avance.fecha_creacion)}</time>}
              </div>;
            })}
          </div>
          {solicitud.tipo_solicitud === 'cambio' && solicitud.estado_solicitud === 'cambio_en_reparto' && solicitud.cambios?.map((cambio) => cambio.codigo_confirmacion && <div key={cambio.id_cambio_postventa} className="mt-4 flex flex-wrap items-center justify-between gap-3 border-l-2 border-red bg-surface px-4 py-3"><span className="text-xs text-soft">Código del reemplazo{cambio.producto_reemplazo ? ` · ${cambio.producto_reemplazo} ${cambio.color_reemplazo ?? ''} ${cambio.talla_reemplazo ?? ''}` : ''}</span><span className="flex items-center gap-3"><strong className="font-narrow text-lg tracking-[0.12em] text-ink">{cambio.codigo_confirmacion}</strong><button type="button" className="border-b border-ink text-xs text-ink" onClick={() => void copiarCodigo(`cambio-${solicitud.id_solicitud_postventa}-${cambio.id_cambio_postventa}`, cambio.codigo_confirmacion!)}>Copiar</button></span></div>)}
          {solicitud.tipo_solicitud === 'reembolso' && <p className="mt-3 text-xs text-soft">{solicitud.reembolso?.estado_reembolso === 'completado' ? 'Importe reembolsado:' : 'Importe aprobado máximo:'} <strong className="text-ink">{solicitud.reembolso?.estado_reembolso === 'completado' && solicitud.reembolso.importe_reembolso != null ? money(Number(solicitud.reembolso.importe_reembolso)) : solicitud.importe_aprobado != null ? money(Number(solicitud.importe_aprobado)) : 'Pendiente de revisión'}</strong> · Medio: {[solicitud.metodo_pago, solicitud.marca_pago].filter(Boolean).join(' · ') || 'No disponible'}</p>}
          {solicitud.tipo_solicitud === 'reembolso' && (solicitud.estado_solicitud === 'completada' || solicitud.estado_solicitud === 'reembolso_realizado') && solicitud.estado_descriptivo === 'REEMBOLSO PROCESADO' && <p className="mt-3 border-l-2 border-red bg-red/5 px-3 py-2 text-xs leading-relaxed text-body">El reembolso quedó registrado en el sistema de Kloset. Los pagos son simulados; no se realizó una transferencia ni un abono real. La devolución efectiva depende de tu banco o entidad emisora. Plazo orientativo: 15 a 20 días hábiles, puede variar según la entidad financiera.</p>}
          {solicitud.estado_solicitud === 'rechazada' && <p className="mt-3 border-l-2 border-red pl-3 text-xs text-body">Motivo del rechazo: {solicitud.motivo_rechazo || 'No especificado'}</p>}
          <details className="mt-4 border-t border-rule pt-3 text-xs">
            <summary className="cursor-pointer font-narrow font-semibold uppercase tracking-[0.08em] text-ink">Ver productos e historial</summary>
            <div className="mt-3 space-y-3">
              <p className="leading-relaxed text-body">{solicitud.descripcion_solicitud}</p>
              <div className="space-y-2">{solicitud.items?.map((item) => <div key={item.id_item_postventa} className="border-l-2 border-rule pl-3 text-soft"><strong className="text-ink">{item.nombre_producto_compra}</strong> · {item.nombre_color_compra} · talla {item.talla_compra} · variante {item.sku_compra}</div>)}</div>
              {solicitud.evidencias && solicitud.evidencias.length > 0 && <div className="flex flex-wrap gap-3">{solicitud.evidencias.map((evidencia) => <button key={evidencia.id_evidencia_postventa} type="button" onClick={() => void verEvidencia(evidencia.id_evidencia_postventa)} className="flex h-16 w-16 items-center justify-center border border-rule bg-surface font-narrow text-xs font-semibold uppercase text-soft hover:border-red hover:text-red" aria-label="Ver evidencia de la incidencia">Ver</button>)}</div>}
              <div className="space-y-1">{solicitud.historial?.map((avance, i) => <p key={`${avance.fecha_creacion}-${i}`} className="text-soft">{avance.estado_nuevo.replace(/_/g, ' ')} · {fecha(avance.fecha_creacion)}{avance.comentario ? ` · ${avance.comentario}` : ''}</p>)}</div>
            </div>
          </details>
        </article>;
      })}
    </section>}
    {errorCopia && <p role="status" className="mb-4 kl-type-secondary text-red">No se pudo copiar el código. Puedes seleccionarlo y copiarlo manualmente.</p>}
    {['pagado','en_preparacion'].includes(pedido.estado_pedido ?? '') && <button type="button" onClick={() => void cancelar()} disabled={cancelando} className="mb-5 min-h-10 text-xs text-soft underline hover:text-red">{cancelando ? 'Cancelando…' : 'Cancelar pedido'}</button>}
    </div><aside className="space-y-3">
      <section className="border border-rule bg-paper p-4">
        <h2 className="mb-3 kl-type-label font-semibold uppercase tracking-[0.12em]">Tu pedido</h2>
        {items.map((it, i) => <div key={it.id_pedido_item ?? i} className="flex items-center gap-3 border-b border-rule py-3 last:border-0"><div className="flex h-[72px] w-[58px] shrink-0 items-center justify-center overflow-hidden bg-surface">{it.url_imagen ? <img src={it.url_imagen} alt="" className="h-full w-full object-cover" /> : <span className="kl-type-label text-center text-soft">Sin foto</span>}</div><div className="min-w-0 flex-1"><p className="kl-type-product">{it.nombre_producto}</p><p className="mt-1 kl-type-meta text-soft">{it.nombre_color} · Talla {it.talla_variante} · {it.cantidad_pedido_item} ud.</p></div><span className="shrink-0 kl-type-meta font-semibold">{money(Number(it.precio_unitario_pedido_item) * Number(it.cantidad_pedido_item))}</span></div>)}
        <div className="mt-2 flex justify-between border-t border-rule pt-2 kl-type-meta text-soft"><span>Subtotal</span><span>{money(Number(pedido.subtotal_pedido ?? pedido.total_pedido))}</span></div><div className="mt-1 flex justify-between kl-type-meta text-soft"><span>Envío</span><span className="text-green-700">Gratis</span></div><div className="mt-2 flex justify-between border-t border-ink pt-2 kl-type-section"><span>Total</span><span>{money(Number(pedido.total_pedido))}</span></div>
      </section>
      <ShipmentInfo pedido={pedido} />
      <aside className="border border-rule bg-paper p-4"><h2 className="kl-type-product">¿Necesitas ayuda?</h2><p className="mt-1 kl-type-meta text-soft">Si tienes alguna consulta sobre tu pedido, contacta con soporte.</p><Link to="/contacto" className="mt-3 inline-flex min-h-11 w-full items-center justify-center border border-ink px-3 font-narrow text-xs font-semibold uppercase">Contactar soporte</Link><Link to="/catalogo" className="mt-2 inline-flex min-h-11 w-full items-center justify-center bg-ink px-3 font-narrow text-xs font-semibold uppercase text-paper">Seguir comprando</Link></aside>
    </aside></div>
    </>}
    {nuevo && <><section className="mt-5">
      <h2 className="border-b border-ink pb-2 kl-type-label font-semibold uppercase tracking-[0.1em]">Productos del pedido ({items.reduce((n, it) => n + (it.cantidad_pedido_item ?? 1), 0)})</h2>
      {items.map((it, i) => <div key={i} className="flex items-center gap-4 border-b border-rule py-3">
        <div className="flex h-16 w-16 shrink-0 items-center justify-center bg-surface">{it.url_imagen ? <img src={it.url_imagen} alt={it.nombre_producto ?? ''} className="h-full w-full object-cover" /> : <span className="kl-type-label text-center text-soft">Sin foto</span>}</div>
        <div className="min-w-0 flex-1"><div className="font-display text-base">{it.nombre_producto}</div><p className="text-xs text-soft">Talla {it.talla_variante} · corte {it.corte_variante} · x{it.cantidad_pedido_item}</p></div>
        <div className="shrink-0 text-right"><div className="font-display text-base">{money(Number(it.precio_unitario_pedido_item) * Number(it.cantidad_pedido_item))}</div><span className="text-xs text-soft">x{it.cantidad_pedido_item}</span></div>
      </div>)}
    </section>
    <section className="mt-5">
      <h2 className="border-b border-ink pb-2 kl-type-label font-semibold uppercase tracking-[0.1em]">Resumen de pago</h2>
      <div className="flex justify-between border-b border-rule py-2 text-sm"><span>Subtotal ({items.reduce((n, it) => n + (it.cantidad_pedido_item ?? 1), 0)} productos)</span><span>{money(Number(pedido.subtotal_pedido ?? pedido.total_pedido))}</span></div>
      <div className="flex justify-between border-b border-rule py-2 text-sm"><span>Costo de envío</span><span className="text-green-700">Gratis</span></div>
      <div className="flex justify-between py-3 font-display text-lg font-semibold"><span>Total</span><span>{money(Number(pedido.total_pedido))}</span></div>
    </section>
    <div className="mt-8 flex flex-wrap justify-center gap-3"><Link to="/cuenta?tab=pedidos" className="inline-flex min-h-12 items-center justify-center border border-ink px-8 font-narrow text-xs font-semibold uppercase">Ver mis pedidos</Link><Link to="/catalogo" className="inline-flex min-h-12 items-center justify-center bg-ink px-8 font-narrow text-xs font-semibold uppercase text-paper">Seguir comprando</Link></div></>}
    {!nuevo && seguimientoId > 0 && <>
      <div className="mb-5 flex flex-wrap items-center gap-2 font-narrow text-xs uppercase tracking-[0.08em] text-soft"><Link to="/cuenta?tab=pedidos">Mis pedidos</Link><span>/</span><Link to={`/pedidos/${pedido.id_pedido}`}>{pedido.ref}</Link></div>
      {cargandoPostventa ? <p className="py-8 text-sm text-soft">Cargando seguimiento…</p> : solicitudSeleccionada ? (() => {
        const solicitud = solicitudSeleccionada;
        const actualizaciones = new Map((solicitud.historial ?? []).map((avance) => [avance.estado_nuevo, avance]));
        const indice = solicitud.estado_solicitud === 'rechazada' ? 2 : indiceEtapaPostventa(solicitud.tipo_solicitud, solicitud.estado_solicitud);
        return <>
          <header className="mb-5"><p className="kl-type-label font-semibold uppercase tracking-[0.12em] text-red">Postventa</p><h1 className="mt-1 kl-type-page">Seguimiento de la incidencia</h1></header>
          <article className="border border-rule bg-paper p-4 sm:p-5">
            <div className="flex flex-wrap items-start justify-between gap-4 border-b border-rule pb-4"><div><p className="kl-type-label font-semibold uppercase tracking-[0.08em] text-soft">Incidencia #{solicitud.id_solicitud_postventa} · {solicitud.tipo_solicitud === 'cambio' ? 'Cambio de prenda' : 'Reembolso'}</p><h2 className="mt-1 kl-type-section">{solicitud.motivo_solicitud}</h2></div><span className={`rounded-full px-3 py-1.5 font-narrow text-xs font-semibold ${colorResultado(solicitud)}`}>{nombreResultado(solicitud)}</span></div>
            <div className="grid gap-5 pt-4 md:grid-cols-[minmax(0,.85fr)_minmax(0,1.15fr)]">
              <section><h3 className="mb-3 kl-type-label font-semibold uppercase tracking-[0.12em]">Historial</h3><ol className="relative ml-1 border-l border-rule pl-4">
                {etapasPostventa[solicitud.tipo_solicitud].map(([codigo, etapa], index) => {
                  const avance = actualizaciones.get(codigo) ?? (codigo === 'aprobada' && solicitud.estado_solicitud === 'rechazada' ? actualizaciones.get('rechazada') : undefined);
                  const completa = index < indice || (index === indice && solicitud.estado_solicitud === 'completada');
                  const actual = index === indice && solicitud.estado_solicitud !== 'completada';
                  return <li key={codigo} className="relative pb-4 last:pb-0"><span className={`absolute -left-[21px] top-1 h-3 w-3 rounded-full border-2 ${actual ? 'border-red bg-red ring-4 ring-red/10' : completa ? 'border-ink bg-ink' : 'border-rule bg-paper'}`} /><p className={`kl-type-secondary font-semibold ${index <= indice ? 'text-ink' : 'text-soft'}`}>{codigo === 'aprobada' && solicitud.estado_solicitud === 'rechazada' ? 'Incidencia rechazada' : etapa}</p><p className="mt-0.5 kl-type-meta text-soft">{avance ? fecha(avance.fecha_creacion) : actual ? 'Estado actual' : completa ? 'Completada' : 'Pendiente'}</p>{avance?.comentario && <p className="mt-1 kl-type-secondary text-soft">{avance.comentario}</p>}</li>;
                })}
              </ol></section>
              <section><h3 className="mb-3 kl-type-label font-semibold uppercase tracking-[0.12em]">{solicitud.tipo_solicitud === 'cambio' ? 'Detalle del cambio' : 'Detalle del reembolso'}</h3><p className="mb-3 bg-surface px-3 py-2 kl-type-secondary text-body">{solicitud.descripcion_solicitud}</p>{solicitud.tipo_solicitud === 'reembolso' && (solicitud.estado_solicitud === 'completada' || solicitud.estado_solicitud === 'reembolso_realizado') && solicitud.estado_descriptivo === 'REEMBOLSO PROCESADO' && <p className="mb-3 border-l-2 border-red bg-red/5 px-3 py-2 kl-type-secondary text-body">El reembolso quedó registrado en el sistema de Kloset. Los pagos son simulados; no se realizó una transferencia ni un abono real. La devolución efectiva depende de tu banco o entidad emisora. Plazo orientativo: 15 a 20 días hábiles, puede variar según la entidad financiera.</p>}{solicitud.tipo_solicitud === 'reembolso' && <p className="mb-3 kl-type-meta text-soft">{solicitud.reembolso?.estado_reembolso === 'completado' ? 'Importe reembolsado:' : 'Importe aprobado máximo:'} <strong className="text-ink">{solicitud.reembolso?.estado_reembolso === 'completado' && solicitud.reembolso.importe_reembolso != null ? money(Number(solicitud.reembolso.importe_reembolso)) : solicitud.importe_aprobado != null ? money(Number(solicitud.importe_aprobado)) : 'Pendiente de revisión'}</strong> · Medio: {[solicitud.metodo_pago, solicitud.marca_pago].filter(Boolean).join(' · ') || 'No disponible'}</p>}<div className="space-y-2">
                {solicitud.items?.map((item) => {
                  const imagenOriginal = items.find((pedidoItem) => pedidoItem.id_pedido_item === item.id_pedido_item)?.url_imagen;
                  return <div key={item.id_item_postventa} className="flex items-center gap-3 border-b border-rule pb-3"><div className="flex h-[80px] w-[64px] shrink-0 items-center justify-center overflow-hidden border border-rule bg-surface">{imagenOriginal ? <img src={imagenOriginal} alt={item.nombre_producto_compra} className="h-full w-full object-cover" /> : <span className="kl-type-label text-center text-soft">Sin foto</span>}</div><div className="min-w-0"><p className="kl-type-product">{item.nombre_producto_compra}</p><p className="kl-type-meta text-soft">Original · {item.nombre_color_compra} · Talla {item.talla_compra} · {item.sku_compra}</p>{solicitud.tipo_solicitud === 'reembolso' && item.cantidad_reembolsada != null && <p className="mt-1 kl-type-meta text-soft">Reembolsadas: {item.cantidad_reembolsada} unidades · {item.importe_reembolsado != null ? money(Number(item.importe_reembolsado)) : 'Importe pendiente'}</p>}</div></div>;
                })}
                {solicitud.cambios?.map((cambio) => <div key={cambio.id_cambio_postventa} className="flex items-center gap-3 border-b border-rule pb-3"><div className="flex h-[80px] w-[64px] shrink-0 items-center justify-center border border-rule bg-surface"><span className="kl-type-label text-center text-soft">Sin foto</span></div><div className="min-w-0"><p className="kl-type-product">{cambio.producto_reemplazo || 'Producto de reemplazo'}</p><p className="kl-type-meta text-soft">Reemplazo · {cambio.color_reemplazo} · Talla {cambio.talla_reemplazo} · {cambio.sku_reemplazo}</p></div></div>)}
              </div>              {solicitud.estado_solicitud === 'rechazada' && <p className="mt-3 border-l-2 border-red pl-3 kl-type-secondary text-body">Resolución: {solicitud.motivo_rechazo || solicitud.historial?.find((avance) => avance.estado_nuevo === 'rechazada')?.comentario || 'Solicitud rechazada.'}</p>}{solicitud.estado_solicitud === 'cambio_en_reparto' && solicitud.cambios?.map((cambio) => cambio.codigo_confirmacion && <div key={cambio.id_cambio_postventa} className="mt-4 border-l-2 border-red bg-surface px-3 py-3"><p className="kl-type-label font-semibold uppercase tracking-[0.1em] text-soft">Código para recibir el reemplazo</p><div className="mt-1 flex items-center justify-between gap-3"><strong className="font-narrow text-lg tracking-[0.12em] text-ink">{cambio.codigo_confirmacion}</strong><button type="button" onClick={() => void copiarCodigo(`reemplazo-${solicitud.id_solicitud_postventa}-${cambio.id_cambio_postventa}`, cambio.codigo_confirmacion!)} className="border-b border-ink font-narrow text-xs font-semibold uppercase text-ink">Copiar</button></div>{cambio.producto_reemplazo && <p className="mt-1 kl-type-meta text-soft">{cambio.producto_reemplazo} · {cambio.color_reemplazo} · Talla {cambio.talla_reemplazo}</p>}</div>)}<Link to="/contacto" className="mt-4 inline-flex min-h-11 items-center border border-ink px-4 font-narrow text-xs font-semibold uppercase">Contactar soporte</Link></section>
            </div>
          </article>
          <div className="mt-4 flex justify-end"><Link to={`/pedidos/${pedido.id_pedido}`} className="min-h-11 inline-flex items-center font-narrow text-xs font-semibold uppercase tracking-[0.08em] text-soft">← Volver al pedido</Link></div>
        </>;
      })() : <div className="border border-rule bg-paper px-4 py-8 text-center"><p className="kl-type-product">No encontramos esa incidencia</p><Link to={`/pedidos/${pedido.id_pedido}`} className="mt-3 inline-flex min-h-11 items-center border border-ink px-4 font-narrow text-xs font-semibold uppercase">Volver al pedido</Link></div>}
    </>}
  </div>;
}
