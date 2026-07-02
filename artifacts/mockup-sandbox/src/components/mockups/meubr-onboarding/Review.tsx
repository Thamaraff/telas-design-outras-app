import "./_group.css";
import {
  PhoneFrame, Brand, TitleBlock, SummaryRow, PrimaryButton, LinkText,
  BackButton, Body, Footer, C, sans,
} from "./_shared/components";

function Chip({ children }: { children: React.ReactNode }) {
  return (
    <span style={{ fontSize: 12, fontWeight: 700, color: C.forest, background: C.chip, borderRadius: 99, padding: "4px 10px", fontFamily: sans }}>
      {children}
    </span>
  );
}

export function Review() {
  return (
    <PhoneFrame>
      <div className="px-6 pt-2 shrink-0 flex items-center">
        <BackButton />
        <div className="flex-1 flex justify-center pr-10"><Brand size={40} /></div>
      </div>

      <Body className="pt-6">
        <div className="mb-anim-1">
          <TitleBlock title="Quase lá!" subtitle="Confira suas informações antes de entrar na comunidade." />
        </div>

        <div className="mb-anim-2" style={{ marginTop: 22, background: C.card, border: `1.5px solid ${C.line}`, borderRadius: 20, padding: "4px 18px" }}>
          <SummaryRow label="Cidade" value="Lisboa 🇵🇹" />
          <SummaryRow label="Região" value="Centro" />
          <SummaryRow label="Divulgação" value="Ativada" />
          <div style={{ padding: "15px 0" }}>
            <div style={{ color: C.slate, fontSize: 14, fontWeight: 600, fontFamily: sans, marginBottom: 10 }}>Interesses</div>
            <div className="flex flex-wrap gap-2">
              <Chip>Gastronomia</Chip><Chip>Eventos</Chip><Chip>Imóveis</Chip><Chip>Viagens</Chip>
            </div>
          </div>
        </div>

        <div className="mb-anim-3 flex justify-center" style={{ marginTop: 16 }}>
          <span style={{ fontSize: 13.5 }}><LinkText strong>Editar informações</LinkText></span>
        </div>
      </Body>

      <Footer><PrimaryButton>Começar agora</PrimaryButton></Footer>
    </PhoneFrame>
  );
}
