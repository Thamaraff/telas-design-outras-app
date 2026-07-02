# P0 Publish Checklist

Este checklist cobre apenas os bloqueadores imediatos de publicacao.

## 1. Firebase

- Validar se o projeto Firebase correto e mesmo `meubr2`.
- Conferir [/.firebaserc](./.firebaserc) e [/firebase/.firebaserc](./firebase/.firebaserc).
- Se o projeto de producao for outro, trocar o `default` antes do deploy.

Comandos:

```bash
firebase use <SEU_PROJECT_ID>
firebase deploy --only firestore:rules,storage
firebase deploy --only functions
```

Observacao:

- Na raiz do repo existe [firebase.json](./firebase.json) apontando para `firebase/functions` e `firebase/firestore.rules`.
- Tambem existe [/firebase/firebase.json](./firebase/firebase.json). Para evitar deploy no alvo errado, rode os comandos a partir da raiz do projeto.

## 2. Android release signing

- Criar `android/key.properties` a partir de [android/key.properties.example](./android/key.properties.example).
- Garantir que o caminho do keystore e as senhas estao corretos.
- Confirmar que o keystore e o alias sao os mesmos que voce pretende usar no Google Play.

Comandos:

```bash
cp android/key.properties.example android/key.properties
```

Depois edite `android/key.properties` com os dados reais.

Build de validacao:

```bash
flutter build appbundle --release
```

## 3. Stripe production

O app agora suporta configuracao por `--dart-define`.

Obrigatorio para producao:

- `STRIPE_FORCE_TEST_MODE=false`
- `STRIPE_PUBLISHABLE_KEY_PROD=<pk_live_...>`
- `STRIPE_APPLE_MERCHANT_ID=<merchant.com.seuapp>` para iOS, se aplicavel

Opcional para mudar a chave de teste:

- `STRIPE_PUBLISHABLE_KEY_TEST=<pk_test_...>`

Exemplo Android:

```bash
flutter build appbundle --release \
  --dart-define=STRIPE_FORCE_TEST_MODE=false \
  --dart-define=STRIPE_PUBLISHABLE_KEY_PROD=pk_live_xxx
```

Exemplo iOS:

```bash
flutter build ipa --release \
  --dart-define=STRIPE_FORCE_TEST_MODE=false \
  --dart-define=STRIPE_PUBLISHABLE_KEY_PROD=pk_live_xxx \
  --dart-define=STRIPE_APPLE_MERCHANT_ID=merchant.com.meubr3
```

## 4. iOS publication readiness

- O privacy manifest ja existe em [ios/Runner/PrivacyInfo.xcprivacy](./ios/Runner/PrivacyInfo.xcprivacy).
- Validar no Xcode:
  - Signing & Capabilities
  - Push Notifications
  - Sign In with Apple
  - Bundle Identifier
  - Team
  - Archive sem erro

Build de validacao:

```bash
flutter build ipa --release
```

## 5. Store smoke tests obrigatorios

Antes de enviar para loja:

- login email
- login Google
- login Apple no iOS
- upload de imagem
- criacao/edicao de business
- push notifications
- assinatura/pagamento em ambiente correto
- abertura de telas protegidas apos login
- fluxo de logout e relogin

## 6. Pontos que continuam pendentes fora do codigo

- confirmar o project id Firebase final
- deploy das regras atualizadas
- criar `android/key.properties`
- configurar chaves live do Stripe
- validar Archive/TestFlight e AAB real
