import { useCallback, useEffect, useRef } from 'react';

export default function useParallax({ maxTilt = 0, maxOffset = 0 } = {}) {
  const ref = useRef(null);
  const frameRef = useRef(null);
  const pendingRef = useRef(null);

  const reset = useCallback(() => {
    if (frameRef.current !== null) {
      cancelAnimationFrame(frameRef.current);
      frameRef.current = null;
    }

    pendingRef.current = null;
    const element = ref.current;
    if (!element) return;

    element.style.setProperty('--parallax-x', '0px');
    element.style.setProperty('--parallax-y', '0px');
    element.style.setProperty('--tilt-x', '0deg');
    element.style.setProperty('--tilt-y', '0deg');
  }, []);

  const onPointerMove = useCallback((event) => {
    if (
      event.pointerType !== 'mouse' ||
      window.matchMedia('(prefers-reduced-motion: reduce)').matches
    ) {
      return;
    }

    const element = ref.current;
    if (!element) return;

    const bounds = element.getBoundingClientRect();
    const x = (event.clientX - bounds.left) / bounds.width - 0.5;
    const y = (event.clientY - bounds.top) / bounds.height - 0.5;
    pendingRef.current = { x, y };

    if (frameRef.current !== null) return;
    frameRef.current = requestAnimationFrame(() => {
      const current = ref.current;
      const pending = pendingRef.current;
      frameRef.current = null;
      if (!current || !pending) return;

      current.style.setProperty('--parallax-x', `${pending.x * maxOffset}px`);
      current.style.setProperty('--parallax-y', `${pending.y * maxOffset}px`);
      current.style.setProperty('--tilt-x', `${pending.y * -maxTilt}deg`);
      current.style.setProperty('--tilt-y', `${pending.x * maxTilt}deg`);
    });
  }, [maxOffset, maxTilt]);

  useEffect(() => () => {
    if (frameRef.current !== null) {
      cancelAnimationFrame(frameRef.current);
    }
  }, []);

  return { ref, onPointerMove, onPointerLeave: reset };
}
