import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/api_client.dart';
import '../core/app_theme.dart';
import '../models/category_model.dart';
import '../models/idea_model.dart';
import '../providers/auth_provider.dart';
import '../providers/category_provider.dart';
import '../providers/idea_provider.dart';
import '../providers/profile_provider.dart';

class IdeaFormPage extends StatefulWidget {
  const IdeaFormPage({super.key, this.ideaId});

  final int? ideaId;

  bool get isEditMode => ideaId != null;

  @override
  State<IdeaFormPage> createState() => _IdeaFormPageState();
}

class _IdeaFormPageState extends State<IdeaFormPage> {
  static const int _maxImageBytes = 2 * 1024 * 1024; // 2 MB
  static const int _maxDocumentBytes = 5 * 1024 * 1024; // 5 MB

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _summaryController = TextEditingController();

  int? _selectedCategoryId;
  Uint8List? _imageBytes;
  String? _imageName;
  Uint8List? _documentBytes;
  String? _documentName;

  String _existingImageUrl = '';
  String _existingDocumentUrl = '';

  bool _initialLoading = false;
  String? _initialError;
  bool _submitting = false;

  String? _localImageError;
  String? _localDocumentError;
  Map<String, String> _serverErrors = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadInitialData();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _summaryController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    final categoryProvider = context.read<CategoryProvider>();
    if (categoryProvider.categories.isEmpty) {
      await categoryProvider.fetchCategories();
    }

    if (!widget.isEditMode || !mounted) return;

    setState(() {
      _initialLoading = true;
      _initialError = null;
    });

    try {
      final ideaProvider = context.read<IdeaProvider>();
      await ideaProvider.fetchIdeaDetail(widget.ideaId!);
      if (!mounted) return;

      final idea = ideaProvider.selectedIdea;
      if (idea == null || idea.id != widget.ideaId) {
        setState(() {
          _initialError = ideaProvider.detailError ?? 'Data ide tidak ditemukan.';
          _initialLoading = false;
        });
        return;
      }

      _applyExistingIdea(idea);
      setState(() => _initialLoading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _initialError = ApiClient.parseError(e).message;
        _initialLoading = false;
      });
    }
  }

  void _applyExistingIdea(IdeaModel idea) {
    _titleController.text = idea.title;
    _locationController.text = idea.location;
    _summaryController.text = idea.summary;
    _selectedCategoryId = idea.category?.id ??
        (idea.categoryId > 0 ? idea.categoryId : null);
    _existingImageUrl = idea.imageUrl;
    _existingDocumentUrl = idea.documentUrl;
  }

  Future<void> _pickImage() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['jpg', 'jpeg', 'png'],
      );
      if (files.isEmpty) return;

      final file = files.first;
      final ext = (file.extension ?? '').toLowerCase();

      if (!const ['jpg', 'jpeg', 'png'].contains(ext)) {
        setState(() {
          _localImageError = 'Format gambar harus JPG, JPEG, atau PNG.';
        });
        return;
      }

      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        setState(() {
          _localImageError = 'Gagal membaca file gambar.';
        });
        return;
      }
      if (bytes.lengthInBytes > _maxImageBytes) {
        setState(() {
          _localImageError = 'Ukuran gambar maksimal 2 MB.';
        });
        return;
      }

      setState(() {
        _imageBytes = bytes;
        _imageName = file.name;
        _localImageError = null;
        _serverErrors = Map.of(_serverErrors)..remove('image');
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _localImageError = 'Tidak dapat memilih file gambar.';
      });
    }
  }

  Future<void> _pickDocument() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf'],
      );
      if (files.isEmpty) return;

      final file = files.first;
      final ext = (file.extension ?? '').toLowerCase();

      if (ext != 'pdf') {
        setState(() {
          _localDocumentError = 'Dokumen harus berformat PDF.';
        });
        return;
      }

      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        setState(() {
          _localDocumentError = 'Gagal membaca file PDF.';
        });
        return;
      }
      if (bytes.lengthInBytes > _maxDocumentBytes) {
        setState(() {
          _localDocumentError = 'Ukuran dokumen PDF maksimal 5 MB.';
        });
        return;
      }

      setState(() {
        _documentBytes = bytes;
        _documentName = file.name;
        _localDocumentError = null;
        _serverErrors = Map.of(_serverErrors)..remove('document');
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _localDocumentError = 'Tidak dapat memilih file PDF.';
      });
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  Future<void> _submit() async {
    setState(() {
      _serverErrors = {};
      _localImageError = null;
      _localDocumentError = null;
    });

    final formValid = _formKey.currentState?.validate() ?? false;

    String? imageErr;
    if (!widget.isEditMode && _imageBytes == null) {
      imageErr = 'Gambar pendukung wajib diunggah.';
    }

    String? docErr;
    if (!widget.isEditMode && _documentBytes == null) {
      docErr = 'Dokumen PDF wajib diunggah.';
    }

    if (!formValid || imageErr != null || docErr != null) {
      setState(() {
        _localImageError = imageErr;
        _localDocumentError = docErr;
      });
      return;
    }

    setState(() => _submitting = true);

    try {
      final ideaProvider = context.read<IdeaProvider>();
      if (widget.isEditMode) {
        await ideaProvider.updateIdea(
          id: widget.ideaId!,
          title: _titleController.text,
          categoryId: _selectedCategoryId!,
          location: _locationController.text,
          summary: _summaryController.text,
          imageBytes: _imageBytes,
          imageName: _imageName,
          documentBytes: _documentBytes,
          documentName: _documentName,
        );
      } else {
        await ideaProvider.createIdea(
          title: _titleController.text,
          categoryId: _selectedCategoryId!,
          location: _locationController.text,
          summary: _summaryController.text,
          imageBytes: _imageBytes!,
          imageName: _imageName ?? 'image.jpg',
          documentBytes: _documentBytes!,
          documentName: _documentName ?? 'document.pdf',
        );
        if (!mounted) return;
        await context.read<ProfileProvider>().loadProfile(
          auth: context.read<AuthProvider>(),
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditMode
                ? 'Ide berhasil diperbarui.'
                : 'Ide baru berhasil diajukan.',
          ),
        ),
      );
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _serverErrors = e.fieldErrors;
        _submitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  void _clearServerError(String field) {
    if (_serverErrors.containsKey(field)) {
      setState(() {
        _serverErrors = Map.of(_serverErrors)..remove(field);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = context.watch<CategoryProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditMode ? 'Edit Ide' : 'Tambah Ide'),
      ),
      body: SafeArea(
        top: false,
        child: _buildBody(context, categoryProvider),
      ),
    );
  }

  Widget _buildBody(BuildContext context, CategoryProvider categoryProvider) {
    if (_initialLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_initialError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 44,
                color: AppTheme.danger,
              ),
              const SizedBox(height: 12),
              Text(
                _initialError!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadInitialData,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final categories = categoryProvider.categories;
    final validCategoryId =
        categories.any((c) => c.id == _selectedCategoryId)
            ? _selectedCategoryId
            : null;
    final imageErrorText = _localImageError ?? _serverErrors['image'];
    final documentErrorText = _localDocumentError ?? _serverErrors['document'];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Informasi Ide',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _titleController,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => _clearServerError('title'),
                      decoration: InputDecoration(
                        labelText: 'Judul Ide *',
                        hintText: 'Contoh: Taman Pintar Ramah Lingkungan',
                        errorText: _serverErrors['title'],
                      ),
                      validator: (val) {
                        final text = val?.trim() ?? '';
                        if (text.isEmpty) return 'Judul ide wajib diisi.';
                        if (text.length < 3) {
                          return 'Judul ide minimal 3 karakter.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    _CategoryDropdownField(
                      categories: categories,
                      selectedCategoryId: validCategoryId,
                      loading: categoryProvider.loading,
                      errorText: _serverErrors['category_id'],
                      onChanged: (val) {
                        _clearServerError('category_id');
                        setState(() => _selectedCategoryId = val);
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _locationController,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => _clearServerError('location'),
                      decoration: InputDecoration(
                        labelText: 'Lokasi *',
                        hintText: 'Contoh: Bandung Wetan',
                        prefixIcon: const Icon(
                          Icons.location_on_outlined,
                          color: AppTheme.primary,
                          size: 20,
                        ),
                        errorText: _serverErrors['location'],
                      ),
                      validator: (val) {
                        if ((val?.trim() ?? '').isEmpty) {
                          return 'Lokasi wajib diisi.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _summaryController,
                      minLines: 4,
                      maxLines: 7,
                      keyboardType: TextInputType.multiline,
                      onChanged: (_) => _clearServerError('summary'),
                      decoration: InputDecoration(
                        labelText: 'Ringkasan Ide *',
                        hintText:
                            'Jelaskan latar belakang, tujuan, dan manfaat ide Anda...',
                        alignLabelWithHint: true,
                        errorText: _serverErrors['summary'],
                      ),
                      validator: (val) {
                        final text = val?.trim() ?? '';
                        if (text.isEmpty) return 'Ringkasan ide wajib diisi.';
                        if (text.length < 10) {
                          return 'Ringkasan minimal 10 karakter.';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: imageErrorText != null
                        ? AppTheme.danger
                        : AppTheme.border,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.isEditMode
                          ? 'Gambar Pendukung (Opsional saat edit)'
                          : 'Gambar Pendukung *',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Format JPG, JPEG, atau PNG (maksimal 2 MB).',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AspectRatio(
                        aspectRatio: 16 / 10,
                        child: _buildImagePreview(),
                      ),
                    ),
                    if (_imageName != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'File baru: $_imageName (${_formatFileSize(_imageBytes!.lengthInBytes)})',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.primary,
                        ),
                      ),
                    ] else if (widget.isEditMode &&
                        _existingImageUrl.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      const Text(
                        'Gambar lama tetap dipakai jika tidak diganti.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _submitting ? null : _pickImage,
                          icon: const Icon(Icons.image_outlined, size: 18),
                          label: Text(
                            (_imageBytes != null ||
                                    (widget.isEditMode &&
                                        _existingImageUrl.isNotEmpty))
                                ? 'Ganti Gambar'
                                : 'Pilih Gambar',
                          ),
                        ),
                        if (_imageBytes != null && widget.isEditMode)
                          TextButton(
                            onPressed: _submitting
                                ? null
                                : () => setState(() {
                                      _imageBytes = null;
                                      _imageName = null;
                                      _localImageError = null;
                                    }),
                            child: const Text('Batal Ganti'),
                          ),
                      ],
                    ),
                    if (imageErrorText != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        imageErrorText,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.danger,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: documentErrorText != null
                        ? AppTheme.danger
                        : AppTheme.border,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.isEditMode
                          ? 'Dokumen PDF (Opsional saat edit)'
                          : 'Dokumen PDF *',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Format PDF (maksimal 5 MB).',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.picture_as_pdf_outlined,
                            color: AppTheme.primary,
                            size: 24,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _documentName != null
                                  ? '$_documentName (${_formatFileSize(_documentBytes!.lengthInBytes)})'
                                  : (widget.isEditMode &&
                                          _existingDocumentUrl.isNotEmpty)
                                      ? 'Dokumen PDF lama tersimpan (tetap dipakai jika tidak diganti).'
                                      : 'Belum ada dokumen PDF dipilih.',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: _documentName != null
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: _documentName != null
                                    ? AppTheme.textPrimary
                                    : AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _submitting ? null : _pickDocument,
                          icon: const Icon(Icons.upload_file_rounded, size: 18),
                          label: Text(
                            (_documentBytes != null ||
                                    (widget.isEditMode &&
                                        _existingDocumentUrl.isNotEmpty))
                                ? 'Ganti PDF'
                                : 'Pilih PDF',
                          ),
                        ),
                        if (_documentBytes != null && widget.isEditMode)
                          TextButton(
                            onPressed: _submitting
                                ? null
                                : () => setState(() {
                                      _documentBytes = null;
                                      _documentName = null;
                                      _localDocumentError = null;
                                    }),
                            child: const Text('Batal Ganti'),
                          ),
                      ],
                    ),
                    if (documentErrorText != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        documentErrorText,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.danger,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _submitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                  ),
                  icon: _submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_outlined, size: 20),
                  label: Text(
                    _submitting
                        ? 'Menyimpan...'
                        : (widget.isEditMode
                            ? 'Simpan Perubahan'
                            : 'Kirim Ide'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    if (_imageBytes != null) {
      return Image.memory(_imageBytes!, fit: BoxFit.cover);
    }

    if (widget.isEditMode && _existingImageUrl.isNotEmpty) {
      return Image.network(
        _existingImageUrl,
        fit: BoxFit.cover,
        webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return _imagePlaceholder(
            icon: Icons.image_outlined,
            label: 'Memuat gambar...',
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return _imagePlaceholder(
            icon: Icons.broken_image_outlined,
            label: 'Gagal memuat gambar lama',
          );
        },
      );
    }

    return _imagePlaceholder(
      icon: Icons.add_photo_alternate_outlined,
      label: 'Pratinjau gambar akan tampil di sini',
    );
  }

  Widget _imagePlaceholder({
    required IconData icon,
    required String label,
  }) {
    return Container(
      color: const Color(0xFFF1F5F9),
      padding: const EdgeInsets.all(16),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 36, color: AppTheme.textSecondary),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryDropdownField extends StatelessWidget {
  const _CategoryDropdownField({
    required this.categories,
    required this.selectedCategoryId,
    required this.loading,
    required this.errorText,
    required this.onChanged,
  });

  final List<CategoryModel> categories;
  final int? selectedCategoryId;
  final bool loading;
  final String? errorText;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      key: ValueKey(selectedCategoryId),
      initialValue: selectedCategoryId,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Kategori *',
        hintText: loading ? 'Memuat kategori...' : 'Pilih kategori',
        errorText: errorText,
      ),
      items: categories
          .map(
            (cat) => DropdownMenuItem<int>(
              value: cat.id,
              child: Text(cat.name, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: loading ? null : onChanged,
      validator: (val) {
        if (val == null) return 'Kategori wajib dipilih.';
        return null;
      },
    );
  }
}
