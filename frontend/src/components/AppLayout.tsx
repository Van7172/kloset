import { useEffect, useRef, useState } from 'react';
import { Link, NavLink, Outlet, useLocation, useNavigate } from 'react-router-dom';
import { useAuth, useCart, useProfile, useTheme } from '../store/KlosetContext';
import logo from '../assets/kloset-logo-transparente.png';

const TABS = [
  { key: 'catalogo', label: 'Catálogo', to: '/catalogo', rutas: ['/catalogo', '/producto'], soloMovil: false, ocultaConSesion: false },
  { key: 'cobertura', label: 'Cobertura', to: '/cobertura', rutas: ['/cobertura'], soloMovil: false, ocultaConSesion: false },
  { key: 'nosotros', label: 'Nosotros', to: '/nosotros', rutas: ['/nosotros'], soloMovil: false, ocultaConSesion: false },
  { key: 'contacto', label: 'Contáctanos', to: '/contacto', rutas: ['/contacto'], soloMovil: false, ocultaConSesion: false },
  { key: 'medidas', label: 'Ajuste de talla', to: '/medidas', rutas: ['/medidas', '/resultado', '/avatar'], soloMovil: true, ocultaConSesion: false },
  { key: 'bolsa', label: 'Bolsa', to: '/bolsa', rutas: ['/bolsa'], soloMovil: true, ocultaConSesion: false },
  { key: 'cuenta', label: 'Cuenta', to: '/cuenta', rutas: ['/cuenta', '/pedidos', '/entrar'], soloMovil: true, ocultaConSesion: false },
];

const COLUMNAS_PIE = [
  {
    title: 'Tienda',
    links: [
      { label: 'Catálogo', to: '/catalogo' },
      { label: 'Ajuste de talla', to: '/medidas' },
      { label: 'Cobertura en Lima', to: '/cobertura' },
    ],
  },
  {
    title: 'Kloset',
    links: [
      { label: 'Nosotros', to: '/nosotros' },
      { label: 'Contáctanos', to: '/contacto' },
    ],
  },
  {
    title: 'Legal',
    links: [
      { label: 'Política de Privacidad', to: '/legal/privacidad' },
      { label: 'Términos y Condiciones', to: '/legal/terminos' },
      { label: 'Libro de Reclamaciones', to: '/legal/reclamaciones' },
    ],
  },
];

function IconoSol() {
  return (
    <svg width="17" height="17" viewBox="0 0 18 18" fill="none" stroke="currentColor" strokeWidth="1.4" aria-hidden="true">
      <circle cx="9" cy="9" r="3.4" />
      <path d="M9 1.4V3M9 15v1.6M1.4 9H3M15 9h1.6M3.6 3.6l1.2 1.2M13.2 13.2l1.2 1.2M14.4 3.6l-1.2 1.2M4.8 13.2l-1.2 1.2" />
    </svg>
  );
}

function IconoLuna() {
  return (
    <svg width="16" height="16" viewBox="0 0 18 18" fill="none" stroke="currentColor" strokeWidth="1.4" aria-hidden="true">
      <path d="M15.2 11.4A6.8 6.8 0 0 1 6.6 2.8a6.8 6.8 0 1 0 8.6 8.6Z" />
    </svg>
  );
}

export function AppLayout() {
  const { tema, alternarTema } = useTheme();
  const { bolsa } = useCart();
  const { usuario } = useAuth();
  const { tienePerfil } = useProfile();
  const { pathname } = useLocation();
  const navigate = useNavigate();
  const [menuAbierto, setMenuAbierto] = useState(false);
  const botonMenuRef = useRef<HTMLButtonElement>(null);
  const cerrarMenuRef = useRef<HTMLButtonElement>(null);
  const panelMenuRef = useRef<HTMLElement>(null);
  const cantidadBolsa = bolsa.reduce((total, producto) => total + producto.cantidad, 0);
  const oscuro = tema === 'dark';
  const esInicio = pathname === '/';

  const activa = (rutas: string[]) =>
    rutas.some((r) => (r === '/' ? pathname === '/' : pathname.startsWith(r)));

  useEffect(() => {
    if (!menuAbierto) return;

    const overflowAnterior = document.body.style.overflow;
    document.body.style.overflow = 'hidden';
    const frame = window.requestAnimationFrame(() => cerrarMenuRef.current?.focus());
    const manejarTeclado = (event: KeyboardEvent) => {
      if (event.key === 'Escape') {
        setMenuAbierto(false);
        return;
      }
      if (event.key !== 'Tab') return;

      const elementos = panelMenuRef.current?.querySelectorAll<HTMLElement>('a[href], button:not([disabled])');
      if (!elementos?.length) return;
      const primero = elementos[0];
      const ultimo = elementos[elementos.length - 1];
      if (event.shiftKey && document.activeElement === primero) {
        event.preventDefault();
        ultimo.focus();
      } else if (!event.shiftKey && document.activeElement === ultimo) {
        event.preventDefault();
        primero.focus();
      }
    };
    window.addEventListener('keydown', manejarTeclado);

    return () => {
      window.cancelAnimationFrame(frame);
      window.removeEventListener('keydown', manejarTeclado);
      document.body.style.overflow = overflowAnterior;
      botonMenuRef.current?.focus();
    };
  }, [menuAbierto]);

  return (
    <div className="flex min-h-screen flex-col bg-paper text-ink">
      <header className="sticky top-0 z-40 border-b border-ink backdrop-blur-md" style={{ background: 'var(--header-bg)' }}>
        <div
          className={
            esInicio
              ? 'flex w-full items-center gap-2 px-3 py-2 sm:gap-[18px] lg:gap-3 xl:gap-[18px] sm:px-[4%] sm:py-[13px]'
              : 'mx-auto flex max-w-[1320px] items-center gap-2 px-3 py-2 sm:gap-[18px] lg:gap-3 xl:gap-[18px] sm:px-[18px] sm:py-[13px]'
          }
        >
          <button
            ref={botonMenuRef}
            type="button"
            onClick={() => setMenuAbierto(true)}
            aria-label={menuAbierto ? 'Cerrar menú' : 'Abrir menú'}
            aria-expanded={menuAbierto}
            aria-controls="kl-mobile-menu"
            className="flex h-[40px] w-[40px] shrink-0 cursor-pointer items-center justify-center border border-ink bg-transparent text-ink hover:bg-hover lg:hidden"
          >
            <svg width="20" height="20" viewBox="0 0 20 20" fill="none" stroke="currentColor" strokeWidth="1.5" aria-hidden="true">
              <path d="M3 5.5h14M3 10h14M3 14.5h14" />
            </svg>
          </button>

          <Link to="/" className="flex shrink-0 select-none items-center">
            <img
              src={logo}
              alt="Kloset"
              width={160}
              height={40}
              decoding="async"
              className="h-8 w-auto sm:h-10"
              style={{ filter: oscuro ? 'brightness(0) invert(1)' : 'none' }}
            />
          </Link>

          <nav className="ml-3 hidden items-stretch gap-[2px] lg:flex">
            {TABS.filter((t) => !t.soloMovil && !(t.ocultaConSesion && usuario)).map((t) => (
              <NavLink
                key={t.key}
                to={t.to}
                className="relative px-[13px] py-[10px] font-narrow text-sm font-semibold uppercase tracking-[0.04em]"
                style={{ color: activa(t.rutas) ? 'var(--ink)' : 'var(--soft)' }}
              >
                {t.label}
                <span
                  className="absolute inset-x-[13px] bottom-[2px] h-[2px]"
                  style={{ background: activa(t.rutas) ? 'var(--red)' : 'transparent' }}
                />
              </NavLink>
            ))}
          </nav>

          <div className="flex-1" />

          <div className="hidden whitespace-nowrap font-narrow text-xs uppercase tracking-[0.1em] text-soft lg:block">
            Medidas · {tienePerfil ? 'guardadas' : 'sin registrar'}
          </div>

          <button
            type="button"
            onClick={alternarTema}
            title={oscuro ? 'Cambiar a modo claro' : 'Cambiar a modo noche'}
            aria-label={oscuro ? 'Cambiar a modo claro' : 'Cambiar a modo noche'}
            aria-pressed={oscuro}
            className="relative h-[42px] w-[76px] shrink-0 cursor-pointer overflow-hidden border border-ink bg-transparent p-0"
          >
            <span
              className="absolute top-[3px] h-[34px] w-[35px] bg-ink transition-[left] duration-300"
              style={{ left: oscuro ? '38px' : '3px', transitionTimingFunction: 'cubic-bezier(.2,.85,.2,1)' }}
            />
            <span
              className="absolute left-0 top-0 flex h-10 w-[38px] items-center justify-center transition-colors"
              style={{ color: oscuro ? 'var(--soft)' : 'var(--paper)' }}
            >
              <IconoSol />
            </span>
            <span
              className="absolute right-0 top-0 flex h-10 w-[38px] items-center justify-center transition-colors"
              style={{ color: oscuro ? 'var(--paper)' : 'var(--soft)' }}
            >
              <IconoLuna />
            </span>
          </button>

          <button
            type="button"
            onClick={() => navigate('/bolsa')}
            title="Tu bolsa"
            aria-label="Bolsa"
            className="relative hidden h-[42px] w-[42px] shrink-0 cursor-pointer items-center justify-center border border-ink bg-transparent text-ink hover:bg-ink hover:text-paper lg:flex"
          >
            <svg width="17" height="18" viewBox="0 0 17 18" fill="none" stroke="currentColor" strokeWidth="1.4" aria-hidden="true">
              <path d="M1.6 5.4h13.8L14.3 17H2.7L1.6 5.4Z" />
              <path d="M5.7 5.4V4a2.8 2.8 0 0 1 5.6 0v1.4" />
            </svg>
            {cantidadBolsa > 0 && (
              <span className="absolute -right-[6px] -top-[6px] flex h-[18px] min-w-[18px] items-center justify-center bg-red px-1 font-narrow text-xs font-semibold leading-none text-[#F2F2F0]">
                {cantidadBolsa}
              </span>
            )}
          </button>

          <button
            type="button"
            onClick={() => navigate(usuario ? '/cuenta' : '/entrar')}
            title={usuario ? `Tu cuenta · ${usuario.nombre}` : 'Iniciar sesión'}
            aria-label={usuario ? 'Tu cuenta' : 'Iniciar sesión'}
            className="relative hidden h-[42px] w-[42px] shrink-0 cursor-pointer items-center justify-center border border-ink bg-transparent text-ink hover:bg-ink hover:text-paper lg:flex"
          >
            <svg width="18" height="18" viewBox="0 0 18 18" fill="none" stroke="currentColor" strokeWidth="1.4" aria-hidden="true">
              <circle cx="9" cy="6" r="3.3" />
              <path d="M2.4 16.6c0-3.3 2.9-5.3 6.6-5.3s6.6 2 6.6 5.3" />
            </svg>
            <span
              className="absolute -bottom-px -left-px -right-px h-[3px]"
              style={{ background: usuario ? 'var(--red)' : 'transparent' }}
            />
          </button>
        </div>
      </header>

      <main
        className={
          esInicio
            ? 'w-full flex-1'
            : 'mx-auto w-full max-w-[1320px] flex-1 px-4 py-[18px] pb-[30px] md:px-[22px] md:py-[26px] md:pb-11 xl:px-7 xl:py-8 xl:pb-14'
        }
      >
        <Outlet />
      </main>

      <footer
        className={`${esInicio ? 'mt-0' : 'mt-[60px]'} border-t-[3px] border-red`}
        style={{ background: 'var(--footer-bg)', color: 'var(--footer-text)' }}
      >
        <div
          className={
            esInicio
              ? 'flex w-full flex-col gap-[30px] px-[4%] pb-[26px] pt-[30px] md:flex-row md:gap-14 md:pb-9 md:pt-11'
              : 'mx-auto flex max-w-[1320px] flex-col gap-[30px] px-4 pb-[26px] pt-[30px] md:flex-row md:gap-14 md:px-7 md:pb-9 md:pt-11'
          }
        >
          <div className="shrink-0">
            <img
              src={logo}
              alt="Kloset"
              width={180}
              height={60}
              loading="lazy"
              decoding="async"
              className="block h-[60px] w-[180px] object-contain"
              style={{ filter: 'brightness(0) invert(1)' }}
            />
            <p className="mt-4 max-w-[26ch] kl-type-secondary" style={{ color: 'var(--footer-muted)' }}>
              Ropa deportiva medida sobre tu cuerpo, no sobre un maniquí estándar.
            </p>
          </div>
          <div className="grid flex-1 grid-cols-2 gap-[26px] md:grid-cols-3">
            {COLUMNAS_PIE.map((col) => (
              <div key={col.title}>
                <div className="mb-3 border-b border-red pb-[9px] kl-type-label uppercase tracking-[0.14em]" style={{ color: 'var(--footer-text)' }}>
                  {col.title}
                </div>
                {col.links.map((l) => (
                  <div key={l.label} className="py-[7px]">
                    <Link to={l.to} className="kl-type-secondary hover:text-ink" style={{ color: 'var(--footer-muted)' }}>
                      {l.label}
                    </Link>
                  </div>
                ))}
              </div>
            ))}
          </div>
        </div>
        <div className="border-t" style={{ borderColor: 'var(--footer-rule)' }}>
          <div
            className={
              esInicio
                ? 'flex w-full flex-wrap items-center justify-between gap-3 px-[4%] py-4 font-narrow text-xs uppercase tracking-[0.1em]'
                : 'mx-auto flex max-w-[1320px] flex-wrap items-center justify-between gap-3 px-[18px] py-4 font-narrow text-xs uppercase tracking-[0.1em]'
            }
            style={{ color: 'var(--footer-muted)' }}
          >
            <span>© 2026 Kloset · Lima</span>
            <span className="flex flex-wrap gap-[18px]">
              <Link to="/legal/privacidad" className="hover:text-ink">Política de Privacidad</Link>
              <Link to="/legal/terminos" className="hover:text-ink">Términos y Condiciones</Link>
              <Link to="/legal/reclamaciones" className="hover:text-ink">Libro de Reclamaciones</Link>
            </span>
          </div>
        </div>
      </footer>

      <div
        className={`fixed inset-0 z-[70] transition-opacity duration-300 motion-reduce:duration-0 lg:hidden ${menuAbierto ? 'opacity-100' : 'pointer-events-none opacity-0'}`}
        aria-hidden={!menuAbierto}
      >
        <button
          type="button"
          tabIndex={-1}
          aria-hidden="true"
          onClick={() => setMenuAbierto(false)}
          className="absolute inset-0 h-full w-full cursor-default border-none bg-black/45 p-0"
        />
        <aside
          ref={panelMenuRef}
          id="kl-mobile-menu"
          role="dialog"
          aria-modal={menuAbierto}
          aria-labelledby="kl-mobile-menu-title"
          aria-hidden={!menuAbierto}
          inert={!menuAbierto}
          className={`absolute inset-y-0 left-0 flex w-[min(88vw,360px)] flex-col overflow-y-auto border-r border-rule bg-paper pb-[env(safe-area-inset-bottom)] pt-[env(safe-area-inset-top)] shadow-[8px_0_30px_rgba(0,0,0,0.16)] transition-transform duration-300 ease-out motion-reduce:duration-0 ${menuAbierto ? 'translate-x-0' : '-translate-x-full'}`}
        >
          <div className="flex min-h-[68px] items-center justify-between border-b border-rule px-5">
            <h2 id="kl-mobile-menu-title" className="kl-type-section">Menú</h2>
            <button
              ref={cerrarMenuRef}
              type="button"
              onClick={() => setMenuAbierto(false)}
              aria-label="Cerrar menú"
              className="flex h-10 w-10 cursor-pointer items-center justify-center border border-ink bg-transparent text-ink hover:bg-hover"
            >
              <svg width="18" height="18" viewBox="0 0 18 18" fill="none" stroke="currentColor" strokeWidth="1.5" aria-hidden="true">
                <path d="m3 3 12 12M15 3 3 15" />
              </svg>
            </button>
          </div>
          <nav aria-label="Navegación principal" className="flex flex-col px-5 py-3">
            {TABS.map((item) => {
              const on = activa(item.rutas);
              const destino = item.key === 'cuenta' ? (usuario ? '/cuenta' : '/entrar') : item.to;
              const etiqueta = item.key === 'cuenta' && !usuario ? 'Iniciar sesión' : item.label;
              return (
                <Link
                  key={item.key}
                  to={destino}
                  onClick={() => setMenuAbierto(false)}
                  aria-current={on ? 'page' : undefined}
                  className="flex min-h-[52px] items-center justify-between border-b border-rule font-narrow text-sm font-semibold uppercase tracking-[0.06em] transition-colors hover:text-red"
                  style={{ color: on ? 'var(--red)' : 'var(--ink)' }}
                >
                  {etiqueta}
                  {item.key === 'bolsa' && cantidadBolsa > 0 && (
                    <span className="flex h-[21px] min-w-[21px] items-center justify-center bg-red px-1 font-sans text-xs font-semibold leading-none text-[#F2F2F0]">
                      {cantidadBolsa}
                    </span>
                  )}
                  {item.key !== 'bolsa' && <span aria-hidden="true" className="text-soft">→</span>}
                </Link>
              );
            })}
          </nav>
        </aside>
      </div>
    </div>
  );
}
