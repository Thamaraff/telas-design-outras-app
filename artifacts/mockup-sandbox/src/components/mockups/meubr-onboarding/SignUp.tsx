import "./_group.css";
import {
  PhoneFrame, Brand, TitleBlock, TextField, PrimaryButton, SocialButton, OrDivider,
  LinkText, BackButton, Body, Footer, C, sans,
} from "./_shared/components";
import { User, AtSign, Lock } from "lucide-react";

export function SignUp() {
  return (
    <PhoneFrame>
      <div className="px-6 pt-2 shrink-0 flex items-center">
        <BackButton />
        <div className="flex-1 flex justify-center pr-10"><Brand size={40} /></div>
      </div>

      <Body className="pt-5">
        <div className="mb-anim-1">
          <TitleBlock title="Crie sua conta" subtitle="Junte-se à maior comunidade brasileira no exterior." />
        </div>

        <div className="mb-anim-2 flex flex-col gap-3.5" style={{ marginTop: 22 }}>
          <TextField label="Nome completo" placeholder="Como podemos te chamar?" value="Thamara Ribeiro" icon={<User size={18} />} />
          <TextField label="E-mail" placeholder="voce@exemplo.com" value="thamara@example.com" icon={<AtSign size={18} />} />
          <TextField label="Senha" placeholder="Crie uma senha segura" value="••••••••" type="password" icon={<Lock size={18} />} />
        </div>

        <div className="mb-anim-3" style={{ marginTop: 20 }}>
          <PrimaryButton>Criar conta</PrimaryButton>
        </div>

        <div className="mb-anim-4" style={{ marginTop: 20 }}><OrDivider /></div>

        <div className="mb-anim-4 flex flex-col gap-3" style={{ marginTop: 16 }}>
          <SocialButton provider="google" />
          <SocialButton provider="apple" />
        </div>

        <p className="text-center" style={{ fontSize: 11.5, color: C.slate, fontFamily: sans, marginTop: 18, lineHeight: 1.5, padding: "0 8px" }}>
          Ao continuar, você concorda com os <LinkText>Termos</LinkText> e a <LinkText>Política de Privacidade</LinkText>.
        </p>
      </Body>

      <Footer>
        <div className="text-center" style={{ fontSize: 14, color: C.slate, fontFamily: sans, fontWeight: 500 }}>
          Já tem uma conta? <LinkText strong>Entrar</LinkText>
        </div>
      </Footer>
    </PhoneFrame>
  );
}
