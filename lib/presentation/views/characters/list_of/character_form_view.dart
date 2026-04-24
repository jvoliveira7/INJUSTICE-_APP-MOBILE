import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../domain/models/character_entity.dart';
import '../../../controllers/characters_view_model.dart';
import '../../../widgets/account_attribute_card.dart';
import 'package:signals_flutter/signals_flutter.dart';

/// Tela de formulário para criar ou editar um personagem
class CharacterFormView extends StatefulWidget {
  final CharactersViewModel viewModel;
  final Character? character; // null = criar, não-nulo = editar

  const CharacterFormView({
    super.key,
    required this.viewModel,
    this.character,
  });

  @override
  State<CharacterFormView> createState() => _CharacterFormViewState();
}

class _CharacterFormViewState extends State<CharacterFormView> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  final _nameController = TextEditingController();
  final _nameFocus = FocusNode();

  bool get _isEditing => widget.character != null;

  // Campos do personagem
  CharacterClass _characterClass = CharacterClass.poderoso;
  CharacterRarity _rarity = CharacterRarity.prata;
  CharacterAlignment _alignment = CharacterAlignment.heroi;
  int _level = 1;
  int _threat = 0;
  int _attack = 0;
  int _health = 0;
  int _stars = 1;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _preencherCampos(widget.character!);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _nameController.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  void _preencherCampos(Character character) {
    _nameController.text = character.name;
    _characterClass = character.characterClass;
    _rarity = character.rarity;
    _alignment = character.alignment;
    _level = character.level;
    _threat = character.threat;
    _attack = character.attack;
    _health = character.health;
    _stars = character.stars;
  }

  bool _validateForm() {
    return _formKey.currentState!.validate();
  }

  Future<void> _salvar() async {
    if (!_validateForm()) return;

    final now = DateTime.now();

    final character = Character(
      id: _isEditing ? widget.character!.id : const Uuid().v4(),
      name: _nameController.text.trim(),
      characterClass: _characterClass,
      rarity: _rarity,
      alignment: _alignment,
      level: _level,
      threat: _threat,
      attack: _attack,
      health: _health,
      stars: _stars,
      createdAt: _isEditing ? widget.character!.createdAt : now,
      updatedAt: now,
    );

    if (_isEditing) {
      await widget.viewModel.commands.updateCharacter(character);
    } else {
      await widget.viewModel.commands.addCharacter(character);
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Personagem' : 'Novo Personagem'),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: AppSpacing.paddingLg,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.person,
                  size: 64,
                  color: Theme.of(context).colorScheme.onSecondary,
                ),
                const SizedBox(height: AppSpacing.lg),

                Text(
                  _isEditing
                      ? 'Edite os dados do personagem'
                      : 'Preencha os dados do novo personagem',
                  style: context.textStyles.bodyMedium?.withColor(
                    Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),

                // Nome
                TextFormField(
                  controller: _nameController,
                  focusNode: _nameFocus,
                  decoration: const InputDecoration(
                    labelText: 'Nome',
                    hintText: 'Digite o nome do personagem',
                    prefixIcon: Icon(Icons.badge),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nome é obrigatório';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),

                // Classe
                DropdownButtonFormField<CharacterClass>(
                  value: _characterClass,
                  decoration: const InputDecoration(
                    labelText: 'Classe',
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: CharacterClass.values.map((c) {
                    return DropdownMenuItem(
                      value: c,
                      child: Text(c.displayName),
                    );
                  }).toList(),
                  onChanged: (value) =>
                      setState(() => _characterClass = value!),
                ),
                const SizedBox(height: AppSpacing.md),

                // Raridade
                DropdownButtonFormField<CharacterRarity>(
                  value: _rarity,
                  decoration: const InputDecoration(
                    labelText: 'Raridade',
                    prefixIcon: Icon(Icons.auto_awesome),
                  ),
                  items: CharacterRarity.values.map((r) {
                    return DropdownMenuItem(
                      value: r,
                      child: Text(r.displayName),
                    );
                  }).toList(),
                  onChanged: (value) => setState(() => _rarity = value!),
                ),
                const SizedBox(height: AppSpacing.md),

                // Alinhamento
                DropdownButtonFormField<CharacterAlignment>(
                  value: _alignment,
                  decoration: const InputDecoration(
                    labelText: 'Alinhamento',
                    prefixIcon: Icon(Icons.balance),
                  ),
                  items: CharacterAlignment.values.map((a) {
                    return DropdownMenuItem(
                      value: a,
                      child: Text(a.displayName),
                    );
                  }).toList(),
                  onChanged: (value) => setState(() => _alignment = value!),
                ),
                const SizedBox(height: AppSpacing.md),

                // Level
                AccountAttributeCard(
                  icon: Icons.star,
                  iconColor: Theme.of(context).colorScheme.primary,
                  label: 'Level',
                  hint: '[1, 80]',
                  minValue: 1,
                  maxValue: 80,
                  value: _level,
                  onChanged: (value) => setState(() => _level = value),
                ),
                const SizedBox(height: 1),

                // Estrelas
                AccountAttributeCard(
                  icon: Icons.grade,
                  iconColor: Colors.amber,
                  label: 'Estrelas',
                  hint: '[1, 14]',
                  minValue: 1,
                  maxValue: 14,
                  value: _stars,
                  onChanged: (value) => setState(() => _stars = value),
                ),
                const SizedBox(height: 1),

                // Ameaça
                AccountAttributeCard(
                  icon: Icons.warning_amber,
                  iconColor: Colors.orange,
                  label: 'Ameaça',
                  hint: 'Min: 0',
                  minValue: 0,
                  maxValue: 999999,
                  value: _threat,
                  onChanged: (value) => setState(() => _threat = value),
                ),
                const SizedBox(height: 1),

                // Ataque
                AccountAttributeCard(
                  icon: Icons.flash_on,
                  iconColor: Colors.red,
                  label: 'Ataque',
                  hint: 'Min: 0',
                  minValue: 0,
                  maxValue: 999999,
                  value: _attack,
                  onChanged: (value) => setState(() => _attack = value),
                ),
                const SizedBox(height: 1),

                // Vida
                AccountAttributeCard(
                  icon: Icons.favorite,
                  iconColor: Colors.green,
                  label: 'Vida',
                  hint: 'Min: 0',
                  minValue: 0,
                  maxValue: 999999,
                  value: _health,
                  onChanged: (value) => setState(() => _health = value),
                ),
                const SizedBox(height: AppSpacing.md),

                // Botão salvar
                Watch((context) {
                  final isCreating =
                      widget.viewModel.commands.createCharacterCommand
                          .isExecuting.value;
                  final isUpdating =
                      widget.viewModel.commands.updateCharacterCommand
                          .isExecuting.value;
                  final isRunning = isCreating || isUpdating;

                  return ElevatedButton(
                    onPressed: isRunning ? null : _salvar,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md,
                      ),
                      foregroundColor:
                          Theme.of(context).colorScheme.onPrimary,
                    ),
                    child: isRunning
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Text(
                            _isEditing ? 'SALVAR' : 'CRIAR',
                            style: context.textStyles.titleMedium?.bold,
                          ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
