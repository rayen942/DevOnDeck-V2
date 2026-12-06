import { useCallback, useEffect, useRef } from 'react';
import { useNavigationType } from 'react-router-dom';
import Card from '../ui/Card.jsx';
import useParallax from '../../hooks/useParallax.js';

export default function AuthCard({ className = '', children }) {
  const navigationType = useNavigationType();
  const cardRef = useRef(null);
  const { ref, onPointerMove, onPointerLeave } = useParallax({
    maxTilt: 8,
    maxOffset: 10,
  });

  const focusFirstField = useCallback(() => {
    cardRef.current?.querySelector('input:not([type="hidden"])')?.focus({
      preventScroll: true,
    });
  }, []);

  useEffect(() => {
    if (
      navigationType !== 'PUSH' ||
      !window.matchMedia('(prefers-reduced-motion: reduce)').matches
    ) {
      return undefined;
    }

    const frame = requestAnimationFrame(focusFirstField);
    return () => cancelAnimationFrame(frame);
  }, [focusFirstField, navigationType]);

  const handleAnimationEnd = (event) => {
    if (
      event.target === event.currentTarget &&
      event.animationName === 'auth-card-enter' &&
      navigationType === 'PUSH'
    ) {
      focusFirstField();
    }
  };

  return (
    <div
      ref={ref}
      className="auth-card-stage relative z-10 w-full max-w-md"
      onPointerMove={onPointerMove}
      onPointerLeave={onPointerLeave}
    >
      <div className="auth-card-flip" onAnimationEnd={handleAnimationEnd}>
        <Card
          className={`auth-form-card relative w-full overflow-hidden p-8 sm:p-10 ${className}`}
        >
          <div ref={cardRef} className="relative z-10">{children}</div>
        </Card>
      </div>
    </div>
  );
}
