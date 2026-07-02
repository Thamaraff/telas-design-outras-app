String normalizeBusinessCategory(String? raw) {
  final value = (raw ?? '').trim();
  final lower = value.toLowerCase();

  switch (lower) {
    case 'alimentação':
    case 'alimentacao':
    case 'comida':
      return 'Comida';
    case 'beleza & estética':
    case 'beleza & estetica':
    case 'beleza':
      return 'Beleza';
    case 'saúde & fitness':
    case 'saude & fitness':
    case 'saúde e fitness':
    case 'saude e fitness':
    case 'bem estar':
      return 'Bem Estar';
    case 'educação':
    case 'educacao':
    case 'cursos e consultorias':
      return 'Cursos e Consultorias';
    case 'serviços gerais':
    case 'servicos gerais':
    case 'general services':
      return 'Serviços Gerais';
    case 'profissional':
    case 'professional':
      return 'Profissional';
    case 'acomodação':
    case 'acomodacao':
    case 'accommodation':
      return 'Acomodação';
    case 'outros':
    case 'others':
      return 'Outros';
    default:
      return value;
  }
}

List<String> businessCategoryQueryVariants(String? raw) {
  final canonical = normalizeBusinessCategory(raw);
  switch (canonical) {
    case 'Comida':
      return const ['Comida', 'Alimentação', 'Food'];
    case 'Beleza':
      return const ['Beleza', 'Beleza & Estética', 'Beauty & Aesthetics'];
    case 'Bem Estar':
      return const ['Bem Estar', 'Saúde & Fitness', 'Health & Fitness'];
    case 'Cursos e Consultorias':
      return const ['Cursos e Consultorias', 'Educação', 'Education'];
    case 'Serviços Gerais':
      return const ['Serviços Gerais', 'General Services'];
    case 'Profissional':
      return const ['Profissional', 'Professional'];
    case 'Acomodação':
      return const ['Acomodação', 'Accommodation'];
    case 'Outros':
      return const ['Outros', 'Others'];
    default:
      return canonical.isEmpty ? const <String>[] : <String>[canonical];
  }
}
