import "./_group.css";
import {
  PhoneFrame, TopNav, TitleBlock, SearchField, ListRow, CityAvatar,
  PrimaryButton, Body, Footer, C, sans,
} from "./_shared/components";

const cities = [
  { emoji: "🇵🇹", label: "Lisboa", sub: "Portugal", sel: true },
  { emoji: "🇬🇧", label: "Londres", sub: "Reino Unido" },
  { emoji: "🇮🇪", label: "Dublin", sub: "Irlanda" },
  { emoji: "🇺🇸", label: "Nova York", sub: "Estados Unidos" },
  { emoji: "🇨🇦", label: "Toronto", sub: "Canadá" },
  { emoji: "🇫🇷", label: "Paris", sub: "França" },
];

export function SelectCity() {
  return (
    <PhoneFrame>
      <div className="px-6 pt-2 shrink-0"><TopNav step={1} total={6} /></div>

      <Body className="pt-6">
        <div className="mb-anim-1">
          <TitleBlock title="Onde você mora?" subtitle="Escolha sua cidade para ver tudo que acontece perto de você." />
        </div>

        <div className="mb-anim-2" style={{ marginTop: 20 }}>
          <SearchField placeholder="Buscar cidade ou país" />
        </div>

        <div className="mb-anim-3" style={{ marginTop: 22, marginBottom: 10 }}>
          <span style={{ fontSize: 12.5, fontWeight: 700, letterSpacing: "0.5px", color: C.slate, fontFamily: sans, textTransform: "uppercase" }}>
            Cidades populares
          </span>
        </div>

        <div className="mb-anim-3 flex flex-col gap-2.5">
          {cities.map((c) => (
            <ListRow key={c.label} avatar={<CityAvatar emoji={c.emoji} />} label={c.label} sub={c.sub} selected={c.sel} radio />
          ))}
        </div>
      </Body>

      <Footer><PrimaryButton>Continuar</PrimaryButton></Footer>
    </PhoneFrame>
  );
}
