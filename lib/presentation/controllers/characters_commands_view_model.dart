import '../../core/failure/failure.dart';
import '../../core/patterns/command.dart';
import '../../domain/models/character_entity.dart';
import '../commands/character_commands.dart';
import 'characters_state_viewmodel.dart';
import 'package:signals_flutter/signals_flutter.dart';

class CharactersCommandsViewModel {
  final CharactersStateViewmodel state;
  final GetAllCharactersCommand _getAccountCommand;
  final CreateCharacterCommand _createCharacterCommand;
  final UpdateCharacterCommand _updateCharacterCommand;
  final DeleteCharacterCommand _deleteCharacterCommand;

  CharactersCommandsViewModel({
    required this.state,
    required GetAllCharactersCommand getAccountCommand,
    required CreateCharacterCommand createCharacterCommand,
    required UpdateCharacterCommand updateCharacterCommand,
    required DeleteCharacterCommand deleteCharacterCommand,
  })  : _getAccountCommand = getAccountCommand,
        _createCharacterCommand = createCharacterCommand,
        _updateCharacterCommand = updateCharacterCommand,
        _deleteCharacterCommand = deleteCharacterCommand {
    _observeGetAllCharacters();
    _observeCreateCharacter();
    _observeUpdateCharacter();
    _observeDeleteCharacter();
  }

  // ========================================================
  //   GETTERS PARA WIDGETS USAREM DIRETAMENTE OS COMANDOS
  // ========================================================
  GetAllCharactersCommand get getAllCharactersCommand => _getAccountCommand;
  CreateCharacterCommand get createCharacterCommand => _createCharacterCommand;
  UpdateCharacterCommand get updateCharacterCommand => _updateCharacterCommand;
  DeleteCharacterCommand get deleteCharacterCommand => _deleteCharacterCommand;

  // ========================================================
  //   MÉTODO GENÉRICO DE OBSERVAÇÃO DE COMANDOS
  // ========================================================
  void _observeCommand<T>(
    Command<T, Failure> command, {
    required void Function(T data) onSuccess,
    void Function(Failure err)? onFailure,
  }) {
    effect(() {
      if (command.isExecuting.value) return;

      final result = command.result.value;
      if (result == null) return;

      result.fold(
        onSuccess: (data) {
          state.clearMessage();
          onSuccess(data);
          command.clear();
        },
        onFailure: (err) {
          state.setMessage(err.msg);
          if (onFailure != null) onFailure(err);
          command.clear();
        },
      );
    });
  }

  // ========================================================
  //   OBSERVERS ESPECÍFICOS
  // ========================================================

  void _observeGetAllCharacters() {
    _observeCommand<List<Character>>(
      _getAccountCommand,
      onSuccess: (characters) {
        state.clearMessage();
        state.state.value = characters;
      },
      onFailure: (err) => state.setMessage(err.msg),
    );
  }

  void _observeCreateCharacter() {
    _observeCommand<Character>(
      _createCharacterCommand,
      onSuccess: (newCharacter) {
        final currentList = state.state.value;
        state.state.value = [...currentList, newCharacter];
      },
      onFailure: (err) => state.setMessage(err.msg),
    );
  }

  void _observeUpdateCharacter() {
    _observeCommand<Character>(
      _updateCharacterCommand,
      onSuccess: (updatedCharacter) {
        final currentList = List<Character>.from(state.state.value);
        final index = currentList.indexWhere((c) => c.id == updatedCharacter.id);
        if (index >= 0) {
          currentList[index] = updatedCharacter;
          state.state.value = currentList;
        }
      },
      onFailure: (err) => state.setMessage(err.msg),
    );
  }

  void _observeDeleteCharacter() {
    _observeCommand<Character>(
      _deleteCharacterCommand,
      onSuccess: (deletedCharacter) {
        final currentList = state.state.value;
        state.state.value =
            currentList.where((c) => c.id != deletedCharacter.id).toList();
      },
      onFailure: (err) => state.setMessage(err.msg),
    );
  }

  // ========================================================
  //   MÉTODOS PÚBLICOS (CHAMADOS PELOS WIDGETS)
  // ========================================================

  Future<void> fetchCharacters() async {
    state.clearMessage();
    await _getAccountCommand.executeWith(());
  }

  Future<void> addCharacter(Character character) async {
    state.clearMessage();
    await _createCharacterCommand.executeWith((character: character));
  }

  Future<void> updateCharacter(Character character) async {
    state.clearMessage();
    await _updateCharacterCommand.executeWith((character: character));
  }

  Future<void> deleteCharacter(String id) async {
    state.clearMessage();
    await _deleteCharacterCommand.executeWith((id: id));
  }
}
