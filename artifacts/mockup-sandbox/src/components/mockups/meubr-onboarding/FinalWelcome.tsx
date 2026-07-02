import "./_group.css";
import {
  PhoneFrame, GoldButton, OutlineButton, C, display, sans,
} from "./_shared/components";

const bg = `${import.meta.env.BASE_URL}images/final-bg.png`;

export function FinalWelcome() {
  return (
    <PhoneFrame bg={C.forest} onDark>
      <div className="relative flex-1 flex flex-col min-h-0">
        <img
          src={bg}
          alt=""
          className="absolute inset-0 pointer-events-none"
          style={{ width: "100%", height: "100%", objectFit: "cover", objectPosition: "center top" }}
        />
        <div
          className="absolute inset-0 pointer-events-none"
          style={{ background: `linear-gradient(180deg, rgba(10,53,39,0.1) 0%, rgba(10,53,39,0.42) 58%, ${C.forestDeep} 92%)` }}
        />

        <div className="relative flex-1" />

        <div className="relative px-8 text-center mb-anim-2">
          <h1 style={{ fontFamily: display, fontSize: 32, lineHeight: 1.12, fontWeight: 700, color: "#F6EFD9", letterSpacing: "-0.4px" }}>
            Tudo pronto,<br />Thamara! 🎉
          </h1>
          <p style={{ fontFamily: sans, fontSize: 16, lineHeight: 1.55, color: "rgba(246,239,217,0.82)", marginTop: 14, maxWidth: 290, marginLeft: "auto", marginRight: "auto" }}>
            Bem-vinda à comunidade meuBR em Lisboa. Sua nova casa longe de casa começa aqui.
          </p>
        </div>

        <div className="relative px-7 pb-2 pt-6 mb-anim-4 flex flex-col gap-3">
          <GoldButton>Explorar o meuBR</GoldButton>
          <OutlineButton onDark>Convidar amigos</OutlineButton>
        </div>
      </div>
    </PhoneFrame>
  );
}
