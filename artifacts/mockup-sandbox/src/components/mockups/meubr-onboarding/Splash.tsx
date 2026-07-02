import "./_group.css";
import { PhoneFrame, WorldMapMotif, Brand, C, sans } from "./_shared/components";

export function Splash() {
  return (
    <PhoneFrame bg={C.forest} onDark>
      <div className="relative flex-1 flex flex-col min-h-0 items-center justify-center">
        <div className="absolute inset-0" style={{ background: `radial-gradient(120% 70% at 50% 35%, ${C.forest700} 0%, ${C.forest} 50%, ${C.forestDeep} 100%)` }} />
        <div className="absolute inset-x-0 top-10 bottom-40"><WorldMapMotif opacity={0.85} /></div>

        <div className="relative flex flex-col items-center mb-anim-1" style={{ marginTop: -40 }}>
          <Brand size={58} onDark />
          <div style={{ marginTop: 12, fontSize: 11, letterSpacing: "4px", color: "rgba(246,239,217,0.6)", fontFamily: sans, fontWeight: 600 }}>
            COMUNIDADE BRASILEIRA
          </div>
        </div>

        <div className="absolute mb-anim-3 flex flex-col items-center gap-3" style={{ bottom: 56 }}>
          <div style={{ width: 120, height: 3, borderRadius: 99, background: "rgba(246,239,217,0.18)", overflow: "hidden" }}>
            <div style={{ width: "55%", height: "100%", borderRadius: 99, background: C.gold }} />
          </div>
          <span style={{ fontSize: 12, color: "rgba(246,239,217,0.55)", fontFamily: sans, fontWeight: 500 }}>Conectando você ao Brasil…</span>
        </div>
      </div>
    </PhoneFrame>
  );
}
