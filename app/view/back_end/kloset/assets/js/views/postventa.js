(function () {
  const panel = document.getElementById('detalle-postventa');
  if (!panel) return;
  const esc = (v) => Kloset.escapeHtml(v ?? '—');
  const money = (v) => 'S/ ' + Number(v || 0).toFixed(2);
  let actual = null;
  const resumen = document.getElementById('post-resumen');
  const items = document.getElementById('post-items');
  const distribucionReembolso = document.getElementById('post-reembolso-distribucion');
  const evidencias = document.getElementById('post-evidencias');
  const historial = document.getElementById('post-historial');
  const estado = document.getElementById('post-estado');
  const comentario = document.getElementById('post-comentario');
  const codigosReemplazo = document.getElementById('post-codigos-reemplazo');
  const error = document.getElementById('form-post-error');
  const reemplazos = document.getElementById('post-reemplazos');
  const cambiarSolucion = document.getElementById('post-cambiar-solucion');

  function aplicarFiltros() {
    const texto = (document.getElementById('post-buscar')?.value || '').trim().toLowerCase();
    const desde = document.getElementById('post-desde')?.value || '';
    const hasta = document.getElementById('post-hasta')?.value || '';
    const estadoFiltro = document.querySelector('#filtros-postventa .kl-filter.active[data-filtro]')?.dataset.filtro || '';
    const tipoFiltro = document.querySelector('#filtros-postventa .kl-filter.active[data-filtro-tipo]')?.dataset.filtroTipo || '';
    let total = 0;
    document.querySelectorAll('#filtros-postventa').length;
    document.querySelectorAll('.kl-grid-row[data-id]').forEach((fila) => {
      const coincide = (!texto || fila.dataset.buscar.includes(texto))
        && (!desde || fila.dataset.fecha >= desde)
        && (!hasta || fila.dataset.fecha <= hasta)
        && (!estadoFiltro || fila.dataset.estado === estadoFiltro)
        && (!tipoFiltro || fila.dataset.tipo === tipoFiltro);
      fila.hidden = !coincide;
      if (coincide) total++;
    });
    const contador = document.getElementById('kl-rowcount');
    if (contador) contador.textContent = total;
  }

  function kv(k, v) { return '<dl class="kl-order-kv"><dt>' + esc(k) + '</dt><dd>' + esc(v) + '</dd></dl>'; }
  function estadoDescriptivoHistorico(tipo, estado) {
    if (estado === 'rechazada') return 'Incidencia rechazada';
    if (tipo === 'cambio') {
      return {
        pendiente_revision: 'Incidencia registrada', en_revision: 'En revisión', aprobada: 'Cambio aprobado',
        cambio_en_preparacion: 'Cambio en preparación', cambio_enviado: 'Reemplazo enviado',
        cambio_en_reparto: 'Reemplazo en reparto', completada: actual.estado_descriptivo || 'Entrega pendiente de confirmación'
      }[estado] || estado.replace(/_/g, ' ');
    }
    if (tipo === 'reembolso') {
      return {
        pendiente_revision: 'Incidencia registrada', en_revision: 'En revisión', aprobada: 'Reembolso aprobado',
        reembolso_en_proceso: 'Reembolso en proceso', reembolso_realizado: actual.estado_descriptivo || 'Reembolso realizado',
        completada: actual.estado_descriptivo || 'Reembolso pendiente de confirmación'
      }[estado] || estado.replace(/_/g, ' ');
    }
    return estado.replace(/_/g, ' ');
  }
  function render(data) {
    actual = data.solicitud;
    document.getElementById('post-kicker').textContent = 'solicitud #' + actual.id_solicitud_postventa;
    document.getElementById('post-titulo').textContent = actual.codigo_pedido || 'Solicitud postventa';
    resumen.innerHTML = kv('Cliente', actual.cliente) + kv('Correo', actual.correo) + kv('Tipo', actual.tipo_solicitud === 'reembolso' ? 'Reembolso' : 'Cambio de prenda') + kv('Estado', actual.estado_descriptivo || estadoDescriptivoHistorico(actual.tipo_solicitud, actual.estado_solicitud)) + kv('Motivo', actual.motivo_solicitud) + kv('Descripción', actual.descripcion_solicitud) + (actual.importe_aprobado ? kv('Importe aprobado máximo', money(actual.importe_aprobado)) : '') + (data.reembolso?.importe_reembolso != null ? kv(data.reembolso.estado_reembolso === 'completado' ? 'Importe reembolsado (simulado)' : 'Importe aprobado máximo', money(data.reembolso.importe_reembolso)) : '');
    const capturarReembolso = actual.tipo_solicitud === 'reembolso'
      && ['pendiente_revision', 'en_revision', 'aprobada'].includes(actual.estado_solicitud);
    items.innerHTML = (data.items || []).map((it) => {
      const lista = (data.opciones_reemplazo?.[it.id_item_postventa] || []).map((v) => '<option value="' + v.id_variante + '">' + esc(v.nombre_color + ' · ' + v.talla_variante + ' · ' + v.corte_variante + ' · ' + v.sku_variante) + ' · stock ' + v.stock_variante + '</option>').join('');
      const selector = actual.tipo_solicitud === 'cambio' && actual.estado_solicitud === 'en_revision'
        ? '<label class="kl-kicker" style="display:block;margin-top:8px;">Variante de reemplazo<select class="kl-field post-reemplazo" data-item="' + it.id_item_postventa + '"><option value="">Selecciona una variante</option>' + lista + '</select></label>'
        : '';
      const importeCapturado = it.importe_reembolsado != null ? money(it.importe_reembolsado) : 'Pendiente';
      const resumenReembolso = actual.tipo_solicitud === 'reembolso' && !capturarReembolso
        ? '<small>Reembolso: ' + esc(it.cantidad_reembolsada ?? 'Pendiente') + ' unidades · ' + esc(importeCapturado) + '</small>'
        : '';
      return '<div class="kl-listrow"><div><b>' + esc(it.nombre_producto_compra) + '</b><small>' + esc(it.nombre_color_compra) + ' · talla ' + esc(it.talla_compra) + ' · corte ' + esc(it.corte_compra) + ' · variante original ' + esc(it.sku_compra) + ' · cantidad solicitada ' + esc(it.cantidad) + '</small>' + selector + resumenReembolso + '</div><strong>' + money(it.importe_item) + '</strong></div>';
    }).join('') || '<p class="kl-fg-soft">Sin productos.</p>';
    distribucionReembolso.innerHTML = capturarReembolso
      ? '<p class="kl-fg-soft" style="margin:10px 0 6px;">Las unidades corresponden a lo solicitado por el cliente. El importe se calcula con el precio unitario registrado en el pedido; ambos valores son de solo lectura.</p>' +
        (data.items || []).map((it) => '<div class="kl-listrow"><div><b>' + esc(it.nombre_producto_compra) + '</b><small>Solicitadas: ' + esc(it.cantidad_reembolso_calculada) + ' unidades · importe calculado</small></div><label class="kl-kicker">Unidades<input class="kl-field" type="text" value="' + esc(it.cantidad_reembolso_calculada) + '" readonly aria-readonly="true"></label><label class="kl-kicker">Importe S/<input class="kl-field" type="text" value="' + esc(it.importe_reembolso_calculado) + '" readonly aria-readonly="true"></label></div>').join('')
      : '';
    evidencias.innerHTML = (data.evidencias || []).map((ev) => '<a href="' + esc(URL_ADMIN + 'evidencia_postventa.php?id=' + ev.id_evidencia_postventa) + '" target="_blank" rel="noreferrer" class="kl-listrow"><span>Adjunto · ' + esc(ev.tipo_mime_evidencia) + '</span><span>Ver evidencia ↗</span></a>').join('') || '<p class="kl-fg-soft">No adjuntó pruebas.</p>';
    historial.innerHTML = (data.historial || []).map((h) => '<div style="padding:8px 0;border-bottom:1px solid var(--rule);"><b>' + esc(estadoDescriptivoHistorico(actual.tipo_solicitud, h.estado_nuevo || '')) + '</b><small class="kl-fg-soft"> · ' + esc(h.fecha_creacion) + '</small><div>' + esc(h.comentario) + '</div></div>').join('') || '<p class="kl-fg-soft">Sin historial.</p>';
    const etiquetasEstado = {
      en_revision: 'En revisión', aprobada: 'Aprobar', rechazada: 'Rechazar',
      cambio_en_preparacion: 'Cambio en preparación', cambio_enviado: 'Cambio enviado',
      cambio_en_reparto: 'Cambio en reparto', completada: actual.tipo_solicitud === 'cambio' ? 'Confirmar entrega y completar' : 'Completar incidencia',
      reembolso_en_proceso: 'Reembolso en proceso', reembolso_realizado: 'Reembolso realizado',
    };
    const opciones = (data.acciones_permitidas || []).map((value) => [value, etiquetasEstado[value] || value.replace(/_/g, ' ')]);
    estado.innerHTML = opciones.length
      ? opciones.map(([value, text]) => '<option value="' + esc(value) + '">' + esc(text) + '</option>').join('')
      : '<option value="" selected disabled>Sin acciones disponibles · estado: ' + esc(actual.estado_solicitud.replace(/_/g, ' ')) + '</option>';
    estado.disabled = opciones.length === 0;
    codigosReemplazo.hidden = actual.tipo_solicitud !== 'cambio' || actual.estado_solicitud !== 'cambio_en_reparto';
    codigosReemplazo.innerHTML = codigosReemplazo.hidden ? '' : (data.cambios || []).map((cambio) =>
      '<label class="kl-kicker" style="display:block;margin-bottom:8px;">Código del reemplazo · ' + esc([cambio.producto_reemplazo, cambio.color_reemplazo, cambio.talla_reemplazo, cambio.corte_reemplazo, cambio.sku_reemplazo].filter(Boolean).join(' · ')) +
      '<input class="kl-field post-codigo-reemplazo" data-cambio="' + esc(cambio.id_cambio_postventa) + '" inputmode="numeric" pattern="[0-9]{8}" maxlength="8" autocomplete="one-time-code" placeholder="Código de 8 dígitos"></label>'
    ).join('') || '<p class="kl-form-error">No hay reemplazos registrados para validar.</p>';
    document.getElementById('post-acciones').hidden = ['completada', 'rechazada'].includes(actual.estado_solicitud);
    cambiarSolucion.hidden = actual.tipo_solicitud !== 'cambio' || !['aprobada', 'cambio_en_preparacion'].includes(actual.estado_solicitud);
    Kloset.abrirDetalle('detalle-postventa');
  }
  async function cargar(id) {
    const res = await Kloset.ajax('Postventa', 'detalle', { id });
    if (res.status !== 'success') return Kloset.toast(res.message || 'No se pudo cargar la solicitud', 'error');
    render(res);
    Kloset.marcarFila(id);
  }
  Kloset.tabla({ onSelect: (id) => cargar(id) });
  const solicitudEnlace = new URLSearchParams(window.location.search).get('solicitud');
  if (solicitudEnlace && /^[0-9]+$/.test(solicitudEnlace)) cargar(solicitudEnlace);
  document.querySelectorAll('#filtros-postventa .kl-filter').forEach((btn) => btn.addEventListener('click', () => {
    if (btn.dataset.filtro !== undefined) {
      document.querySelectorAll('#filtros-postventa .kl-filter[data-filtro]').forEach((otro) => {
        otro.classList.toggle('active', otro === btn);
      });
    }
    if (btn.dataset.filtroTipo !== undefined) {
      const estabaActivo = btn.classList.contains('active');
      document.querySelectorAll('#filtros-postventa .kl-filter[data-filtro-tipo]').forEach((otro) => {
        otro.classList.toggle('active', !estabaActivo && otro === btn);
      });
    }
    aplicarFiltros();
  }));
  ['post-buscar', 'post-desde', 'post-hasta'].forEach((id) => document.getElementById(id)?.addEventListener('input', aplicarFiltros));
  document.querySelectorAll('[data-cerrar-detalle]').forEach((btn) => btn.addEventListener('click', () => Kloset.cerrarDetalle('detalle-postventa')));
  document.getElementById('post-guardar').addEventListener('click', async () => {
    error.hidden = true;
    if (!estado.value) { error.textContent = 'No hay una acción permitida para este estado'; error.hidden = false; return; }
    if (estado.value === 'rechazada' && comentario.value.trim().length < 10) {
      error.textContent = 'Indica obligatoriamente el motivo del rechazo'; error.hidden = false; return;
    }
    const codigos = {};
    document.querySelectorAll('.post-codigo-reemplazo').forEach((input) => { codigos[input.dataset.cambio] = input.value.trim(); });
    if (estado.value === 'completada' && actual.tipo_solicitud === 'cambio' && Object.values(codigos).some((codigo) => !/^[0-9]{8}$/.test(codigo))) {
      error.textContent = 'Introduce el código de 8 dígitos de cada producto de reemplazo'; error.hidden = false; return;
    }
    const reemplazosSeleccionados = {};
    document.querySelectorAll('.post-reemplazo').forEach((select) => { reemplazosSeleccionados[select.dataset.item] = select.value; });
    const res = await Kloset.ajax('Postventa', 'cambiarEstado', { id: actual.id_solicitud_postventa, estado: estado.value, comentario: comentario.value, motivo_rechazo: comentario.value, codigos_reemplazo: JSON.stringify(codigos), reemplazos: JSON.stringify(reemplazosSeleccionados) });
    if (res.status !== 'success') { error.textContent = res.message || 'No se pudo actualizar'; error.hidden = false; return; }
    if (res.correo_enviado === false) {
      Kloset.toast(res.message, 'warning');
      await cargar(actual.id_solicitud_postventa);
      return;
    }
    Kloset.toast(res.message || 'Solicitud actualizada', 'ok');
    window.location.reload();
  });
  cambiarSolucion.addEventListener('click', async () => {
    const motivo = window.prompt('Motivo del cambio de solución a reembolso:') || '';
    if (motivo.trim().length < 10) return Kloset.toast('Indica un motivo de al menos 10 caracteres', 'error');
    const res = await Kloset.ajax('Postventa', 'cambiarSolucion', { id: actual.id_solicitud_postventa, motivo: motivo.trim() });
    if (res.status !== 'success') return Kloset.toast(res.message || 'No se pudo cambiar la solución', 'error');
    Kloset.toast(res.message, 'ok'); window.location.reload();
  });
})();
