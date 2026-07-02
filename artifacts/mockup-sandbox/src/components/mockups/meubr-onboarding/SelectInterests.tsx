import "./_group.css";
import {
  PhoneFrame, TopNav, TitleBlock, InterestChip, PrimaryButton, Body, Footer, C, sans,
} from "./_shared/components";
import {
  Utensils, CalendarDays, Briefcase, Home, Users, Plane, Palette, GraduationCap, HeartPulse, Wrench,
} from "lucide-react";

const interests = [
  { icon: <Utensils size={18} />, label: "Gastronomia", sel: true },
  { icon: <CalendarDays size={18} />, label: "Eventos", sel: true },
  { icon: <Briefcase size={18} />, label: "Trabalho", sel: false },
  { icon: <Home size={18} />, label: "Imóveis", sel: true },
  { icon: <Users size={18} />, label: "Comunidade", sel: false },
  { icon: <Plane size={18} />, label: "Viagens", sel: true },
  { icon: <Palette size={18} />, label: "Cultura", sel: false },
  { icon: <GraduationCap size={18} />, label: "Educação", sel: false },
  { icon: <HeartPulse size={18} />, label: "Saúde", sel: false },
  { icon: <Wrench size={18} />, label: "Serviços", sel: false },
];

export function SelectInterests() {
  const count = interests.filter((i) => i.sel).length;
  return (
    <PhoneFrame>
      <div className="px-6 pt-2 shrink-0"><TopNav step={3} total={6} /></div>

      <Body className="pt-6">
        <div className="mb-anim-1">
          <TitleBlock title="O que te interessa?" subtitle="Escolha os temas que você quer acompanhar. Dá para mudar depois." />
        </div>

        <div className="mb-anim-2 grid grid-cols-2 gap-2.5" style={{ marginTop: 22 }}>
          {interests.map((i) => (
            <InterestChip key={i.label} icon={i.icon} label={i.label} selected={i.sel} />
          ))}
        </div>
      </Body>

      <Footer>
        <PrimaryButton>Continuar · {count} selecionados</PrimaryButton>
      </Footer>
    </PhoneFrame>
  );
}
