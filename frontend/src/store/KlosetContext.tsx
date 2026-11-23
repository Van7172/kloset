import {
  type Context,
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useRef,
  useState,
  type ReactNode,
} from 'react';
import {
  api,
  getToken,
  setToken,
  type ApiCarritoItem,
  type ApiPedido,
  type ApiPedidoItem,
  type ApiUsuario,
} from '../services/api';
import { MEDIDAS_INICIALES, configurarTolerancia, type Corte, type Medidas, type Talla } from '../lib/fit';

export type ItemBolsa = {
  /** Ausente en el ítem "optimista" que se guarda como intención antes de iniciar sesión. */
  id_carrito_item?: number;
  id_variante: number;
  color: string;
  sku: string;
  id_producto: number;
  url_producto: string;
  name: string;
  size: Talla;
  fit: string;
  price: number;
  imagen: string | null;
  cantidad: number;
};

export type Pedido = {
  id: number;
  ref: string;
  fecha: string;
  fechaRaw: string;
  entregaEstimada: string | null;
  total: number;
  subtotal: number;
  items: ItemBolsa[];
  card: string;
  estado: string;
  direccion: string;
  ciudad: string;
  referencia: string;
  reembolsoParcialConfirmado: boolean;
};

/** Intención guardada cuando el usuario debe autenticarse a mitad de un flujo. */
export type Intencion = { then: 'cart' | 'checkout'; item?: ItemBolsa } | null;

export type DireccionEnvio = { id_direccion?: number; direccion?: string; ciudad?: string; referencia?: string };

type Estado = {
  usuario: ApiUsuario | null;
  tema: 'light' | 'dark';
  medidas: Medidas;
  tienePerfil: boolean;
  corte: Corte;
  bolsa: ItemBolsa[];
  pedidos: Pedido[];
  intencion: Intencion;
  cargandoSesion: boolean;
  cargandoPerfil: boolean;
  cargandoBolsa: boolean;
  sesionVersion: number;
};

type Acciones = {
  alternarTema: () => void;
  guardarPerfil: (m: Medidas) => Promise<string | null>;
  setCorte: (c: Corte) => void;
  añadirABolsa: (item: ItemBolsa) => Promise<string | null>;
  recargarBolsa: () => Promise<string | null>;
  quitarDeBolsa: (idCarritoItem: number) => Promise<string | null>;
  cambiarCantidad: (idCarritoItem: number, cantidad: number) => Promise<string | null>;
  guardarParaDespues: (idCarritoItem: number) => Promise<string | null>;
  recuperarGuardado: (idVariante: number) => Promise<string | null>;
  crearPedido: (direccion: DireccionEnvio, tarjeta: { marca: string; ultimos: string; numero: string; otp?: string }) => Promise<{ error: string | null; correoEnviado: boolean }>;
  borrarPerfil: () => Promise<string | null>;
  actualizarNombre: (nombre: string) => void;
  recargarPedidos: () => Promise<void>;
  setIntencion: (i: Intencion) => void;
  entrar: (correo: string, password: string) => Promise<string | null>;
  salir: () => void;
};

type AuthState = Pick<Estado, 'usuario' | 'cargandoSesion' | 'intencion' | 'sesionVersion'>
  & Pick<Acciones, 'entrar' | 'salir' | 'actualizarNombre' | 'setIntencion'>;
type ThemeState = Pick<Estado, 'tema'> & Pick<Acciones, 'alternarTema'>;
type ProfileState = Pick<Estado, 'medidas' | 'tienePerfil' | 'corte' | 'cargandoPerfil'>
  & Pick<Acciones, 'guardarPerfil' | 'setCorte' | 'borrarPerfil'>;
type CartState = Pick<Estado, 'bolsa' | 'cargandoBolsa'>;
type CartActions = Pick<Acciones, 'añadirABolsa' | 'recargarBolsa' | 'quitarDeBolsa' | 'cambiarCantidad' | 'guardarParaDespues' | 'recuperarGuardado'>;
type OrdersState = Pick<Estado, 'pedidos'> & Pick<Acciones, 'recargarPedidos'>;
type OrdersActions = Pick<Acciones, 'crearPedido'>;
type KlosetState = Estado & Acciones;

const AuthContext = createContext<AuthState | null>(null);
const ThemeContext = createContext<ThemeState | null>(null);
const ProfileContext = createContext<ProfileState | null>(null);
const CartContext = createContext<CartState | null>(null);
const CartActionsContext = createContext<CartActions | null>(null);
const OrdersContext = createContext<OrdersState | null>(null);
const OrdersActionsContext = createContext<OrdersActions | null>(null);

function leer<T>(clave: string, porDefecto: T): T {
  try {
    const raw = localStorage.getItem(clave);
    return raw ? (JSON.parse(raw) as T) : porDefecto;
  } catch {
    return porDefecto;
  }
}

function guardar(clave: string, valor: unknown) {
  try {
    localStorage.setItem(clave, JSON.stringify(valor));
  } catch {
    /* almacenamiento no disponible */
  }
}

function temaInicial(): 'light' | 'dark' {
  try {
    const saved = localStorage.getItem('kloset-theme');
    if (saved === 'light' || saved === 'dark') return saved;
  } catch {
    /* ignorar */
  }
  return 'light';
}

function mapCarritoItem(it: ApiCarritoItem): ItemBolsa {
  return {
    id_carrito_item: it.id_carrito_item,
    id_variante: it.id_variante,
    color: it.nombre_color,
    sku: it.sku_variante,
    id_producto: it.id_producto,
    url_producto: it.url_producto,
    name: it.nombre_producto,
    size: it.talla_variante as Talla,
    fit: it.corte_variante as Corte,
    price: Number(it.precio_producto),
    imagen: it.url_imagen,
    cantidad: Number(it.cantidad_carrito_item),
  };
}

function mapPedidoItem(it: ApiPedidoItem): ItemBolsa {
  return {
    id_variante: it.id_variante ?? 0,
    color: it.nombre_color ?? '',
    sku: it.sku_variante ?? '',
    id_producto: it.id_producto ?? 0,
    url_producto: it.url_producto ?? '',
    name: it.nombre_producto ?? '',
    size: (it.talla_variante ?? it.talla ?? 'M') as Talla,
    fit: (it.corte_variante ?? it.corte ?? 'Regular') as Corte,
    price: Number(it.precio_unitario_pedido_item ?? it.precio ?? 0),
    imagen: it.url_imagen ?? null,
    cantidad: it.cantidad_pedido_item ?? it.cantidad ?? 1,
  };
}

function mapPedido(p: ApiPedido): Pedido {
  const fechaIso = p.fecha ?? p.fecha_creacion ?? '';
  const fecha = fechaIso
    ? new Date(fechaIso.replace(' ', 'T')).toLocaleDateString('es-PE', { day: 'numeric', month: 'short', year: 'numeric' })
    : '';
  return {
    id: p.id_pedido,
    ref: p.ref,
    fecha,
    fechaRaw: fechaIso,
    entregaEstimada: p.entrega_estimada_pedido ?? null,
    total: Number(p.total ?? p.total_pedido ?? 0),
    subtotal: Number(p.subtotal_pedido ?? p.total ?? p.total_pedido ?? 0),
    items: p.items.map(mapPedidoItem),
    card: p.ultimos_digitos_pago ?? p.ultimos_digitos ?? '',
    estado: p.estado ?? p.estado_pedido ?? 'pagado',
    direccion: p.direccion_envio_cliente ?? '',
    ciudad: p.ciudad_envio_cliente ?? '',
    referencia: p.referencia_envio_cliente ?? '',
    reembolsoParcialConfirmado: Number(p.reembolso_parcial_confirmado) === 1,
  };
}

export function KlosetProvider({ children }: { children: ReactNode }) {
  const [toleranciaVersion, setToleranciaVersion] = useState(0);
  useEffect(() => { void api.configuracion().then((r) => { if (r.status === 'success') { configurarTolerancia(Number(r.tolerancia_cm)); setToleranciaVersion((v) => v + 1); } }).catch(() => undefined); }, []);
  const [usuario, setUsuario] = useState<ApiUsuario | null>(null);
  const [sesionVersion, setSesionVersion] = useState(0);
  const tokenDeSesion = useRef<string | null>(null);
  const [cargandoSesion, setCargandoSesion] = useState(true);
  const [cargandoPerfil, setCargandoPerfil] = useState(Boolean(getToken()));
  const [cargandoBolsa, setCargandoBolsa] = useState(Boolean(getToken()));
  const [tema, setTema] = useState<'light' | 'dark'>(temaInicial);
  const [medidas, setMedidasState] = useState<Medidas>(() => leer('kloset-medidas', MEDIDAS_INICIALES));
  const [tienePerfil, setTienePerfil] = useState(() => leer('kloset-perfil', false));
  const [corte, setCorteState] = useState<Corte>(() => leer<Corte>('kloset-corte', 'Regular'));
  const [bolsa, setBolsa] = useState<ItemBolsa[]>([]);
  const [pedidos, setPedidos] = useState<Pedido[]>([]);
  const [intencion, setIntencion] = useState<Intencion>(null);
  const sesionActiva = usuario !== null;
  const carritoRevision = useRef(0);
  const pedidosRevision = useRef(0);

  useEffect(() => {
    document.documentElement.setAttribute('data-theme', tema);
    try {
      localStorage.setItem('kloset-theme', tema);
    } catch {
      /* ignorar */
    }
  }, [tema]);

  // Las medidas y el corte son la única parte del perfil que también tiene sentido
  // para un visitante sin cuenta (probar la recomendación de talla antes de registrarse).
  useEffect(() => guardar('kloset-medidas', medidas), [medidas]);
  useEffect(() => guardar('kloset-perfil', tienePerfil), [tienePerfil]);
  useEffect(() => guardar('kloset-corte', corte), [corte]);

  // Restaura la sesión si el token sigue siendo válido
  useEffect(() => {
    const controller = new AbortController();
    if (!getToken()) {
      setCargandoSesion(false);
      return;
    }
    api
      .me({ signal: controller.signal })
      .then((res) => {
        if (controller.signal.aborted) return;
        if (res.status === 'success' && res.usuario) {
          setUsuario((actual) =>
            actual
            && actual.id === res.usuario?.id
            && actual.rol === res.usuario?.rol
            && actual.nombre === res.usuario?.nombre
            && actual.correo === res.usuario?.correo
              ? actual
              : res.usuario ?? null,
          );
          const token = getToken();
          if (token && tokenDeSesion.current !== token) {
            tokenDeSesion.current = token;
            setSesionVersion((version) => version + 1);
          }
        } else {
          tokenDeSesion.current = null;
          setToken(null);
        }
      })
      .catch(() => {
        if (controller.signal.aborted) return;
        tokenDeSesion.current = null;
        setToken(null);
      })
      .finally(() => {
        if (!controller.signal.aborted) setCargandoSesion(false);
      });
    return () => controller.abort();
  }, []);

  // La bolsa, el perfil corporal y los pedidos viven en la cuenta: se cargan al
  // iniciar sesión (o al restaurarla) y se limpian al cerrarla.
  useEffect(() => {
    if (!usuario) {
      setBolsa([]);
      setPedidos([]);
      setCargandoPerfil(false);
      if (!getToken()) setCargandoBolsa(false);
      return;
    }
    const controller = new AbortController();
    const options = { signal: controller.signal };
    setCargandoPerfil(true);
    setCargandoBolsa(true);

    api
      .medidas.obtener(options)
      .then((res) => {
        if (controller.signal.aborted) return;
        if (res.status === 'success' && res.perfil) {
          setMedidasState({
            h: Number(res.perfil.estatura_perfil_corporal),
            chest: Number(res.perfil.pecho_perfil_corporal),
            waist: Number(res.perfil.cintura_perfil_corporal),
            hip: Number(res.perfil.cadera_perfil_corporal),
          });
          setTienePerfil(true);
        } else if (res.status === 'success') {
          setTienePerfil(false);
        }
      })
      .catch(() => undefined)
      .finally(() => { if (!controller.signal.aborted) setCargandoPerfil(false); });

    const revisionCarrito = carritoRevision.current;
    api
      .carrito.obtener(options)
      .then((res) => {
        if (!controller.signal.aborted && res.status === 'success' && revisionCarrito === carritoRevision.current) setBolsa(res.items.map(mapCarritoItem));
      })
      .catch(() => undefined)
      .finally(() => { if (!controller.signal.aborted) setCargandoBolsa(false); });

    const revisionPedidos = pedidosRevision.current;
    api
      .pedidos.listar(options)
      .then((res) => {
        if (!controller.signal.aborted && res.status === 'success' && revisionPedidos === pedidosRevision.current) setPedidos(res.pedidos.map(mapPedido));
      })
      .catch(() => undefined);
    return () => controller.abort();
  }, [usuario?.id, usuario?.rol, sesionVersion]);

  const recargarPedidos = useCallback(async () => {
    const token = getToken();
    if (!token) return;
    try {
      const res = await api.pedidos.listar();
      if (getToken() === token && res.status === 'success') {
        pedidosRevision.current++;
        setPedidos(res.pedidos.map(mapPedido));
      }
    } catch { /* El detalle muestra el error de conexión en su propio flujo. */ }
  }, []);

  const entrar = useCallback(async (correo: string, password: string) => {
    try {
      const res = await api.login(correo, password);
      if (res.status !== 'success' || !res.token || !res.usuario) {
        return res.message || 'No pudimos iniciar tu sesión';
      }
      setToken(res.token);
      tokenDeSesion.current = res.token;
      setUsuario(res.usuario);
      setSesionVersion((version) => version + 1);
      return null;
    } catch {
      return 'No hay conexión con la API';
    }
  }, []);

  const guardarPerfil = useCallback(async (m: Medidas) => {
    if (!sesionActiva) {
      setMedidasState(m);
      setTienePerfil(true);
      return null; // invitado: se queda solo en este dispositivo
    }

    try {
      const res = await api.medidas.guardar({ estatura: m.h, pecho: m.chest, cintura: m.waist, cadera: m.hip, corte });
      if (res.status !== 'success') return res.message || 'No pudimos guardar tus medidas';
      setMedidasState(m);
      setTienePerfil(true);
      return null;
    } catch {
      return 'No hay conexión con la API';
    }
  }, [sesionActiva, corte]);

  const añadirABolsa = useCallback(async (item: ItemBolsa) => {
    // `getToken()` (no el estado `usuario`) porque esto puede llamarse justo tras
    // `entrar()`, antes de que el contexto vuelva a renderizar.
    if (!getToken()) return 'Inicia sesión para guardar tu bolsa';
    try {
      const res = await api.carrito.agregar({
        id_variante: item.id_variante,
        cantidad: item.cantidad,
      });
      if (res.status !== 'success' || !res.items) return res.message || 'No se pudo añadir a la bolsa';
      carritoRevision.current++;
      setBolsa(res.items.map(mapCarritoItem));
      return null;
    } catch {
      return 'No hay conexión con la API';
    }
  }, []);

  const recargarBolsa = useCallback(async () => {
    const token = getToken();
    if (!token) {
      setBolsa([]);
      setCargandoBolsa(false);
      return null;
    }

    setCargandoBolsa(true);
    carritoRevision.current++;
    try {
      const res = await api.carrito.obtener();
      if (getToken() !== token) return null;
      if (res.status !== 'success') return res.message || 'No se pudo cargar la bolsa';
      setBolsa(res.items.map(mapCarritoItem));
      return null;
    } catch {
      if (getToken() !== token) return null;
      return 'No hay conexión con la API';
    } finally {
      if (getToken() === token) setCargandoBolsa(false);
    }
  }, []);

  const quitarDeBolsa = useCallback(async (idCarritoItem: number) => {
    try {
      const res = await api.carrito.quitar(idCarritoItem);
      if (res.status !== 'success' || !res.items) return res.message || 'No se pudo quitar la prenda de tu bolsa.';
      carritoRevision.current++;
      setBolsa(res.items.map(mapCarritoItem));
      return null;
    } catch {
      return 'No hay conexión con la API.';
    }
  }, []);

  const cambiarCantidad = useCallback(async (idCarritoItem: number, cantidad: number) => {
    try {
      const res = await api.carrito.cantidad(idCarritoItem, cantidad);
      if (res.status !== 'success' || !res.items) return res.message || 'No se pudo cambiar la cantidad';
      carritoRevision.current++;
      setBolsa(res.items.map(mapCarritoItem));
      return null;
    } catch {
      return 'No hay conexión con la API';
    }
  }, []);

  const guardarParaDespues = useCallback(async (idCarritoItem: number) => {
    try {
      const res = await api.carrito.guardar(idCarritoItem);
      if (res.status !== 'success' || !res.items) return res.message || 'No se pudo guardar la prenda';
      carritoRevision.current++; setBolsa(res.items.map(mapCarritoItem)); return null;
    } catch { return 'No hay conexión con la API'; }
  }, []);
  const recuperarGuardado = useCallback(async (idVariante: number) => {
    try {
      const res = await api.carrito.restaurar(idVariante);
      if (res.status !== 'success' || !res.items) return res.message || 'No se pudo recuperar la prenda';
      carritoRevision.current++; setBolsa(res.items.map(mapCarritoItem)); return null;
    } catch { return 'No hay conexión con la API'; }
  }, []);

  const borrarPerfil = useCallback(async () => {
    try {
      if (sesionActiva) {
        const res = await api.medidas.eliminar();
        if (res.status !== 'success') return res.message || 'No pudimos borrar tus medidas';
      }
      setMedidasState(MEDIDAS_INICIALES);
      setTienePerfil(false);
      localStorage.removeItem('kloset-medidas');
      localStorage.removeItem('kloset-perfil');
      return null;
    } catch {
      return 'No hay conexión con la API';
    }
  }, [sesionActiva]);

  const crearPedido = useCallback(
    async (direccion: DireccionEnvio, tarjeta: { marca: string; ultimos: string; numero: string; otp?: string }) => {
      try {
        const res = await api.pedidos.crear({
          id_direccion: direccion.id_direccion,
          direccion: direccion.direccion,
          ciudad: direccion.ciudad,
          referencia: direccion.referencia,
          marca_tarjeta: tarjeta.marca,
          ultimos_digitos: tarjeta.ultimos,
          numero_simulado: tarjeta.numero,
          otp_simulado: tarjeta.otp,
        });
        if (res.status !== 'success' || !res.pedido) return { error: res.message || 'No se pudo registrar el pedido', correoEnviado: false };
        pedidosRevision.current++;
        carritoRevision.current++;
        setPedidos((p) => [mapPedido(res.pedido as ApiPedido), ...p]);
        setBolsa([]);
        return { error: null, correoEnviado: res.correo_enviado !== false };
      } catch {
        return { error: 'No hay conexión con la API', correoEnviado: false };
      }
    },
    [],
  );

  const alternarTema = useCallback(() => setTema((actual) => (actual === 'dark' ? 'light' : 'dark')), []);
  const setCorte = useCallback((nuevoCorte: Corte) => setCorteState(nuevoCorte), []);
  const actualizarNombre = useCallback((nombre: string) => setUsuario((actual) => actual ? { ...actual, nombre } : actual), []);
  const salir = useCallback(() => {
    setToken(null);
    tokenDeSesion.current = null;
    setUsuario(null);
    setMedidasState(MEDIDAS_INICIALES);
    setTienePerfil(false);
    localStorage.removeItem('kloset-medidas');
    localStorage.removeItem('kloset-perfil');
  }, []);

  const authValue = useMemo<AuthState>(
    () => ({ usuario, cargandoSesion, intencion, sesionVersion, entrar, salir, actualizarNombre, setIntencion }),
    [usuario, cargandoSesion, intencion, sesionVersion, entrar, salir, actualizarNombre],
  );
  const themeValue = useMemo<ThemeState>(() => ({ tema, alternarTema }), [tema, alternarTema]);
  const profileValue = useMemo<ProfileState>(
    () => ({ medidas, tienePerfil, corte, cargandoPerfil, guardarPerfil, setCorte, borrarPerfil }),
    // La tolerancia vive en fit.ts; notificar este contexto actualiza las tallas derivadas.
    [medidas, tienePerfil, corte, cargandoPerfil, guardarPerfil, setCorte, borrarPerfil, toleranciaVersion],
  );
  const cartValue = useMemo<CartState>(
    () => ({ bolsa, cargandoBolsa }),
    [bolsa, cargandoBolsa],
  );
  const cartActionsValue = useMemo<CartActions>(
    () => ({ añadirABolsa, recargarBolsa, quitarDeBolsa, cambiarCantidad, guardarParaDespues, recuperarGuardado }),
    [añadirABolsa, recargarBolsa, quitarDeBolsa, cambiarCantidad, guardarParaDespues, recuperarGuardado],
  );
  const ordersValue = useMemo<OrdersState>(() => ({ pedidos, recargarPedidos }), [pedidos, recargarPedidos]);
  const ordersActionsValue = useMemo<OrdersActions>(() => ({ crearPedido }), [crearPedido]);

  return (
    <AuthContext.Provider value={authValue}>
      <ThemeContext.Provider value={themeValue}>
        <ProfileContext.Provider value={profileValue}>
          <CartContext.Provider value={cartValue}>
            <CartActionsContext.Provider value={cartActionsValue}>
              <OrdersContext.Provider value={ordersValue}>
                <OrdersActionsContext.Provider value={ordersActionsValue}>{children}</OrdersActionsContext.Provider>
              </OrdersContext.Provider>
            </CartActionsContext.Provider>
          </CartContext.Provider>
        </ProfileContext.Provider>
      </ThemeContext.Provider>
    </AuthContext.Provider>
  );
}

function useRequiredContext<T>(context: Context<T | null>, hookName: string): T {
  const ctx = useContext(context);
  if (!ctx) throw new Error(`${hookName} debe usarse dentro de KlosetProvider`);
  return ctx;
}

export function useAuth() {
  return useRequiredContext(AuthContext, 'useAuth');
}

export function useTheme() {
  return useRequiredContext(ThemeContext, 'useTheme');
}

export function useProfile() {
  return useRequiredContext(ProfileContext, 'useProfile');
}

export function useCart() {
  return useRequiredContext(CartContext, 'useCart');
}

export function useCartActions() {
  return useRequiredContext(CartActionsContext, 'useCartActions');
}

export function useOrders() {
  return useRequiredContext(OrdersContext, 'useOrders');
}

export function useOrderActions() {
  return useRequiredContext(OrdersActionsContext, 'useOrderActions');
}

export function useKloset(): KlosetState {
  const auth = useAuth();
  const theme = useTheme();
  const profile = useProfile();
  const cart = useCart();
  const cartActions = useCartActions();
  const orders = useOrders();
  const ordersActions = useOrderActions();
  return useMemo(
    () => ({ ...auth, ...theme, ...profile, ...cart, ...cartActions, ...orders, ...ordersActions }),
    [auth, theme, profile, cart, cartActions, orders, ordersActions],
  );
}
