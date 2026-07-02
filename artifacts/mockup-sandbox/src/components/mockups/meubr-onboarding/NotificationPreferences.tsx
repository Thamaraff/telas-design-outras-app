import "./_group.css";
import {
  PhoneFrame, TopNav, TitleBlock, ToggleRow, PrimaryButton, Body, Footer,
} from "./_shared/components";
import { Bell, Mail, CalendarDays, Tag } from "lucide-react";

export function NotificationPreferences() {
  return (
    <PhoneFrame>
      <div className="px-6 pt-2 shrink-0"><TopNav step={6} total={6} /></div>

      <Body className="pt-6">
        <div className="mb-anim-1">
          <TitleBlock title="Fique por dentro" subtitle="Escolha como você prefere receber novidades da comunidade." />
        </div>

        <div className="mb-anim-2 flex flex-col gap-3" style={{ marginTop: 24 }}>
          <ToggleRow icon={<Bell size={20} />} title="Notificações push" desc="Eventos e novidades perto de você" on />
          <ToggleRow icon={<Mail size={20} />} title="Novidades por e-mail" desc="Resumo do que importa, sem spam" on />
          <ToggleRow icon={<CalendarDays size={20} />} title="Resumo semanal" desc="O melhor da semana, todo domingo" />
          <ToggleRow icon={<Tag size={20} />} title="Ofertas e promoções" desc="Descontos de negócios brasileiros" />
        </div>
      </Body>

      <Footer><PrimaryButton>Concluir</PrimaryButton></Footer>
    </PhoneFrame>
  );
}
