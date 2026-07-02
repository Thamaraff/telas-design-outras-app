import "./_group.css";
import {
  PhoneFrame, TopNav, TitleBlock, ListRow, PrimaryButton, Body, Footer, C, sans,
} from "./_shared/components";
import { MapPin } from "lucide-react";

const regions = [
  { label: "Centro", sub: "Baixa, Chiado, Alfama", sel: true },
  { label: "Cascais & Estoril", sub: "Litoral oeste" },
  { label: "Sintra", sub: "Serra e arredores" },
  { label: "Oeiras", sub: "Linha de Cascais" },
  { label: "Amadora", sub: "Grande Lisboa" },
  { label: "Outra região", sub: "Não encontrei a minha" },
];

function Pin() {
  return (
    <div className="flex items-center justify-center" style={{ width: 42, height: 42, borderRadius: 13, background: C.chip }}>
      <MapPin size={20} color={C.forest} />
    </div>
  );
}

export function SelectRegion() {
  return (
    <PhoneFrame>
      <div className="px-6 pt-2 shrink-0"><TopNav step={2} total={6} /></div>

      <Body className="pt-6">
        <div className="mb-anim-1">
          <TitleBlock title="Qual a sua região?" subtitle="Em Lisboa, escolha a área onde você está para conteúdos mais próximos." />
        </div>

        <div className="mb-anim-2 flex flex-col gap-2.5" style={{ marginTop: 22 }}>
          {regions.map((r) => (
            <ListRow key={r.label} avatar={<Pin />} label={r.label} sub={r.sub} selected={r.sel} radio />
          ))}
        </div>
      </Body>

      <Footer><PrimaryButton>Continuar</PrimaryButton></Footer>
    </PhoneFrame>
  );
}
