/// Rótulos humanos das opções do Learning Profile (fonte única de exibição).
///
/// Usado pela tela de coleta e pela tela final "Tudo pronto".
const Map<String, String> _learningStyles = {
  'conversation': 'Falando',
  'visual': 'Com imagens e vídeos',
  'reading': 'Com textos e exercícios escritos',
  'auditory': 'Ouvindo e repetindo',
};

const Map<String, String> _interactionStyles = {
  'passive': 'Prefiro consumir conteúdo',
  'active': 'Gosto de participar',
  'balanced': 'Um pouco de cada',
  'immersive': 'Quero mergulhar no idioma',
};

const Map<String, String> _feedbackStyles = {
  'immediate': 'Correção imediata',
  'detailed': 'Explicações detalhadas',
  'encouraging': 'Incentivo e motivação',
  'direct': 'Direto ao ponto',
};

const Map<String, String> _communicationStyles = {
  'chat': 'Com mensagens de texto (chat)',
  'audio': 'Com áudio e comandos de voz',
  'visual': 'Com imagens, cards e exemplos visuais',
  'all': 'Uma mistura de tudo',
};

String learningStyleLabel(String style) => _learningStyles[style] ?? style;

String interactionStyleLabel(String style) =>
    _interactionStyles[style] ?? style;

String feedbackStyleLabel(String style) => _feedbackStyles[style] ?? style;

String communicationStyleLabel(String style) =>
    _communicationStyles[style] ?? style;
