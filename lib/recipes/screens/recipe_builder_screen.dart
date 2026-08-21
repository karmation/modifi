import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../../theme/design_tokens.dart';
import '../../image_tools/compress/compress_screen.dart';
import '../../theme/design_tokens.dart';

class RecipeBuilderScreen extends StatefulWidget {
  const RecipeBuilderScreen({super.key});

  @override
  State<RecipeBuilderScreen> createState() => _RecipeBuilderScreenState();
}

class _RecipeBuilderScreenState extends State<RecipeBuilderScreen> {
  final List<RecipeStep> _steps = [];
  final TextEditingController _nameController = TextEditingController();

  void _addStep() async {
    // Navigate to a full-screen tool picker wizard.
    // In a full implementation, this opens a generic tool picker list.
    // We demonstrate it here specifically for CompressImage.
    
    // We push the actual CompressScreen in configure mode
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => const CompressScreen(isConfigureMode: true),
      ),
    );

    if (result != null) {
      setState(() {
        _steps.add(RecipeStep(
          action: RecipeAction.values.firstWhere((e) => e.name == result['action']),
          configuration: result['config'],
          title: 'Compress Image (${result['config']['quality']}%)',
        ));
      });
    }
  }

  void _saveRecipe() {
    if (_nameController.text.isEmpty || _steps.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide a name and at least one step.')),
      );
      return;
    }
    // Save recipe to local storage logic here
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Build Recipe'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveRecipe,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(DesignTokens.spacing16),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Recipe Name',
                filled: true,
                fillColor: DesignTokens.surfaceLight,
                border: OutlineInputBorder(
                  borderRadius: DesignTokens.borderMedium,
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: DesignTokens.spacing24),
            Expanded(
              child: _steps.isEmpty
                  ? Center(
                      child: Text(
                        'No steps yet.\nTap + to add a tool to the chain.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: DesignTokens.textSecondaryLight),
                      ),
                    )
                  : ReorderableListView.builder(
                      itemCount: _steps.length,
                      onReorder: (oldIndex, newIndex) {
                        setState(() {
                          if (oldIndex < newIndex) {
                            newIndex -= 1;
                          }
                          final item = _steps.removeAt(oldIndex);
                          _steps.insert(newIndex, item);
                        });
                      },
                      itemBuilder: (context, index) {
                        final step = _steps[index];
                        return Card(
                          key: ValueKey(step.hashCode),
                          margin: const EdgeInsets.only(bottom: DesignTokens.spacing8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: DesignTokens.accentColor,
                              child: Text('${index + 1}', style: const TextStyle(color: Colors.white)),
                            ),
                            title: Text(step.title),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                              onPressed: () {
                                setState(() {
                                  _steps.removeAt(index);
                                });
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addStep,
        icon: const Icon(Icons.add),
        label: const Text('Add Step'),
        backgroundColor: DesignTokens.accentColor,
        foregroundColor: Colors.white,
      ),
    );
  }
}
