/* Shared atmosphere components — ash particles, tower silhouette, character */
const { useMemo } = React;

function AshParticles({ count = 60, emberRatio = 0.15, intensity = 1, seed = 0 }) {
  const particles = useMemo(() => {
    const rng = mulberry32(seed * 9301 + 49297);
    return Array.from({ length: count }).map((_, i) => {
      const isEmber = rng() < emberRatio;
      const left = rng() * 100;
      const delay = rng() * 18;
      const dur = 12 + rng() * 18;
      const drift = (rng() - 0.5) * 80;
      const size = 1 + rng() * (isEmber ? 1.5 : 2);
      const opacity = (0.3 + rng() * 0.5) * intensity;
      return { isEmber, left, delay, dur, drift, size, opacity, key: i };
    });
  }, [count, emberRatio, intensity, seed]);

  return (
    <div className="ash-layer">
      {particles.map(p => (
        <span
          key={p.key}
          className={`ash ${p.isEmber ? "ember" : ""}`}
          style={{
            left: `${p.left}%`,
            top: `-5%`,
            width: `${p.size}px`,
            height: `${p.size}px`,
            animationDuration: `${p.dur}s`,
            animationDelay: `-${p.delay}s`,
            "--drift": `${p.drift}px`,
            "--max-opacity": p.opacity,
          }}
        />
      ))}
    </div>
  );
}

function mulberry32(a) {
  return function() {
    a |= 0; a = a + 0x6D2B79F5 | 0;
    let t = a;
    t = Math.imul(t ^ t >>> 15, t | 1);
    t ^= t + Math.imul(t ^ t >>> 7, t | 61);
    return ((t ^ t >>> 14) >>> 0) / 4294967296;
  };
}

/* Distant tower silhouette — irregular gothic shape */
function TowerSilhouette({ opacity = 0.55, scale = 1, x = 0, glow = true }) {
  return (
    <svg
      className="tower-bg"
      style={{
        opacity,
        transform: `translateX(calc(-50% + ${x}px)) scale(${scale})`,
        transformOrigin: "bottom center",
      }}
      viewBox="0 0 480 720"
      preserveAspectRatio="xMidYEnd meet"
    >
      <defs>
        <linearGradient id="towerGrad" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stopColor="#000" stopOpacity="0.95" />
          <stop offset="60%" stopColor="#000" stopOpacity="0.85" />
          <stop offset="100%" stopColor="#000" stopOpacity="0.4" />
        </linearGradient>
        <radialGradient id="emberHalo" cx="0.5" cy="0.15" r="0.5">
          <stop offset="0%" stopColor="oklch(0.7 0.17 45)" stopOpacity="0.45" />
          <stop offset="40%" stopColor="oklch(0.55 0.18 35)" stopOpacity="0.18" />
          <stop offset="100%" stopColor="transparent" />
        </radialGradient>
      </defs>
      {glow && (
        <ellipse cx="240" cy="100" rx="220" ry="140" fill="url(#emberHalo)" />
      )}
      {/* Fragile, leaning, broken tower — slight tilt, jagged broken top, missing chunks */}
      <g transform="rotate(-2.4 240 720)">
        {/* Main shaft — uneven, narrowing, with gaps */}
        <path
          d="
            M 200 720
            L 198 690
            L 188 670
            L 192 600
            L 180 580
            L 184 520
            L 174 500
            L 178 420
            L 168 400
            L 174 320
            L 166 300
            L 172 230
            L 164 210
            L 172 150
            L 168 130
            L 178 100
            L 188 80
            L 200 64
            L 196 52
            L 210 38
            L 206 24
            L 220 14
            L 218 4
            L 232 0
            L 244 22
            L 240 36
            L 252 56
            L 248 72
            L 264 92
            L 274 116
            L 268 132
            L 280 156
            L 274 178
            L 286 210
            L 280 230
            L 290 260
            L 284 300
            L 296 320
            L 288 380
            L 296 410
            L 290 460
            L 300 490
            L 292 540
            L 302 570
            L 294 620
            L 300 660
            L 286 690
            L 290 720
            Z
          "
          fill="url(#towerGrad)"
        />
        {/* Crack — diagonal split through middle */}
        <path d="M 196 360 L 220 358 L 216 372 L 240 370 L 236 384 L 268 380" stroke="#000" strokeWidth="1.5" fill="none" opacity="0.9" />
        <path d="M 184 480 L 210 478 L 206 492 L 232 490" stroke="#000" strokeWidth="1.2" fill="none" opacity="0.85" />
        {/* Missing chunk — bite out of left side */}
        <path d="M 168 250 L 180 245 L 184 268 L 174 280 Z" fill="#000" opacity="0.95" />
        {/* Broken jagged top — small debris floating */}
        <path d="M 226 -2 L 230 -10 L 234 -2 Z" fill="oklch(0.06 0.012 250)" opacity="0.7" />
        <path d="M 248 14 L 252 6 L 256 16 Z" fill="oklch(0.06 0.012 250)" opacity="0.6" />
        {/* Lone window slit with ember light — only one, deep up */}
        <rect x="228" y="180" width="2" height="9" fill="oklch(0.72 0.17 45)" opacity="0.7">
          <animate attributeName="opacity" values="0.3;0.85;0.5;0.75;0.3" dur="4.2s" repeatCount="indefinite" />
        </rect>
        <rect x="240" y="320" width="1.5" height="7" fill="oklch(0.72 0.17 45)" opacity="0.5">
          <animate attributeName="opacity" values="0.2;0.6;0.3;0.5;0.2" dur="5.6s" repeatCount="indefinite" />
        </rect>
        {/* Subtle erosion — irregular pockmarks down the side */}
        <circle cx="206" cy="500" r="2" fill="#000" opacity="0.6" />
        <circle cx="280" cy="540" r="1.5" fill="#000" opacity="0.55" />
        <circle cx="194" cy="600" r="1.8" fill="#000" opacity="0.55" />
        <circle cx="274" cy="420" r="1.2" fill="#000" opacity="0.5" />
      </g>
      {/* Falling debris near tower base — tiny stones */}
      <circle cx="160" cy="710" r="1.5" fill="#000" opacity="0.8" />
      <circle cx="320" cy="708" r="2" fill="#000" opacity="0.85" />
      <circle cx="120" cy="715" r="1.2" fill="#000" opacity="0.7" />
      {/* Ground rubble suggestion — broken, jagged */}
      <path d="M 0 720 L 0 698 L 30 695 L 60 705 L 100 692 L 140 700 L 180 690 L 220 705 L 260 695 L 300 708 L 340 696 L 390 702 L 440 690 L 480 700 L 480 720 Z" fill="#000" opacity="0.75" />
    </svg>
  );
}

/* Player character — small idle silhouette, hooded figure */
function HoodedFigure({ x = "50%", y = 620, scale = 1, animated = true }) {
  return (
    <svg
      style={{
        position: "absolute",
        left: x,
        top: y,
        transform: `translateX(-50%) scale(${scale})`,
        zIndex: 3,
        pointerEvents: "none",
      }}
      width="60" height="100" viewBox="0 0 60 100"
    >
      <defs>
        <radialGradient id="figGrad" cx="0.5" cy="0.3" r="0.7">
          <stop offset="0%" stopColor="oklch(0.18 0.012 250)" />
          <stop offset="100%" stopColor="#000" />
        </radialGradient>
      </defs>
      <g style={animated ? { animation: "figBreathe 4.5s ease-in-out infinite" } : undefined}>
        {/* Cloak */}
        <path
          d="M 30 18 L 18 30 L 12 60 L 8 95 L 52 95 L 48 60 L 42 30 Z"
          fill="url(#figGrad)"
        />
        {/* Hood */}
        <path
          d="M 30 8 L 20 14 L 18 30 L 25 26 L 35 26 L 42 30 L 40 14 Z"
          fill="#000"
        />
        {/* Face shadow */}
        <ellipse cx="30" cy="22" rx="6" ry="4" fill="#000" />
        {/* Faint ember eye */}
        <circle cx="28" cy="22" r="0.6" fill="oklch(0.7 0.17 45)">
          <animate attributeName="opacity" values="0.4;1;0.6;0.9;0.4" dur="3.2s" repeatCount="indefinite" />
        </circle>
        <circle cx="32" cy="22" r="0.6" fill="oklch(0.7 0.17 45)">
          <animate attributeName="opacity" values="0.4;1;0.6;0.9;0.4" dur="3.2s" repeatCount="indefinite" />
        </circle>
      </g>
    </svg>
  );
}

/* Footer input hints */
function InputHints({ items }) {
  return (
    <div className="input-hints">
      {items.map((it, i) => (
        <span className="hint" key={i}>
          {it.kind === "key" ? <span className="key">{it.label}</span> :
           it.kind === "pad" ? <span className={`pad ${it.variant || ""}`}>{it.label}</span> :
           it.kind === "stick" ? <span className="pad" style={{borderRadius: 4}}>{it.label}</span> : null}
          <span>{it.action}</span>
        </span>
      ))}
    </div>
  );
}

Object.assign(window, { AshParticles, TowerSilhouette, HoodedFigure, InputHints });
