import { CheckCircle2, MinusCircle, TrendingUp } from 'lucide-react';

export const HIGH_MATCH_THRESHOLD = 75;
export const MEDIUM_MATCH_THRESHOLD = 50;

function getMatchLevel(percent) {
  if (percent >= HIGH_MATCH_THRESHOLD) {
    return {
      label: 'Forte correspondance',
      Icon: CheckCircle2,
      classes: 'border-emerald-300 bg-emerald-50 text-emerald-900',
    };
  }
  if (percent >= MEDIUM_MATCH_THRESHOLD) {
    return {
      label: 'Correspondance moyenne',
      Icon: TrendingUp,
      classes: 'border-amber-300 bg-amber-50 text-amber-900',
    };
  }
  return {
    label: 'Correspondance faible',
    Icon: MinusCircle,
    classes: 'border-line bg-gray-100 text-ink',
  };
}

export default function MatchBadge({ percent }) {
  const normalizedPercent = Math.max(0, Math.min(100, Math.round(Number(percent) || 0)));
  const { Icon, classes, label } = getMatchLevel(normalizedPercent);

  return (
    <div
      className={`inline-flex shrink-0 items-center gap-1.5 rounded-full border px-3 py-1 text-xs font-bold ${classes}`}
      aria-label={`Correspondance de ${normalizedPercent} %`}
      title={label}
    >
      <Icon className="h-3.5 w-3.5 shrink-0" aria-hidden="true" />
      <span>Correspondance : {normalizedPercent} %</span>
    </div>
  );
}
