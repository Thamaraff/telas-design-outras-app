import "./_group.css";
import {
  PhoneFrame, GoldButton, OutlineButton, Dots, C, display, sans,
} from "./_shared/components";

const bg = `${import.meta.env.BASE_URL}images/welcome-bg.png`;

export function Welcome() {
  return (
    <PhoneFrame bg={C.forest} onDark>
      <div className="relative flex-1 flex flex-col min-h-0">
        <img
          src={bg}
          alt="meuBr — comunidade brasileira ao redor do mundo"
          className="absolute inset-0 pointer-events-none"
          style={{ width: "100%", height: "100%", objectFit: "cover", objectPosition: "center top" }}
        />
        <div
          className="absolute inset-0 pointer-events-none"
          style={{ background: `linear-gradient(180deg, rgba(11,46,33,0) 42%, ${C.forestDeep} 92%)` }}
        />

        <div className="relative flex-1" />

        <div className="relative px-7 pb-2 text-center">
          <div className="mb-anim-3">
            <h1 style={{ fontFamily: display, fontSize: 34, lineHeight: 1.1, fontWeight: 700, color: "#F6EFD9", letterSpacing: "-0.5px" }}>
              Bem-vindo ao<br />meuBR
            </h1>
            <p style={{ fontFamily: sans, fontSize: 16, lineHeight: 1.55, color: "rgba(246,239,217,0.82)", marginTop: 14, maxWidth: 300, marginLeft: "auto", marginRight: "auto" }}>
              Sua jornada na comunidade brasileira ao redor do mundo começa agora.
            </p>
          </div>

          <div className="mb-anim-4 flex justify-center" style={{ marginTop: 26 }}>
            <Dots count={4} active={0} />
          </div>

          <div className="mb-anim-5 flex flex-col gap-3" style={{ marginTop: 22 }}>
            <GoldButton>Começar</GoldButton>
            <OutlineButton onDark>Entrar</OutlineButton>
          </div>
        </div>
      </div>
    </PhoneFrame>
  );
}
