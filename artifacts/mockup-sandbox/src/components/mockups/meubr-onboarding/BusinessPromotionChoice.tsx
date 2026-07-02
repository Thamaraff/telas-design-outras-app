import "./_group.css";
import {
  PhoneFrame, TopNav, TitleBlock, OptionCard, PrimaryButton, Body, Footer, C, sans,
} from "./_shared/components";
import { Megaphone, Clock3 } from "lucide-react";

export function BusinessPromotionChoice() {
  return (
    <PhoneFrame>
      <div className="px-6 pt-2 shrink-0"><TopNav step={4} total={6} /></div>

      <Body className="pt-6">
        <div className="mb-anim-1">
          <TitleBlock title="Você quer divulgar algo?" subtitle="Anuncie seu negócio, serviço ou evento para milhares de brasileiros." />
        </div>

        <div className="mb-anim-2 flex flex-col gap-3.5" style={{ marginTop: 24 }}>
          <OptionCard
            icon={<Megaphone size={24} />}
            title="Sim, quero divulgar"
            desc="Crie anúncios e alcance a comunidade brasileira na sua cidade."
            selected
          />
          <OptionCard
            icon={<Clock3 size={24} />}
            title="Agora não"
            desc="Quero apenas explorar. Você pode ativar isso quando quiser."
          />
        </div>

        <div className="mb-anim-3" style={{ marginTop: 22, borderRadius: 18, background: "#EAF1EC", padding: "16px 18px" }}>
          <div style={{ fontSize: 13, fontWeight: 800, color: C.forest, fontFamily: sans, marginBottom: 4 }}>✨ Primeiro anúncio grátis</div>
          <div style={{ fontSize: 12.5, color: C.slate, fontFamily: sans, lineHeight: 1.45 }}>
            Novos membros ganham destaque por 7 dias ao publicar.
          </div>
        </div>
      </Body>

      <Footer><PrimaryButton>Continuar</PrimaryButton></Footer>
    </PhoneFrame>
  );
}
