import "./_group.css";
import {
  PhoneFrame, Brand, TitleBlock, TextField, PrimaryButton, SocialButton, OrDivider,
  LinkText, BackButton, Body, Footer, C, sans,
} from "./_shared/components";
import { Lock, AtSign } from "lucide-react";

export function Login() {
  return (
    <PhoneFrame>
      <div className="px-6 pt-2 shrink-0 flex items-center">
        <BackButton />
        <div className="flex-1 flex justify-center pr-10"><Brand size={40} /></div>
      </div>

      <Body className="pt-6">
        <div className="mb-anim-1">
          <TitleBlock title="Entrar" subtitle="Que bom te ver de novo. Acesse sua conta para continuar." />
        </div>

        <div className="mb-anim-2 flex flex-col gap-4" style={{ marginTop: 26 }}>
          <TextField label="E-mail" placeholder="voce@exemplo.com" value="thamara@example.com" icon={<AtSign size={18} />} />
          <TextField label="Senha" placeholder="Sua senha" value="••••••••" type="password" icon={<Lock size={18} />} />
          <div className="flex justify-end" style={{ marginTop: -4 }}>
            <span style={{ fontSize: 13.5 }}><LinkText>Esqueceu a senha?</LinkText></span>
          </div>
        </div>

        <div className="mb-anim-3" style={{ marginTop: 22 }}>
          <PrimaryButton>Entrar</PrimaryButton>
        </div>

        <div className="mb-anim-4" style={{ marginTop: 22 }}>
          <OrDivider />
        </div>

        <div className="mb-anim-4 flex flex-col gap-3" style={{ marginTop: 18 }}>
          <SocialButton provider="google" />
          <SocialButton provider="apple" />
        </div>
      </Body>

      <Footer>
        <div className="text-center" style={{ fontSize: 14, color: C.slate, fontFamily: sans, fontWeight: 500 }}>
          Não tem uma conta? <LinkText strong>Criar conta</LinkText>
        </div>
      </Footer>
    </PhoneFrame>
  );
}
