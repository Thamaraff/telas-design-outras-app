import React from "react";
import "../_group.css";
import { C, display, sans } from "./theme";
import {
  Wifi, BatteryFull, Signal, ChevronLeft, ChevronRight, Search, Check,
  Mail, Apple, ArrowRight,
} from "lucide-react";

const asset = (p: string) => `${import.meta.env.BASE_URL}${p.replace(/^\//, "")}`;

/* ----------------------------- Brand logo ----------------------------- */
export function Brand({ size = 34, onDark = false }: { size?: number; onDark?: boolean }) {
  return (
    <img
      src={asset("images/logo.png")}
      alt="meuBr — Eventos e Serviços Brasileiros"
      style={{
        height: Math.round(size * 1.45),
        width: "auto",
        display: "block",
        objectFit: "contain",
        filter: onDark ? "brightness(0) invert(1)" : "none",
      }}
    />
  );
}

/* ----------------------------- Status bar ----------------------------- */
export function StatusBar({ onDark = false }: { onDark?: boolean }) {
  const c = onDark ? "#F6EFD9" : C.ink;
  return (
    <div className="flex items-center justify-between px-6 pt-3 pb-1 shrink-0" style={{ fontFamily: sans }}>
      <span style={{ color: c, fontSize: 14, fontWeight: 700, letterSpacing: "0.3px" }}>9:41</span>
      <div className="flex items-center gap-1.5" style={{ color: c }}>
        <Signal size={15} strokeWidth={2.4} />
        <Wifi size={15} strokeWidth={2.4} />
        <BatteryFull size={20} strokeWidth={2} />
      </div>
    </div>
  );
}

function HomeIndicator({ onDark = false }: { onDark?: boolean }) {
  return (
    <div className="flex justify-center pb-2 pt-1 shrink-0">
      <div style={{ width: 130, height: 5, borderRadius: 99, background: onDark ? "rgba(246,239,217,0.5)" : "rgba(22,35,28,0.25)" }} />
    </div>
  );
}

/* ----------------------------- Phone frame ----------------------------- */
export function PhoneFrame({
  children, bg = C.cream, onDark = false,
}: { children: React.ReactNode; bg?: string; onDark?: boolean }) {
  return (
    <div className="min-h-screen w-full flex items-center justify-center" style={{ background: "#ECE7DA", fontFamily: sans }}>
      <div
        className="relative flex flex-col overflow-hidden"
        style={{
          width: 390, height: 844, background: bg,
          borderRadius: 44, boxShadow: "0 30px 80px -20px rgba(14,71,51,0.35), 0 0 0 10px #11140F, 0 0 0 11px #2A2D26",
        }}
      >
        <StatusBar onDark={onDark} />
        <div className="flex-1 flex flex-col min-h-0">{children}</div>
        <HomeIndicator onDark={onDark} />
      </div>
    </div>
  );
}

/* ----------------------------- World map motif ----------------------------- */
export function WorldMapMotif({ opacity = 1 }: { opacity?: number }) {
  return (
    <div className="absolute inset-0 pointer-events-none overflow-hidden" style={{ opacity }}>
      <img
        src={asset("images/worldmap.png")}
        alt=""
        style={{
          position: "absolute", inset: 0,
          width: "100%", height: "100%",
          objectFit: "cover", objectPosition: "center 30%",
        }}
      />
      <div
        className="absolute inset-0"
        style={{ background: `linear-gradient(180deg, rgba(11,46,33,0) 36%, ${C.forestDeep} 96%)` }}
      />
    </div>
  );
}

/* ----------------------------- Buttons ----------------------------- */
type BtnProps = { children: React.ReactNode; full?: boolean; className?: string; icon?: React.ReactNode };

export function PrimaryButton({ children, full = true, className = "", icon }: BtnProps) {
  return (
    <button
      className={`flex items-center justify-center gap-2 transition-transform active:scale-[0.98] ${full ? "w-full" : ""} ${className}`}
      style={{
        height: 56, borderRadius: 18, background: C.forest, color: "#F6EFD9",
        fontFamily: sans, fontWeight: 700, fontSize: 16, letterSpacing: "0.2px",
        boxShadow: "0 12px 24px -10px rgba(14,71,51,0.55)",
      }}
    >
      {children}{icon}
    </button>
  );
}

export function GoldButton({ children, full = true, className = "", icon }: BtnProps) {
  return (
    <button
      className={`flex items-center justify-center gap-2 transition-transform active:scale-[0.98] ${full ? "w-full" : ""} ${className}`}
      style={{
        height: 56, borderRadius: 18, background: C.gold, color: C.forestDeep,
        fontFamily: sans, fontWeight: 800, fontSize: 16, letterSpacing: "0.2px",
        boxShadow: "0 14px 28px -10px rgba(214,164,58,0.6)",
      }}
    >
      {children}{icon}
    </button>
  );
}

export function OutlineButton({ children, full = true, className = "", onDark = false }: BtnProps & { onDark?: boolean }) {
  return (
    <button
      className={`flex items-center justify-center gap-2 transition-colors ${full ? "w-full" : ""} ${className}`}
      style={{
        height: 56, borderRadius: 18, background: "transparent",
        border: `1.5px solid ${onDark ? "rgba(246,239,217,0.45)" : C.line}`,
        color: onDark ? "#F6EFD9" : C.ink, fontFamily: sans, fontWeight: 700, fontSize: 16,
      }}
    >
      {children}
    </button>
  );
}

export function LinkText({ children, strong = false }: { children: React.ReactNode; strong?: boolean }) {
  return <span style={{ color: C.forest, fontWeight: strong ? 800 : 700, fontFamily: sans }}>{children}</span>;
}

/* ----------------------------- Inputs ----------------------------- */
export function TextField({
  label, placeholder, value, type = "text", icon,
}: { label?: string; placeholder?: string; value?: string; type?: string; icon?: React.ReactNode }) {
  return (
    <div className="w-full">
      {label && <div style={{ color: C.slate, fontSize: 13, fontWeight: 600, marginBottom: 7, fontFamily: sans }}>{label}</div>}
      <div
        className="flex items-center gap-2.5 w-full"
        style={{ height: 56, borderRadius: 16, background: C.card, border: `1.5px solid ${C.line}`, padding: "0 16px" }}
      >
        {icon && <span style={{ color: C.slate }}>{icon}</span>}
        <span style={{ color: value ? C.ink : "#A6AEA4", fontSize: 15, fontFamily: sans, fontWeight: value ? 600 : 500 }}>
          {value || placeholder}
        </span>
        {type === "password" && <span className="ml-auto" style={{ color: C.slate, fontSize: 13, fontWeight: 600 }}>Mostrar</span>}
      </div>
    </div>
  );
}

export function SearchField({ placeholder = "Buscar" }: { placeholder?: string }) {
  return (
    <div className="flex items-center gap-2.5 w-full" style={{ height: 52, borderRadius: 16, background: C.card, border: `1.5px solid ${C.line}`, padding: "0 16px" }}>
      <Search size={18} style={{ color: C.slate }} />
      <span style={{ color: "#A6AEA4", fontSize: 15, fontFamily: sans }}>{placeholder}</span>
    </div>
  );
}

/* ----------------------------- Social buttons ----------------------------- */
export function SocialButton({ provider }: { provider: "google" | "apple" | "email" }) {
  const map = {
    google: { label: "Continuar com Google", icon: <GoogleIcon /> },
    apple: { label: "Continuar com Apple", icon: <Apple size={20} fill={C.ink} color={C.ink} /> },
    email: { label: "Continuar com e-mail", icon: <Mail size={20} color={C.forest} /> },
  }[provider];
  return (
    <button
      className="flex items-center gap-3 w-full transition-transform active:scale-[0.99]"
      style={{ height: 56, borderRadius: 16, background: C.card, border: `1.5px solid ${C.line}`, padding: "0 18px" }}
    >
      <span className="shrink-0">{map.icon}</span>
      <span style={{ color: C.ink, fontWeight: 700, fontSize: 15, fontFamily: sans }}>{map.label}</span>
    </button>
  );
}

function GoogleIcon() {
  return (
    <svg width="20" height="20" viewBox="0 0 24 24">
      <path fill="#4285F4" d="M22.56 12.25c0-.78-.07-1.53-.2-2.25H12v4.26h5.92a5.06 5.06 0 0 1-2.2 3.32v2.77h3.57c2.08-1.92 3.27-4.74 3.27-8.1z" />
      <path fill="#34A853" d="M12 23c2.97 0 5.46-.98 7.28-2.66l-3.57-2.77c-.98.66-2.23 1.06-3.71 1.06-2.86 0-5.29-1.93-6.16-4.53H2.18v2.84A11 11 0 0 0 12 23z" />
      <path fill="#FBBC05" d="M5.84 14.1a6.6 6.6 0 0 1 0-4.2V7.06H2.18a11 11 0 0 0 0 9.88l3.66-2.84z" />
      <path fill="#EA4335" d="M12 5.38c1.62 0 3.06.56 4.21 1.64l3.15-3.15C17.45 2.09 14.97 1 12 1 7.7 1 3.99 3.47 2.18 7.06l3.66 2.84C6.71 7.31 9.14 5.38 12 5.38z" />
    </svg>
  );
}

export function OrDivider({ label = "ou" }: { label?: string }) {
  return (
    <div className="flex items-center gap-3 w-full">
      <div className="flex-1" style={{ height: 1, background: C.line }} />
      <span style={{ color: C.slate, fontSize: 13, fontWeight: 600, fontFamily: sans }}>{label}</span>
      <div className="flex-1" style={{ height: 1, background: C.line }} />
    </div>
  );
}

/* ----------------------------- Headings & nav ----------------------------- */
export function TitleBlock({ title, subtitle, onDark = false }: { title: string; subtitle?: string; onDark?: boolean }) {
  return (
    <div>
      <h1 style={{ fontFamily: display, fontSize: 29, lineHeight: 1.12, fontWeight: 700, color: onDark ? "#F6EFD9" : C.ink, letterSpacing: "-0.4px" }}>
        {title}
      </h1>
      {subtitle && (
        <p style={{ fontFamily: sans, fontSize: 15, lineHeight: 1.5, color: onDark ? "rgba(246,239,217,0.8)" : C.slate, marginTop: 10, maxWidth: 320 }}>
          {subtitle}
        </p>
      )}
    </div>
  );
}

export function BackButton() {
  return (
    <button className="flex items-center justify-center shrink-0" style={{ width: 42, height: 42, borderRadius: 14, background: C.card, border: `1.5px solid ${C.line}` }}>
      <ChevronLeft size={20} color={C.ink} />
    </button>
  );
}

export function StepProgress({ step, total }: { step: number; total: number }) {
  return (
    <div className="flex items-center gap-1.5">
      {Array.from({ length: total }).map((_, i) => (
        <div key={i} style={{ height: 6, width: i === step - 1 ? 22 : 6, borderRadius: 99, background: i < step ? C.forest : C.line, transition: "all .3s" }} />
      ))}
    </div>
  );
}

export function TopNav({ step, total, showBack = true }: { step?: number; total?: number; showBack?: boolean }) {
  return (
    <div className="flex items-center justify-between">
      {showBack ? <BackButton /> : <div style={{ width: 42 }} />}
      {step && total ? <StepProgress step={step} total={total} /> : <div />}
      <div style={{ width: 42 }} />
    </div>
  );
}

export function Dots({ count, active }: { count: number; active: number }) {
  return (
    <div className="flex items-center justify-center gap-2">
      {Array.from({ length: count }).map((_, i) => (
        <div key={i} style={{ height: 7, width: i === active ? 22 : 7, borderRadius: 99, background: i === active ? C.gold : "rgba(246,239,217,0.4)", transition: "all .3s" }} />
      ))}
    </div>
  );
}

/* ----------------------------- List & selection ----------------------------- */
export function ListRow({ avatar, label, sub, selected = false, radio = false }: { avatar?: React.ReactNode; label: string; sub?: string; selected?: boolean; radio?: boolean }) {
  return (
    <div
      className="flex items-center gap-3 w-full"
      style={{
        height: 62, borderRadius: 16, padding: "0 16px",
        background: selected ? "#EAF1EC" : C.card,
        border: `1.5px solid ${selected ? C.forest : C.line}`,
      }}
    >
      {avatar && <div className="shrink-0">{avatar}</div>}
      <div className="min-w-0">
        <div style={{ color: C.ink, fontSize: 15, fontWeight: 700, fontFamily: sans }}>{label}</div>
        {sub && <div style={{ color: C.slate, fontSize: 12.5, fontFamily: sans }}>{sub}</div>}
      </div>
      <div className="ml-auto shrink-0">
        {radio ? (
          <div className="flex items-center justify-center" style={{ width: 24, height: 24, borderRadius: 99, border: `2px solid ${selected ? C.forest : C.line}`, background: selected ? C.forest : "transparent" }}>
            {selected && <Check size={14} color="#fff" strokeWidth={3} />}
          </div>
        ) : (
          <ChevronRight size={18} color={C.slate} />
        )}
      </div>
    </div>
  );
}

export function CityAvatar({ emoji }: { emoji: string }) {
  return (
    <div className="flex items-center justify-center" style={{ width: 42, height: 42, borderRadius: 13, background: C.chip, fontSize: 20 }}>
      {emoji}
    </div>
  );
}

export function InterestChip({ icon, label, selected = false }: { icon: React.ReactNode; label: string; selected?: boolean }) {
  return (
    <div
      className="flex items-center gap-2.5 transition-all"
      style={{
        height: 52, borderRadius: 15, padding: "0 16px",
        background: selected ? C.forest : C.card,
        border: `1.5px solid ${selected ? C.forest : C.line}`,
        boxShadow: selected ? "0 10px 20px -12px rgba(14,71,51,0.5)" : "none",
      }}
    >
      <span style={{ color: selected ? C.gold : C.forest }}>{icon}</span>
      <span style={{ color: selected ? "#F6EFD9" : C.ink, fontSize: 14, fontWeight: 700, fontFamily: sans }}>{label}</span>
      {selected && <Check size={15} color={C.gold} strokeWidth={3} className="ml-auto" />}
    </div>
  );
}

export function OptionCard({ icon, title, desc, selected = false }: { icon: React.ReactNode; title: string; desc: string; selected?: boolean }) {
  return (
    <div
      className="relative flex items-center gap-4 w-full transition-all"
      style={{
        borderRadius: 20, padding: "18px 18px",
        background: selected ? "#EAF1EC" : C.card,
        border: `1.5px solid ${selected ? C.forest : C.line}`,
        boxShadow: selected ? "0 16px 30px -16px rgba(14,71,51,0.4)" : "0 8px 18px -14px rgba(0,0,0,0.15)",
      }}
    >
      <div className="flex items-center justify-center shrink-0" style={{ width: 50, height: 50, borderRadius: 15, background: selected ? C.forest : C.chip }}>
        <span style={{ color: selected ? C.gold : C.forest }}>{icon}</span>
      </div>
      <div className="min-w-0">
        <div style={{ color: C.ink, fontSize: 16, fontWeight: 800, fontFamily: sans }}>{title}</div>
        <div style={{ color: C.slate, fontSize: 13, lineHeight: 1.4, fontFamily: sans, marginTop: 2 }}>{desc}</div>
      </div>
      <div className="absolute" style={{ top: 14, right: 14 }}>
        <div className="flex items-center justify-center" style={{ width: 22, height: 22, borderRadius: 99, border: `2px solid ${selected ? C.forest : C.line}`, background: selected ? C.forest : "transparent" }}>
          {selected && <Check size={13} color="#fff" strokeWidth={3} />}
        </div>
      </div>
    </div>
  );
}

export function ToggleRow({ icon, title, desc, on = false }: { icon: React.ReactNode; title: string; desc: string; on?: boolean }) {
  return (
    <div className="flex items-center gap-3.5 w-full" style={{ borderRadius: 18, padding: "16px 16px", background: C.card, border: `1.5px solid ${C.line}` }}>
      <div className="flex items-center justify-center shrink-0" style={{ width: 44, height: 44, borderRadius: 13, background: C.chip }}>
        <span style={{ color: C.forest }}>{icon}</span>
      </div>
      <div className="min-w-0 flex-1">
        <div style={{ color: C.ink, fontSize: 14.5, fontWeight: 700, fontFamily: sans }}>{title}</div>
        <div style={{ color: C.slate, fontSize: 12.5, lineHeight: 1.4, fontFamily: sans, marginTop: 1 }}>{desc}</div>
      </div>
      <div className="shrink-0 flex items-center" style={{ width: 50, height: 30, borderRadius: 99, background: on ? C.forest : "#D9D3C4", padding: 3, justifyContent: on ? "flex-end" : "flex-start" }}>
        <div style={{ width: 24, height: 24, borderRadius: 99, background: "#fff", boxShadow: "0 2px 4px rgba(0,0,0,0.2)" }} />
      </div>
    </div>
  );
}

export function SummaryRow({ label, value, last = false }: { label: string; value: React.ReactNode; last?: boolean }) {
  return (
    <div className="flex items-center justify-between" style={{ padding: "15px 0", borderBottom: last ? "none" : `1px solid ${C.line}` }}>
      <span style={{ color: C.slate, fontSize: 14, fontWeight: 600, fontFamily: sans }}>{label}</span>
      <span style={{ color: C.ink, fontSize: 14.5, fontWeight: 700, fontFamily: sans }}>{value}</span>
    </div>
  );
}

/* ----------------------------- Layout helpers ----------------------------- */
export function Body({ children, className = "" }: { children: React.ReactNode; className?: string }) {
  return <div className={`flex-1 min-h-0 overflow-y-auto mb-scroll px-6 ${className}`}>{children}</div>;
}

export function Footer({ children }: { children: React.ReactNode }) {
  return <div className="px-6 pt-3 pb-2 shrink-0">{children}</div>;
}

export { C, display, sans, ArrowRight };
