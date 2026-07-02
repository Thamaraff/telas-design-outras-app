import "./_group.css";
import {
  PhoneFrame, Brand, TitleBlock, TextField, PrimaryButton, LinkText,
  BackButton, Body, Footer, C, sans,
} from "./_shared/components";
import { AtSign, KeyRound } from "lucide-react";

export function ForgotPassword() {
  return (
    <PhoneFrame>
      <div className="px-6 pt-2 shrink-0 flex items-center">
        <BackButton />
        <div className="flex-1 flex justify-center pr-10"><Brand size={40} /></div>
      </div>

      <Body className="pt-8">
        <div className="mb-anim-1 flex justify-center" style={{ marginBottom: 24 }}>
          <div className="flex items-center justify-center" style={{ width: 76, height: 76, borderRadius: 24, background: "#EAF1EC", border: `1.5px solid ${C.line}` }}>
            <KeyRound size={32} color={C.forest} />
          </div>
        </div>

        <div className="mb-anim-2 text-center flex flex-col items-center">
          <TitleBlock title="Recuperar senha" subtitle="Digite o e-mail da sua conta e enviaremos um link para você criar uma nova senha." />
        </div>

        <div className="mb-anim-3" style={{ marginTop: 28 }}>
          <TextField label="E-mail" placeholder="voce@exemplo.com" value="thamara@example.com" icon={<AtSign size={18} />} />
        </div>

        <div className="mb-anim-4" style={{ marginTop: 20 }}>
          <PrimaryButton>Enviar link de recuperação</PrimaryButton>
        </div>
      </Body>

      <Footer>
        <div className="text-center" style={{ fontSize: 14, color: C.slate, fontFamily: sans, fontWeight: 500 }}>
          Lembrou da senha? <LinkText strong>Voltar para entrar</LinkText>
        </div>
      </Footer>
    </PhoneFrame>
  );
}
