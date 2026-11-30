import { useEffect, useMemo, useState, type CSSProperties } from 'react';
import { Link, useNavigate, useSearchParams } from 'react-router-dom';
import { api, isAbortError, type ApiProducto } from '../services/api';
import { useProfile } from '../store/KlosetContext';
import { CORTES, money, tallaRecomendada, type Corte } from '../lib/fit';
import { Marco } from '../components/Marco';
import { Seo } from '../components/Seo';
import { HomeScrollShowcase } from '../components/HomeScrollShowcase';

const ASSETS = (window as Window & { __KLOSET_ASSETS__?: string }).__KLOSET_ASSETS__ ?? '';
const categorias = [
  { nombre: 'Polos', detalle: 'Tejido piqué y caída estructurada', imagen: ASSETS + '/imagenes/polos.webp' },
  { nombre: 'Camisetas', detalle: 'Secado rápido y máxima ligereza', imagen: ASSETS + '/imagenes/camisetas.webp' },
  { nombre: 'Shorts', detalle: 'Libertad total en cada zancada', imagen: ASSETS + '/imagenes/shorts.webp' },
  { nombre: 'Pantalones', detalle: 'Joggers técnicos y corte urbano', imagen: ASSETS + '/imagenes/pantalones.webp' },
  { nombre: 'Casacas', detalle: 'Protección térmica y cortavientos', imagen: ASSETS + '/imagenes/casacas.webp' },
];

function CarruselCategorias3D({ onSelect }: { onSelect: (nombre: string) => void }) {
  const total = categorias.length;
  const [activo, setActivo] = useState(0);
  const [pausado, setPausado] = useState(false);

  useEffect(() => {
    if (pausado) return;
    const timer = window.setInterval(() => {
      setActivo((prev) => (prev + 1) % total);
    }, 2600);
    return () => window.clearInterval(timer);
  }, [pausado, total]);

  return (
    <div
      className="home-carousel3d"
      onMouseEnter={() => setPausado(true)}
      onMouseLeave={() => setPausado(false)}
    >
      <div className="home-carousel3d-stage" role="region" aria-label="Carrusel 3D de categorías Kloset">
        {categorias.map((item, idx) => {
          let offset = idx - activo;
          if (offset > Math.floor(total / 2)) offset -= total;
          if (offset < -Math.floor(total / 2)) offset += total;

          const esCentro = offset === 0;
          const abs = Math.abs(offset);

          return (
            <button
              key={item.nombre}
              type="button"
              data-offset={offset}
              aria-current={esCentro ? 'true' : undefined}
              onClick={() => {
                if (esCentro) onSelect(item.nombre);
                else setActivo(idx);
              }}
              className={`home-carousel3d-card ${esCentro ? 'is-center' : ''}`}
              style={{
                '--offset': offset,
                '--abs-offset': abs,
                zIndex: 30 - abs * 10,
              } as CSSProperties}
            >
              <span className="home-carousel3d-photo">
                <img src={item.imagen} alt={item.nombre} loading="lazy" />
              </span>
              <span className="home-carousel3d-meta">
                <span>
                  <strong>{item.nombre}</strong>
                  <em className="home-carousel3d-sub">{item.detalle}</em>
                </span>
                <small>{esCentro ? 'Ver más →' : ''}</small>
              </span>
            </button>
          );
        })}
      </div>
    </div>
  );
}

function Icono({ nombre }: { nombre: 'escudo' | 'cambio' | 'ajuste' | 'soporte' | 'reloj' | 'envio' }) {
  const trazos = {
    escudo: <><path d="M12 2 3 6v5c0 6 4 9.5 9 11 5-1.5 9-5 9-11V6l-9-4Z" /><path d="m8 12 2.5 2.5L16 9" /></>,
    cambio: <><path d="M20 7v5h-5M4 17v-5h5" /><path d="M5.7 9A7 7 0 0 1 18 7l2 5M4 12l2 5a7 7 0 0 0 12.3-2" /></>,
    ajuste: <><path d="m3 8 5-4 4 2 4-2 5 4-3 4-2-2v11H8V10l-2 2-3-4Z" /><path d="M10 6v3h4V6" /></>,
    soporte: <><path d="M4 14v-3a8 8 0 0 1 16 0v3M4 14H2v5h4v-5H4Zm16 0h2v5h-4v-5h2ZM18 20c-1 2-3 2-6 2" /></>,
    reloj: <><circle cx="12" cy="12" r="9" /><path d="M12 6v6l4 2" /></>,
    envio: <><path d="M2 6h12v12H2zM14 10h4l4 4v4h-8z" /><circle cx="6" cy="19" r="2" /><circle cx="18" cy="19" r="2" /></>,
  };
  return <svg viewBox="0 0 24 24" width="30" height="30" fill="none" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">{trazos[nombre]}</svg>;
}

function MapaCobertura() {
  return <div className="home-map" role="img" aria-label="Mapa referencial de cobertura en Lima Metropolitana y Callao">
    <svg viewBox="0 0 420 280" aria-hidden="true">
      <path className="home-map-sea" d="M0 0h150c-12 34-9 47-23 71-14 25-9 45-18 66-12 27-27 43-38 73-8 21-19 46-33 70H0Z" />
      <path className="home-map-land" d="M149 0h271v280H39c14-24 25-49 33-70 11-30 26-46 38-73 9-21 4-41 18-66 14-24 11-37 21-71Z" />
      <path className="home-map-area" d="m161 18 39 6 13 19 38-3 15 24-12 25 30 27-15 24 27 32-9 24 13 28-29 27-32-10-22 20-32-19-32 3-27-24-21-4 17-32-10-26 19-29-8-24 21-23Z" />
      <path className="home-map-callao" d="m129 95 25-13 19 9 4 26-17 26-29-4-16-15Z" />
      <path className="home-map-lines" d="m155 82 65 149M177 118l92 78M134 139l153 33M190 35l48 188M112 186l170-70" />
      <path className="home-map-coast" d="M149 0c-12 34-9 47-23 71-14 25-9 45-18 66-12 27-27 43-38 73-8 21-19 46-33 70" />
      <circle className="home-map-pin" cx="145" cy="112" r="7" /><circle className="home-map-pin" cx="224" cy="158" r="7" />
      <text x="105" y="99">Callao</text><text x="238" y="160">Lima</text><text x="238" y="176">Metropolitana</text>
    </svg>
    <span className="home-map-note">Mapa referencial · Lima y Callao</span>
  </div>;
}

export function CatalogPage({ irAlCatalogo = false }: { irAlCatalogo?: boolean }) {
  const { medidas, corte, tienePerfil, setCorte } = useProfile();
  const navigate = useNavigate();
  const [searchParams] = useSearchParams();
  const categoriaUrl = searchParams.get('categoria') ?? 'Todo';
  const [productos, setProductos] = useState<ApiProducto[]>([]);
  const [q, setQ] = useState('');
  const [cat, setCat] = useState(categoriaUrl);
  const [precioHasta, setPrecioHasta] = useState(0);
  const [pagina, setPagina] = useState(1);
  const [error, setError] = useState('');
  const [cargando, setCargando] = useState(true);
  const productosPorPagina = 16;

  useEffect(() => {
    const controller = new AbortController();
    api.productos({ signal: controller.signal }).then((res) => {
      if (controller.signal.aborted) return;
      if (res.status === 'success') setProductos(res.productos ?? []);
      else setError('No se pudo cargar el catálogo.');
    }).catch((error: unknown) => {
      if (!controller.signal.aborted && !isAbortError(error)) {
        setError('No pudimos cargar el catálogo. Vuelve a intentarlo en un momento.');
      }
    }).finally(() => {
      if (!controller.signal.aborted) setCargando(false);
    });
    return () => controller.abort();
  }, []);

  const mostrados = useMemo(() => productos.filter((p) =>
    (cat === 'Todo' || p.nombre_categoria === cat) &&
    (!q || (p.codigo_producto + ' ' + p.nombre_producto + ' ' + (p.nombre_categoria ?? '')).toLowerCase().includes(q.toLowerCase())) &&
    (!precioHasta || Number(p.precio_producto) <= precioHasta)
  ), [productos, cat, q, precioHasta]);
  const precioMaximo = useMemo(() => Math.ceil(Math.max(0, ...productos.map((p) => Number(p.precio_producto)))), [productos]);
  const paginas = Math.max(1, Math.ceil(mostrados.length / productosPorPagina));
  const paginaVisible = Math.min(pagina, paginas);
  const productosVisibles = mostrados.slice((paginaVisible - 1) * productosPorPagina, paginaVisible * productosPorPagina);
  const nombresCategorias = useMemo(() => {
    const base = categorias.map((c) => c.nombre);
    for (const p of productos) {
      if (p.nombre_categoria && !base.includes(p.nombre_categoria)) {
        base.push(p.nombre_categoria);
      }
    }
    return base;
  }, [productos]);

  useEffect(() => {
    if (irAlCatalogo) document.getElementById('catalogo')?.scrollIntoView({ behavior: 'smooth' });
  }, [irAlCatalogo]);

  useEffect(() => {
    const categoriasValidas = ['Todo', ...nombresCategorias];
    setCat(categoriasValidas.includes(categoriaUrl) ? categoriaUrl : 'Todo');
    setQ('');
    setPagina(1);
  }, [categoriaUrl, nombresCategorias]);

  useEffect(() => {
    setPagina(1);
  }, [q, cat, precioHasta]);

  const talla = tallaRecomendada(medidas, corte);

  function elegirCategoria(nombre: string) {
    navigate('/catalogo?categoria=' + encodeURIComponent(nombre));
  }

  const listadoCatalogo = (
    <section id="catalogo" className="home-products" aria-labelledby="catalogo-title">
      <div className="mb-8 border-b border-ink pb-6">
        <p className="home-eyebrow">PRENDAS PARA MOVERTE</p>
        <h2 id="catalogo-title">El catálogo Kloset</h2>
        <p>Encuentra prendas que se adaptan a tu estilo y a tu talla.</p>
      </div>
      <div className="grid gap-8 lg:grid-cols-[210px_minmax(0,1fr)] lg:gap-10">
        <aside className="border-t border-ink pt-4 lg:sticky lg:top-24 lg:self-start" aria-label="Filtros del catálogo">
          <div className="mb-6 flex items-center justify-between">
            <h3 className="font-narrow text-xs font-semibold uppercase tracking-[0.14em]">Filtrar</h3>
            <span className="text-xs text-soft">{mostrados.length} prendas</span>
          </div>
          <label className="mb-6 block border-b border-rule pb-5">
            <span className="mb-2 block font-narrow text-[11px] font-semibold uppercase tracking-[0.12em] text-soft">Buscar</span>
            <input value={q} onChange={(e) => setQ(e.target.value)} placeholder="Buscar prendas" className="min-h-10 w-full border-b border-ink bg-transparent text-sm text-ink outline-none placeholder:text-soft" />
          </label>
          <div className="mb-6 border-b border-rule pb-5">
            <h3 className="mb-3 font-narrow text-[11px] font-semibold uppercase tracking-[0.12em] text-soft">Categoría</h3>
            <div className="space-y-1">
              {['Todo', ...nombresCategorias].map((nombre) => <button key={nombre} type="button" className={`block w-full cursor-pointer border-none bg-transparent py-1 text-left text-sm ${cat === nombre ? 'font-semibold text-ink' : 'text-body'}`} onClick={() => setCat(nombre)}><span className="mr-2 text-soft">{cat === nombre ? '●' : '○'}</span>{nombre}</button>)}
            </div>
          </div>
          <div className="mb-6 border-b border-rule pb-5">
            <h3 className="mb-3 font-narrow text-[11px] font-semibold uppercase tracking-[0.12em] text-soft">Precio máximo</h3>
            <input type="range" min={0} max={precioMaximo || 1} step="1" value={precioHasta || precioMaximo || 1} onChange={(event) => setPrecioHasta(Number(event.target.value))} aria-label="Precio máximo" className="w-full cursor-pointer" />
            <div className="mt-2 flex justify-between text-xs text-soft"><span>S/ 0</span><span>{money(precioHasta || precioMaximo)}</span></div>
          </div>
          <div className="border-b border-rule pb-5">
            <h3 className="mb-3 font-narrow text-[11px] font-semibold uppercase tracking-[0.12em] text-soft">Corte</h3>
            <div className="space-y-1">
              {CORTES.map((opcion) => <button key={opcion} type="button" className={`block w-full cursor-pointer border-none bg-transparent py-1 text-left text-sm ${corte === opcion ? 'font-semibold text-ink' : 'text-body'}`} onClick={() => setCorte(opcion as Corte)}><span className="mr-2 text-soft">{corte === opcion ? '●' : '○'}</span>{opcion}</button>)}
            </div>
          </div>
          <Link to="/medidas" className="mt-5 block border-b border-ink pb-1 font-narrow text-[11px] font-semibold uppercase tracking-[0.08em] text-ink">Descubre tu talla <span aria-hidden="true">→</span></Link>
        </aside>
        <div className="min-w-0">
          {error && <div className="home-message" role="alert">{error}</div>}
          {!error && !cargando && mostrados.length === 0 && <p className="home-message">{productos.length === 0 ? 'Todavía no hay productos publicados.' : 'Ninguna prenda coincide con tu búsqueda.'}</p>}
          <div className="home-product-grid">
            {productosVisibles.map((p, i) => <Link key={p.id_producto} to={'/producto/' + p.url_producto} className="home-product">
              <Marco src={p.url_imagen} alt={p.nombre_producto} etiqueta="foto de producto" className="p-3" prioridad={i < 4}>{tienePerfil && <div className="home-size-tag">TU TALLA · {talla}</div>}</Marco>
              <div className="home-product-details"><div><strong>{p.nombre_producto}</strong><small>{p.codigo_producto ? `${p.codigo_producto} · ` : ''}{corte} · {p.nombre_categoria ?? 'Sin categoría'}</small></div><span>{money(Number(p.precio_producto))}</span></div>
            </Link>)}
          </div>
          {paginas > 1 && <nav className="mt-8 flex items-center justify-center gap-2 border-t border-rule pt-5" aria-label="Paginación del catálogo">
            <button type="button" onClick={() => setPagina((actual) => Math.max(1, actual - 1))} disabled={paginaVisible === 1} className="min-h-10 min-w-10 cursor-pointer border border-rule bg-transparent px-3 font-narrow text-xs uppercase disabled:cursor-default disabled:opacity-40" aria-label="Página anterior">←</button>
            {Array.from({ length: paginas }, (_, indice) => indice + 1).map((numero) => <button key={numero} type="button" onClick={() => setPagina(numero)} className={`min-h-10 min-w-10 cursor-pointer border px-3 font-narrow text-xs ${paginaVisible === numero ? 'border-ink bg-ink text-paper' : 'border-rule bg-transparent text-ink'}`} aria-current={paginaVisible === numero ? 'page' : undefined}>{numero}</button>)}
            <button type="button" onClick={() => setPagina((actual) => Math.min(paginas, actual + 1))} disabled={paginaVisible === paginas} className="min-h-10 min-w-10 cursor-pointer border border-rule bg-transparent px-3 font-narrow text-xs uppercase disabled:cursor-default disabled:opacity-40" aria-label="Página siguiente">→</button>
          </nav>}
        </div>
      </div>
    </section>
  );

  if (irAlCatalogo) {
    return <div className="kl-rise home">
      <Seo title="Catálogo deportivo" description="Explora el catálogo de ropa deportiva Kloset y encuentra prendas para tu estilo y tu talla." path="/catalogo" />
      {listadoCatalogo}
    </div>;
  }

  return <div className="home home-full">
    <Seo title="Kloset | Ropa que ya sabe cómo te queda" description="Ropa deportiva que combina comodidad, estilo y tu talla ideal. Explora camisetas, mallas, shorts, capas, tops y pantalones en Kloset." path="/" />

    <HomeScrollShowcase />
  
    <section className="home-benefits" aria-label="Beneficios de comprar en Kloset">
      <div><Icono nombre="escudo" /><p><strong>Compra segura</strong><span>Proceso claro de principio a fin</span></p></div>
      <div><Icono nombre="cambio" /><p><strong>Devoluciones fáciles</strong><span>Hasta 30 días</span></p></div>
      <div><Icono nombre="ajuste" /><p><strong>Ajuste personalizado</strong><span>Guía de tallas a tu medida</span></p></div>
      <div><Icono nombre="soporte" /><p><strong>Siempre contigo</strong><span>Te ayudamos a elegir</span></p></div>
    </section>

    <section className="home-categories" aria-labelledby="categorias-title">
      <div className="home-section-heading">
        <div><p className="home-eyebrow">NUESTRO CATÁLOGO</p><h2 id="categorias-title">Encuentra tu próximo look</h2><p>Explora prendas que se adaptan a tu estilo y a tus metas.</p></div>
        <Link to="/catalogo" className="home-text-link">Ver catálogo completo <span aria-hidden="true">→</span></Link>
      </div>
      <CarruselCategorias3D onSelect={elegirCategoria} />
    </section>

    <section className="home-service" aria-label="Cobertura y contacto">
      <div className="home-coverage">
        <div className="home-coverage-copy">
          <p className="home-eyebrow">COBERTURA</p><h2>Lima y Callao,<br /><em>más cerca de ti.</em></h2>
          <p>Repartimos en Lima Metropolitana y la Provincia Constitucional del Callao. Tu pedido llega en 24 a 72 horas hábiles sin coste de envío.</p>
          <div className="home-coverage-facts">
            <div><span>◎</span><strong>51 distritos</strong><small>en Lima y Callao</small></div>
            <div><Icono nombre="reloj" /><strong>24 – 72 h</strong><small>según tu distrito</small></div>
            <div><Icono nombre="envio" /><strong>Envío gratis</strong><small>en zona de cobertura</small></div>
          </div>
          <Link to="/cobertura" className="home-button home-button-outline">VER COBERTURA COMPLETA <span aria-hidden="true">→</span></Link>
        </div>
        <MapaCobertura />
      </div>
      <div className="home-contact">
        <p className="home-eyebrow">CONTÁCTANOS</p><h2>¿Tienes alguna duda?</h2>
        <p>Estamos aquí para ayudarte. Escríbenos y te responderemos lo antes posible.</p>
        <Link to="/contacto" className="home-button home-button-dark">IR A CONTACTO <span aria-hidden="true">→</span></Link>
        <div className="home-contact-note">Tu experiencia también nos inspira.</div>
      </div>
    </section>

    <section className="home-story" aria-labelledby="story-title">
      <img src={ASSETS + '/imagenes/historia.webp'} alt="Modelo vistiendo una sudadera deportiva negra" loading="lazy" />
      <div className="home-story-copy"><p className="home-eyebrow">SOBRE KLOSET</p><h2 id="story-title">Más que una tienda,<br /><em>una mejor forma de comprar.</em></h2>
        <p>Creemos que la moda deportiva debe adaptarse a ti, no tú a la ropa. Unimos tecnología, estilo y tus medidas para recomendarte la talla ideal.</p>
        <Link to="/nosotros" className="home-button home-button-outline">CONOCE NUESTRA HISTORIA <span aria-hidden="true">→</span></Link>
      </div>
      <p className="home-story-note">Moda que<br />te acompaña<br />en cada paso.</p>
    </section>

    <section className="home-promo" aria-labelledby="promo-title">
      <img src={ASSETS + '/imagenes/banner.webp'} alt="Zapatillas deportivas blancas con mallas negras" loading="lazy" />
      <div className="home-promo-copy"><h2 id="promo-title">Vístete con confianza<br />todos los días.</h2><p>Ropa deportiva que se adapta a ti, para que solo te preocupes por llegar más lejos.</p>
        <Link to="/catalogo" className="home-button home-button-red">IR AL CATÁLOGO <span aria-hidden="true">→</span></Link>
      </div>
      <p className="home-promo-mark">TU CUERPO.<br />TU RITMO.<br />TU KLOSET.</p>
    </section>
  </div>;
}
