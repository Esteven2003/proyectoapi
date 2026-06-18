import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../logic/providers/auth_provider.dart';
import '../../logic/providers/digest_provider.dart';
import '../../logic/providers/settings_provider.dart';
import '../widgets/digest_card.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  int _selectedSection = 0; // 0 = Mis Registros

  // Secciones del drawer
  static const List<Map<String, dynamic>> _drawerItems = [
    {'icon': Icons.restaurant_menu, 'label': 'Mis Registros', 'section': 0},
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ── Diálogo: agregar registro nutricional ──────────────────────────────────
  void _showAddReportDialog() {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            decoration: AppTheme.glassDecoration(
              color: const Color(0xFF1B2E20),
              opacity: 0.97,
              blur: 20,
            ),
            padding: const EdgeInsets.all(24),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Encabezado
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryIndigo.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.add_circle_outline,
                          color: AppTheme.primaryIndigo,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Nuevo Registro Nutricional',
                          style: TextStyle(
                            color: AppTheme.textMain,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close,
                          color: AppTheme.textMuted,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Título del alimento / registro
                  TextFormField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre del Alimento o Registro',
                      prefixIcon: Icon(Icons.food_bank_outlined),
                    ),
                    validator:
                        (val) =>
                            val == null || val.trim().isEmpty
                                ? 'Ingresa el nombre'
                                : null,
                  ),
                  const SizedBox(height: 16),

                  // Contenido / detalles nutricionales
                  TextFormField(
                    controller: contentController,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      labelText: 'Información Nutricional / Descripción',
                      alignLabelWithHint: true,
                      prefixIcon: Padding(
                        padding: EdgeInsets.only(bottom: 80),
                        child: Icon(Icons.notes_outlined),
                      ),
                    ),
                    validator:
                        (val) =>
                            val == null || val.trim().isEmpty
                                ? 'Ingresa el contenido'
                                : null,
                  ),
                  const SizedBox(height: 24),

                  ElevatedButton.icon(
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label: const Text('GUARDAR'),
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      final messenger = ScaffoldMessenger.of(context);
                      final provider = Provider.of<DigestProvider>(
                        context,
                        listen: false,
                      );
                      Navigator.pop(context);
                      final success = await provider.addCustomReport(
                        titleController.text.trim(),
                        contentController.text.trim(),
                      );
                      if (success && mounted) {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              '✅ Registro procesado y guardado correctamente.',
                            ),
                            backgroundColor: AppTheme.primaryIndigo,
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ── Sección 0: Mis Registros ───────────────────────────────────────────────
  Widget _buildMisRegistros(DigestProvider digestProvider) {
    final filteredDigests =
        digestProvider.digests.where((d) {
          final query = _searchQuery.toLowerCase();
          return d.title.toLowerCase().contains(query) ||
              d.summary.toLowerCase().contains(query) ||
              d.originalContent.toLowerCase().contains(query) ||
              d.category.toLowerCase().contains(query);
        }).toList();

    return Column(
      children: [
        // Barra de búsqueda
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            controller: _searchController,
            onChanged: (val) => setState(() => _searchQuery = val),
            decoration: InputDecoration(
              hintText: 'Buscar alimentos, resúmenes o categorías...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon:
                  _searchQuery.isNotEmpty
                      ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                      : null,
            ),
          ),
        ),

        // Estadística rápida
        if (digestProvider.digests.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                _StatChip(
                  icon: Icons.inventory_2_outlined,
                  label: '${digestProvider.digests.length} registros',
                  color: AppTheme.primaryIndigo,
                ),
                const SizedBox(width: 8),
                if (digestProvider.digests.any((d) => d.isPendingSync))
                  _StatChip(
                    icon: Icons.sync_problem_outlined,
                    label: 'Pendientes de sync',
                    color: Colors.orangeAccent,
                  ),
              ],
            ),
          ),

        // Lista de registros
        Expanded(
          child:
              filteredDigests.isEmpty
                  ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.no_food_outlined,
                          size: 72,
                          color: AppTheme.textMuted.withValues(alpha: 0.4),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _searchQuery.isNotEmpty
                              ? 'No se encontraron resultados'
                              : 'Aún no tienes registros nutricionales',
                          style: const TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 15,
                          ),
                        ),
                        if (_searchQuery.isEmpty) ...[
                          const SizedBox(height: 8),
                          TextButton.icon(
                            icon: const Icon(
                              Icons.add_circle_outline,
                              color: AppTheme.primaryIndigo,
                            ),
                            label: const Text(
                              'Agrega tu primer registro',
                              style: TextStyle(color: AppTheme.primaryIndigo),
                            ),
                            onPressed: _showAddReportDialog,
                          ),
                        ],
                      ],
                    ),
                  )
                  : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredDigests.length,
                    itemBuilder:
                        (context, index) =>
                            DigestCard(digest: filteredDigests[index]),
                  ),
        ),
      ],
    );
  }

  // ── Drawer lateral ────────────────────────────────────────────────────────
  Widget _buildDrawer(
    AuthProvider authProvider,
    DigestProvider digestProvider,
  ) {
    return Drawer(
      backgroundColor: const Color(0xFF0F1F14),
      child: SafeArea(
        child: Column(
          children: [
            // ── Header del drawer ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryIndigo.withValues(alpha: 0.35),
                    const Color(0xFF0F1F14),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Logo
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryIndigo.withValues(alpha: 0.5),
                          blurRadius: 18,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.eco_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Nombre de la app
                  const Text(
                    'Nutrición',
                    style: TextStyle(
                      color: AppTheme.textMain,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                  ShaderMask(
                    shaderCallback:
                        (bounds) => const LinearGradient(
                          colors: [Color(0xFF4CAF50), Color(0xFFFF8C42)],
                        ).createShader(bounds),
                    child: const Text(
                      'Yavirac',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                        height: 1.0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Badge de estado de conexión
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color:
                              digestProvider.isOnline
                                  ? AppTheme.primaryIndigo
                                  : Colors.orangeAccent,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        digestProvider.isOnline
                            ? 'Conectado · Firebase'
                            : 'Modo offline activo',
                        style: TextStyle(
                          fontSize: 11,
                          color:
                              digestProvider.isOnline
                                  ? AppTheme.primaryIndigo
                                  : Colors.orangeAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // ── Ítems de navegación ──
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  const _DrawerSectionLabel(label: 'NAVEGACIÓN'),
                  ..._drawerItems.map((item) {
                    final isSelected = _selectedSection == item['section'];
                    return _DrawerNavItem(
                      icon: item['icon'] as IconData,
                      label: item['label'] as String,
                      isSelected: isSelected,
                      onTap: () {
                        setState(
                          () => _selectedSection = item['section'] as int,
                        );
                        Navigator.pop(context);
                      },
                    );
                  }),

                  const SizedBox(height: 12),
                  const _DrawerSectionLabel(label: 'ACCIONES'),

                  _DrawerNavItem(
                    icon: Icons.add_circle_outline,
                    label: 'Nuevo Registro',
                    isSelected: false,
                    accentColor: AppTheme.secondaryTeal,
                    onTap: () {
                      Navigator.pop(context);
                      _showAddReportDialog();
                    },
                  ),
                ],
              ),
            ),

            // ── Footer: cerrar sesión ──
            const Divider(color: Color(0xFF2A4030), height: 1),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 4,
              ),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.accentRose.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: AppTheme.accentRose,
                  size: 20,
                ),
              ),
              title: const Text(
                'Cerrar Sesión',
                style: TextStyle(
                  color: AppTheme.accentRose,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              onTap: () => authProvider.signOut(),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  // ── Build principal ────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final digestProvider = Provider.of<DigestProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    final List<String> sectionTitles = ['Mis Registros'];
    final List<IconData> sectionIcons = [Icons.restaurant_menu];

    return Scaffold(
      drawer: _buildDrawer(authProvider, digestProvider),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1F14),
        elevation: 0,
        // El ícono de hamburguesa lo genera automáticamente el Scaffold
        leading: Builder(
          builder:
              (ctx) => IconButton(
                icon: const Icon(Icons.menu_rounded, color: AppTheme.textMain),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              ),
        ),
        title: Row(
          children: [
            Icon(
              sectionIcons[_selectedSection],
              color: AppTheme.primaryIndigo,
              size: 20,
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nutrición Yavirac',
                  style: TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  sectionTitles[_selectedSection],
                  style: const TextStyle(
                    color: AppTheme.textMain,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          if (digestProvider.isSyncing)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppTheme.secondaryTeal,
                    ),
                  ),
                ),
              ),
            ),
          // Botón de añadir rápido
          if (_selectedSection == 0)
            IconButton(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppTheme.primaryIndigo.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.add,
                  color: AppTheme.primaryIndigo,
                  size: 20,
                ),
              ),
              onPressed: _showAddReportDialog,
            ),
const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFF2A4030)),
        ),
      ),
      body: Column(
        children: [
          // Banner de conectividad
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
            decoration: BoxDecoration(
              color:
                  digestProvider.isOnline
                      ? AppTheme.primaryIndigo.withValues(alpha: 0.10)
                      : Colors.orangeAccent.withValues(alpha: 0.12),
              border: Border(
                bottom: BorderSide(
                  color:
                      digestProvider.isOnline
                          ? AppTheme.primaryIndigo.withValues(alpha: 0.25)
                          : Colors.orangeAccent.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  digestProvider.isOnline ? Icons.wifi : Icons.wifi_off,
                  size: 13,
                  color:
                      digestProvider.isOnline
                          ? AppTheme.primaryIndigo
                          : Colors.orangeAccent,
                ),
                const SizedBox(width: 7),
                Text(
                  digestProvider.isOnline
                      ? 'Conectado · Firebase'
                      : 'Modo Offline · Guardando cambios localmente',
                  style: TextStyle(
                    fontSize: 11,
                    color:
                        digestProvider.isOnline
                            ? AppTheme.primaryIndigo
                            : Colors.orangeAccent,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),

          // Contenido principal según sección seleccionada
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child:
                  _buildMisRegistros(digestProvider),
            ),
          ),
        ],
      ),
      floatingActionButton:
          FloatingActionButton.extended(
                backgroundColor: AppTheme.primaryIndigo,
                foregroundColor: Colors.white,
                elevation: 6,
                icon: const Icon(Icons.add),
                label: const Text(
                  'Nuevo Registro',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                onPressed: _showAddReportDialog,
              ),
    );
  }
}

// ── Widgets auxiliares del Drawer ─────────────────────────────────────────────

class _DrawerSectionLabel extends StatelessWidget {
  final String label;
  const _DrawerSectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 6),
      child: Text(
        label,
        style: const TextStyle(
          color: AppTheme.textMuted,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

class _DrawerNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final Color accentColor;
  final bool isLoading;
  final VoidCallback? onTap;

  const _DrawerNavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    this.accentColor = AppTheme.primaryIndigo,
    this.isLoading = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color:
            isSelected
                ? accentColor.withValues(alpha: 0.15)
                : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border:
            isSelected
                ? Border.all(
                  color: accentColor.withValues(alpha: 0.3),
                  width: 1,
                )
                : null,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color:
                isSelected
                    ? accentColor.withValues(alpha: 0.25)
                    : accentColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child:
              isLoading
                  ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: accentColor,
                    ),
                  )
                  : Icon(icon, color: accentColor, size: 20),
        ),
        title: Text(
          label,
          style: TextStyle(
            color: isSelected ? accentColor : AppTheme.textMain,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 14,
          ),
        ),
        trailing:
            isSelected
                ? Container(
                  width: 4,
                  height: 24,
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                )
                : null,
        onTap: onTap,
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _StatChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
