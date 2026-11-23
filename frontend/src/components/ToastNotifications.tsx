import { createContext, useCallback, useContext, useEffect, useRef, useState, type ReactNode } from 'react';

export type ToastType = 'success' | 'error' | 'warning' | 'info';

type Toast = {
  id: number;
  key: string;
  type: ToastType;
  message: string;
};

type ToastContextValue = {
  notify: (message: string, type?: ToastType) => void;
};

const ToastContext = createContext<ToastContextValue | null>(null);

const TOAST_META: Record<ToastType, { label: string; icon: string }> = {
  success: { label: 'Éxito', icon: '✓' },
  error: { label: 'Error', icon: '!' },
  warning: { label: 'Atención', icon: '!' },
  info: { label: 'Información', icon: 'i' },
};

function ToastItem({ toast, onDismiss }: { toast: Toast; onDismiss: (id: number) => void }) {
  const [leaving, setLeaving] = useState(false);
  const leavingRef = useRef(false);
  const timeoutRef = useRef<number | null>(null);
  const removeTimeoutRef = useRef<number | null>(null);
  const dismiss = useCallback(() => {
    if (leavingRef.current) return;
    leavingRef.current = true;
    setLeaving(true);
    removeTimeoutRef.current = window.setTimeout(() => onDismiss(toast.id), 180);
  }, [onDismiss, toast.id]);

  const startTimer = useCallback(() => {
    if (leavingRef.current) return;
    if (timeoutRef.current !== null) window.clearTimeout(timeoutRef.current);
    timeoutRef.current = window.setTimeout(dismiss, toast.type === 'error' ? 6500 : 4500);
  }, [dismiss, toast.type]);

  const pauseTimer = useCallback(() => {
    if (timeoutRef.current !== null) window.clearTimeout(timeoutRef.current);
    timeoutRef.current = null;
  }, []);

  useEffect(() => {
    startTimer();
    return () => {
      if (timeoutRef.current !== null) window.clearTimeout(timeoutRef.current);
      if (removeTimeoutRef.current !== null) window.clearTimeout(removeTimeoutRef.current);
    };
  }, [startTimer]);

  return (
    <div
      className={`kl-store-toast kl-store-toast--${toast.type}${leaving ? ' kl-store-toast--leaving' : ''}`}
      role={toast.type === 'error' ? 'alert' : 'status'}
      aria-live={toast.type === 'error' ? 'assertive' : 'polite'}
      onMouseEnter={pauseTimer}
      onMouseLeave={startTimer}
      onFocus={pauseTimer}
      onBlur={(event) => {
        const nextTarget = event.relatedTarget;
        if (!(nextTarget instanceof Node) || !event.currentTarget.contains(nextTarget)) startTimer();
      }}
    >
      <span className="kl-store-toast-icon" aria-hidden="true">{TOAST_META[toast.type].icon}</span>
      <div className="kl-store-toast-copy">
        <strong>{TOAST_META[toast.type].label}</strong>
        <span>{toast.message}</span>
      </div>
      <button type="button" className="kl-store-toast-close" onClick={dismiss} aria-label="Cerrar notificación">
        <span aria-hidden="true">×</span>
      </button>
    </div>
  );
}

export function ToastProvider({ children }: { children: ReactNode }) {
  const [toasts, setToasts] = useState<Toast[]>([]);
  const toastsRef = useRef<Toast[]>([]);
  const activeKeys = useRef(new Set<string>());
  const recentKeys = useRef(new Map<string, number>());
  const nextId = useRef(0);

  const dismiss = useCallback((id: number) => {
    const removed = toastsRef.current.find((toast) => toast.id === id);
    if (!removed) return;
    toastsRef.current = toastsRef.current.filter((toast) => toast.id !== id);
    activeKeys.current.delete(removed.key);
    setToasts(toastsRef.current);
  }, []);

  const notify = useCallback((message: string, type: ToastType = 'info') => {
    const text = message.trim();
    if (!text) return;
    const key = `${type}:${text}`;
    const now = Date.now();
    const lastShown = recentKeys.current.get(key);
    if (activeKeys.current.has(key) || (lastShown !== undefined && now - lastShown < 1800)) return;

    for (const [recentKey, timestamp] of recentKeys.current) {
      if (now - timestamp >= 1800) recentKeys.current.delete(recentKey);
    }
    recentKeys.current.set(key, now);
    activeKeys.current.add(key);

    const next = [...toastsRef.current, { id: ++nextId.current, key, type, message: text }];
    if (next.length > 4) {
      const removed = next.shift();
      if (removed) activeKeys.current.delete(removed.key);
    }
    toastsRef.current = next;
    setToasts(next);
  }, []);

  return (
    <ToastContext.Provider value={{ notify }}>
      {children}
      <div className="kl-store-toasts" role="region" aria-label="Notificaciones">
        {toasts.map((toast) => <ToastItem key={toast.id} toast={toast} onDismiss={dismiss} />)}
      </div>
    </ToastContext.Provider>
  );
}

export function useToast() {
  const context = useContext(ToastContext);
  if (!context) throw new Error('useToast debe usarse dentro de ToastProvider');
  return context;
}
