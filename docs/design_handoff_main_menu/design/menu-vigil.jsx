/* V1 — VIGIL: Classic left-aligned stack, restrained Souls-like */
const V1_ITEMS = [
  { id: "new", label: "New Run", primary: true },
  { id: "char", label: "Character" },
  { id: "codex", label: "Bestiary" },
  { id: "ach", label: "Achievements" },
  { id: "set", label: "Settings" },
  { id: "quit", label: "Quit" },
];

function MenuVigil({ tweaks }) {
  const [hover, setHover] = React.useState("new");
  const [pressed, setPressed] = React.useState(null);

  const t = tweaks || {};
  const ash = t.ashIntensity ?? 1;
  const particleCount = Math.round(60 * (t.particleDensity ?? 1));
  const towerOpacity = (t.towerVisibility ?? 0.55);
  const menuPos = t.menuPosition || "left";

  const menuStyle = {
    left: menuPos === "left" ? "92px" : menuPos === "right" ? "auto" : "50%",
    right: menuPos === "right" ? "92px" : "auto",
    transform: menuPos === "center" ? "translateX(-50%)" : "none",
    textAlign: menuPos === "right" ? "right" : "left",
    alignItems: menuPos === "right" ? "flex-end" : "flex-start",
  };

  return (
    <div className="stage" style={{ fontFamily: t.bodyFont || "Inter, system-ui, sans-serif" }}>
      {/* Background plate */}
      <div style={{
        position: "absolute", inset: 0, zIndex: 0,
        background: `
          radial-gradient(ellipse 80% 60% at 50% 110%, oklch(0.22 0.09 30 / 0.55), transparent 60%),
          radial-gradient(ellipse 60% 50% at 50% 30%, oklch(0.14 0.012 250), transparent 70%),
          linear-gradient(180deg, oklch(0.06 0.008 250) 0%, oklch(0.10 0.012 250) 60%, oklch(0.14 0.04 30) 100%)
        `
      }} />

      {/* Distant mountain ridge */}
      <svg style={{position:"absolute", bottom: 0, left: 0, width: "100%", height: 280, zIndex: 1, opacity: 0.6}} viewBox="0 0 1280 280" preserveAspectRatio="none">
        <path d="M 0 280 L 0 220 L 80 200 L 160 230 L 240 180 L 340 210 L 440 170 L 560 200 L 680 160 L 800 200 L 920 180 L 1060 220 L 1180 190 L 1280 230 L 1280 280 Z" fill="oklch(0.10 0.01 250)" opacity="0.7"/>
        <path d="M 0 280 L 0 250 L 100 240 L 220 260 L 360 235 L 500 255 L 640 230 L 780 250 L 920 240 L 1080 260 L 1220 245 L 1280 255 L 1280 280 Z" fill="oklch(0.07 0.008 250)" opacity="0.9"/>
      </svg>

      <TowerSilhouette opacity={towerOpacity} scale={1} x={t.towerX ?? 0} />

      {/* Foreground rubble */}
      <svg style={{position:"absolute", bottom: 0, left: 0, width: "100%", height: 140, zIndex: 7, pointerEvents:"none"}} viewBox="0 0 1280 140" preserveAspectRatio="none">
        <path d="M 0 140 L 0 100 Q 80 90 180 110 L 320 95 Q 460 105 560 90 L 720 100 Q 860 92 980 105 L 1140 95 L 1280 110 L 1280 140 Z" fill="#000" opacity="0.92"/>
      </svg>

      <AshParticles count={particleCount} intensity={ash} emberRatio={0.18} seed={1} />
      <div className="vignette" />
      <div className="scanline-grain" />

      {/* Logo / title */}
      <div style={{ position: "absolute", top: 64, ...menuStyle, zIndex: 12, transform: menuPos === "center" ? "translateX(-50%)" : "none" }}>
        <div className="font-mono" style={{ fontSize: 10, letterSpacing: "0.42em", color: "var(--ink-3)", marginBottom: 14 }}>
          ⌁ THE TOWER REMEMBERS ⌁
        </div>
        <h1 className="font-display" style={{
          fontSize: 92,
          lineHeight: 0.9,
          color: "var(--ink-0)",
          textShadow: "0 0 40px oklch(0.55 0.15 35 / 0.25)",
          fontWeight: 600,
          letterSpacing: "0.12em",
        }}>
          {t.title || "MALYX"}
        </h1>
        <div style={{
          width: 180, height: 1,
          background: "linear-gradient(90deg, var(--ember) 0%, var(--rule) 60%, transparent)",
          marginTop: 18, marginLeft: menuPos === "right" ? "auto" : 0,
        }} />
        <div className="font-display" style={{
          fontSize: 11, letterSpacing: "0.4em", color: "var(--ink-2)",
          marginTop: 14, fontWeight: 400,
        }}>
          A R&nbsp;O&nbsp;G&nbsp;U&nbsp;E&nbsp;-&nbsp;L&nbsp;I&nbsp;T&nbsp;E &nbsp; A S C E N T
        </div>
      </div>

      {/* Menu stack */}
      <nav style={{
        position: "absolute", top: 320, ...menuStyle, zIndex: 13,
        display: "flex", flexDirection: "column", gap: 4,
      }}>
        {V1_ITEMS.map(item => {
          const isHover = hover === item.id;
          const isPressed = pressed === item.id;
          return (
            <button
              key={item.id}
              onMouseEnter={() => setHover(item.id)}
              onMouseDown={() => setPressed(item.id)}
              onMouseUp={() => setPressed(null)}
              onMouseLeave={() => setPressed(null)}
              style={{
                position: "relative",
                background: "transparent",
                border: "none",
                color: isHover ? "var(--ink-0)" : "var(--ink-1)",
                fontFamily: "Cinzel, serif",
                fontSize: item.primary ? 30 : 22,
                fontWeight: item.primary ? 600 : 500,
                letterSpacing: "0.22em",
                padding: "10px 0 10px 38px",
                cursor: "pointer",
                textAlign: "left",
                textTransform: "uppercase",
                transition: "color 180ms ease, transform 180ms cubic-bezier(.2,.8,.2,1), letter-spacing 200ms",
                transform: isPressed ? "translateX(2px) scale(0.98)" : isHover ? "translateX(8px)" : "translateX(0)",
                textShadow: isHover ? "0 0 24px oklch(0.7 0.17 45 / 0.5)" : "none",
              }}
            >
              {/* Selection indicator */}
              <span style={{
                position: "absolute", left: 0, top: "50%", transform: "translateY(-50%)",
                display: "flex", alignItems: "center", gap: 6,
                opacity: isHover ? 1 : 0,
                transition: "opacity 200ms",
              }}>
                <span style={{
                  width: 8, height: 8, transform: "rotate(45deg)",
                  background: "var(--ember)",
                  boxShadow: "0 0 12px var(--ember-glow), 0 0 24px var(--ember-deep)",
                }} />
                <span style={{
                  width: 16, height: 1, background: "var(--ember)",
                }} />
              </span>
              {item.label}
              {item.primary && (
                <span className="font-mono" style={{
                  fontSize: 10, letterSpacing: "0.3em",
                  color: "var(--ember)", marginLeft: 18, verticalAlign: "middle",
                  opacity: isHover ? 1 : 0.55,
                }}>
                  ▸ ASCEND
                </span>
              )}
              {/* Ember spark on hover */}
              {isHover && <HoverEmbers />}
            </button>
          );
        })}
      </nav>

      {/* Character preview card (bottom-right) */}
      <CharacterCard tweaks={t} />

      {/* Footer */}
      <InputHints items={[
        { kind: "pad", variant: "a", label: "A", action: "Select" },
        { kind: "pad", variant: "b", label: "B", action: "Back" },
        { kind: "stick", label: "L", action: "Navigate" },
        { kind: "key", label: "Enter", action: "Select" },
        { kind: "key", label: "Esc", action: "Quit" },
      ]} />
      <div className="version">v 0.4.2 · BUILD 1147 · ALPHA</div>
    </div>
  );
}

function HoverEmbers() {
  return (
    <span style={{
      position: "absolute", left: 0, top: 0, right: 0, bottom: 0, pointerEvents: "none",
    }}>
      {Array.from({ length: 8 }).map((_, i) => (
        <span key={i} style={{
          position: "absolute",
          left: `${10 + i * 6}%`,
          top: "50%",
          width: 2, height: 2,
          background: "var(--ember)",
          borderRadius: "50%",
          boxShadow: "0 0 6px var(--ember-glow)",
          animation: `emberRise ${1.2 + (i % 3) * 0.4}s ease-out ${i * 0.08}s infinite`,
        }} />
      ))}
      <style>{`
        @keyframes emberRise {
          0% { transform: translateY(0) translateX(0); opacity: 0; }
          15% { opacity: 1; }
          100% { transform: translateY(-30px) translateX(${Math.random() * 10 - 5}px); opacity: 0; }
        }
        @keyframes figBreathe {
          0%, 100% { transform: translateY(0); }
          50% { transform: translateY(-1.5px); }
        }
      `}</style>
    </span>
  );
}

function CharacterCard({ tweaks }) {
  return (
    <div style={{
      position: "absolute", right: 32, top: 96, width: 280, zIndex: 14,
      background: "linear-gradient(180deg, oklch(0.10 0.012 250 / 0.85), oklch(0.06 0.008 250 / 0.85))",
      border: "1px solid var(--rule)",
      padding: "18px 20px",
      backdropFilter: "blur(2px)",
    }}>
      <div className="font-mono" style={{
        fontSize: 9, letterSpacing: "0.32em", color: "var(--ink-3)", marginBottom: 12,
        display: "flex", justifyContent: "space-between",
      }}>
        <span>VESSEL</span><span style={{color:"var(--ember)"}}>◆ ACTIVE</span>
      </div>
      <div className="font-display" style={{ fontSize: 22, color: "var(--ink-0)", marginBottom: 4, letterSpacing: "0.1em" }}>
        ASHKEEPER
      </div>
      <div className="font-mono" style={{ fontSize: 10, color: "var(--ink-2)", letterSpacing: "0.16em", marginBottom: 14 }}>
        ECHO &middot; LV 17
      </div>

      {/* Mini figure */}
      <div style={{
        position: "relative", height: 110,
        background: "radial-gradient(ellipse at 50% 70%, oklch(0.16 0.04 30 / 0.5), transparent 70%), repeating-linear-gradient(45deg, oklch(0.08 0.008 250) 0 6px, oklch(0.10 0.008 250) 6px 12px)",
        border: "1px solid oklch(0.20 0.012 250)",
        marginBottom: 14,
        overflow: "hidden",
      }}>
        <HoodedFigure x="50%" y={8} scale={0.9} />
        <div className="font-mono" style={{
          position: "absolute", bottom: 4, left: 6, fontSize: 8,
          color: "var(--ink-3)", letterSpacing: "0.2em",
        }}>PORTRAIT</div>
      </div>

      {/* Run progress */}
      <div className="font-mono" style={{ fontSize: 9, letterSpacing: "0.28em", color: "var(--ink-3)", marginBottom: 6 }}>
        LAST ASCENT
      </div>
      <div style={{ display: "flex", justifyContent: "space-between", alignItems: "baseline", marginBottom: 10 }}>
        <span className="font-display" style={{ fontSize: 28, color: "var(--ember)" }}>FLOOR 23</span>
        <span className="font-mono" style={{ fontSize: 10, color: "var(--ink-2)" }}>/ 100</span>
      </div>

      {/* Progress bar */}
      <div style={{
        height: 4, background: "oklch(0.14 0.008 250)", border: "1px solid var(--rule)",
        position: "relative", marginBottom: 14,
      }}>
        <div style={{
          position: "absolute", left: 0, top: 0, bottom: 0, width: "23%",
          background: "linear-gradient(90deg, var(--ember-deep), var(--ember))",
          boxShadow: "0 0 8px var(--ember-glow)",
        }} />
      </div>

      {/* Stats */}
      <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: "8px 16px", fontSize: 10, fontFamily: "JetBrains Mono, monospace", letterSpacing: "0.12em" }}>
        {[
          ["DEATHS", "47"],
          ["RELICS", "12"],
          ["RUN TIME", "1:42:08"],
          ["ECHOES", "3,841"],
        ].map(([k, v]) => (
          <div key={k} style={{ display: "flex", justifyContent: "space-between", borderBottom: "1px dashed var(--rule)", paddingBottom: 4 }}>
            <span style={{ color: "var(--ink-3)" }}>{k}</span>
            <span style={{ color: "var(--ink-1)" }}>{v}</span>
          </div>
        ))}
      </div>
    </div>
  );
}

window.MenuVigil = MenuVigil;
