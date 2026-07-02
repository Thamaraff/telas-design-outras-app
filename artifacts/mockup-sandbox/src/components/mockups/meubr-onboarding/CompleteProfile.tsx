import "./_group.css";
import {
  PhoneFrame, TopNav, TitleBlock, TextField, PrimaryButton, Body, Footer, C, sans,
} from "./_shared/components";
import { Camera, User, Phone } from "lucide-react";

function AvatarUploader() {
  return (
    <div className="relative" style={{ width: 104, height: 104 }}>
      <div className="flex items-center justify-center" style={{ width: 104, height: 104, borderRadius: 99, background: "#EAF1EC", border: `2px solid ${C.line}` }}>
        <User size={44} color={C.forest} strokeWidth={1.6} />
      </div>
      <div className="absolute flex items-center justify-center" style={{ right: 0, bottom: 2, width: 36, height: 36, borderRadius: 99, background: C.forest, border: "3px solid #FAF6EC" }}>
        <Camera size={17} color="#F6EFD9" />
      </div>
    </div>
  );
}

export function CompleteProfile() {
  return (
    <PhoneFrame>
      <div className="px-6 pt-2 shrink-0"><TopNav step={5} total={6} /></div>

      <Body className="pt-5">
        <div className="mb-anim-1">
          <TitleBlock title="Complete seu perfil" subtitle="Adicione uma foto e seus dados para a comunidade te conhecer." />
        </div>

        <div className="mb-anim-2 flex flex-col items-center" style={{ marginTop: 24 }}>
          <AvatarUploader />
          <span style={{ marginTop: 12, fontSize: 13, fontWeight: 700, color: C.forest, fontFamily: sans }}>Adicionar foto</span>
        </div>

        <div className="mb-anim-3 flex flex-col gap-3.5" style={{ marginTop: 26 }}>
          <TextField label="Nome" placeholder="Seu nome" value="Thamara" icon={<User size={18} />} />
          <TextField label="Sobrenome" placeholder="Seu sobrenome" value="Ribeiro" icon={<User size={18} />} />
          <TextField label="Telefone (opcional)" placeholder="+351 ..." icon={<Phone size={18} />} />
        </div>
      </Body>

      <Footer><PrimaryButton>Continuar</PrimaryButton></Footer>
    </PhoneFrame>
  );
}
