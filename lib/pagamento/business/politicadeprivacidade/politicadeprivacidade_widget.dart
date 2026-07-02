import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'politicadeprivacidade_model.dart';
export 'politicadeprivacidade_model.dart';

class PoliticadeprivacidadeWidget extends StatefulWidget {
  const PoliticadeprivacidadeWidget({super.key});

  static String routeName = 'politicadeprivacidade';
  static String routePath = '/politicadeprivacidade';

  @override
  State<PoliticadeprivacidadeWidget> createState() =>
      _PoliticadeprivacidadeWidgetState();
}

class _PoliticadeprivacidadeWidgetState
    extends State<PoliticadeprivacidadeWidget> {
  late PoliticadeprivacidadeModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  String _privacyPolicyText() => FFLocalizations.of(context).getVariableText(
        ptText:
            'Política de Privacidade — meuBR\nÚltima atualização: 30 de abril de 2026\n\nEsta Política de Privacidade explica como o meuBR coleta, usa, armazena, compartilha e protege informações pessoais quando você utiliza o aplicativo meuBR e serviços relacionados.\n\n1. Quem Somos\n\nO meuBR é uma plataforma que ajuda usuários a encontrar negócios, serviços, promoções e eventos voltados à comunidade brasileira, e ajuda anunciantes a publicar e gerenciar seus anúncios e conteúdos promocionais.\n\n2. Informações que Podemos Coletar\n\nInformações fornecidas por você\n• Nome, e-mail, telefone e dados de perfil\n• Informações de business ou evento que você decidir publicar\n• Fotos, imagens, materiais promocionais e outros conteúdos enviados\n• Mensagens, pedidos de suporte e feedback enviados a nós\n• Localização, cidade, endereço ou região informados por você\n\nInformações coletadas automaticamente\n• Tipo de dispositivo, sistema operacional, versão do app e identificadores do app\n• Dados de uso, como anúncios visualizados, buscas e interações\n• Tokens de notificação usados para envio de notificações push\n• Dados técnicos aproximados necessários para segurança, diagnósticos e desempenho\n\nInformações relacionadas à localização\nSe você conceder permissões de localização ou usar recursos relacionados à localização no app, poderemos tratar dados de localização ou endereço para viabilizar funcionalidades como cadastro de anúncio, descoberta de conteúdo, seleção de região ou busca de locais. Usamos essas informações apenas quando necessário para o recurso correspondente e conforme as permissões do seu dispositivo.\n\n3. Como Usamos as Informações\n\nPodemos usar informações pessoais para:\n• Fornecer, operar, manter e melhorar o app e serviços relacionados\n• Criar e gerenciar contas de usuários, businesses e eventos\n• Exibir anúncios, promoções e conteúdos relacionados\n• Processar solicitações, assinaturas, publicações e pagamentos\n• Enviar mensagens operacionais, respostas de suporte e notificações\n• Personalizar experiências relevantes e melhorar busca e descoberta\n• Proteger o app, prevenir abusos e cumprir obrigações legais\n\n4. Pagamentos\n\nOs pagamentos podem ser processados por provedores terceiros, como Stripe, Apple ou Google, dependendo do fluxo de pagamento usado. O meuBR não armazena dados completos de cartão. Os processadores de pagamento podem coletar e tratar informações de pagamento de acordo com seus próprios termos e obrigações legais.\n\n5. Quando Compartilhamos Informações\n\nPodemos compartilhar informações nas seguintes situações:\n• Com prestadores de serviço que ajudam a operar o app e sua infraestrutura\n• Com parceiros de pagamento, autenticação, mensagens, hospedagem, armazenamento ou análise\n• Quando exigido por lei, regulação, processo legal ou solicitação válida\n• Para proteger usuários, nossa plataforma, direitos, segurança ou operações\n• Em caso de transferência de negócio, fusão ou reorganização, quando permitido por lei\n\nNunca vendemos dados pessoais.\n\n6. Serviços de Terceiros que Utilizamos\n\nDependendo do recurso utilizado, o meuBR pode contar com fornecedores terceiros como:\n• Firebase Authentication\n• Cloud Firestore\n• Firebase Storage\n• Firebase Cloud Messaging\n• Stripe\n• Google Sign-In ou Sign in with Apple\n• Google Maps ou serviços relacionados ao Google Places\n\nEsses fornecedores podem tratar dados em nosso nome ou como operadores/controladores independentes, conforme seus próprios termos de privacidade.\n\n7. Transferências Internacionais\n\nSuas informações podem ser armazenadas ou tratadas em países diferentes do seu, inclusive por meio de provedores globais de infraestrutura. Quando aplicável, adotamos medidas razoáveis para proteger informações pessoais durante transferências internacionais.\n\n8. Retenção de Dados\n\nMantemos informações pessoais pelo tempo razoavelmente necessário para:\n• Fornecer o app e os serviços solicitados\n• Manter registros de publicações, transações e suporte\n• Resolver disputas, aplicar contratos e proteger a plataforma\n• Cumprir obrigações legais, fiscais, contábeis, antifraude ou de segurança\n\nOs períodos de retenção podem variar conforme o tipo de dado e as necessidades legais ou operacionais.\n\n9. Seus Direitos e Escolhas\n\nDependendo da sua jurisdição, você poderá:\n• Solicitar acesso às informações pessoais que mantemos sobre você\n• Solicitar correção de informações incorretas ou desatualizadas\n• Solicitar exclusão da sua conta ou de informações pessoais\n• Desativar notificações pelas configurações do dispositivo ou controles do app, quando disponíveis\n• Optar por não fornecer certas informações, observando que alguns recursos podem não funcionar corretamente\n\n10. Exclusão de Conta\n\nVocê pode solicitar a exclusão da sua conta pelo app ou pelo e-mail abaixo. Algumas informações poderão ser mantidas quando necessário por motivos legais, financeiros, de prevenção à fraude, segurança ou manutenção de registros.\n\n11. Segurança\n\nUtilizamos medidas técnicas e organizacionais razoáveis para proteger informações pessoais. Ainda assim, nenhum sistema ou método de transmissão pode ser garantido como totalmente seguro.\n\n12. Crianças\n\nO meuBR não é destinado a crianças menores de 13 anos, e não coletamos intencionalmente informações pessoais de crianças menores de 13 anos.\n\n13. Alterações nesta Política\n\nPodemos atualizar esta Política de Privacidade periodicamente. A versão atual será disponibilizada em nossos canais oficiais. O uso continuado do app após uma atualização poderá ser tratado como aceitação da política revisada, quando permitido por lei.\n\n14. Contato\n\nSe você tiver dúvidas ou pedidos relacionados à privacidade, escreva para:\nmeu.br.au.23@gmail.com',
        enText:
            'Privacy Policy — meuBR\nLast updated: April 30, 2026\n\nThis Privacy Policy explains how meuBR collects, uses, stores, shares, and protects personal information when you use the meuBR app and related services.\n\n1. Who We Are\n\nmeuBR is a platform that helps users discover businesses, services, promotions, and events aimed at the Brazilian community, and helps advertisers publish and manage their listings and promotional content.\n\n2. Information We May Collect\n\nInformation you provide\n• Name, email address, phone number, and profile details\n• Business or event information you choose to publish\n• Photos, images, promotional materials, and other uploaded content\n• Messages, support requests, and feedback you send to us\n• Location, city, address, or region information you enter\n\nInformation collected automatically\n• Device type, operating system, app version, and app identifiers\n• App usage data, such as viewed listings, searches, and interactions\n• Notification tokens used to deliver push notifications\n• Approximate technical data needed for security, diagnostics, and app performance\n\nLocation-related information\nIf you grant location-related permissions or use location tools in the app, we may process location or address information to support features such as listing setup, discovery, region selection, or place search. We only use this information as needed for the relevant feature and subject to your device permissions.\n\n3. How We Use Information\n\nWe may use personal information to:\n• Provide, operate, maintain, and improve the app and related services\n• Create and manage user, business, and event accounts\n• Display listings, promotional placements, and related content\n• Process requests, subscriptions, publications, and payments\n• Send operational messages, support responses, and notifications\n• Personalize relevant experiences and improve search and discovery\n• Protect the app, prevent abuse, and comply with legal obligations\n\n4. Payments\n\nPayments may be processed by third-party providers such as Stripe, Apple, or Google, depending on the payment flow used. meuBR does not store full payment card details. Payment processors may collect and process payment information under their own privacy terms and legal obligations.\n\n5. When We Share Information\n\nWe may share information:\n• With service providers who help us operate the app and infrastructure\n• With payment, authentication, messaging, hosting, storage, or analytics partners\n• When required to comply with law, regulation, legal process, or lawful request\n• To protect users, our platform, rights, security, or operations\n• As part of a business transfer, merger, or restructuring, where legally permitted\n\nWe do not sell personal information.\n\n6. Third-Party Services We Use\n\nDepending on the feature used, meuBR may rely on third-party providers such as:\n• Firebase Authentication\n• Cloud Firestore\n• Firebase Storage\n• Firebase Cloud Messaging\n• Stripe\n• Google Sign-In or Sign in with Apple\n• Google Maps or Google Places-related services\n\nThese providers may process data on our behalf or as independent processors/controllers according to their own privacy terms.\n\n7. International Transfers\n\nYour information may be stored or processed in countries other than your own, including through global infrastructure providers. Where applicable, we take reasonable steps to protect personal information during international transfers.\n\n8. Data Retention\n\nWe retain personal information for as long as reasonably necessary to:\n• Provide the app and requested services\n• Maintain records of publications, transactions, and support matters\n• Resolve disputes, enforce agreements, and protect the platform\n• Comply with legal, tax, accounting, fraud prevention, or security obligations\n\nRetention periods may vary depending on the type of data and legal or operational requirements.\n\n9. Your Rights and Choices\n\nDepending on your jurisdiction, you may be able to:\n• Request access to personal information we hold about you\n• Request correction of inaccurate or outdated information\n• Request deletion of your account or personal information\n• Turn off notifications through device settings or app controls, where available\n• Choose not to provide certain information, noting that some features may not work properly\n\n10. Account Deletion\n\nYou may request deletion of your account through the app or by contacting us at the email below. Some information may be retained where necessary for legal, financial, fraud prevention, security, or record-keeping reasons.\n\n11. Security\n\nWe use reasonable technical and organizational measures designed to protect personal information. However, no system or transmission method can be guaranteed to be completely secure.\n\n12. Children\n\nmeuBR is not intended for children under 13, and we do not knowingly collect personal information from children under 13.\n\n13. Changes to This Policy\n\nWe may update this Privacy Policy from time to time. The current version will be made available through our official channels. Your continued use of the app after an update may be treated as acceptance of the updated policy where permitted by law.\n\n14. Contact\n\nIf you have questions or privacy requests, contact:\nmeu.br.au.23@gmail.com',
      );

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => PoliticadeprivacidadeModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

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
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
          automaticallyImplyLeading: false,
          leading: FlutterFlowIconButton(
            borderColor: Colors.transparent,
            borderRadius: 30.0,
            borderWidth: 1.0,
            buttonSize: 60.0,
            icon: Icon(
              Icons.arrow_back_rounded,
              color: FlutterFlowTheme.of(context).primary,
              size: 30.0,
            ),
            onPressed: () async {
              context.pop();
            },
          ),
          title: Text(
            FFLocalizations.of(context).getVariableText(
              ptText: 'Política de Privacidade',
              enText: 'Privacy Policy',
            ),
            style: FlutterFlowTheme.of(context).titleLarge.override(
                  fontFamily: FlutterFlowTheme.of(context).headlineMediumFamily,
                  fontSize: 22.0,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).headlineMediumIsCustom,
                ),
          ),
          actions: [],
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
              child: Column(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Text(
                    _privacyPolicyText(),
                    textAlign: TextAlign.start,
                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                          fontFamily:
                              FlutterFlowTheme.of(context).bodyMediumFamily,
                          letterSpacing: 0.0,
                          fontWeight: FontWeight.w400,
                          lineHeight: 1.45,
                          useGoogleFonts:
                              !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
