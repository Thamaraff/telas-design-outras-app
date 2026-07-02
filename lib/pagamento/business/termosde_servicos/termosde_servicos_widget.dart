import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'termosde_servicos_model.dart';
export 'termosde_servicos_model.dart';

class TermosdeServicosWidget extends StatefulWidget {
  const TermosdeServicosWidget({super.key});

  static String routeName = 'termosdeServicos';
  static String routePath = '/termosdeServicos';

  @override
  State<TermosdeServicosWidget> createState() => _TermosdeServicosWidgetState();
}

class _TermosdeServicosWidgetState extends State<TermosdeServicosWidget> {
  late TermosdeServicosModel _model;
  String _termsText() => FFLocalizations.of(context).getVariableText(
        ptText:
            'Termos de Serviço — meuBR\nÚltima atualização: 21 Abril 2026\n\nBem-vindo ao meuBR. Estes Termos de Serviço regulam o uso do aplicativo, da plataforma e dos serviços relacionados. Ao criar uma conta, acessar ou utilizar o meuBR, você concorda com estes Termos.\n\n1. Sobre o meuBR\n\nO meuBR é uma plataforma destinada à divulgação de serviços, negócios, promoções e eventos voltados à comunidade brasileira no exterior. O aplicativo pode permitir que usuários naveguem por publicações comerciais, entrem em contato com anunciantes, favoritem conteúdos e publiquem informações, conforme os recursos disponíveis.\n\n2. Elegibilidade e conta\n\nPara usar determinados recursos, você poderá precisar criar uma conta e fornecer informações corretas, completas e atualizadas. Você é responsável por manter a confidencialidade dos seus dados de login e por todas as atividades realizadas em sua conta.\n\n3. Uso permitido\n\nVocê concorda em usar o meuBR apenas para fins legítimos e de acordo com estes Termos. É proibido:\n\n• publicar conteúdo falso, enganoso, ofensivo, ilegal ou fraudulento;\n• violar direitos de terceiros, incluindo propriedade intelectual, privacidade e imagem;\n• enviar spam, malware, vírus ou qualquer material nocivo;\n• usar a plataforma para práticas abusivas, discriminatórias ou enganosas;\n• manipular avaliações, favoritamentos, métricas, mensagens ou publicações.\n\n4. Conteúdo publicado por usuários e anunciantes\n\nUsuários e anunciantes são os únicos responsáveis pelas informações, imagens, links, promoções, eventos e demais conteúdos que publicarem no meuBR.\n\nO meuBR pode, mas não é obrigado a, monitorar, revisar, recusar, suspender, limitar ou remover conteúdos ou contas que violem estes Termos, a legislação aplicável ou as políticas internas da plataforma.\n\nA disponibilização de um serviço, negócio ou evento no aplicativo não representa endosso, garantia, parceria ou recomendação por parte do meuBR.\n\n5. Divulgação, serviços e eventos\n\nO meuBR funciona como plataforma de divulgação e conexão. Salvo quando indicado expressamente, o meuBR não é parte da transação entre usuários e anunciantes.\n\nCada anunciante é responsável por:\n\n• manter suas informações corretas e atualizadas;\n• cumprir a legislação aplicável ao seu serviço, negócio ou evento;\n• honrar as ofertas, informações e condições que divulgar.\n\nUsuários devem avaliar com cuidado qualquer serviço, negócio ou evento antes de contratar, pagar, comparecer ou interagir.\n\n6. Mensagens, suporte e comunicações\n\nO aplicativo pode disponibilizar ferramentas de mensagens, suporte e notificações. O uso desses recursos deve respeitar estes Termos. O meuBR poderá enviar comunicações operacionais, de segurança, suporte e notificações relacionadas à conta, mensagens, eventos, atualizações e recursos do app.\n\n7. Serviços pagos, contratações recorrentes e cancelamento\n\nAlguns serviços oferecidos pelo meuBR podem envolver contratação de divulgação comercial, publicação de negócios ou eventos, placements promocionais por período contratado ou serviços mensais de promoção.\n\nSalvo indicação diferente na oferta exibida no momento da contratação:\n\n• serviços mensais poderão ser cobrados de forma recorrente, conforme a oferta contratada;\n• o usuário pode cancelar a renovação futura quando aplicável;\n• o cancelamento não apaga automaticamente períodos já pagos ou serviços já contratados;\n• a divulgação ou publicação contratada poderá permanecer disponível até o final do ciclo ou período já pago, quando aplicável.\n\nSe a contratação for feita por Apple App Store ou Google Play, o gerenciamento da assinatura, da compra aplicável e eventuais reembolsos poderão estar sujeitos às regras da loja aplicável.\n\n8. Reembolsos e direitos do consumidor\n\nNada nestes Termos exclui, restringe ou modifica direitos do consumidor que não possam ser excluídos pela legislação aplicável, incluindo direitos previstos no Australian Consumer Law, quando aplicável. Não fazemos declarações do tipo “sem reembolso em qualquer hipótese”, pois isso pode ser incompatível com direitos legais obrigatórios.\n\nQuando permitido por lei e pela forma de pagamento utilizada, pedidos de cancelamento ou reembolso serão avaliados conforme:\n\n• a natureza do serviço contratado;\n• o estágio de execução do serviço;\n• as regras da plataforma de pagamento ou store aplicável;\n• os direitos obrigatórios do consumidor.\n\n9. Propriedade intelectual\n\nO aplicativo, sua marca, layout, software, textos, elementos visuais e demais materiais do meuBR pertencem ao meuBR ou aos seus licenciadores e são protegidos por leis aplicáveis de propriedade intelectual.\n\nVocê não pode copiar, reproduzir, modificar, distribuir, exibir, vender ou explorar qualquer parte do aplicativo sem autorização prévia por escrito, exceto quando permitido por lei.\n\nAo publicar conteúdo no app, você declara possuir os direitos necessários sobre esse conteúdo e concede ao meuBR uma licença não exclusiva, mundial, gratuita, revogável na medida permitida pela operação da plataforma, para hospedar, exibir, reproduzir e disponibilizar esse conteúdo dentro do funcionamento do serviço.\n\n10. Suspensão e encerramento de conta\n\nPodemos suspender, restringir ou encerrar contas, publicações, eventos, anúncios ou acessos, com ou sem aviso prévio, se entendermos que houve:\n\n• violação destes Termos;\n• fraude, abuso ou risco à plataforma;\n• uso ilegal ou indevido do aplicativo;\n• necessidade técnica, operacional, legal ou de segurança.\n\n11. Disponibilidade da plataforma\n\nO meuBR é fornecido “como disponível”. Podemos alterar, suspender, remover ou atualizar recursos, serviços, categorias, integrações e partes da plataforma a qualquer momento. Não garantimos disponibilidade ininterrupta, ausência de erros ou compatibilidade com todos os dispositivos e versões.\n\n12. Limitação de responsabilidade\n\nNa máxima extensão permitida por lei, o meuBR não será responsável por danos indiretos, incidentais, especiais, consequenciais, perda de lucro, perda de dados ou danos decorrentes:\n\n• do uso ou impossibilidade de uso da plataforma;\n• de conteúdo publicado por terceiros;\n• de interações entre usuários e anunciantes;\n• de eventos cancelados, alterados ou mal executados por terceiros.\n\nNada nestes Termos exclui responsabilidade que não possa ser excluída por lei.\n\n13. Privacidade\n\nO uso do meuBR também está sujeito à nossa Política de Privacidade, que descreve como coletamos, usamos e protegemos dados pessoais.\n\n14. Alterações destes Termos\n\nPodemos atualizar estes Termos periodicamente. A versão vigente será disponibilizada no aplicativo e/ou em nossos canais oficiais. O uso continuado do meuBR após a atualização poderá representar aceitação da versão revisada.\n\n15. Lei aplicável e foro\n\nEstes Termos serão regidos pelas leis aplicáveis na Austrália, sem prejuízo de direitos obrigatórios do consumidor previstos na legislação aplicável. As partes elegem os tribunais competentes da Austrália, salvo quando a lei aplicável estabelecer foro diverso de forma obrigatória.\n\n16. Contato\n\nEm caso de dúvidas sobre estes Termos, entre em contato:\nmeu.br.au.23@gmail.com',
        enText:
            'Terms of Service — meuBR\nLast updated: 21 April 2026\n\nWelcome to meuBR. These Terms of Service govern your use of the app, platform, and related services. By creating an account, accessing, or using meuBR, you agree to these Terms.\n\n1. About meuBR\n\nmeuBR is a platform designed to promote services, businesses, promotions, and events aimed at the Brazilian community abroad. The app may allow users to browse business listings, contact advertisers, save favourites, and publish content, depending on the available features.\n\n2. Eligibility and account\n\nTo use certain features, you may need to create an account and provide accurate, complete, and up-to-date information. You are responsible for keeping your login details confidential and for all activity under your account.\n\n3. Acceptable use\n\nYou agree to use meuBR only for lawful purposes and in accordance with these Terms. You must not:\n\n• publish false, misleading, offensive, illegal, or fraudulent content;\n• infringe third-party rights, including intellectual property, privacy, and image rights;\n• upload spam, malware, viruses, or harmful material;\n• use the platform for abusive, discriminatory, or deceptive conduct;\n• manipulate ratings, favourites, messages, listings, or platform metrics.\n\n4. User and advertiser content\n\nUsers and advertisers are solely responsible for the information, images, links, promotions, events, and other content they publish on meuBR.\n\nmeuBR may, but is not obligated to, monitor, review, reject, suspend, restrict, or remove content or accounts that breach these Terms, applicable law, or internal platform policies.\n\nA business, service, or event listing on the app does not constitute endorsement, warranty, partnership, or recommendation by meuBR.\n\n5. Promotion, services, and events\n\nmeuBR operates as a promotion and connection platform. Unless expressly stated otherwise, meuBR is not a party to transactions between users and advertisers.\n\nEach advertiser is responsible for:\n\n• keeping information accurate and up to date;\n• complying with applicable laws for their services, business, or event;\n• honouring the offers, statements, and conditions they publish.\n\nUsers should exercise their own judgment before purchasing, attending, booking, or otherwise engaging with any listed business, service, or event.\n\n6. Messages, support, and communications\n\nThe app may provide messaging, support, and notification tools. These resources must be used in accordance with these Terms. meuBR may send operational, security, support, and account-related communications, including notifications about messages, updates, events, and app resources.\n\n7. Paid services, recurring charges, and cancellation\n\nSome services offered by meuBR may involve commercial promotion services, publication of businesses or events, promotional placements for a contracted period, or monthly promotion services.\n\nUnless stated otherwise at the time of purchase:\n\n• monthly services may renew on a recurring basis, according to the contracted offer;\n• users may cancel future renewals when applicable;\n• cancellation does not automatically erase already-paid periods or already-contracted services;\n• the contracted promotion or publication may remain available until the end of the already-paid cycle or contracted period, where applicable.\n\nIf a purchase is made through Apple App Store or Google Play, subscription management, the applicable purchase flow, and any refunds may also be subject to the relevant store rules.\n\n8. Refunds and consumer rights\n\nNothing in these Terms excludes, restricts, or modifies any non-excludable consumer rights under applicable law, including rights that may apply under the Australian Consumer Law. We do not state that refunds are unavailable in all circumstances, because that may be inconsistent with mandatory consumer rights.\n\nWhere permitted by law and by the payment method used, cancellation and refund requests will be assessed based on:\n\n• the nature of the purchased service;\n• the stage of service delivery;\n• the rules of the relevant payment provider or app store; and\n• any mandatory consumer rights that apply.\n\n9. Intellectual property\n\nThe app, brand, layout, software, text, visuals, and other meuBR materials are owned by meuBR or its licensors and are protected by applicable intellectual property laws.\n\nYou may not copy, reproduce, modify, distribute, display, sell, or exploit any part of the app without prior written permission, except as allowed by law.\n\nBy uploading content to the app, you represent that you have the necessary rights to that content and grant meuBR a non-exclusive, worldwide, royalty-free licence, revocable to the extent permitted by platform operation, to host, display, reproduce, and make that content available within the service.\n\n10. Suspension and termination\n\nWe may suspend, restrict, or terminate accounts, publications, events, listings, or platform access, with or without notice, if we believe there has been:\n\n• a breach of these Terms;\n• fraud, abuse, or risk to the platform;\n• unlawful or improper use of the app; or\n• a technical, operational, legal, or safety need.\n\n11. Platform availability\n\nmeuBR is provided on an “as available” basis. We may change, suspend, remove, or update resources, services, categories, integrations, and parts of the platform at any time. We do not guarantee uninterrupted availability, error-free operation, or compatibility with all devices and software versions.\n\n12. Limitation of liability\n\nTo the maximum extent permitted by law, meuBR is not liable for indirect, incidental, special, consequential, punitive, or similar losses, including loss of profit or data, arising from:\n\n• use of, or inability to use, the platform;\n• content posted by third parties;\n• interactions between users and advertisers;\n• events cancelled, changed, or poorly delivered by third parties.\n\nNothing in these Terms excludes liability that cannot be excluded by law.\n\n13. Privacy\n\nUse of meuBR is also subject to our Privacy Policy, which explains how we collect, use, and protect personal information.\n\n14. Changes to these Terms\n\nWe may update these Terms from time to time. The current version will be made available in the app and/or through our official channels. Continued use of meuBR after an update may constitute acceptance of the revised Terms.\n\n15. Governing law and jurisdiction\n\nThese Terms are governed by the laws applicable in Australia, without limiting any mandatory consumer protections under applicable law. The parties submit to the competent courts of Australia, unless another forum is required by law.\n\n16. Contact\n\nIf you have questions about these Terms, contact:\nmeu.br.au.23@gmail.com',
      );

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => TermosdeServicosModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_rounded,
              color: FlutterFlowTheme.of(context).primary,
              size: 30.0,
            ),
            onPressed: () => context.pop(),
          ),
          title: Text(
            FFLocalizations.of(context).getVariableText(
              ptText: 'Termos de Serviço',
              enText: 'Terms of Service',
            ),
            style: FlutterFlowTheme.of(context).titleLarge.override(
                  fontFamily: FlutterFlowTheme.of(context).headlineMediumFamily,
                  fontSize: 22.0,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).headlineMediumIsCustom,
                ),
          ),
          centerTitle: true,
          elevation: 2.0,
        ),
        body: SafeArea(
          top: true,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              12.0,
              8.0,
              12.0,
              24.0,
            ),
            child: SingleChildScrollView(
              child: Text(
                _termsText(),
                textAlign: TextAlign.start,
                style: FlutterFlowTheme.of(context).bodyMedium.override(
                      fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
                      letterSpacing: 0.0,
                      fontWeight: FontWeight.w400,
                      lineHeight: 1.45,
                      useGoogleFonts:
                          !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
