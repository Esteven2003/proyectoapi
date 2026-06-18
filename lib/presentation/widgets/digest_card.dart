import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/models/digest_model.dart';
import '../theme/app_theme.dart';

class DigestCard extends StatefulWidget {
  final DigestModel digest;

  const DigestCard({super.key, required this.digest});

  @override
  State<DigestCard> createState() => _DigestCardState();
}

class _DigestCardState extends State<DigestCard> with SingleTickerProviderStateMixin {
  bool _isExpanded = false;

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'nutrition':
      case 'nutrición':
        return AppTheme.primaryIndigo;       // Verde esmeralda
      case 'vitamins':
      case 'vitaminas':
        return const Color(0xFF66BB6A);      // Verde claro
      case 'fitness':
        return AppTheme.secondaryTeal;       // Naranja cálido
      case 'recipes':
      case 'recetas':
        return const Color(0xFFFFCA28);      // Amarillo dorado
      case 'health':
      case 'salud':
        return const Color(0xFF26C6DA);      // Celeste
      case 'science':
      case 'ciencia':
        return const Color(0xFF10B981);      // Esmeralda
      case 'pending sync':
        return Colors.orangeAccent;
      default:
        return AppTheme.secondaryTeal;
    }
  }

  @override
  Widget build(BuildContext context) {
    final catColor = _getCategoryColor(widget.digest.category);
    final dateStr = DateFormat('dd MMM yyyy, hh:mm a').format(widget.digest.createdAt);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.digest.isPendingSync
              ? Colors.orangeAccent.withValues(alpha: 0.4)
              : const Color(0xFF2E3A52),
          width: widget.digest.isPendingSync ? 1.5 : 1,
        ),
        boxShadow: widget.digest.isPendingSync
            ? [
                BoxShadow(
                  color: Colors.orangeAccent.withValues(alpha: 0.1),
                  blurRadius: 10,
                  spreadRadius: 1,
                )
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Card Header / Top Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Category Chip
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: catColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: catColor.withValues(alpha: 0.3), width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.digest.isPendingSync) ...[
                        const _PulsingDot(color: Colors.orangeAccent),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        widget.digest.category.toUpperCase(),
                        style: TextStyle(
                          color: catColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
                // Timestamp
                Text(
                  dateStr,
                  style: const TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          // Card Main Title (Original Title - Prominently featured)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              widget.digest.title,
              style: const TextStyle(
                color: AppTheme.textMain,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // Short AI Summary Section
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Text(
              widget.digest.summary,
              style: const TextStyle(
                color: Color(0xFFE2E8F0),
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ),

          // Expandable section wrapper
          ClipRect(
            child: AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: _isExpanded
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Divider(color: Color(0xFF2E3A52), height: 24),
                          
                          // Key points if available and not pending sync
                          if (widget.digest.keyPoints.isNotEmpty) ...[
                            const Row(
                              children: [
                                Icon(Icons.auto_awesome_outlined, size: 16, color: AppTheme.secondaryTeal),
                                SizedBox(width: 6),
                                Text(
                                  'Análisis Nutricional (IA)',
                                  style: TextStyle(
                                    color: AppTheme.secondaryTeal,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ...widget.digest.keyPoints.map((point) => Padding(
                                  padding: const EdgeInsets.only(bottom: 6, left: 4),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('• ', style: TextStyle(color: AppTheme.secondaryTeal, fontWeight: FontWeight.bold)),
                                      Expanded(
                                        child: Text(
                                          point,
                                          style: const TextStyle(color: AppTheme.textMain, fontSize: 13),
                                        ),
                                      ),
                                    ],
                                  ),
                                )),
                            const SizedBox(height: 16),
                          ],

                          // Sección de contenido original
                          const Row(
                            children: [
                              Icon(Icons.receipt_long_outlined, size: 16, color: AppTheme.primaryIndigo),
                              SizedBox(width: 6),
                              Text(
                                'Registro Original Ingresado',
                                style: TextStyle(
                                  color: AppTheme.primaryIndigo,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              widget.digest.originalContent,
                              style: const TextStyle(
                                color: AppTheme.textMuted,
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),

          // Bottom Tap-to-Expand bar
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: Color(0xFF2E3A52), width: 0.8),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _isExpanded ? 'Ver Menos' : 'Ver Contenido Completo',
                    style: const TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: AppTheme.textMuted,
                    size: 16,
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

// Sub-widget for a pulsing dot indicator (used for offline pending items)
class _PulsingDot extends StatefulWidget {
  final Color color;

  const _PulsingDot({required this.color});

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color.withValues(alpha: 0.3 + (_controller.value * 0.7)),
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: _controller.value * 0.5),
                blurRadius: 4,
                spreadRadius: 2 * _controller.value,
              )
            ],
          ),
        );
      },
    );
  }
}
