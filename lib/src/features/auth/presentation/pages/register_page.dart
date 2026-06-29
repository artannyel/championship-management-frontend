import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/theme.dart';
import '../../data/datasources/auth_remote_data_source.dart' show WebImageCache;
import '../controllers/auth_state_notifier.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _selectedPhotoPath;
  Uint8List? _webImageBytes;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _birthDateController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _selectBirthDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.primaryGreen,
              onPrimary: Colors.black,
              surface: AppTheme.cardColor,
              onSurface: AppTheme.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        // Format dd/MM/yyyy
        final monthStr = picked.month.toString().padLeft(2, '0');
        final dayStr = picked.day.toString().padLeft(2, '0');
        _birthDateController.text = "$dayStr/$monthStr/${picked.year}";
      });
    }
  }

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
      );

      if (image == null) return;

      // Validate extension
      final extension = image.name.split('.').last.toLowerCase();
      final allowedExtensions = ['jpg', 'jpeg', 'png', 'heic'];
      
      final int sizeInBytes = await image.length();
      final bool isValidSize = sizeInBytes <= 10 * 1024 * 1024; // 10MB
      final bool isValidExtension = allowedExtensions.contains(extension);

      if (!isValidSize || !isValidExtension) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Não foi possível carregar a imagem. Certifique-se de que é um formato válido (JPG, PNG, HEIC) e menor que 10MB.',
              ),
              backgroundColor: AppTheme.errorRed,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }

      if (kIsWeb) {
        final bytes = await image.readAsBytes();
        setState(() {
          _webImageBytes = bytes;
          _selectedPhotoPath = image.name;
        });
        WebImageCache.bytes = bytes;
        WebImageCache.fileName = image.name;
      } else {
        setState(() {
          _selectedPhotoPath = image.path;
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Foto selecionada com sucesso.'),
            backgroundColor: AppTheme.primaryGreen,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Não foi possível carregar a imagem. Certifique-se de que é um formato válido (JPG, PNG, HEIC) e menor que 10MB.',
            ),
            backgroundColor: AppTheme.errorRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _removeImage() {
    setState(() {
      _selectedPhotoPath = null;
      _webImageBytes = null;
    });
    if (kIsWeb) {
      WebImageCache.bytes = null;
      WebImageCache.fileName = null;
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      final parts = _birthDateController.text.split('/');
      final formattedBirthDate = "${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}";

      ref.read(authStateProvider.notifier).register(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            username: _usernameController.text.trim(),
            birthDate: formattedBirthDate,
            password: _passwordController.text,
            passwordConfirmation: _confirmPasswordController.text,
            role: 'player',
            profilePhotoPath: _selectedPhotoPath,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);

    ref.listen<AuthState>(authStateProvider, (previous, next) {
      if (next is AuthErrorState) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.message),
            backgroundColor: AppTheme.errorRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    final isLoading = authState is AuthLoading;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Criar Conta'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Photo Upload Picker Widget
                    Center(
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: isLoading ? null : _pickImage,
                            child: Container(
                              height: 100,
                              width: 100,
                              decoration: BoxDecoration(
                                color: AppTheme.cardColor,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _selectedPhotoPath != null
                                      ? AppTheme.primaryGreen
                                      : Colors.white.withOpacity(0.1),
                                  width: 2.5,
                                ),
                                boxShadow: _selectedPhotoPath != null
                                    ? [
                                        BoxShadow(
                                          color: AppTheme.primaryGreen.withOpacity(0.3),
                                          blurRadius: 10,
                                          spreadRadius: 2,
                                        )
                                      ]
                                    : [],
                              ),
                              child: ClipOval(
                                child: _selectedPhotoPath != null
                                    ? (kIsWeb
                                        ? (_webImageBytes != null
                                            ? Image.memory(
                                                _webImageBytes!,
                                                fit: BoxFit.cover,
                                                errorBuilder: (context, error, stackTrace) => const Icon(
                                                  Icons.image,
                                                  size: 50,
                                                  color: AppTheme.textSecondary,
                                                ),
                                              )
                                            : const SizedBox())
                                        : Image.file(
                                            File(_selectedPhotoPath!),
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) => const Icon(
                                              Icons.image,
                                              size: 50,
                                              color: AppTheme.textSecondary,
                                            ),
                                          ))
                                    : const Icon(
                                        Icons.add_a_photo_outlined,
                                        size: 36,
                                        color: AppTheme.textSecondary,
                                      ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: isLoading ? null : _pickImage,
                            child: Text(
                              _selectedPhotoPath != null
                                  ? 'Alterar foto'
                                  : 'Selecionar foto de perfil',
                              style: const TextStyle(
                                color: AppTheme.primaryGreen,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (_selectedPhotoPath != null)
                            TextButton(
                              onPressed: isLoading ? null : _removeImage,
                              child: const Text(
                                'Remover foto',
                                style: TextStyle(
                                  color: AppTheme.errorRed,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Nome field
                    TextFormField(
                      controller: _nameController,
                      enabled: !isLoading,
                      decoration: const InputDecoration(
                        labelText: 'Nome',
                        hintText: 'Digite seu nome completo',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Este campo é obrigatório.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Email field
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      enabled: !isLoading,
                      decoration: const InputDecoration(
                        labelText: 'E-mail',
                        hintText: 'Digite seu e-mail',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Este campo é obrigatório.';
                        }
                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                          return 'Por favor, insira um e-mail válido.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Username field (alphanumeric/dashes only, no spaces)
                    TextFormField(
                      controller: _usernameController,
                      enabled: !isLoading,
                      decoration: const InputDecoration(
                        labelText: 'Nome de usuário',
                        hintText: 'Ex: joaodoe',
                        prefixIcon: Icon(Icons.alternate_email_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Este campo é obrigatório.';
                        }
                        if (!RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(value)) {
                          return 'O nome de usuário deve conter apenas letras, números, hífen ou underline (sem espaços).';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Birthdate calendar picker
                    TextFormField(
                      controller: _birthDateController,
                      readOnly: true,
                      enabled: !isLoading,
                      decoration: const InputDecoration(
                        labelText: 'Data de nascimento',
                        hintText: 'Selecione sua data de nascimento',
                        prefixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                      onTap: () => _selectBirthDate(context),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Este campo é obrigatório.';
                        }
                        try {
                          final parts = value.split('/');
                          if (parts.length != 3) {
                            return 'Por favor, insira uma data de nascimento válida.';
                          }
                          final day = int.tryParse(parts[0]);
                          final month = int.tryParse(parts[1]);
                          final year = int.tryParse(parts[2]);
                          if (day == null || month == null || year == null) {
                            return 'Por favor, insira uma data de nascimento válida.';
                          }
                          final parsedDate = DateTime(year, month, day);
                          if (parsedDate.year != year || parsedDate.month != month || parsedDate.day != day) {
                            return 'Por favor, insira uma data de nascimento válida.';
                          }
                          if (parsedDate.isAfter(DateTime.now()) || parsedDate.year < 1900) {
                            return 'Por favor, insira uma data de nascimento válida.';
                          }
                        } catch (_) {
                          return 'Por favor, insira uma data de nascimento válida.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Password field
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      enabled: !isLoading,
                      decoration: InputDecoration(
                        labelText: 'Senha',
                        hintText: 'Digite sua senha',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Este campo é obrigatório.';
                        }
                        if (value.length < 8) {
                          return 'A senha deve ter pelo menos 8 caracteres.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Confirm Password field
                    TextFormField(
                      controller: _confirmPasswordController,
                      obscureText: _obscureConfirmPassword,
                      enabled: !isLoading,
                      decoration: InputDecoration(
                        labelText: 'Confirmar Senha',
                        hintText: 'Confirme sua senha',
                        prefixIcon: const Icon(Icons.lock_reset_outlined),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirmPassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscureConfirmPassword = !_obscureConfirmPassword;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Este campo é obrigatório.';
                        }
                        if (value != _passwordController.text) {
                          return 'As senhas não coincidem.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 40),

                    // Register button
                    ElevatedButton(
                      onPressed: isLoading ? null : _submit,
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                              ),
                            )
                          : const Text('Cadastrar'),
                    ),
                    const SizedBox(height: 24),

                    // Redirect back to login
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Já tem uma conta? ',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                        TextButton(
                          onPressed: isLoading
                              ? null
                              : () {
                                  context.pop();
                                },
                          child: const Text(
                            'Entrar',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
