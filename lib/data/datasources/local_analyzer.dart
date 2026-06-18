class LocalAnalyzer {
  Map<String, dynamic> analyzeReport(String title, String content) {
    String category = 'Nutrición';
    final lower = content.toLowerCase();
    if (lower.contains('vitamina') || lower.contains('vitamin') || lower.contains('suplemento')) {
      category = 'Vitaminas';
    } else if (lower.contains('ejercicio') || lower.contains('fitness') || lower.contains('deporte') || lower.contains('gym')) {
      category = 'Fitness';
    } else if (lower.contains('receta') || lower.contains('ingrediente') || lower.contains('cocina') || lower.contains('preparar')) {
      category = 'Recetas';
    } else if (lower.contains('salud') || lower.contains('enfermedad') || lower.contains('médico') || lower.contains('tratamiento')) {
      category = 'Salud';
    } else if (lower.contains('investigación') || lower.contains('estudio') || lower.contains('ciencia') || lower.contains('research')) {
      category = 'Ciencia';
    }

    final words = content.split(' ');
    final snippet = words.take(15).join(' ');

    return {
      'summary': 'Análisis local completado. El registro trata sobre: "$snippet..."',
      'keyPoints': [
        'Registro analizado: "$title"',
        'Se requiere un balance de nutrientes para mejorar la salud general.',
        'Análisis local (sin conexión a servidores de IA externos).',
      ],
      'category': category,
    };
  }
}
