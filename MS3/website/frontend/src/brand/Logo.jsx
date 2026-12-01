// Quick Bite brand: a pink badge with a lightning bolt (quick) shaped
// like a bite taken out of the corner.

export function LogoMark({ size = 36 }) {
  return (
    <svg width={size} height={size} viewBox="0 0 40 40" aria-hidden="true">
      <defs>
        <linearGradient id="qb-grad" x1="0" y1="0" x2="1" y2="1">
          <stop offset="0" stopColor="#f472b6" />
          <stop offset="1" stopColor="#db2777" />
        </linearGradient>
        <mask id="qb-bite">
          <rect width="40" height="40" fill="white" />
          <circle cx="38" cy="2" r="7" fill="black" />
          <circle cx="31" cy="0" r="4" fill="black" />
          <circle cx="40" cy="9" r="4" fill="black" />
        </mask>
      </defs>
      <rect width="40" height="40" rx="11" fill="url(#qb-grad)" mask="url(#qb-bite)" />
      <path d="M22.5 7 L12 22 h7 l-2.5 11 L28 17 h-7.2 z" fill="white" />
    </svg>
  );
}

export default function Logo({ size = 36, suffix, light = false }) {
  return (
    <span className="inline-flex items-center gap-2.5">
      <LogoMark size={size} />
      <span className={`font-extrabold tracking-tight ${light ? 'text-white' : 'text-pink-500'}`} style={{ fontSize: size * 0.55 }}>
        Quick<span className={light ? 'text-white' : 'text-slate-900'}>Bite</span>
      </span>
      {suffix && <span className="text-sm font-medium text-slate-400">{suffix}</span>}
    </span>
  );
}
