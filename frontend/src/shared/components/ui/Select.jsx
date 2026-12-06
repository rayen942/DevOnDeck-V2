export default function Select({
  id,
  label,
  icon: Icon,
  error,
  className = '',
  children,
  ...props
}) {
  return (
    <div className={className}>
      <label htmlFor={id} className="mb-1.5 block text-sm font-semibold text-ink">
        {label}
      </label>
      <div className="auth-input-control relative">
        {Icon && (
          <Icon
            className="pointer-events-none absolute left-3.5 top-1/2 h-5 w-5 -translate-y-1/2 text-muted"
            aria-hidden="true"
          />
        )}
        <select
          id={id}
          aria-invalid={error ? 'true' : 'false'}
          aria-describedby={error ? `${id}-error` : undefined}
          className={`h-12 w-full rounded-xl border bg-white text-ink outline-none transition focus:border-brand focus:ring-2 focus:ring-brand/30 ${
            Icon ? 'pl-11' : 'pl-4'
          } pr-4 ${error ? 'border-red-600' : 'border-line'} hover:border-brand/50`}
          {...props}
        >
          {children}
        </select>
      </div>
      {error && (
        <p id={`${id}-error`} role="alert" className="mt-1.5 text-sm text-red-600">
          {error}
        </p>
      )}
    </div>
  );
}
