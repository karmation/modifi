import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/savings_provider.dart';
import '../theme/design_tokens.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  final Set<String> _favorites = {'Compress Image', 'Merge PDF'}; // Mock favorites state

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final savings = ref.watch(savingsProvider.notifier).formattedSavings;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifi'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(DesignTokens.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Search Bar (B5)
            TextField(
              decoration: InputDecoration(
                hintText: 'Search tools...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: DesignTokens.surfaceLight,
                border: OutlineInputBorder(
                  borderRadius: DesignTokens.borderMedium,
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: DesignTokens.spacing24),
            
            // Savings Tracker (B7)
            Container(
              padding: const EdgeInsets.all(DesignTokens.spacing16),
              decoration: BoxDecoration(
                color: DesignTokens.toolGreen.withOpacity(0.1),
                borderRadius: DesignTokens.borderMedium,
              ),
              child: Row(
                children: [
                  const Icon(Icons.eco, color: DesignTokens.toolGreen),
                  const SizedBox(width: DesignTokens.spacing12),
                  Text(
                    'You\'ve saved $savings this month!',
                    style: const TextStyle(fontWeight: FontWeight.w600, color: DesignTokens.toolGreen),
                  ),
                ],
              ),
            ),
            const SizedBox(height: DesignTokens.spacing24),
            
            // Favorites Row (B5)
            if (_favorites.isNotEmpty && _searchQuery.isEmpty) ...[
              const Text(
                'Favorites',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: DesignTokens.spacing12),
              SizedBox(
                height: 80,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: _favorites.map((fav) => Padding(
                    padding: const EdgeInsets.only(right: DesignTokens.spacing12),
                    child: InkWell(
                      onTap: () {},
                      onLongPress: () {
                        setState(() {
                          _favorites.remove(fav);
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spacing16, vertical: DesignTokens.spacing12),
                        decoration: BoxDecoration(
                          color: DesignTokens.accentColor.withOpacity(0.1),
                          borderRadius: DesignTokens.borderMedium,
                        ),
                        child: Center(child: Text(fav, style: const TextStyle(fontWeight: FontWeight.w500))),
                      ),
                    ),
                  )).toList(),
                ),
              ),
              const SizedBox(height: DesignTokens.spacing24),
            ],

            if ('image tools'.contains(_searchQuery) || 'convert'.contains(_searchQuery) || 'resize'.contains(_searchQuery)) ...[
              const Text(
                'Select a toolset',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: DesignTokens.spacing16),
              _buildActionCard(
                context,
                title: 'Image Tools',
                description: 'Convert, resize, crop images',
                icon: Icons.image,
                color: DesignTokens.toolBlue,
                onTap: () => context.push('/image-tools'),
              ),
              const SizedBox(height: DesignTokens.spacing16),
            ],
            
            if ('pdf tools'.contains(_searchQuery) || 'merge'.contains(_searchQuery) || 'split'.contains(_searchQuery)) ...[
              _buildActionCard(
                context,
                title: 'PDF Tools',
                description: 'Merge, split, compress PDF files',
                icon: Icons.picture_as_pdf,
                color: DesignTokens.toolRed,
                onTap: () => context.push('/pdf-tools'),
              ),
              const SizedBox(height: DesignTokens.spacing24),
            ],
            ListTile(
              leading: const Icon(Icons.folder_outlined),
              title: const Text('My Files'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/files'),
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long),
              title: const Text('Recipes'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/recipes'), // B8 Integration
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Settings'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/settings'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 32, color: color),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      description,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
