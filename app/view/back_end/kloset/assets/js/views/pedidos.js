(function () {
  const PANEL = 'detalle-pedido';
  const panel = document.getElementById(PANEL);
  if (!panel) return;

  const SIGUIENTES = {
    pagado: ['en_preparacion'],
    en_preparacion: ['enviado'],
    enviado: ['en_reparto'],
    en_reparto: ['entregado', 'cancelado'],
  };
  const esc = (value) => String(value ?? '').replace(/[&<>"']/g, (char) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[char]));
  const label = (e) => e.replace(/_/g, ' ');
  const money = (n) => 'S/ ' + Number(n).toFixed(2);
  const estadoClase = (e) => (e === 'entregado' ? 'kl-fg-ok' : e === 'reembolsado' ? 'kl-fg-warn' : e === 'cancelado' ? 'kl-fg-red' : '');

  const titulo = document.getElementById('ped-titulo');
  const kicker = document.getElementById('ped-kicker');
  const resumen = document.getElementById('ped-resumen');
  const itemsBox = document.getElementById('ped-items');
  const estadosBox = document.getElementById('ped-estados');
  const historialBox = document.getElementById('ped-historial');
  const postventaPanel = document.getElementById('ped-postventa');
  const postventaInfo = document.getElementById('ped-postventa-info');
  const comentario = document.getElementById('ped-comentario');
  const btnGuardar = document.getElementById('ped-guardar');
  const formularioEstado = document.getElementById('ped-formulario-estado');
  const bloqueCodigo = document.getElementById('ped-codigo-bloque');
  const etiquetaCodigo = document.getElementById('ped-codigo-etiqueta');
  const entradaCodigo = document.getElementById('ped-codigo');
  const logistica = document.getElementById('ped-logistica');

  let idActual = null;
  let codigoActual = '';
  let estadoElegido = null;
  let estadoRegistrado = null;
  let incidenciaActiva = false;
  let incidenciaCompletada = false;
  let incidenciaActual = null;

  function kv(clave, valor, clase = '') {
    return (
      '<dl class="kl-order-kv"><dt>' + clave + '</dt>' +
      '<dd class="' + clase + '">' + valor + '</dd></dl>'
    );
  }

  function grupo(tituloGrupo, contenido, clase = '') {
    return '<section class="kl-order-card ' + clase + '"><h3>' + tituloGrupo + '</h3>' + contenido + '</section>';
  }

  function pintarEstados(seleccionado = null) {
    const seleccionAnterior = estadoElegido;
    estadoElegido = seleccionado;
    const entregaParcialPermitida = estadoRegistrado === 'en_reparto'
      && incidenciaCompletada
      && incidenciaActual?.tipo_solicitud === 'reembolso'
      && incidenciaActual.reembolso_confirmado === true
      && incidenciaActual.tipo_reembolso === 'parcial';
    const opciones = (SIGUIENTES[estadoRegistrado] || []).filter((estado) =>
      (!incidenciaActiva && !incidenciaCompletada)
      || (estado === 'entregado' && entregaParcialPermitida)
    );
    estadosBox.innerHTML = opciones.map((e) => {
      const cur = e === seleccionado;
      return (
        '<button type="button" class="kl-btn' + (cur ? '' : ' kl-btn--ghost') + '" style="font-size:11.5px; min-height:40px;" data-estado="' + e + '"' +
        '>' + label(e) + '</button>'
      );
    }).join('');
    const requiereCodigo = seleccionado === 'entregado' || seleccionado === 'cancelado';
    formularioEstado.hidden = opciones.length === 0;
    logistica.hidden = seleccionado !== 'enviado';
    bloqueCodigo.hidden = !requiereCodigo;
    entradaCodigo.required = requiereCodigo;
    etiquetaCodigo.textContent = seleccionado === 'cancelado'
      ? 'Código de cancelación proporcionado por el cliente *'
      : 'Código de confirmación proporcionado por el cliente *';
    if (!requiereCodigo || seleccionAnterior !== seleccionado) entradaCodigo.value = '';
    btnGuardar.disabled = !seleccionado;
  }

  async function cargar(id) {
    const res = await Kloset.ajax('PedidosAdmin', 'getById', { id: id });
    if (res.status !== 'success') {
      Kloset.toast(res.message || 'No se pudo cargar el pedido', 'error');
      return;
    }
    idActual = id;
    const p = res.pedido;
    incidenciaActual = res.incidencia
      ? {
        ...res.incidencia,
        reembolso_confirmado: Number(p.reembolso_confirmado) === 1,
        tipo_reembolso: p.tipo_reembolso,
      }
      : null;
    incidenciaActiva = Boolean(incidenciaActual && ['pendiente_revision','en_revision','aprobada','cambio_en_preparacion','cambio_enviado','cambio_en_reparto','reembolso_en_proceso','reembolso_realizado'].includes(incidenciaActual.estado_solicitud));
    incidenciaCompletada = Boolean(incidenciaActual && incidenciaActual.estado_solicitud === 'completada');
    codigoActual = p.codigo_pedido || `pedido #${p.id_pedido}`;

    kicker.textContent = 'pedidos · id interno ' + p.id_pedido;
    titulo.textContent = p.cliente;

    const direccion = [p.direccion_envio_cliente, p.ciudad_envio_cliente, 'Lima']
      .filter(Boolean)
      .map(esc)
      .join(', ');
    const direccionCompleta = direccion + (p.referencia_envio_cliente
      ? '<span class="kl-order-note">Referencia: ' + esc(p.referencia_envio_cliente) + '</span>'
      : '');
    const estadoPagoClase = p.estado_pago === 'aprobado' ? 'kl-fg-ok' : p.estado_pago === 'reembolsado'
      ? 'kl-fg-soft'
      : p.estado_pago === 'rechazado' ? 'kl-fg-red' : 'kl-fg-warn';
    resumen.innerHTML = [
      grupo('Pedido', kv('Código visible', '<strong class="kl-order-code">' + esc(p.codigo_pedido || 'Pendiente') + '</strong>') + kv('ID interno', esc(p.id_pedido))),
      grupo('Cliente', kv('Nombre', esc(p.cliente)) + kv('Correo electrónico', esc(p.correo)) + kv('Fecha de creación', esc(p.fecha_creacion))),
      grupo('Estado y entrega', kv('Estado actual', '<span class="kl-order-status ' + estadoClase(p.estado_pedido) + '">' + esc(label(p.estado_pedido)) + '</span>') +
        kv('Dirección de entrega', direccionCompleta) +
        kv('Fecha estimada', esc(p.entrega_estimada_pedido || 'Por confirmar')) +
        kv('Transportista', esc(p.transportista_pedido || 'Por registrar'))),
      grupo('Pago y totales', kv('Información del pago', esc([p.metodo_pago, p.marca_pago].filter(Boolean).join(' · ') || '—')) +
        kv('Estado del pago', '<span class="' + estadoPagoClase + '">' + esc(p.estado_pago || 'No disponible') + '</span>') +
        kv('Transacción', '<span class="kl-order-transaction">' + esc(p.id_transaccion_pasarela_pago || '—') + '</span>') +
        kv('Subtotal', money(p.subtotal_pedido)) +
        kv('Total', '<strong class="kl-order-total">' + money(p.total_pedido) + '</strong>')),
    ].join('');

    postventaPanel.hidden = !incidenciaActual;
    if (incidenciaActual) {
      const estadoPostventa = incidenciaActual.estado_solicitud || 'Estado no disponible';
      const resultado = incidenciaActual.resultado_postventa || 'INCIDENCIA EN PROCESO';
      const resultadoFinal = ['REEMPLAZO ENTREGADO', 'REEMBOLSO PROCESADO', 'INCIDENCIA RECHAZADA'].includes(resultado);
      const mensaje = resultado === 'REEMPLAZO ENTREGADO'
        ? 'El producto de reemplazo fue entregado correctamente. El pedido conserva su estado e historial original.'
        : resultado === 'REEMBOLSO PROCESADO'
          ? 'El reembolso quedó registrado en el sistema de Kloset. Los pagos son simulados; la devolución efectiva depende del banco o la entidad emisora.'
          : resultado === 'INCIDENCIA RECHAZADA'
            ? 'Esta solicitud de incidencia fue rechazada. Consulta el detalle para revisar la resolución administrativa.'
            : 'Este pedido tiene una incidencia en proceso. Las acciones de entrega y cancelación del pedido original están bloqueadas mientras se gestiona la solución.';
      const resultadoClase = ['REEMPLAZO ENTREGADO', 'REEMBOLSO PROCESADO'].includes(resultado)
        ? 'is-success'
        : resultado === 'INCIDENCIA RECHAZADA' ? 'is-rejected' : '';
      const historialPostventa = (incidenciaActual.historial || []).map((h) =>
        '<div style="padding:8px 0;border-bottom:1px solid var(--rule);">' +
        '<div style="display:flex;justify-content:space-between;gap:10px;">' +
        '<span class="kl-mono">' + (h.estado_anterior ? esc(label(h.estado_anterior)) + ' → ' : '') + esc(label(h.estado_nuevo || '')) + '</span>' +
        '<span class="kl-fg-soft" style="font-size:10.5px;white-space:nowrap;">' + esc(h.fecha_creacion || '') + '</span>' +
        '</div><div style="margin-top:4px;font-size:12px;color:var(--body);">' + esc(h.comentario || '—') + (h.autor ? ' · ' + esc(h.autor) : '') + '</div></div>'
      ).join('') || '<p class="kl-fg-soft" style="font-size:12px;">Sin movimientos de postventa.</p>';
      const accion = incidenciaActual.estado_solicitud === 'rechazada' || resultadoFinal
        ? 'Consultar resolución'
        : incidenciaActual.estado_solicitud === 'cambio_en_reparto' || incidenciaActual.estado_solicitud === 'reembolso_en_proceso'
          ? 'Ver seguimiento'
          : 'Ver incidencia';
      const postventaUrl = panel.dataset.postventaUrl + '?solicitud=' + encodeURIComponent(incidenciaActual.id_solicitud_postventa);
      postventaInfo.innerHTML =
        '<div class="kl-order-alert ' + resultadoClase + '">' + esc(mensaje) + '</div>' +
        grupo('Solicitud #' + esc(incidenciaActual.id_solicitud_postventa),
          kv('Tipo de solución', esc(incidenciaActual.tipo_solicitud === 'cambio' ? 'CAMBIO' : 'REEMBOLSO')) +
          kv('Estado actual', '<span class="kl-order-status">' + esc(label(estadoPostventa)) + '</span>') +
          kv('Resultado postventa', '<strong>' + esc(resultado) + '</strong>') +
          '<div class="kl-order-history"><h4>Historial de postventa</h4>' + historialPostventa + '</div>' +
          '<a class="kl-btn kl-btn--ghost kl-order-postventa-link" href="' + esc(postventaUrl) + '">' + esc(accion) + '</a>');
    } else {
      postventaInfo.innerHTML = '';
    }

    const resItems = res.items || [];
    itemsBox.innerHTML = resItems
      .map((it) => {
        const cantidad = Number(it.cantidad_pedido_item);
        const precio = Number(it.precio_unitario_pedido_item);
        return (
          '<article class="kl-order-item"><div class="kl-order-item-main"><h3>' + esc(it.nombre_producto) + '</h3>' +
          '<div class="kl-order-item-attributes">' +
          '<span><b>Color</b>' + esc(it.nombre_color) + '</span>' +
          '<span><b>Talla</b>' + esc(it.talla_variante) + '</span>' +
          '<span><b>Corte</b>' + esc(it.corte_variante) + '</span>' +
          '<span><b>Cantidad</b>' + cantidad + '</span>' +
          '</div><small>SKU: ' + esc(it.sku_variante) + '</small></div>' +
          '<div class="kl-order-item-price"><span>' + money(precio) + ' c/u</span><strong>' + money(precio * cantidad) + '</strong></div></article>'
        );
      })
      .join('') || '<p class="kl-fg-soft" style="font-size:13px;">Sin ítems.</p>';

    estadoRegistrado = p.estado_pedido;
    pintarEstados();
    document.getElementById('ped-transportista').value = p.transportista_pedido || '';
    entradaCodigo.value = '';
    comentario.value = '';
    Kloset.showError('form-pedido-error', '');

    historialBox.innerHTML = res.historial
      .map((h) => (
        '<div style="padding:11px 0; border-bottom:1px solid var(--rule);">' +
        '<div style="display:flex; justify-content:space-between; gap:10px;">' +
        '<span class="kl-mono ' + estadoClase(h.estado_historial_estado_pedido) + '" style="font-size:11.5px;">' + (h.estado_anterior_historial ? label(h.estado_anterior_historial) + ' → ' : '') + label(h.estado_historial_estado_pedido) + '</span>' +
        '<span class="kl-fg-soft" style="font-family:\'Archivo Narrow\',sans-serif; font-size:10.5px; white-space:nowrap;">' + h.fecha_creacion + '</span>' +
        '</div><div style="font-size:12.5px; color:var(--body); margin-top:4px; line-height:1.45;">' + (h.origen_historial_estado_pedido === 'POSTVENTA' ? '<b>Origen: POSTVENTA</b>' + (h.id_solicitud_postventa ? ' · Solicitud #' + esc(h.id_solicitud_postventa) : '') + '<br>' : '') + esc(h.comentario_historial_estado_pedido || '—') +
        (h.autor ? ' · ' + esc(h.autor) : '') + '</div></div>'
      ))
      .join('') || '<p class="kl-fg-soft" style="font-size:13px;">Sin movimientos.</p>';

    Kloset.marcarFila(id);
    Kloset.abrirDetalle(PANEL);
  }

  Kloset.tabla({ onSelect: (id) => cargar(id) });
  const pedidoEnlace = new URLSearchParams(window.location.search).get('pedido');
  if (pedidoEnlace && /^[0-9]+$/.test(pedidoEnlace)) cargar(pedidoEnlace);

  document.querySelectorAll('[data-cerrar-detalle]').forEach((btn) => {
    btn.addEventListener('click', () => Kloset.cerrarDetalle(PANEL));
  });

  estadosBox.addEventListener('click', (ev) => {
    const btn = ev.target.closest('button[data-estado]');
    if (!btn) return;
    pintarEstados(btn.dataset.estado);
  });

  btnGuardar.addEventListener('click', async () => {
    if (!idActual || !estadoElegido) return;
    if ((estadoElegido === 'entregado' || estadoElegido === 'cancelado') && !/^\d{8}$/.test(entradaCodigo.value.trim())) {
      return Kloset.reportarError('form-pedido-error', 'Ingresa el código de 8 dígitos proporcionado por el cliente');
    }
    if (!await Kloset.confirmar({
      titulo: 'Cambiar estado del pedido',
      mensaje: `El pedido ${codigoActual} pasará a ${label(estadoElegido)}.`,
      aceptar: 'Guardar cambios',
    })) return;
    btnGuardar.disabled = true;
    Kloset.showError('form-pedido-error', '');

    const res = await Kloset.ajax('PedidosAdmin', 'cambiarEstado', {
      id: idActual,
      estado: estadoElegido,
      comentario: comentario.value,
      transportista: document.getElementById('ped-transportista').value,
      codigo_confirmacion: entradaCodigo.value.trim(),
    });

    if (res.status !== 'success') {
      btnGuardar.disabled = false;
      Kloset.reportarError('form-pedido-error', res.message || 'No se pudo guardar');
      return;
    }
    Kloset.toast(res.message);
    Kloset.recargar();
  });
})();
